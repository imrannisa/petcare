import 'package:flutter/material.dart';
import '../models/vaccine.dart';
import '../services/vaccine_storage.dart';

class OverdueVaccinesBanner extends StatefulWidget {
  const OverdueVaccinesBanner({super.key});

  @override
  State<OverdueVaccinesBanner> createState() => _OverdueVaccinesBannerState();
}

class _OverdueVaccinesBannerState extends State<OverdueVaccinesBanner> {
  List<Vaccine> _overdueVaccines = [];

  @override
  void initState() {
    super.initState();
    _loadOverdueVaccines();
  }

  @override
  void didUpdateWidget(covariant OverdueVaccinesBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadOverdueVaccines();
  }

  void _loadOverdueVaccines() {
    final allVaccines = VaccineStorage.getAllVaccines();

    final overdue = allVaccines.where((vaccine) {
      final days = _daysLeft(vaccine.nextDate);
      return days < 0;
    }).toList();

    overdue.sort((a, b) {
      final aDate = _parseDate(a.nextDate);
      final bDate = _parseDate(b.nextDate);
      return aDate.compareTo(bDate);
    });

    setState(() {
      _overdueVaccines = overdue;
    });
  }

  DateTime _parseDate(String value) {
    try {
      final parts = value.split('.');
      if (parts.length != 3) return DateTime.now();

      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);

      return DateTime(year, month, day);
    } catch (_) {
      return DateTime.now();
    }
  }

  int _daysLeft(String nextDate) {
    final target = _parseDate(nextDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return target.difference(today).inDays;
  }

  @override
  Widget build(BuildContext context) {
    if (_overdueVaccines.isEmpty) {
      return const SizedBox.shrink();
    }

    final count = _overdueVaccines.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Colors.red.shade100,
            child: const Icon(
              Icons.warning_amber_rounded,
              color: Colors.red,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Geciken Aşı Uyarısı',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$count adet gecikmiş aşı kaydı var.',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'En yakın gecikme: ${_overdueVaccines.first.petName} - ${_overdueVaccines.first.name} (${_overdueVaccines.first.nextDate})',
                  style: TextStyle(
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}