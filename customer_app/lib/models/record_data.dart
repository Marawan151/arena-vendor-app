/// Plain application data, not a Firestore snapshot.
class RecordData {
  final String id;
  final bool exists;
  final Map<String, dynamic> _fields;
  RecordData(this.id, Map<String, dynamic> fields, {this.exists = true})
    : _fields = Map<String, dynamic>.unmodifiable(fields);
  Map<String, dynamic> data() => _fields;
}
