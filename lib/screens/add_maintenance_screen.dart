import 'package:flutter/material.dart';

import '../models/maintenance.dart';
import '../services/database_service.dart';

class AddMaintenanceScreen extends StatefulWidget {
  final int carId;

  const AddMaintenanceScreen({super.key, required this.carId});

  @override
  State<AddMaintenanceScreen> createState() => _AddMaintenanceScreenState();
}

class _AddMaintenanceScreenState extends State<AddMaintenanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _typeController = TextEditingController();
  final _mileageController = TextEditingController();
  final _costController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  final _db = DatabaseService.instance;

  @override
  void dispose() {
    _typeController.dispose();
    _mileageController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveMaintenance() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final maintenance = Maintenance(
      carId: widget.carId,
      type: _typeController.text.trim(),
      mileage: int.parse(_mileageController.text.trim()),
      date: _selectedDate,
      cost: double.parse(_costController.text.trim()),
    );

    await _db.insertMaintenance(maintenance);
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Добавить ТО')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _typeController,
                decoration: const InputDecoration(labelText: 'Тип обслуживания'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Введите тип обслуживания'
                    : null,
              ),
              TextFormField(
                controller: _mileageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Пробег (км)'),
                validator: (value) {
                  final mileage = int.tryParse(value ?? '');
                  if (mileage == null) {
                    return 'Введите корректный пробег';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _costController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Стоимость'),
                validator: (value) {
                  final cost = double.tryParse(value ?? '');
                  if (cost == null) {
                    return 'Введите корректную стоимость';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Дата: ${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}',
                    ),
                  ),
                  TextButton(
                    onPressed: _pickDate,
                    child: const Text('Выбрать дату'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveMaintenance,
                  child: const Text('Сохранить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
