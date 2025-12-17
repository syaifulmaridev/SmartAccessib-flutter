import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_access/models/student.dart';
import 'package:smart_access/providers/student_provider.dart';

class StudentFormScreen extends StatefulWidget {
  final Student? student;
  const StudentFormScreen({super.key, this.student});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nimC;
  late TextEditingController _nameC;
  late TextEditingController _majorC;
  late TextEditingController _phoneC;

  @override
  void initState() {
    super.initState();
    _nimC = TextEditingController(text: widget.student?.nim ?? '');
    _nameC = TextEditingController(text: widget.student?.name ?? '');
    _majorC = TextEditingController(text: widget.student?.major ?? '');
    _phoneC = TextEditingController(text: widget.student?.phone ?? '');
  }

  @override
  void dispose() {
    _nimC.dispose();
    _nameC.dispose();
    _majorC.dispose();
    _phoneC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final prov = context.read<StudentProvider>();

    if (widget.student == null) {
      await prov.addStudent(
        Student(
          nim: _nimC.text.trim(),
          name: _nameC.text.trim(),
          major: _majorC.text.trim(),
          phone: _phoneC.text.trim(),
        ),
      );
    } else {
      await prov.updateStudent(
        Student(
          id: widget.student!.id,
          nim: _nimC.text.trim(),
          name: _nameC.text.trim(),
          major: _majorC.text.trim(),
          phone: _phoneC.text.trim(),
        ),
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.student != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Mahasiswa' : 'Tambah Mahasiswa'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nimC,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'NIM wajib diisi' : null,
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
                controller: _majorC,
                decoration: const InputDecoration(
                  labelText: 'Program Studi',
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
