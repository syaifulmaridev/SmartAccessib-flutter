import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../utils/helpers.dart';

class GateControlScreen extends StatefulWidget {
  const GateControlScreen({super.key});

  @override
  State<GateControlScreen> createState() => _GateControlScreenState();
}

class _GateControlScreenState extends State<GateControlScreen> {
  bool _gateOpen = false;
  bool _isSending = false;

  Future<void> _toggleGate() async {
    setState(() => _isSending = true);

    final success = await ApiService.toggleGate(!_gateOpen);

    if (!mounted) return;

    setState(() => _isSending = false);

    if (success) {
      setState(() {
        _gateOpen = !_gateOpen;
      });
      showSnack(
          context, _gateOpen ? 'Palang dibuka' : 'Palang ditutup');
    } else {
      showSnack(context, 'Gagal mengirim perintah ke palang');
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusText = _gateOpen ? 'TERBUKA' : 'TERTUTUP';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kontrol Palang'),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Status Palang: $statusText',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: _isSending
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(_gateOpen ? Icons.lock : Icons.lock_open),
              label: Text(_gateOpen ? 'Tutup Palang' : 'Buka Palang'),
              onPressed: _isSending ? null : _toggleGate,
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Catatan: tombol ini dapat dihubungkan ke perangkat IoT '
                '(misalnya ESP32/NodeMCU) melalui REST API atau MQTT.',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
