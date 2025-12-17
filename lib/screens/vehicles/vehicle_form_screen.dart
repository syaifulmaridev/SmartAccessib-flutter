import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/vehicle.dart';
import '../../providers/vehicle_provider.dart';

class VehicleFormScreen extends StatefulWidget {
  final Vehicle? vehicle;

  const VehicleFormScreen({super.key, this.vehicle});

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _plateC;
  late TextEditingController _ownerC;
  String _type = 'Motor';
  String _category = 'Mahasiswa';

  @override
  void initState() {
    super.initState();
    _plateC = TextEditingController(text: widget.vehicle?.plateNumber ?? '');
    _ownerC = TextEditingController(text: widget.vehicle?.ownerName ?? '');
    _type = widget.vehicle?.type ?? 'Motor';
    _category = widget.vehicle?.category ?? 'Mahasiswa';
  }

  @override
  void dispose() {
    _plateC.dispose();
    _ownerC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final newVehicle = Vehicle(
      id: widget.vehicle?.id,
      plateNumber: _plateC.text.trim(),
      ownerName: _ownerC.text.trim(),
      type: _type,
      category: _category,
    );

    final prov = context.read<VehicleProvider>();
    if (widget.vehicle == null) {
      await prov.addVehicle(newVehicle);
    } else {
      await prov.updateVehicle(newVehicle);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.vehicle != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Kendaraan' : 'Tambah Kendaraan'),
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
                  labelText: 'Plat Nomor',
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
              TextFormField(
                controller: _ownerC,
                decoration: const InputDecoration(
                  labelText: 'Nama Pemilik',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama pemilik wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                items: const [
                  DropdownMenuItem(value: 'Motor', child: Text('Motor')),
                  DropdownMenuItem(value: 'Mobil', child: Text('Mobil')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                },
                decoration: const InputDecoration(
                  labelText: 'Jenis Kendaraan',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                items: const [
                  DropdownMenuItem(
                      value: 'Mahasiswa', child: Text('Mahasiswa')),
                  DropdownMenuItem(value: 'Dosen', child: Text('Dosen')),
                  DropdownMenuItem(value: 'Tamu', child: Text('Tamu')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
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
