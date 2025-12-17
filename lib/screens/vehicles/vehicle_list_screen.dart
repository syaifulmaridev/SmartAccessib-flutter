import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_access/screens/widgets/empty_state.dart.';

import '../../providers/vehicle_provider.dart';
import 'vehicle_form_screen.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vehicleProv = context.watch<VehicleProvider>();
    final vehicles = vehicleProv.vehicles;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Kendaraan'),
      ),
      body: RefreshIndicator(
        onRefresh: () => vehicleProv.loadVehicles(),
        child: vehicles.isEmpty
            ? const EmptyState(message: 'Belum ada data kendaraan')
            : ListView.builder(
                itemCount: vehicles.length,
                itemBuilder: (context, index) {
                  final v = vehicles[index];
                  return ListTile(
                    title: Text(v.plateNumber),
                    subtitle: Text('${v.ownerName} • ${v.type} • ${v.category}'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'edit') {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => VehicleFormScreen(vehicle: v),
                            ),
                          );
                        } else if (value == 'delete') {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Hapus'),
                              content: const Text(
                                  'Yakin ingin menghapus data kendaraan ini?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Batal'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, true),
                                  child: const Text('Hapus'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await context
                                .read<VehicleProvider>()
                                .deleteVehicle(v.id!);
                          }
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Hapus'),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const VehicleFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
