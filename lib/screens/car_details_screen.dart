import 'package:flutter/material.dart';

import '../models/car.dart';
import '../models/maintenance.dart';
import '../services/database_service.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/maintenance_card.dart';
import 'add_maintenance_screen.dart';

class CarDetailsScreen extends StatefulWidget {
  final Car car;

  const CarDetailsScreen({super.key, required this.car});

  @override
  State<CarDetailsScreen> createState() => _CarDetailsScreenState();
}

class _CarDetailsScreenState extends State<CarDetailsScreen> {
  // Параллельно отображаем список ТО и общую сумму затрат.
  final DatabaseService _db = DatabaseService.instance;
  late Future<List<Maintenance>> _maintenanceFuture;
  late Future<double> _totalCostFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _maintenanceFuture = _db.getMaintenanceByCarId(widget.car.id!);
      _totalCostFuture = _db.getTotalCostByCarId(widget.car.id!);
    });
  }

  Future<void> _openAddMaintenance() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddMaintenanceScreen(carId: widget.car.id!),
      ),
    );
    _refresh();
  }

  Future<void> _deleteMaintenance(Maintenance item) async {
    try {
      await _db.deleteMaintenance(item.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запись ТО удалена')),
      );
      _refresh();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось удалить запись ТО')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(widget.car.fullName)),
      body: Column(
        children: [
          Hero(
            tag: 'car-${widget.car.id}',
            child: Card(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.directions_car_filled_rounded, color: color.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.car.fullName,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text('Год: ${widget.car.year}'),
                          Text('Пробег: ${widget.car.mileage} км'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FutureBuilder<double>(
              future: _totalCostFuture,
              builder: (context, snapshot) {
                final total = snapshot.data ?? 0;
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: color.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Общие расходы на ТО: ${total.toStringAsFixed(2)} ₽',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: color.onPrimaryContainer,
                        ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<Maintenance>>(
              future: _maintenanceFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const EmptyStateWidget(
                    icon: Icons.error_outline_rounded,
                    title: 'Ошибка',
                    subtitle: 'Не удалось загрузить данные по ТО.',
                  );
                }

                final list = snapshot.data ?? [];
                if (list.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.build_circle_outlined,
                    title: 'ТО отсутствует',
                    subtitle: 'Добавьте первую запись о техническом обслуживании.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, index) {
                    final item = list[index];
                    return MaintenanceCard(
                      maintenance: item,
                      onDelete: () => _deleteMaintenance(item),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddMaintenance,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Добавить ТО'),
      ),
    );
  }
}
