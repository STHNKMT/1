import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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

  bool _saving = false;
  DateTime _selectedDate = DateTime.now();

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
      locale: const Locale('ru', 'RU'),
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Выберите дату ТО',
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);
    final db = DatabaseService.instance;

    final item = Maintenance(
      carId: widget.carId,
      type: _typeController.text.trim(),
      mileage: int.parse(_mileageController.text.trim()),
      date: _selectedDate,
      cost: double.parse(_costController.text.trim().replaceAll(',', '.')),
    );

    try {
      await db.createMaintenance(item);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка сохранения ТО')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText = DateFormat('dd.MM.yyyy').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(title: const Text('Добавить ТО')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _typeController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Тип обслуживания'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите тип обслуживания';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _mileageController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Пробег (км)'),
                validator: (value) {
                  final mileage = int.tryParse(value ?? '');
                  if (mileage == null || mileage < 0) {
                    return 'Введите корректный пробег';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _costController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Стоимость (₽)'),
                validator: (value) {
                  final cost =
                      double.tryParse((value ?? '').replaceAll(',', '.'));
                  if (cost == null || cost < 0) {
                    return 'Введите корректную стоимость';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Дата ТО'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(dateText),
                      const Icon(Icons.calendar_today_rounded, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(_saving ? 'Сохранение...' : 'Сохранить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
