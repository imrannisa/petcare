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
    final targetOnly = DateTime(target.year, target.month, target.day);

    return targetOnly.difference(today).inDays;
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
    if (days < 0) return Icons.warning_amber_rounded;
    if (days == 0) return Icons.today;
    if (days <= 3) return Icons.notifications_active;
    return Icons.event_available;
  }

  String _statusText(int days) {
    if (days < 0) {
      return '${days.abs()} gün gecikti';
    }

    if (days == 0) {
      return 'Bugün';
    }

    return '$days gün kaldı';
  }

  String _statusTitle(int days) {
    if (days < 0) return 'Geciken aşı';
    if (days == 0) return 'Bugün yapılmalı';
    if (days <= 3) return 'Çok yaklaştı';
    return 'Yaklaşıyor';
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.teal.shade100),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.celebration,
              color: Colors.teal.shade400,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Önümüzdeki 7 gün içinde yaklaşan veya geciken aşı yok.',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccineItem(Vaccine vaccine) {
    final days = _daysLeft(vaccine.nextDate);
    final color = _statusColor(days);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(
              _statusIcon(days),
              color: color,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _statusTitle(days),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  vaccine.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${vaccine.petName} için • ${vaccine.nextDate}',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              _statusText(days),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final importantVaccines = _importantVaccines;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.teal.shade50,
                child: const Icon(
                  Icons.vaccines,
                  color: Colors.teal,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Aşı Hatırlatmaları',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (importantVaccines.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${importantVaccines.length} kayıt',
                    style: const TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            'Yaklaşan veya geciken aşıları buradan takip edebilirsin.',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 14),

          if (importantVaccines.isEmpty)
            _buildEmptyState()
          else
            Column(
              children: importantVaccines.take(4).map(_buildVaccineItem).toList(),
            ),

          if (importantVaccines.length > 4)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '+${importantVaccines.length - 4} aşı daha var',
                style: const TextStyle(
                  color: Colors.teal,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }
}