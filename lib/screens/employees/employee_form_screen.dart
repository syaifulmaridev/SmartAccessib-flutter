import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_access/models/employee.dart';
import 'package:smart_access/providers/employee_provider.dart';

class EmployeeFormScreen extends StatefulWidget {
  final Employee? employee;
  const EmployeeFormScreen({super.key, this.employee});

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nipC;
  late TextEditingController _nameC;
  late TextEditingController _positionC;
  late TextEditingController _phoneC;

  @override
  void initState() {
    super.initState();
    _nipC = TextEditingController(text: widget.employee?.nip ?? '');
    _nameC = TextEditingController(text: widget.employee?.name ?? '');
    _positionC = TextEditingController(text: widget.employee?.position ?? '');
    _phoneC = TextEditingController(text: widget.employee?.phone ?? '');
  }

  @override
  void dispose() {
    _nipC.dispose();
    _nameC.dispose();
    _positionC.dispose();
    _phoneC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final prov = context.read<EmployeeProvider>();

    if (widget.employee == null) {
      await prov.addEmployee(
        Employee(
          nip: _nipC.text.trim(),
          name: _nameC.text.trim(),
          position: _positionC.text.trim(),
          phone: _phoneC.text.trim(),
        ),
      );
    } else {
      await prov.updateEmployee(
        Employee(
          id: widget.employee!.id,
          nip: _nipC.text.trim(),
          name: _nameC.text.trim(),
          position: _positionC.text.trim(),
          phone: _phoneC.text.trim(),
        ),
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.employee != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Pegawai' : 'Tambah Pegawai'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nipC,
                decoration: const InputDecoration(
                  labelText: 'NIP',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'NIP wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameC,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _positionC,
                decoration: const InputDecoration(
                  labelText: 'Jabatan',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneC,
                decoration: const InputDecoration(
                  labelText: 'No. HP',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
