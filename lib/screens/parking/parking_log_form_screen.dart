import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/parking_log.dart';
import '../../providers/parking_log_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/formatters.dart';

class ParkingLogFormScreen extends StatefulWidget {
  final ParkingLog? parkingLog;

  const ParkingLogFormScreen({super.key, this.parkingLog});

  @override
  State<ParkingLogFormScreen> createState() => _ParkingLogFormScreenState();
}

class _ParkingLogFormScreenState extends State<ParkingLogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _plateC;
  late DateTime _timeIn;
  DateTime? _timeOut;

  @override
  void initState() {
    super.initState();
    _plateC =
        TextEditingController(text: widget.parkingLog?.plateNumber ?? '');
    _timeIn = widget.parkingLog?.timeIn ?? DateTime.now();
    _timeOut = widget.parkingLog?.timeOut;
  }

  @override
  void dispose() {
    _plateC.dispose();
    super.dispose();
  }

  Future<void> _pickTimeIn() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _timeIn,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_timeIn),
    );
    if (time == null) return;

    setState(() {
      _timeIn = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _pickTimeOut() async {
    final base = _timeOut ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (time == null) return;

    setState(() {
      _timeOut = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();

    // 🔑 PEMISAH ADMIN vs USER
    final logUserId = auth.isAdmin
        ? 'SYSTEM'            // ⬅️ log operasional admin
        : auth.currentUserId; // ⬅️ log milik user

    final newLog = ParkingLog(
      id: widget.parkingLog?.id,
      plateNumber: _plateC.text.trim(),
      timeIn: _timeIn,
      timeOut: _timeOut,
      userId: logUserId,
    );

    final prov = context.read<ParkingLogProvider>();

    if (widget.parkingLog == null) {
      await prov.addLog(newLog);
    } else {
      await prov.updateLog(newLog);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.parkingLog != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Log Parkir' : 'Tambah Log Parkir'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _plateC,
                decoration: const InputDecoration(
                  labelText: 'Plat Nomor Kendaraan',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Plat nomor wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Waktu Masuk'),
                subtitle: Text(formatDateTime(_timeIn)),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_month),
                  onPressed: _pickTimeIn,
                ),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Waktu Keluar'),
                subtitle:
                    Text(_timeOut != null ? formatDateTime(_timeOut!) : '-'),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_month),
                  onPressed: _pickTimeOut,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: Icon(isEdit ? Icons.save : Icons.add),
                  label: Text(isEdit ? 'Update' : 'Simpan'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
