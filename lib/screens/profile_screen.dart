import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../services/locale_provider.dart';
import '../services/notification_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Box _settings;

  @override
  void initState() {
    super.initState();
    _settings = Hive.box('settings');
  }

  String _get(String key, String def) =>
      (_settings.get(key) as String?) ?? def;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final name   = _get('name',  l.fullName);
    final email  = _get('email', '');
    final age    = _get('age',   '');
    final blood  = _get('blood', '');
    final weight = _get('weight', '');
    final height = _get('height', '');
    final conditions =
        (_settings.get('conditions') as List?)?.cast<String>() ?? [];
    final initials =
        name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: Text(l.profile),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _openEdit(context, l),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(
          child: Column(children: [
            Container(
              width: 72, height: 72,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [kAccent, kAccent2],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(child: Text(initials,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white))),
            ),
            const SizedBox(height: 10),
            Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kText)),
            if (email.isNotEmpty)
              Text(email, style: const TextStyle(fontSize: 12, color: kTextMuted)),
          ]),
        ),
        const SizedBox(height: 20),

        SectionHeader(l.healthInfo),
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 2.8,
          children: [
            _infoCard(l.age,        age.isEmpty    ? '—' : '$age yrs',  Icons.cake_outlined),
            _infoCard(l.bloodGroup, blood.isEmpty  ? '—' : blood,       Icons.water_drop_outlined, valueColor: kRed),
            _infoCard(l.weight,     weight.isEmpty ? '—' : '$weight kg',Icons.monitor_weight_outlined),
            _infoCard(l.height,     height.isEmpty ? '—' : '$height cm',Icons.height_outlined),
          ],
        ),
        const SizedBox(height: 16),

        SectionHeader(l.medicalConditions),
        if (conditions.isEmpty)
          Text(l.noConditions, style: const TextStyle(color: kTextMuted, fontSize: 12)),
        Wrap(spacing: 6, runSpacing: 6, children: conditions.map((c) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFF2B1414),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF4B1C1C)),
          ),
          child: Text(c, style: const TextStyle(fontSize: 12, color: kRed)),
        )).toList()),
        const SizedBox(height: 32),
      ]),
    );
  }

  Widget _infoCard(String label, String value, IconData icon, {Color? valueColor}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(10), border: Border.all(color: kBorder)),
        child: Row(children: [
          Icon(icon, size: 16, color: kTextMuted),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 10, color: kTextMuted)),
            Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: valueColor ?? kText)),
          ]),
        ]),
      );

  void _openEdit(BuildContext context, AppLocalizations l) {
    final nameCtrl   = TextEditingController(text: _get('name', ''));
    final emailCtrl  = TextEditingController(text: _get('email', ''));
    final ageCtrl    = TextEditingController(text: _get('age', ''));
    final bloodCtrl  = TextEditingController(text: _get('blood', ''));
    final weightCtrl = TextEditingController(text: _get('weight', ''));
    final heightCtrl = TextEditingController(text: _get('height', ''));
    final condCtrl   = TextEditingController(
        text: ((_settings.get('conditions') as List?)?.cast<String>() ?? []).join(', '));

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 32),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Text(l.editProfile, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kText)),
          const SizedBox(height: 16),
          _field(nameCtrl, l.fullName),
          _field(emailCtrl, l.email),
          Row(children: [
            Expanded(child: _field(ageCtrl, l.age, kb: TextInputType.number)),
            const SizedBox(width: 8),
            Expanded(child: _field(bloodCtrl, l.bloodGroup)),
          ]),
          Row(children: [
            Expanded(child: _field(weightCtrl, '${l.weight} (kg)', kb: TextInputType.number)),
            const SizedBox(width: 8),
            Expanded(child: _field(heightCtrl, '${l.height} (cm)', kb: TextInputType.number)),
          ]),
          _field(condCtrl, l.conditionsHint),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              await _settings.put('name',   nameCtrl.text.trim());
              await _settings.put('email',  emailCtrl.text.trim());
              await _settings.put('age',    ageCtrl.text.trim());
              await _settings.put('blood',  bloodCtrl.text.trim());
              await _settings.put('weight', weightCtrl.text.trim());
              await _settings.put('height', heightCtrl.text.trim());
              final conds = condCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
              await _settings.put('conditions', conds);
              if (mounted) { setState(() {}); Navigator.pop(context); }
            },
            child: Text(l.save),
          )),
        ])),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String hint, {TextInputType? kb}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(controller: ctrl, keyboardType: kb, decoration: InputDecoration(hintText: hint)),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// Settings Screen
