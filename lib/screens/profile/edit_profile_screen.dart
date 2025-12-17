import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:smart_access/providers/auth_provider.dart';
import 'package:smart_access/utils/helpers.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameC;
  late TextEditingController _avatarUrlC;
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser!;
    _nameC = TextEditingController(text: user.name);
    _avatarUrlC = TextEditingController(text: user.avatarUrl ?? '');
    _avatarPath = user.avatarPath;
  }

  @override
  void dispose() {
    _nameC.dispose();
    _avatarUrlC.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _avatarPath = picked.path;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    await context.read<AuthProvider>().updateProfile(
          name: _nameC.text.trim(),
          avatarPath: _avatarPath,
          avatarUrl:
              _avatarUrlC.text.trim().isEmpty ? null : _avatarUrlC.text.trim(),
    );

    if (!mounted) return;
    showSnack(context, 'Profil berhasil diperbarui');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;

    Widget avatarWidget;
    if (_avatarPath != null && _avatarPath!.isNotEmpty) {
      avatarWidget = CircleAvatar(
        radius: 40,
        backgroundImage: FileImage(File(_avatarPath!)),
      );
    } else if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
      avatarWidget = CircleAvatar(
        radius: 40,
        backgroundImage: NetworkImage(user.avatarUrl!),
      );
    } else {
      avatarWidget = CircleAvatar(
        radius: 40,
        backgroundColor: Colors.green.shade100,
        child: Text(
          user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ubah Profil'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Center(
                child: Stack(
                  children: [
                    avatarWidget,
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: _pickImage,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.green,
                          child: const Icon(
                            Icons.camera_alt,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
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
                controller: _avatarUrlC,
                decoration: const InputDecoration(
                  labelText: 'URL Foto Profil (opsional)',
                  border: OutlineInputBorder(),
                  hintText: 'https://contoh.com/foto.jpg',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Simpan Perubahan'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
