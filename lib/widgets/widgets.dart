import 'package:flutter/material.dart';
import '../utils/theme.dart';

// ─── AppCard ────────────────────────────────────────────────────────────────

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  const AppCard({super.key, required this.child, this.padding, this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      padding: padding ?? const EdgeInsets.all(12),
      child: child,
    ),
  );
}

// ─── StatusChip ─────────────────────────────────────────────────────────────

class StatusChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const StatusChip(this.label, {super.key, required this.bg, required this.fg});

  factory StatusChip.done()    => const StatusChip('Done',    bg: Color(0xFF112B1E), fg: kGreen);
  factory StatusChip.missed()  => const StatusChip('Missed',  bg: Color(0xFF2B1414), fg: kRed);
  factory StatusChip.pending() => const StatusChip('Pending', bg: Color(0xFF1A2E4A), fg: kBlue);
  factory StatusChip.active()  => const StatusChip('Active',  bg: Color(0xFF112B1E), fg: kGreen);
  factory StatusChip.expired() => const StatusChip('Expired', bg: Color(0xFF2B1414), fg: kRed);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
    child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: fg)),
  );
}

// ─── SectionHeader ──────────────────────────────────────────────────────────

class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader(this.title, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 4),
    child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: kTextSub)),
  );
}

// ─── FilterTabs ─────────────────────────────────────────────────────────────

class FilterTabs extends StatelessWidget {
  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onChanged;

  const FilterTabs({super.key, required this.tabs, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 34,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: tabs.length,
      separatorBuilder: (_, __) => const SizedBox(width: 6),
      itemBuilder: (_, i) {
        final sel = i == selected;
        return GestureDetector(
          onTap: () => onChanged(i),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: sel ? const Color(0xFF1E1640) : kCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: sel ? kAccent : kBorder),
            ),
            child: Text(tabs[i],
              style: TextStyle(fontSize: 12, color: sel ? kAccent2 : kTextMuted, fontWeight: sel ? FontWeight.w500 : FontWeight.normal)),
          ),
        );
      },
    ),
  );
}

// ─── DeleteDialog ───────────────────────────────────────────────────────────

Future<bool> showDeleteDialog(BuildContext context, {
  required String title,
  required String subtitle,
}) async {
  return await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: kCard,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4, decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(color: const Color(0xFF2B1414), shape: BoxShape.circle),
          child: const Icon(Icons.delete_outline_rounded, color: kRed, size: 24),
        ),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kText)),
        const SizedBox(height: 6),
        Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: kTextMuted, height: 1.5)),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7F1D1D), foregroundColor: kRed),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('হ্যাঁ, Delete করুন'),
        )),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: OutlinedButton(
          style: OutlinedButton.styleFrom(side: const BorderSide(color: kBorder), foregroundColor: kTextSub),
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        )),
      ]),
    ),
  ) ?? false;
}

// ─── TimePicker ─────────────────────────────────────────────────────────────

Future<String?> pickTimeString(BuildContext context) async {
  final tod = await showTimePicker(context: context, initialTime: TimeOfDay.now());
  if (tod == null) return null;
  final h = tod.hour.toString().padLeft(2, '0');
  final m = tod.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String formatTimeStr(String t) {
  final parts = t.split(':');
  if (parts.length < 2) return t;
  int h = int.tryParse(parts[0]) ?? 0;
  int m = int.tryParse(parts[1]) ?? 0;
  final suffix = h >= 12 ? 'PM' : 'AM';
  if (h > 12) h -= 12;
  if (h == 0) h = 12;
  return '${h}:${m.toString().padLeft(2, '0')} $suffix';
}
