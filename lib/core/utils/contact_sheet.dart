import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/primary_button.dart';

class ContactSheetResult {
  const ContactSheetResult({
    required this.name,
    required this.phone,
    required this.message,
  });

  final String name;
  final String phone;
  final String message;
}

Future<ContactSheetResult?> showContactSheet(
  BuildContext context, {
  required String title,
  required String messageHint,
  bool askName = false,
  bool askPhone = false,
  String initialName = '',
  String initialPhone = '',
  String buttonLabel = 'Send',
}) {
  return showModalBottomSheet<ContactSheetResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(sheetContext).viewInsets.bottom + 20,
      ),
      child: _ContactSheet(
        title: title,
        messageHint: messageHint,
        askName: askName,
        askPhone: askPhone,
        initialName: initialName,
        initialPhone: initialPhone,
        buttonLabel: buttonLabel,
      ),
    ),
  );
}

class _ContactSheet extends StatefulWidget {
  const _ContactSheet({
    required this.title,
    required this.messageHint,
    required this.askName,
    required this.askPhone,
    required this.initialName,
    required this.initialPhone,
    required this.buttonLabel,
  });

  final String title;
  final String messageHint;
  final bool askName;
  final bool askPhone;
  final String initialName;
  final String initialPhone;
  final String buttonLabel;

  @override
  State<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<_ContactSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  final _message = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name =
        TextEditingController(text: widget.askName ? '' : widget.initialName);
    _phone =
        TextEditingController(text: widget.askPhone ? '' : widget.initialPhone);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _message.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      ContactSheetResult(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        message: _message.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asking = widget.askName || widget.askPhone;

    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text(
              asking
                  ? 'Share your details so our team can call you back. '
                      'We never share them with anyone else.'
                  : 'Sending as ${widget.initialName.isEmpty ? 'your account' : widget.initialName}'
                      '${widget.initialPhone.isEmpty ? '' : '  •  +91 ${widget.initialPhone}'}',
              style: const TextStyle(fontSize: 12.5, color: Colors.black54),
            ),
            const SizedBox(height: 14),
            if (widget.askName) ...[
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Your name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                  counterText: '',
                ),
                validator: (v) => (v == null || v.trim().length < 2)
                    ? 'Enter your name'
                    : null,
              ),
              const SizedBox(height: 12),
            ],
            if (widget.askPhone) ...[
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixText: '+91 ',
                  prefixIcon: Icon(Icons.call_outlined),
                  counterText: '',
                ),
                validator: (v) =>
                    RegExp(r'^[6-9]\d{9}$').hasMatch((v ?? '').trim())
                        ? null
                        : 'Enter a valid 10-digit mobile number',
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _message,
              autofocus: !asking,
              maxLines: 4,
              maxLength: 2000,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                hintText: widget.messageHint,
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'Please write a short message'
                  : null,
            ),
            const SizedBox(height: 8),
            PrimaryButton(label: widget.buttonLabel, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
