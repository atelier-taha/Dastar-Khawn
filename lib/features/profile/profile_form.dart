import 'package:flutter/material.dart';

import '../../data/models.dart';

/// Profile fields shared by the welcome dialog and the edit screen.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    required this.initial,
    required this.submitLabel,
    required this.onSubmit,
    super.key,
  });

  final Profile initial;
  final String submitLabel;
  final ValueChanged<Profile> onSubmit;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.initial.name == 'Guest' ? '' : widget.initial.name,
  );
  late final _studentId = TextEditingController(text: widget.initial.studentId);
  late final _email = TextEditingController(text: widget.initial.email);
  late final _hostel = TextEditingController(text: widget.initial.hostelName);
  late final _phone = TextEditingController(text: widget.initial.phone);

  @override
  void dispose() {
    for (final c in [_name, _studentId, _email, _hostel, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(
      Profile(
        name: _name.text.trim(),
        studentId: _studentId.text.trim(),
        email: _email.text.trim(),
        hostelName: _hostel.text.trim(),
        phone: _phone.text.trim(),
      ),
    );
  }

  /// Validator for an optional field that must match [pattern] when filled.
  static FormFieldValidator<String> _optional(String pattern, String error) =>
      (value) {
        final v = value?.trim() ?? '';
        return v.isEmpty || RegExp(pattern).hasMatch(v) ? null : error;
      };

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboard,
    FormFieldValidator<String>? validator,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboard,
          validator: validator,
          decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
        ),
      );

  @override
  Widget build(BuildContext context) => Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            _field(
              _name,
              'Full name',
              Icons.person_outline,
              validator: (v) =>
                  (v?.trim().length ?? 0) < 2 ? 'Enter your name' : null,
            ),
            _field(_studentId, 'Student / roll no.', Icons.badge_outlined),
            _field(
              _email,
              'Email (optional)',
              Icons.email_outlined,
              keyboard: TextInputType.emailAddress,
              validator:
                  _optional(r'^[^@\s]+@[^@\s]+\.[^@\s]+$', 'Invalid email'),
            ),
            _field(_hostel, 'Hostel name / room', Icons.location_city),
            _field(
              _phone,
              'Phone (optional)',
              Icons.call_outlined,
              keyboard: TextInputType.phone,
              validator: _optional(r'^\+?\d[\d\s\-]{6,}$', 'Invalid phone'),
            ),
            FilledButton(onPressed: _submit, child: Text(widget.submitLabel)),
          ],
        ),
      );
}
