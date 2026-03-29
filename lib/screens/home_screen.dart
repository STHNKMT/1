import 'package:flutter/material.dart';

import '../models/car.dart';
import '../services/database_service.dart';
import 'add_car_screen.dart';
import 'car_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseService.instance;
  late Future<List<Car>> _carsFuture;

  @override
  void initState() {
    super.initState();
    _loadCars();
  }

  void _loadCars() {
    setState(() {
      _carsFuture = _db.getCars();
    });
  }

  Future<void> _goToAddCar() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddCarScreen()),
    );
    _loadCars();
  }

  Future<void> _deleteCar(int id) async {
    await _db.deleteCar(id);
    _loadCars();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мои автомобили')),
      body: FutureBuilder<List<Car>>(
        future: _carsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final cars = snapshot.data ?? [];
          if (cars.isEmpty) {
            return const Center(child: Text('Автомобили не добавлены'));
          }

          return ListView.builder(
            itemCount: cars.length,
            itemBuilder: (context, index) {
              final car = cars[index];
              return ListTile(
                title: Text('${car.brand} ${car.model}'),
                subtitle: Text('Год: ${car.year} • Пробег: ${car.mileage} км'),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CarDetailsScreen(car: car),
                    ),
                  );
                  _loadCars();
                },
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteCar(car.id!),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToAddCar,
        child: const Icon(Icons.add),
      ),
    );
  }
}
