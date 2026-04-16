import 'file_viewer_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

const _uuid = Uuid();
final _fmt = DateFormat('dd MMM yyyy');

// ═══════════════════════════════════════════════════════════════════════════
// Records Screen (TabBar: Prescriptions | Reports)
// ═══════════════════════════════════════════════════════════════════════════

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});
  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: kBg,
    appBar: AppBar(
      title: const Text('Records'),
      bottom: TabBar(
        controller: _tab,
        indicatorColor: kAccent,
        labelColor: kAccent,
        unselectedLabelColor: kTextMuted,
        tabs: const [Tab(text: 'Prescriptions'), Tab(text: 'Reports')],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          color: kAccent,
          onPressed: () {
            if (_tab.index == 0) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AddPrescriptionScreen()));
            } else {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AddReportScreen()));
            }
          },
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      backgroundColor: kAccent,
      onPressed: () {
        if (_tab.index == 0) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddPrescriptionScreen()));
        } else {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddReportScreen()));
        }
      },
      child: const Icon(Icons.add, color: Colors.white),
    ),
    body: TabBarView(
      controller: _tab,
      children: const [PrescriptionTab(), ReportTab()],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// Prescription Tab
// ═══════════════════════════════════════════════════════════════════════════

class PrescriptionTab extends StatefulWidget {
  const PrescriptionTab({super.key});
  @override
  State<PrescriptionTab> createState() => _PrescriptionTabState();
}

class _PrescriptionTabState extends State<PrescriptionTab> {
  int _filter = 0;
  final _filters = ['All', 'Active', 'Expired', 'Archived'];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Prescription>('prescriptions').listenable(),
      builder: (_, Box<Prescription> box, __) {
        var items = box.values.toList()
          ..sort((a, b) => b.visitDate.compareTo(a.visitDate));
        if (_filter == 1) items = items.where((p) => p.isActive).toList();
        if (_filter == 2) items = items.where((p) => !p.isActive).toList();
        // 3 = archived (same as expired for now)

        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: FilterTabs(tabs: _filters, selected: _filter, onChanged: (i) => setState(() => _filter = i)),
          ),
          Expanded(
            child: items.isEmpty
              ? const Center(child: Text('কোনো prescription নেই।', style: TextStyle(color: kTextMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _PrescriptionCard(pres: items[i]),
                ),
          ),
        ]);
      },
    );
  }
}

class _PrescriptionCard extends StatelessWidget {
  final Prescription pres;
  const _PrescriptionCard({required this.pres});

  @override
  Widget build(BuildContext context) {
    final medBox = Hive.box<Medicine>('medicines');
    final linkedMeds = pres.medicineIds
      .map((id) => medBox.values.where((m) => m.id == id).firstOrNull)
      .whereType<Medicine>().toList();

    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(pres.doctorName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
            if (pres.hospital.isNotEmpty)
              Text(pres.hospital, style: const TextStyle(fontSize: 11, color: kTextMuted)),
            Text(_fmt.format(pres.visitDate), style: const TextStyle(fontSize: 11, color: kTextMuted)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            pres.isActive ? StatusChip.active() : StatusChip.expired(),
            const SizedBox(height: 6),
            Row(mainAxisSize: MainAxisSize.min, children: [
              _iconBtn(context, Icons.edit_outlined, const Color(0xFF1A2E4A), kBlue,
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddPrescriptionScreen(editing: pres)))),
              const SizedBox(width: 4),
              _iconBtn(context, Icons.delete_outline_rounded, const Color(0xFF2B1414), kRed, () async {
                final ok = await showDeleteDialog(context,
                  title: 'Delete Prescription?',
                  subtitle: 'Dr. ${pres.doctorName} এর prescription মুছে যাবে। Linked medicines আলাদা থাকবে।',
                );
                if (ok) await pres.delete();
              }),
            ]),
          ]),
        ]),
        if (pres.nextVisit != null) ...[
          const SizedBox(height: 4),
          Text('Next visit: ${_fmt.format(pres.nextVisit!)}',
            style: const TextStyle(fontSize: 10, color: kAccent2)),
        ],
        if (pres.imagePath != null) ...[
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => FileViewerScreen(filePath: pres.imagePath!, title: 'Dr. \${pres.doctorName}'),
            )),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF1A2E4A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kBlue.withOpacity(.4)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: const [
                Icon(Icons.image_outlined, size: 14, color: kBlue),
                SizedBox(width: 6),
                Text('Prescription দেখুন', style: TextStyle(fontSize: 11, color: kBlue)),
              ]),
            ),
          ),
        ],
        if (linkedMeds.isNotEmpty) ...[
          const SizedBox(height: 6),
          const Text('Linked medicines:', style: TextStyle(fontSize: 10, color: kTextMuted)),
          const SizedBox(height: 4),
          Wrap(spacing: 4, runSpacing: 4, children: linkedMeds.map((m) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(6), border: Border.all(color: kBorder)),
            child: Text(m.name, style: const TextStyle(fontSize: 10, color: kTextSub)),
          )).toList()),
        ],
      ]),
    );
  }

  Widget _iconBtn(BuildContext context, IconData icon, Color bg, Color fg, VoidCallback onTap) =>
    GestureDetector(onTap: onTap, child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 14, color: fg),
    ));
}

