# Arena Vendor App (Flutter + Firebase)

The vendor side of the Stadium Arena Match Booking project. No login. The vendor can add and delete shows, see which seats are booked (live), and gets a phone notification on every booking.

> Status: the code passes the Dart parser, but I couldn't run it on a device. If you hit a compile error, send it to me and I'll fix it.

## 1. What each file does

| File | Job |
|---|---|
| `main.dart` | Starts Firebase + notifications, opens the home screen |
| `constants.dart` | 47 seats, max 5 slots, seats per row (change it to match Figure 1) |
| `theme.dart` | Colours and theme |
| `models/show.dart` | The `Show` object = one Firestore document |
| `services/firestore_service.dart` | ALL database calls (add/delete show, watch booked seats...) |
| `services/notification_service.dart` | Listens for new bookings, shows the phone notification |
| `screens/shows_screen.dart` | Home: live list of shows |
| `screens/add_show_screen.dart` | Form: image (gallery or camera), title, description, date, up to 5 time slots |
| `screens/show_details_screen.dart` | One show + its sessions, each with "x of 47 seats booked" |
| `screens/session_seats_screen.dart` | Live seat map of one session |
| `widgets/` | Reusable pieces: show card, seat grid, image, delete dialog |

## 2. One-time setup

**1. Tools.** Install Flutter and Android Studio (for the emulator), or use a real phone with USB debugging. Run `flutter doctor` until Android has a green tick. You also need Node.js for the Firebase CLI.

**2. Firebase project.** ONE project for the whole team, both apps use it. Whoever does the database: console.firebase.google.com, create a project, then Build > Firestore Database > Create database > start in **test mode**. Add everyone under Project settings > Users and permissions.

**3. Install the CLIs.**
```
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

**4. Create the app and connect it to Firebase.**
```
flutter create vendor_app
cd vendor_app
flutterfire configure
```
Pick the team's project and tick Android (and iOS if you have a Mac). This creates `lib/firebase_options.dart`.

**5. Add the packages.**
```
flutter pub add firebase_core cloud_firestore image_picker flutter_local_notifications intl
```

**6. Copy the code.** Copy this zip's `lib/` folder into your project's `lib/`. Replace `main.dart`, keep `firebase_options.dart`.

**7. Android settings** (the notifications package needs them). Open `android/app/build.gradle.kts` and:
- inside `android { compileOptions { ... } }` add `isCoreLibraryDesugaringEnabled = true` and set both Java versions to `JavaVersion.VERSION_17`
- if there is a `kotlinOptions { jvmTarget = ... }` block, set it to `JavaVersion.VERSION_17.toString()`
- inside `defaultConfig { ... }` set `minSdk = 24`
- at the very bottom of the file add:
```kotlin
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```
(If Gradle says it needs a newer desugar version, use the number it asks for. If your file looks different from this, send it to me.)

Then open `android/app/src/main/AndroidManifest.xml` and add this line just above `<application`:
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

**8. iOS only** (needs a Mac). In `ios/Runner/Info.plist` add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` with any short text.

**9. Run.** `flutter run` (the first build takes several minutes). Use `flutter devices` to list devices and `flutter run -d <id>` to pick one.

## 3. Database contract (send this to the other 4 teammates)

```
shows/{showId}                          written by the VENDOR app
    title, description        text
    imageBase64               text   (poster, shrunk JPEG as base64)
    date                      timestamp
    timeSlots                 list of text, e.g. ["10:00 AM Matinee", "2:00 PM Afternoon Session"]
    totalSeats                47
    createdAt                 server timestamp

shows/{showId}/sessions/{slotIndex}     created by the VENDOR app, ids are "0", "1", "2"...
    slotLabel                 text
    bookedSeats               list of numbers, e.g. [12, 13]

bookings/{autoId}                       written by the CUSTOMER app
    showId, showTitle         text
    slotIndex                 number (0 = first time slot)
    slotLabel                 text
    seats                     list of numbers
    userEmail                 text
    createdAt                 server timestamp
```

- The images are base64 text inside the show document because Firebase Storage now needs the paid Blaze plan, and one Firestore document can hold 1 MB.
- **Booking must be one transaction** so two users can't take the same seat. The customer app should also listen to the session document with `.snapshots()` and grey out seats in `bookedSeats` (that is the real-time blocking).

