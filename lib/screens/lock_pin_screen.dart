import 'package:flutter/material.dart';
import '../services/auth_lock_service.dart';

class LockPinScreen extends StatefulWidget {
  final bool isCreatingPin; // true = crear PIN, false = ingresar PIN

  const LockPinScreen({super.key, this.isCreatingPin = false});

  @override
  State<LockPinScreen> createState() => _LockPinScreenState();
}

class _LockPinScreenState extends State<LockPinScreen> {
  final TextEditingController _pinCtrl = TextEditingController();
  String? _savedPin;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    _savedPin = await AuthLockService.instance.getPin();
    setState(() {});
  }

  void _submit() async {
    final entered = _pinCtrl.text.trim();

    if (widget.isCreatingPin) {
      await AuthLockService.instance.savePin(entered);
      Navigator.pop(context, true);
      return;
    }

    if (entered == _savedPin) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('PIN incorrecto')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final creating = widget.isCreatingPin;

    return Scaffold(
      appBar: AppBar(title: Text(creating ? 'Crear PIN' : 'Ingresar PIN')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'PIN de 4 dígitos'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: Text(creating ? 'Guardar PIN' : 'Acceder'),
            ),
          ],
        ),
      ),
    );
  }
}