// ═══════════════════════════════════════════════════════════════════════════
// Report Tab
// ═══════════════════════════════════════════════════════════════════════════

class ReportTab extends StatefulWidget {
  const ReportTab({super.key});
  @override
  State<ReportTab> createState() => _ReportTabState();
}

class _ReportTabState extends State<ReportTab> {
  int _filter = 0;
  final _filterKeys = ['all', 'blood', 'xray', 'ecg', 'mri', 'urine', 'other'];
  final _filterLabels = ['All', 'Blood', 'X-Ray', 'ECG', 'MRI', 'Urine', 'অন্যান্য'];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Report>('reports').listenable(),
      builder: (_, Box<Report> box, __) {
        var items = box.values.toList()
          ..sort((a, b) => b.testDate.compareTo(a.testDate));
        if (_filter > 0) items = items.where((r) => r.type == _filterKeys[_filter]).toList();

        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: FilterTabs(tabs: _filterLabels, selected: _filter, onChanged: (i) => setState(() => _filter = i)),
          ),
          Expanded(
            child: items.isEmpty
              ? const Center(child: Text('কোনো report নেই।', style: TextStyle(color: kTextMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _ReportCard(report: items[i]),
                ),
          ),
        ]);
      },
    );
  }
}

class _ReportCard extends StatelessWidget {
  final Report report;
  const _ReportCard({required this.report});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: reportBgColor(report.type), borderRadius: BorderRadius.circular(10)),
          child: Center(child: Text(reportEmoji(report.type), style: const TextStyle(fontSize: 20))),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(report.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: kText)),
          Text('${_fmt.format(report.testDate)}${report.labName.isNotEmpty ? " · ${report.labName}" : ""}',
            style: const TextStyle(fontSize: 11, color: kTextMuted)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          _typeChip(report.type),
          const SizedBox(height: 6),
          if (report.filePath != null) ...[
            GestureDetector(
              onTap: () => _viewFile(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF112B1E),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: kGreen.withOpacity(.4)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: const [
                  Icon(Icons.visibility_outlined, size: 12, color: kGreen),
                  SizedBox(width: 4),
                  Text('View', style: TextStyle(fontSize: 10, color: kGreen)),
                ]),
              ),
            ),
          ],
          Row(mainAxisSize: MainAxisSize.min, children: [
            _iconBtn(context, Icons.edit_outlined, const Color(0xFF1A2E4A), kBlue,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddReportScreen(editing: report)))),
            const SizedBox(width: 4),
            _iconBtn(context, Icons.delete_outline_rounded, const Color(0xFF2B1414), kRed, () async {
              final ok = await showDeleteDialog(context,
                title: 'Delete Report?',
                subtitle: '${report.title} permanently মুছে যাবে।',
              );
              if (ok) await report.delete();
            }),
          ]),
        ]),
      ]),
    );
  }

  void _viewFile(BuildContext context) {
    if (report.filePath == null) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => FileViewerScreen(filePath: report.filePath!, title: report.title),
    ));
  }

  Widget _typeChip(String type) {
    final label = reportLabel(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: reportBgColor(type), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: const TextStyle(fontSize: 10, color: kTextSub)),
    );
  }

  Widget _iconBtn(BuildContext context, IconData icon, Color bg, Color fg, VoidCallback onTap) =>
    GestureDetector(onTap: onTap, child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 14, color: fg),
    ));
}