```dart
Future<void> bookSeats({
  required String showId,
  required String showTitle,
  required int slotIndex,
  required String slotLabel,
  required List<int> seats,
  required String userEmail,
}) async {
  final db = FirebaseFirestore.instance;
  final sessionRef =
      db.collection('shows').doc(showId).collection('sessions').doc('$slotIndex');
  final bookingRef = db.collection('bookings').doc();

  await db.runTransaction((tx) async {
    final session = await tx.get(sessionRef);
    final already = List<int>.from(session.data()?['bookedSeats'] ?? []);
    if (seats.any(already.contains)) {
      throw Exception('Some of these seats were just taken');
    }
    tx.update(sessionRef, {'bookedSeats': FieldValue.arrayUnion(seats)});
    tx.set(bookingRef, {
      'showId': showId,
      'showTitle': showTitle,
      'slotIndex': slotIndex,
      'slotLabel': slotLabel,
      'seats': seats,
      'userEmail': userEmail,
      'createdAt': FieldValue.serverTimestamp(),
    });
  });
}
```

- Test mode rules **expire after 30 days**. Before the demo, the database people should replace them. The vendor app has no login, so something like:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /shows/{showId} {
      allow read, create, delete: if true;
      match /sessions/{slot} {
        allow read, create, delete: if true;
        allow update: if request.auth != null;
      }
    }
    match /bookings/{id} {
      allow read, delete: if true;
      allow create: if request.auth != null;
    }
  }
}
```

## 4. Test it (same as the project scenario)

1. Vendor app: Add show, pick a poster (gallery or camera), choose a date, add two time slots (2:00 PM and 7:00 PM), Publish.
2. Customer app, user 1: log in, open the show, pick the 7 PM slot, book seats #12 and #13. The vendor phone shows a notification like "7:00 PM: 2 of 47 seats booked".
3. Customer app, user 2: same show and slot, book other seats. Second notification with the new total. If user 1's seat screen is open, #12 and #13 are already blocked there.
4. Vendor app: open the show, tap the 7 PM session, the booked seats are orange. Keep that screen open while a customer books and watch it update by itself.

## 5. How it works (for the project discussion)

- **Widgets.** Everything on screen is a widget. `StatelessWidget` = never changes by itself (`ShowCard`). `StatefulWidget` = holds data that changes and calls `setState()` to redraw (`AddShowScreen` holds the picked image, date and slots).
- **Real time.** Firestore's `.snapshots()` gives a `Stream` that emits every time the data changes. `StreamBuilder` rebuilds the UI on each emit. That is why the seat map and the shows list update with no refresh button.
- **`async` / `await`.** Database and picker calls take time and return a `Future`. `await` pauses that function until the result is ready, without freezing the app.
- **Why `FirestoreService`?** UI and database code stay separate. Screens call methods, only that file knows Firestore.
- **Images.** `image_picker` gets the picture from the gallery or camera, shrunk to 1000px and quality 70, then `base64Encode` turns it into text for the show document.
- **Batch writes.** Adding a show saves the show and its session documents together, all or nothing. Deleting removes the sessions and bookings too, because Firestore doesn't delete sub-collections on its own.
- **Notifications.** `NotificationService` listens to `bookings`. A new booking document means: read how many seats that session has, then show a local notification. It works while the app is open or in the background. Real push when the app is fully closed needs Firebase Cloud Messaging plus a Cloud Function (paid plan).
- **Constants.** 47 seats and 5 slots live in `constants.dart`.

## 6. If something breaks

| Problem | Fix |
|---|---|
| `requires core library desugaring to be enabled` | Step 7 isn't done or isn't saved |
| `firebase_options.dart` not found | Run `flutterfire configure` inside the project |
| `permission-denied` from Firestore | Rules problem, or test mode expired |
| Shows list stays empty | Firestore database not created, or `flutterfire configure` picked the wrong project |
| No notification | Allow notifications for the app in phone settings. The app must be running. The booking document needs `showId` and `slotIndex` |
| Errors about positional arguments in `initialize` / `show` | Old notifications package: `flutter pub upgrade --major-versions flutter_local_notifications` |
| "That image is too large" | Pick a smaller picture |
