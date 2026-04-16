// GENERATED CODE - DO NOT MODIFY BY HAND
// Run: flutter pub run build_runner build
// ignore_for_file: type=lint

part of 'models.dart';

// ─── MedicineAdapter ────────────────────────────────────────────────────────
class MedicineAdapter extends TypeAdapter<Medicine> {
  @override final int typeId = 0;

  @override
  Medicine read(BinaryReader reader) {
    final fields = reader.readMap();
    return Medicine(
      id: fields[0] as String,
      name: fields[1] as String,
      dosage: fields[2] as String,
      unit: fields[3] as String? ?? 'mg',
      form: fields[4] as String? ?? 'Tablet',
      times: (fields[5] as List).cast<String>(),
      stockCount: fields[6] as int? ?? 30,
      refillAlert: fields[7] as int? ?? 7,
      doctorName: fields[8] as String? ?? '',
      note: fields[9] as String? ?? '',
      prescriptionId: fields[10] as String?,
      startDate: fields[11] as DateTime?,
      endDate: fields[12] as DateTime?,
      isActive: fields[13] as bool? ?? true,
      colorIndex: fields[14] as int? ?? 0,
      mealInstruction: fields[15] as String? ?? 'After meal',
    );
  }

  @override
  void write(BinaryWriter writer, Medicine obj) {
    writer.writeMap({
      0: obj.id, 1: obj.name, 2: obj.dosage, 3: obj.unit,
      4: obj.form, 5: obj.times, 6: obj.stockCount, 7: obj.refillAlert,
      8: obj.doctorName, 9: obj.note, 10: obj.prescriptionId,
      11: obj.startDate, 12: obj.endDate, 13: obj.isActive,
      14: obj.colorIndex, 15: obj.mealInstruction,
    });
  }
}

// ─── PrescriptionAdapter ────────────────────────────────────────────────────
class PrescriptionAdapter extends TypeAdapter<Prescription> {
  @override final int typeId = 1;

  @override
  Prescription read(BinaryReader reader) {
    final f = reader.readMap();
    return Prescription(
      id: f[0] as String,
      doctorName: f[1] as String,
      hospital: f[2] as String? ?? '',
      visitDate: f[3] as DateTime,
      nextVisit: f[4] as DateTime?,
      imagePath: f[5] as String?,
      medicineIds: (f[6] as List?)?.cast<String>() ?? [],
      notes: f[7] as String? ?? '',
      isActive: f[8] as bool? ?? true,
    );
  }

  @override
  void write(BinaryWriter writer, Prescription obj) {
    writer.writeMap({
      0: obj.id, 1: obj.doctorName, 2: obj.hospital,
      3: obj.visitDate, 4: obj.nextVisit, 5: obj.imagePath,
      6: obj.medicineIds, 7: obj.notes, 8: obj.isActive,
    });
  }
}

// ─── ReportAdapter ──────────────────────────────────────────────────────────
class ReportAdapter extends TypeAdapter<Report> {
  @override final int typeId = 2;

  @override
  Report read(BinaryReader reader) {
    final f = reader.readMap();
    return Report(
      id: f[0] as String,
      title: f[1] as String,
      type: f[2] as String,
      testDate: f[3] as DateTime,
      labName: f[4] as String? ?? '',
      filePath: f[5] as String?,
      prescriptionId: f[6] as String?,
      notes: f[7] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, Report obj) {
    writer.writeMap({
      0: obj.id, 1: obj.title, 2: obj.type, 3: obj.testDate,
      4: obj.labName, 5: obj.filePath, 6: obj.prescriptionId, 7: obj.notes,
    });
  }
}

// ─── DoseLogAdapter ─────────────────────────────────────────────────────────
class DoseLogAdapter extends TypeAdapter<DoseLog> {
  @override final int typeId = 3;

  @override
  DoseLog read(BinaryReader reader) {
    final f = reader.readMap();
    return DoseLog(
      id: f[0] as String,
      medicineId: f[1] as String,
      medicineName: f[2] as String,
      scheduledTime: f[3] as DateTime,
      takenTime: f[4] as DateTime?,
      status: f[5] as String? ?? 'pending',
    );
  }

  @override
  void write(BinaryWriter writer, DoseLog obj) {
    writer.writeMap({
      0: obj.id, 1: obj.medicineId, 2: obj.medicineName,
      3: obj.scheduledTime, 4: obj.takenTime, 5: obj.status,
    });
  }
}