// ═══════════════════════════════════════════════════════════════════════════
// Add / Edit Prescription Screen
// ═══════════════════════════════════════════════════════════════════════════

class AddPrescriptionScreen extends StatefulWidget {
  final Prescription? editing;
  const AddPrescriptionScreen({super.key, this.editing});
  @override
  State<AddPrescriptionScreen> createState() => _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _drCtrl   = TextEditingController();
  final _hospCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  DateTime _visitDate   = DateTime.now();
  DateTime? _nextVisit;
  String? _imagePath;
  Set<String> _linkedMeds = {};
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    final p = widget.editing;
    if (p != null) {
      _drCtrl.text   = p.doctorName;
      _hospCtrl.text = p.hospital;
      _noteCtrl.text = p.notes;
      _visitDate     = p.visitDate;
      _nextVisit     = p.nextVisit;
      _imagePath     = p.imagePath;
      _linkedMeds    = Set.from(p.medicineIds);
      _isActive      = p.isActive;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editing != null;
    final medBox = Hive.box<Medicine>('medicines');
    final allMeds = medBox.values.toList();

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: Text(isEdit ? 'Edit Prescription' : 'Add Prescription')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          _lbl('Doctor Name *'),
          TextFormField(controller: _drCtrl, validator: (v) => v!.isEmpty ? 'Required' : null,
            decoration: const InputDecoration(hintText: 'Dr. Name')),
          const SizedBox(height: 12),

          _lbl('Hospital / Clinic'),
          TextFormField(controller: _hospCtrl, decoration: const InputDecoration(hintText: 'Hospital name')),
          const SizedBox(height: 12),

          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _lbl('Visit Date *'),
              _datePicker(context, _visitDate, (d) => setState(() => _visitDate = d)),
            ])),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _lbl('Next Visit'),
              _datePicker(context, _nextVisit, (d) => setState(() => _nextVisit = d), hint: 'Optional'),
            ])),
          ]),
          const SizedBox(height: 12),

          _lbl('Prescription Image / PDF'),
          _uploadZone(
            label: _imagePath != null ? '📷 File selected' : 'Camera · Gallery · File',
            onTap: () async {
              final picker = ImagePicker();
              final img = await picker.pickImage(source: ImageSource.gallery);
              if (img != null) setState(() => _imagePath = img.path);
            },
          ),
          const SizedBox(height: 12),

          _lbl('Status'),
          Row(children: [
            _toggleBtn('Active', _isActive, () => setState(() => _isActive = true)),
            const SizedBox(width: 8),
            _toggleBtn('Expired', !_isActive, () => setState(() => _isActive = false)),
          ]),
          const SizedBox(height: 12),

          _lbl('Link Medicines'),
          if (allMeds.isEmpty)
            const Text('Medicine list empty. Add medicines first.', style: TextStyle(color: kTextMuted, fontSize: 12)),
          Wrap(spacing: 6, runSpacing: 6, children: allMeds.map((m) {
            final linked = _linkedMeds.contains(m.id);
            return GestureDetector(
              onTap: () => setState(() => linked ? _linkedMeds.remove(m.id) : _linkedMeds.add(m.id)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: linked ? const Color(0xFF1E1640) : kCard,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: linked ? kAccent : kBorder),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (linked) const Icon(Icons.check, size: 12, color: kAccent2),
                  if (linked) const SizedBox(width: 4),
                  Text(m.name, style: TextStyle(fontSize: 12, color: linked ? kAccent2 : kTextSub)),
                ]),
              ),
            );
          }).toList()),
          const SizedBox(height: 12),

          _lbl('Notes'),
          TextFormField(controller: _noteCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Optional')),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: Text(isEdit ? 'Update Prescription' : 'Save Prescription'),
          ),
          if (isEdit) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF4B1C1C)), foregroundColor: kRed,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () async {
                final ok = await showDeleteDialog(context,
                  title: 'Delete Prescription?', subtitle: 'এই prescription permanently মুছে যাবে।');
                if (ok && mounted) { await widget.editing!.delete(); Navigator.pop(context); }
              },
              child: const Text('Delete Prescription'),
            ),
          ],
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _lbl(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(t, style: const TextStyle(fontSize: 12, color: kTextSub)),
  );

  Widget _datePicker(BuildContext ctx, DateTime? date, ValueChanged<DateTime> onPick, {String? hint}) =>
    GestureDetector(
      onTap: () async {
        final d = await showDatePicker(
          context: ctx, initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020), lastDate: DateTime(2030),
          builder: (ctx, child) => Theme(data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: kAccent),
          ), child: child!),
        );
        if (d != null) onPick(d);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(8), border: Border.all(color: kBorder)),
        child: Text(
          date != null ? _fmt.format(date) : (hint ?? 'Select date'),
          style: TextStyle(fontSize: 13, color: date != null ? kText : kTextMuted),
        ),
      ),
    );

  Widget _uploadZone({required String label, required VoidCallback onTap}) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kCard, borderRadius: BorderRadius.circular(10),
          border: Border.all(color: kBorder, style: BorderStyle.solid),
        ),
        child: Column(children: [
          const Icon(Icons.upload_file_outlined, color: kTextMuted, size: 28),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12, color: kAccent)),
        ]),
      ),
    );

  Widget _toggleBtn(String label, bool active, VoidCallback onTap) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1E1640) : kCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? kAccent : kBorder),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, color: active ? kAccent2 : kTextMuted)),
      ),
    );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final box = Hive.box<Prescription>('prescriptions');
    final p = widget.editing ?? Prescription(id: _uuid.v4(), doctorName: '', visitDate: DateTime.now());
    p
      ..doctorName  = _drCtrl.text.trim()
      ..hospital    = _hospCtrl.text.trim()
      ..visitDate   = _visitDate
      ..nextVisit   = _nextVisit
      ..imagePath   = _imagePath
      ..medicineIds = _linkedMeds.toList()
      ..notes       = _noteCtrl.text.trim()
      ..isActive    = _isActive;

    if (widget.editing != null) {
      await p.save();
    } else {
      await box.add(p);
    }
    if (mounted) Navigator.pop(context);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Add / Edit Report Screen
