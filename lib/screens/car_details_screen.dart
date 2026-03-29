import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/car.dart';
import '../models/maintenance.dart';
import '../services/database_service.dart';
import 'add_maintenance_screen.dart';

class CarDetailsScreen extends StatefulWidget {
  final Car car;

  const CarDetailsScreen({super.key, required this.car});

  @override
  State<CarDetailsScreen> createState() => _CarDetailsScreenState();
}

class _CarDetailsScreenState extends State<CarDetailsScreen> {
  final _db = DatabaseService.instance;
  late Future<List<Maintenance>> _maintenanceFuture;

  @override
  void initState() {
    super.initState();
    _loadMaintenance();
  }

  void _loadMaintenance() {
    setState(() {
      _maintenanceFuture = _db.getMaintenancesByCarId(widget.car.id!);
    });
  }

  Future<void> _addMaintenance() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddMaintenanceScreen(carId: widget.car.id!),
      ),
    );
    _loadMaintenance();
  }

  Future<void> _deleteMaintenance(int id) async {
    await _db.deleteMaintenance(id);
    _loadMaintenance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.car.brand} ${widget.car.model}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Год выпуска: ${widget.car.year}'),
                Text('Пробег: ${widget.car.mileage} км'),
                const SizedBox(height: 12),
                const Text(
                  'История ТО',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Maintenance>>(
              future: _maintenanceFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final list = snapshot.data ?? [];
                if (list.isEmpty) {
                  return const Center(child: Text('ТО пока не добавлены'));
                }

                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final item = list[index];
                    return ListTile(
                      title: Text(item.type),
                      subtitle: Text(
                        'Пробег: ${item.mileage} км\n'
                        'Дата: ${DateFormat('dd.MM.yyyy').format(item.date)}\n'
                        'Стоимость: ${item.cost.toStringAsFixed(2)} ₽',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _deleteMaintenance(item.id!),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMaintenance,
        child: const Icon(Icons.add),
      ),
    );
  }
}