// ═══════════════════════════════════════════════════════════════════════════

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Box _s;

  @override
  void initState() {
    super.initState();
    _s = Hive.box('settings');
  }

  bool _b(String key, {bool def = true}) => (_s.get(key) as bool?) ?? def;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final localeProvider = context.watch<LocaleProvider>();
    final isBangla = localeProvider.isBangla;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(padding: const EdgeInsets.all(16), children: [

        // ── Language ──────────────────────────────────────────────────────
        SectionHeader(l.language),
        AppCard(
          child: Row(children: [
            const Icon(Icons.language_outlined, color: kAccent2, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(l.language,
                style: const TextStyle(fontSize: 13, color: kText))),
            // Language toggle pills
            GestureDetector(
              onTap: () async {
                await localeProvider.setLocale(const Locale('en'));
                await _s.put('locale', 'en');
                await NotificationService().scheduleAllMedicines();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: !isBangla ? kAccent : kCard,
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(8)),
                  border: Border.all(color: !isBangla ? kAccent : kBorder),
                ),
                child: Text('EN', style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: !isBangla ? Colors.white : kTextMuted)),
              ),
            ),
            GestureDetector(
              onTap: () async {
                await localeProvider.setLocale(const Locale('bn'));
                await _s.put('locale', 'bn');
                await NotificationService().scheduleAllMedicines();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isBangla ? kAccent : kCard,
                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                  border: Border.all(color: isBangla ? kAccent : kBorder),
                ),
                child: Text('বাং', style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: isBangla ? Colors.white : kTextMuted)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),

        // ── Notifications ─────────────────────────────────────────────────
        SectionHeader(l.notifications),
        _toggle(l.medicineReminder, 'notif_medicine', onChanged: (_) async {
          await NotificationService().scheduleAllMedicines();
        }),
        _toggle(l.missedDoseAlert,   'notif_missed'),
        _toggle(l.lowStockAlert,     'notif_stock', def: false),
        _toggle(l.nextVisitReminder, 'notif_visit'),
        const SizedBox(height: 8),

        // ── Appearance ────────────────────────────────────────────────────
        SectionHeader(l.appearance),
        _toggle(l.darkMode, 'dark_mode'),
        const SizedBox(height: 8),

        // ── Data ─────────────────────────────────────────────────────────
        SectionHeader(l.data),
        AppCard(
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l.exportFeature))),
          child: Row(children: [
            const Icon(Icons.download_outlined, color: kBlue, size: 18),
            const SizedBox(width: 10),
            Text(l.exportData, style: const TextStyle(fontSize: 13, color: kBlue)),
            const Spacer(),
            const Icon(Icons.chevron_right, color: kTextMuted, size: 18),
          ]),
        ),
        AppCard(
          onTap: () => _clearData(context, l),
          child: Row(children: [
            const Icon(Icons.delete_sweep_outlined, color: kRed, size: 18),
            const SizedBox(width: 10),
            Text(l.clearAllData, style: const TextStyle(fontSize: 13, color: kRed)),
            const Spacer(),
            const Icon(Icons.chevron_right, color: kTextMuted, size: 18),
          ]),
        ),
        const SizedBox(height: 24),
        Center(child: Text('${l.appName} v1.0.0',
            style: const TextStyle(fontSize: 11, color: kTextMuted))),
        const SizedBox(height: 32),
      ]),
    );
  }

  Widget _toggle(String label, String key,
      {bool def = true, Future<void> Function(bool)? onChanged}) =>
      AppCard(
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: kText))),
          Switch(
            value: _b(key, def: def),
            activeColor: kAccent,
            onChanged: (v) async {
              await _s.put(key, v);
              setState(() {});
              if (onChanged != null) await onChanged(v);
            },
          ),
        ]),
      );

  Future<void> _clearData(BuildContext context, AppLocalizations l) async {
    final ok = await showDeleteDialog(context,
      title: l.clearAllData, subtitle: l.clearDataWarning);
    if (!ok) return;
    await Hive.box<dynamic>('medicines').clear();
    await Hive.box<dynamic>('prescriptions').clear();
    await Hive.box<dynamic>('reports').clear();
    await Hive.box<dynamic>('dose_logs').clear();
    await NotificationService().cancelAll();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.dataCleared)));
    }
  }
}
