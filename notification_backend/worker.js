const PROJECT = 'arena-vendor-app';
const TOPIC = 'arena_vendor_demo_v1';
const b64 = bytes => btoa(String.fromCharCode(...bytes)).replace(/=/g,'').replace(/\+/g,'-').replace(/\//g,'_');
const enc = s => b64(new TextEncoder().encode(s));
const reply = (status, body) => Response.json(body, {status});
let cachedToken;
async function accessToken(env) {
  if (cachedToken && cachedToken.exp > Date.now() + 60000) return cachedToken.token;
  const sa = JSON.parse(env.FIREBASE_SERVICE_ACCOUNT);
  if (sa.project_id !== PROJECT) throw new Error('Wrong service account project');
  const now = Math.floor(Date.now()/1000);
  const unsigned = enc(JSON.stringify({alg:'RS256',typ:'JWT'})) + '.' + enc(JSON.stringify({iss:sa.client_email,scope:'https://www.googleapis.com/auth/firebase.messaging',aud:'https://oauth2.googleapis.com/token',iat:now,exp:now+3600}));
  const der = Uint8Array.from(atob(sa.private_key.replace(/-----BEGIN PRIVATE KEY-----|-----END PRIVATE KEY-----|\s/g,'')), c=>c.charCodeAt(0));
  const key = await crypto.subtle.importKey('pkcs8',der,{name:'RSASSA-PKCS1-v1_5',hash:'SHA-256'},false,['sign']);
  const sig = await crypto.subtle.sign('RSASSA-PKCS1-v1_5',key,new TextEncoder().encode(unsigned));
  const res = await fetch('https://oauth2.googleapis.com/token',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:new URLSearchParams({grant_type:'urn:ietf:params:oauth:grant-type:jwt-bearer',assertion:unsigned+'.'+b64(new Uint8Array(sig))})});
  if (!res.ok) throw new Error('OAuth failed: '+res.status);
  const t=await res.json(); cachedToken={token:t.access_token,exp:Date.now()+t.expires_in*1000}; return cachedToken.token;
}

function verifiedClaims(token) {
  // Only called AFTER Firestore has verified this exact token and authorized the read.
  const s=token.split('.')[1].replace(/-/g,'+').replace(/_/g,'/');
  return JSON.parse(new TextDecoder().decode(Uint8Array.from(atob(s.padEnd(Math.ceil(s.length/4)*4,'=')),c=>c.charCodeAt(0))));
}
export default { async fetch(request,env) {
  const url=new URL(request.url);
  if(request.method==='GET' && url.pathname==='/') return reply(200,{service:'Arena notifications',status:'ready'});
  if(request.method!=='POST' || url.pathname!=='/notify') return reply(404,{error:'Not found'});
  const auth=request.headers.get('Authorization')||'';
  if(!/^Bearer [A-Za-z0-9_.-]+$/.test(auth)) return reply(401,{error:'Firebase token required'});
  let body;
  try { body=JSON.parse(await request.text()); } catch { return reply(400,{error:'Invalid JSON'}); }
  const id=body?.bookingId;
  if(typeof id!=='string'|| !/^[A-Za-z0-9_-]{1,128}$/.test(id)) return reply(400,{error:'Invalid booking ID'});
  try {
    const result=await fetch(`https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents/bookings/${id}`,{headers:{Authorization:auth}});
    if(!result.ok) return reply(result.status===404?404:403,{error:'Booking not accessible'});
    const booking=(await result.json()).fields;
    const claims=verifiedClaims(auth.slice(7));
    if(claims.firebase?.sign_in_provider!=='password'||booking?.userId?.stringValue!==claims.sub) return reply(403,{error:'Not booking owner'});
    const created=Date.parse(booking.createdAt?.timestampValue);
    if(!Number.isFinite(created)||Date.now()-created>15*60*1000||created>Date.now()+60000) return reply(409,{error:'Booking is not recent'});
    const token=await accessToken(env);
    // Unique primary key prevents repeated requests sending repeated notifications.
    const inserted=await env.DB.prepare('INSERT OR IGNORE INTO notifications (booking_id, created_at) VALUES (?, ?)').bind(id,Date.now()).run();
    if(inserted.meta.changes===0) return reply(200,{status:'already_requested'});
    let res;
    try {
      res=await fetch(`https://fcm.googleapis.com/v1/projects/${PROJECT}/messages:send`,{method:'POST',headers:{Authorization:'Bearer '+token,'Content-Type':'application/json'},body:JSON.stringify({message:{topic:TOPIC,notification:{title:'New Arena reservation',body:'Tap to view the reservation and live seats.'},data:{bookingId:id},android:{priority:'HIGH',notification:{channel_id:'new_bookings',tag:id}}}})});
    } catch(e) {
      // Ambiguous outcome: preserve the claim to avoid duplicate delivery.
      console.error('FCM network failure'); return reply(502,{error:'Delivery status unknown'});
    }
    if(!res.ok) { console.error('FCM rejected request',res.status); await env.DB.prepare('DELETE FROM notifications WHERE booking_id = ?').bind(id).run(); return reply(502,{error:'FCM rejected request'}); }
    return reply(200,{status:'accepted'});
  } catch(e) { console.error('Notification processing failed',e.message); return reply(500,{error:'Notification processing failed'}); }
}};
