import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/admin_manager.dart';

Future<bool?> showAdminPinDialog(BuildContext context) {
  return showDialog<bool?>(
    context: context,
    builder: (context) => const AdminPinDialog(),
  );
}

class AdminPinDialog extends StatefulWidget {
  const AdminPinDialog({super.key});

  @override
  State<AdminPinDialog> createState() => _AdminPinDialogState();
}

class _AdminPinDialogState extends State<AdminPinDialog> {
  final _controllers = List.generate(4, (_) => TextEditingController());
  final _focusNodes = List.generate(4, (_) => FocusNode());
  bool _isVerifying = false;

  String get _pin => _controllers.map((c) => c.text).join();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes.first.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  Future<void> _submitPin() async {
    if (_pin.length != 4) return;
    setState(() => _isVerifying = true);
    final verified = await AdminManager.verifyPin(_pin);
    if (!mounted) return;
    Navigator.of(context).pop(verified == true);
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      value = value[value.length - 1];
      _controllers[index].text = value;
      _controllers[index].selection = TextSelection.fromPosition(TextPosition(offset: value.length));
    }

    if (value.isNotEmpty) {
      if (index + 1 < _focusNodes.length) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _submitPin();
      }
    } else {
      if (index - 1 >= 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Enter Admin PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Type your 4-digit PIN directly into the squares below.'),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SizedBox(
                  width: 56,
                  height: 64,
                  child: TextField(
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    autofocus: index == 0,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 1,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.black12),
                      ),
                    ),
                    onChanged: (value) => _onDigitChanged(index, value),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          if (_isVerifying) const CircularProgressIndicator(),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _submitPin,
          child: const Text('Enter'),
        ),
      ],
    );
  }
}
