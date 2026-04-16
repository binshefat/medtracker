import 'package:hive/hive.dart';

part 'models.g.dart';

// ─── Medicine ───────────────────────────────────────────────────────────────

@HiveType(typeId: 0)
class Medicine extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String name;
  @HiveField(2) late String dosage;
  @HiveField(3) late String unit;       // mg / ml / mcg
  @HiveField(4) late String form;       // Tablet / Capsule / Syrup / Injection / Drop / Inhaler
  @HiveField(5) late List<String> times; // ["08:00", "14:00", "21:00"]
  @HiveField(6) late int stockCount;
  @HiveField(7) late int refillAlert;
  @HiveField(8) late String doctorName;
  @HiveField(9) late String note;
  @HiveField(10) late String? prescriptionId;
  @HiveField(11) late DateTime? startDate;
  @HiveField(12) late DateTime? endDate;
  @HiveField(13) late bool isActive;
  @HiveField(14) late int colorIndex;   // 0-7 palette index
  @HiveField(15) late String mealInstruction; // Before meal / After meal / With meal / Any time

  Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    this.unit = 'mg',
    this.form = 'Tablet',
    required this.times,
    this.stockCount = 30,
    this.refillAlert = 7,
    this.doctorName = '',
    this.note = '',
    this.prescriptionId,
    this.startDate,
    this.endDate,
    this.isActive = true,
    this.colorIndex = 0,
    this.mealInstruction = 'After meal',
  });
}

// ─── Prescription ───────────────────────────────────────────────────────────

@HiveType(typeId: 1)
class Prescription extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String doctorName;
  @HiveField(2) late String hospital;
  @HiveField(3) late DateTime visitDate;
  @HiveField(4) late DateTime? nextVisit;
  @HiveField(5) late String? imagePath;
  @HiveField(6) late List<String> medicineIds;
  @HiveField(7) late String notes;
  @HiveField(8) late bool isActive;

  Prescription({
    required this.id,
    required this.doctorName,
    this.hospital = '',
    required this.visitDate,
    this.nextVisit,
    this.imagePath,
    List<String>? medicineIds,
    this.notes = '',
    this.isActive = true,
  }) : medicineIds = medicineIds ?? [];
}

// ─── Report ─────────────────────────────────────────────────────────────────

@HiveType(typeId: 2)
class Report extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String title;
  @HiveField(2) late String type; // blood / xray / ecg / mri / urine / other
  @HiveField(3) late DateTime testDate;
  @HiveField(4) late String labName;
  @HiveField(5) late String? filePath;
  @HiveField(6) late String? prescriptionId;
  @HiveField(7) late String notes;

  Report({
    required this.id,
    required this.title,
    required this.type,
    required this.testDate,
    this.labName = '',
    this.filePath,
    this.prescriptionId,
    this.notes = '',
  });
}

// ─── DoseLog ────────────────────────────────────────────────────────────────

@HiveType(typeId: 3)
class DoseLog extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String medicineId;
  @HiveField(2) late String medicineName;
  @HiveField(3) late DateTime scheduledTime;
  @HiveField(4) late DateTime? takenTime;
  @HiveField(5) late String status; // done / missed / pending

  DoseLog({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    required this.scheduledTime,
    this.takenTime,
    this.status = 'pending',
  });
}
