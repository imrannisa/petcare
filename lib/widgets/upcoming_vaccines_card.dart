import 'package:flutter/material.dart';
import '../models/vaccine.dart';
import '../services/vaccine_storage.dart';

class UpcomingVaccinesCard extends StatefulWidget {
  const UpcomingVaccinesCard({super.key});

  @override
  State<UpcomingVaccinesCard> createState() => _UpcomingVaccinesCardState();
}

class _UpcomingVaccinesCardState extends State<UpcomingVaccinesCard> {
  List<Vaccine> _allVaccines = [];

  @override
  void initState() {
    super.initState();
    _loadVaccines();
  }

  @override
  void didUpdateWidget(covariant UpcomingVaccinesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadVaccines();
  }

  void _loadVaccines() {
    final vaccines = VaccineStorage.getAllVaccines();

    vaccines.sort((a, b) {
      final aDate = _parseDate(a.nextDate);
      final bDate = _parseDate(b.nextDate);
      return aDate.compareTo(bDate);
    });

    setState(() {
      _allVaccines = vaccines;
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

  List<Vaccine> get _importantVaccines {
    return _allVaccines.where((vaccine) {
      final days = _daysLeft(vaccine.nextDate);
      return days <= 7;
    }).toList();
  }

  Color _statusColor(int days) {
    if (days < 0) return Colors.red;
    if (days <= 3) return Colors.orange;
    return Colors.teal;
  }

  IconData _statusIcon(int days) {
    if (days < 0) return Icons.warning_rounded;
    if (days <= 3) return Icons.notifications_active;
    return Icons.calendar_today;
  }

  String _statusText(int days) {
    if (days < 0) {
      return '${days.abs()} gün gecikti';
    } else if (days == 0) {
      return 'Bugün';
    } else {
      return '$days gün kaldı';
    }
  }

  @override
  Widget build(BuildContext context) {
    final importantVaccines = _importantVaccines;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.teal.shade50,
                child: const Icon(Icons.vaccines, color: Colors.teal),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Yaklaşan Aşılar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (importantVaccines.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Önümüzdeki 7 gün içinde yaklaşan veya geciken aşı yok 🎉',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            )
          else
            Column(
              children: importantVaccines.take(4).map((vaccine) {

                final days = _daysLeft(vaccine.nextDate);
                final color = _statusColor(days);

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: color.withOpacity(0.25)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Icon(_statusIcon(days), color: color),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(
                              vaccine.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text('${vaccine.petName} için'),

                            const SizedBox(height: 4),

                            Text(
                              'Tarih: ${vaccine.nextDate}',
                              style: const TextStyle(
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _statusText(days),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );

              }).toList(),
            ),
        ],
      ),
    );
  }
}