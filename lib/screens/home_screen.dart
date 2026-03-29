import 'package:flutter/material.dart';

import '../models/car.dart';
import '../services/database_service.dart';
import '../widgets/car_card.dart';
import '../widgets/empty_state_widget.dart';
import 'add_car_screen.dart';
import 'car_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Загружаем список машин из БД и обновляем после добавления/удаления.
  final DatabaseService _db = DatabaseService.instance;
  late Future<List<Car>> _carsFuture;

  @override
  void initState() {
    super.initState();
    _refreshCars();
  }

  void _refreshCars() {
    setState(() {
      _carsFuture = _db.getCars();
    });
  }

  Future<void> _openAddCar() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddCarScreen()),
    );
    _refreshCars();
  }

  Future<void> _confirmDelete(Car car) async {
    final shouldDelete = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Удалить автомобиль?'),
            content: Text('Будут удалены и все записи ТО для ${car.fullName}.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Отмена'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Удалить'),
              ),
            ],
          ),
        ) ??
        false;

    if (!shouldDelete) {
      return;
    }

    try {
      await _db.deleteCar(car.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Автомобиль удалён')),
      );
      _refreshCars();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось удалить автомобиль')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('АвтоУчет'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.directions_car_filled_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<Car>>(
        future: _carsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              title: 'Ошибка загрузки',
              subtitle: 'Не удалось получить список автомобилей.',
            );
          }

          final cars = snapshot.data ?? [];
          if (cars.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.directions_car_rounded,
              title: 'Нет автомобилей',
              subtitle: 'Нажмите «+», чтобы добавить первый автомобиль.',
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _refreshCars(),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
              itemCount: cars.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final car = cars[index];
                return CarCard(
                  car: car,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CarDetailsScreen(car: car),
                      ),
                    );
                    _refreshCars();
                  },
                  onDelete: () => _confirmDelete(car),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddCar,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Добавить авто'),
      ),
    );
  }
}