// ═══════════════════════════════════════════════════════════════════════════

class AddReportScreen extends StatefulWidget {
  final Report? editing;
  const AddReportScreen({super.key, this.editing});
  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _labCtrl   = TextEditingController();
  final _noteCtrl  = TextEditingController();

  String _type = 'blood';
  DateTime _testDate = DateTime.now();
  String? _filePath;
  String? _prescriptionId;

  @override
  void initState() {
    super.initState();
    final r = widget.editing;
    if (r != null) {
      _titleCtrl.text = r.title;
      _labCtrl.text   = r.labName;
      _noteCtrl.text  = r.notes;
      _type           = r.type;
      _testDate       = r.testDate;
      _filePath       = r.filePath;
      _prescriptionId = r.prescriptionId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editing != null;
    final presBox = Hive.box<Prescription>('prescriptions');
    final allPres = presBox.values.toList();

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: Text(isEdit ? 'Edit Report' : 'Add Report')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [

          _lbl('Report Type *'),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.2,
            children: kReportTypes.map((rt) {
              final sel = rt['key'] == _type;
              return GestureDetector(
                onTap: () => setState(() => _type = rt['key'] as String),
                child: Container(
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFF1E1640) : kSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: sel ? kAccent : kBorder),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(rt['emoji'] as String, style: const TextStyle(fontSize: 22)),
                    const SizedBox(height: 4),
                    Text(rt['label'] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: sel ? kAccent2 : kTextMuted)),
                  ]),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          _lbl('Report Title *'),
          TextFormField(controller: _titleCtrl, validator: (v) => v!.isEmpty ? 'Required' : null,
            decoration: const InputDecoration(hintText: 'e.g. CBC Blood Test')),
          const SizedBox(height: 12),

          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _lbl('Test Date'),
              _datePicker(context, _testDate, (d) => setState(() => _testDate = d)),
            ])),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _lbl('Lab / Hospital'),
              TextFormField(controller: _labCtrl, decoration: const InputDecoration(hintText: 'Optional')),
            ])),
          ]),
          const SizedBox(height: 12),

          _lbl('Upload Report File'),
          GestureDetector(
            onTap: () async {
              final result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
              );
              if (result != null) setState(() => _filePath = result.files.single.path);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(10), border: Border.all(color: kBorder)),
              child: Column(children: [
                const Icon(Icons.upload_file_outlined, color: kTextMuted, size: 28),
                const SizedBox(height: 6),
                Text(
                  _filePath != null ? '📎 File selected' : 'PDF বা Image upload করুন',
                  style: TextStyle(fontSize: 12, color: _filePath != null ? kGreen : kAccent),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),

          _lbl('Attach to Prescription'),
          DropdownButtonFormField<String>(
            value: _prescriptionId,
            dropdownColor: kCard,
            hint: const Text('Select prescription...', style: TextStyle(color: kTextMuted)),
            items: [
              const DropdownMenuItem(value: null, child: Text('None')),
              ...allPres.map((p) => DropdownMenuItem(
                value: p.id,
                child: Text('${p.doctorName} — ${_fmt.format(p.visitDate)}',
                  style: const TextStyle(fontSize: 12)),
              )),
            ],
            onChanged: (v) => setState(() => _prescriptionId = v),
            decoration: const InputDecoration(),
          ),
          const SizedBox(height: 12),

          _lbl('Notes'),
          TextFormField(controller: _noteCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Optional')),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: Text(isEdit ? 'Update Report' : 'Save Report'),
          ),
          if (isEdit) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF4B1C1C)), foregroundColor: kRed,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () async {
                final ok = await showDeleteDialog(context,
                  title: 'Delete Report?', subtitle: '${widget.editing!.title} permanently মুছে যাবে।');
                if (ok && mounted) { await widget.editing!.delete(); Navigator.pop(context); }
              },
              child: const Text('Delete Report'),
            ),
          ],
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _lbl(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(t, style: const TextStyle(fontSize: 12, color: kTextSub)),
  );

  Widget _datePicker(BuildContext ctx, DateTime? date, ValueChanged<DateTime> onPick) =>
    GestureDetector(
      onTap: () async {
        final d = await showDatePicker(
          context: ctx, initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2015), lastDate: DateTime(2030),
          builder: (ctx, child) => Theme(data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: kAccent),
          ), child: child!),
        );
        if (d != null) onPick(d);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(8), border: Border.all(color: kBorder)),
        child: Text(
          date != null ? _fmt.format(date) : 'Select date',
          style: TextStyle(fontSize: 13, color: date != null ? kText : kTextMuted),
        ),
      ),
    );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final box = Hive.box<Report>('reports');
    final r = widget.editing ?? Report(id: _uuid.v4(), title: '', type: '', testDate: DateTime.now());
    r
      ..title          = _titleCtrl.text.trim()
      ..type           = _type
      ..testDate       = _testDate
      ..labName        = _labCtrl.text.trim()
      ..filePath       = _filePath
      ..prescriptionId = _prescriptionId
      ..notes          = _noteCtrl.text.trim();

    if (widget.editing != null) {
      await r.save();
    } else {
      await box.add(r);
    }
    if (mounted) Navigator.pop(context);
  }
}
