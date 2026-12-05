
import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../constants.dart';
import '../services/firestore_service.dart';
import '../utils/format.dart';

class _Slot {
  final TimeOfDay time;
  final String name;

  const _Slot(this.time, this.name);

  int get minutes => time.hour * 60 + time.minute;

  String get label =>
      name.isEmpty ? formatTime(time) : '${formatTime(time)} $name';
}

class AddShowScreen extends StatefulWidget {
  const AddShowScreen({super.key});

  @override
  State<AddShowScreen> createState() => _AddShowScreenState();
}

class _AddShowScreenState extends State<AddShowScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _slotNameCtrl = TextEditingController();
  final _picker = ImagePicker();

  Uint8List? _imageBytes;
  DateTime? _date;
  final List<_Slot> _slots = [];
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _slotNameCtrl.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 70,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (!mounted) return;

      setState(() => _imageBytes = bytes);
    } catch (error) {
      _toast('Could not get the image: $error');
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );

    if (picked == null || !mounted) return;

    setState(() => _date = picked);
  }

  Future<void> _addSlot() async {
    if (_slots.length >= kMaxSlots) {
      _toast('A show can have at most $kMaxSlots time slots.');
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 14, minute: 0),
    );

    if (time == null || !mounted) return;

    final slot = _Slot(time, _slotNameCtrl.text.trim());

    if (_slots.any((s) => s.minutes == slot.minutes)) {
      _toast('You already have a slot at ${formatTime(time)}.');
      return;
    }

    setState(() {
      _slots.add(slot);
      _slots.sort((a, b) => a.minutes.compareTo(b.minutes));
      _slotNameCtrl.clear();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageBytes == null) {
      _toast('Add an image for the show.');
      return;
    }

    if (_date == null) {
      _toast('Choose the show date.');
      return;
    }

    if (_slots.isEmpty) {
      _toast('Add at least one time slot.');
      return;
    }

    final imageBase64 = base64Encode(_imageBytes!);
    if (imageBase64.length > 900000) {
      _toast('Image too large. Choose a smaller image.');
      return;
    }

    setState(() => _saving = true);

    try {
      await FirestoreService.instance.addShow(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        date: _date!,
        timeSlots: _slots.map((s) => s.label).toList(),
        imageBase64: imageBase64,
      );

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Show published')),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => _saving = false);
      _toast('Could not publish the show: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Add show')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: _imageBytes == null
                    ? Container(
                        color: scheme.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 40,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add a poster image',
                              style: text.bodyMedium,
                            ),
                          ],
                        ),
                      )
                    : Image.memory(_imageBytes!, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Camera'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Enter a title'
                      : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Enter a description'
                      : null,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Show date',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.event),
                ),
                child: Text(
                  _date == null ? 'Tap to choose' : formatDate(_date!),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.event_seat_outlined, size: 20),
                const SizedBox(width: 8),
                Text(
                  '$kTotalSeats seats per session (fixed)',
                  style: text.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Time slots (${_slots.length}/$kMaxSlots)',
              style: text.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _slotNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Slot name (optional)',
                      hintText: 'Matinee',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.tonalIcon(
                  onPressed: _slots.length >= kMaxSlots ? null : _addSlot,
                  icon: const Icon(Icons.schedule),
                  label: const Text('Add time'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_slots.isEmpty)
              Text(
                'No time slots yet. Choose a time to add one.',
                style: text.bodySmall,
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final slot in _slots)
                    Chip(
                      label: Text(slot.label),
                      onDeleted: () => setState(() => _slots.remove(slot)),
                    ),
                ],
              ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Publish show'),
            ),
          ],
        ),
      ),
    );
  }
}

