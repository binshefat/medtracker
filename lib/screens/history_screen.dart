import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<DoseLog>('dose_logs').listenable(),
      builder: (_, Box<DoseLog> box, __) {
        final today = DateTime.now();
        final logs = box.values.toList()
          ..sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));

        final todayLogs  = _dayLogs(logs, today);
        final todayDone  = todayLogs.where((l) => l.status == 'done').length;
        final todayTotal = todayLogs.length;
        final todayPct   = todayTotal > 0 ? (todayDone / todayTotal * 100).round() : 0;
        final totalMissed = logs.where((l) => l.status == 'missed').length;

        // streak
        int streak = 0;
        DateTime c = DateTime(today.year, today.month, today.day)
            .subtract(const Duration(days: 1));
        while (true) {
          final dl = _dayLogs(logs, c);
          if (dl.isEmpty || !dl.every((l) => l.status == 'done')) break;
          streak++;
          c = c.subtract(const Duration(days: 1));
        }

        // 7-day bars
        final bars = List.generate(7, (i) {
          final d = today.subtract(Duration(days: 6 - i));
          final dl = _dayLogs(logs, d);
          final pct = dl.isEmpty
              ? 0
              : (dl.where((l) => l.status == 'done').length / dl.length * 100)
                  .round();
          return (day: d, pct: pct, has: dl.isNotEmpty);
        });

        // group by date
        final grouped = <String, List<DoseLog>>{};
        for (final l in logs) {
          final key = DateFormat('dd MMM yyyy').format(l.scheduledTime);
          grouped.putIfAbsent(key, () => []).add(l);
        }

        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(title: const Text('History & Stats')),
          body: ListView(padding: const EdgeInsets.all(16), children: [

            // ── Stat cards ──
            Row(children: [
              Expanded(child: _statCard('Streak', '$streak🔥', kAccent2)),
              const SizedBox(width: 8),
              Expanded(child: _statCard('Today', '$todayPct%', kGreen)),
              const SizedBox(width: 8),
              Expanded(child: _statCard('Missed', '$totalMissed', kRed)),
            ]),
            const SizedBox(height: 18),

            // ── Weekly bar chart ──
            const SectionHeader('Weekly Adherence'),
            SizedBox(
              height: 110,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: bars.map((b) {
                  final isToday = b.day.day == today.day &&
                      b.day.month == today.month &&
                      b.day.year == today.year;
                  final barH =
                      b.has ? (b.pct / 100 * 72).clamp(4.0, 72.0) : 4.0;
                  final barColor = !b.has
                      ? kBorder
                      : b.pct >= 80
                          ? kAccent
                          : b.pct >= 50
                              ? kAmber
                              : kRed;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (b.has)
                          Text('${b.pct}%',
                              style: TextStyle(
                                  fontSize: 8,
                                  color: isToday ? kAccent : kTextMuted)),
                        const SizedBox(height: 2),
                        Container(
                          height: barH,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(3)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('E').format(b.day),
                          style: TextStyle(
                            fontSize: 9,
                            color: isToday ? kAccent : kTextMuted,
                            fontWeight: isToday
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),

            // ── Dose log ──
            const SectionHeader('Dose Log'),
            if (grouped.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('কোনো dose log নেই।',
                      style: TextStyle(color: kTextMuted)),
                ),
              ),
            ...grouped.entries.map((e) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 6),
                      child: Text(e.key,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: kTextSub)),
                    ),
                    ...e.value.map((l) => _LogTile(log: l)),
                  ],
                )),
            const SizedBox(height: 32),
          ]),
        );
      },
    );
  }

  List<DoseLog> _dayLogs(List<DoseLog> logs, DateTime d) => logs
      .where((l) =>
          l.scheduledTime.year == d.year &&
          l.scheduledTime.month == d.month &&
          l.scheduledTime.day == d.day)
      .toList();

  Widget _statCard(String label, String value, Color color) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        child: Column(children: [
          Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10, color: kTextMuted)),
        ]),
      );
}

class _LogTile extends StatelessWidget {
  final DoseLog log;
  const _LogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    final isDone   = log.status == 'done';
    final isMissed = log.status == 'missed';
    final bgColor  = isDone
        ? const Color(0xFF112B1E)
        : isMissed
            ? const Color(0xFF2B1414)
            : const Color(0xFF1A2E4A);
    final iconColor = isDone ? kGreen : isMissed ? kRed : kBlue;
    final icon = isDone
        ? Icons.check_circle_outline
        : isMissed
            ? Icons.cancel_outlined
            : Icons.radio_button_unchecked;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder),
      ),
      child: Row(children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: Icon(icon, size: 15, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(log.medicineName,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w500, color: kText)),
            Text(DateFormat('h:mm a').format(log.scheduledTime),
                style: const TextStyle(fontSize: 10, color: kTextMuted)),
          ]),
        ),
        isDone
            ? StatusChip.done()
            : isMissed
                ? StatusChip.missed()
                : StatusChip.pending(),
      ]),
    );
  }
}
