import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/maintenance.dart';

class MaintenanceCard extends StatelessWidget {
  final Maintenance maintenance;
  final VoidCallback? onDelete;

  const MaintenanceCard({
    super.key,
    required this.maintenance,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final date = DateFormat('dd MMMM yyyy', 'ru_RU').format(maintenance.date);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: color.tertiaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(10),
              child: Icon(
                Icons.car_repair_rounded,
                color: color.onTertiaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    maintenance.type,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text('Пробег: ${maintenance.mileage} км'),
                  Text('Дата: $date'),
                  const SizedBox(height: 4),
                  Text(
                    '${maintenance.cost.toStringAsFixed(2)} ₽',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: color.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
      ),
    );
  }
}
