import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/primary_button.dart';

Future<String?> showInputSheet(
  BuildContext context, {
  required String title,
  required String hint,
  String buttonLabel = 'Send',
  bool numeric = false,
}) {
  return showModalBottomSheet<String>(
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
      child: _InputSheet(
        title: title,
        hint: hint,
        buttonLabel: buttonLabel,
        numeric: numeric,
      ),
    ),
  );
}

class _InputSheet extends StatefulWidget {
  const _InputSheet({
    required this.title,
    required this.hint,
    required this.buttonLabel,
    required this.numeric,
  });

  final String title;
  final String hint;
  final String buttonLabel;
  final bool numeric;

  @override
  State<_InputSheet> createState() => _InputSheetState();
}

class _InputSheetState extends State<_InputSheet> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'This field cannot be empty');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style:
              Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          autofocus: true,
          maxLines: widget.numeric ? 1 : 3,
          keyboardType:
              widget.numeric ? TextInputType.number : TextInputType.multiline,
          inputFormatters:
              widget.numeric ? [FilteringTextInputFormatter.digitsOnly] : null,
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(
            hintText: widget.hint,
            errorText: _error,
            prefixText: widget.numeric ? '₹ ' : null,
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: widget.buttonLabel, onPressed: _submit),
      ],
    );
  }
}
