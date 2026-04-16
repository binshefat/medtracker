// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Mediary';

  @override
  String get home => 'Home';

  @override
  String get medicines => 'Medicines';

  @override
  String get records => 'Records';

  @override
  String get history => 'History';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get today => 'Today';

  @override
  String get streak => 'Streak';

  @override
  String get missed => 'Missed';

  @override
  String get done => 'Done';

  @override
  String get pending => 'Pending';

  @override
  String get active => 'Active';

  @override
  String get expired => 'Expired';

  @override
  String get addMedicine => 'Add Medicine';

  @override
  String get editMedicine => 'Edit Medicine';

  @override
  String get deleteMedicine => 'Delete Medicine';

  @override
  String get medicineName => 'Medicine Name';

  @override
  String get dosage => 'Dosage';

  @override
  String get form => 'Form';

  @override
  String get mealInstruction => 'Meal Instruction';

  @override
  String get scheduleTimes => 'Schedule Times';

  @override
  String get stockCount => 'Stock Count';

  @override
  String get refillAlert => 'Refill Alert at';

  @override
  String get doctorName => 'Doctor Name';

  @override
  String get notes => 'Notes';

  @override
  String get saveMedicine => 'Save Medicine';

  @override
  String get updateMedicine => 'Update Medicine';

  @override
  String get addPrescription => 'Add Prescription';

  @override
  String get editPrescription => 'Edit Prescription';

  @override
  String get deletePrescription => 'Delete Prescription';

  @override
  String get prescriptions => 'Prescriptions';

  @override
  String get hospital => 'Hospital / Clinic';

  @override
  String get visitDate => 'Visit Date';

  @override
  String get nextVisit => 'Next Visit';

  @override
  String get linkMedicines => 'Link Medicines';

  @override
  String get savePrescription => 'Save Prescription';

  @override
  String get updatePrescription => 'Update Prescription';

  @override
  String get addReport => 'Add Report';

  @override
  String get editReport => 'Edit Report';

  @override
  String get deleteReport => 'Delete Report';

  @override
  String get reports => 'Medical Reports';

  @override
  String get reportType => 'Report Type';

  @override
  String get reportTitle => 'Report Title';

  @override
  String get testDate => 'Test Date';

  @override
  String get labName => 'Lab / Hospital';

  @override
  String get uploadFile => 'Upload Report File';

  @override
  String get attachPrescription => 'Attach to Prescription';

  @override
  String get saveReport => 'Save Report';

  @override
  String get updateReport => 'Update Report';

  @override
  String get bloodTest => 'Blood Test';

  @override
  String get xray => 'X-Ray';

  @override
  String get ecg => 'ECG';

  @override
  String get mriCt => 'MRI / CT';

  @override
  String get urineTest => 'Urine Test';

  @override
  String get other => 'Other';

  @override
  String get all => 'All';

  @override
  String get morning => 'Morning';

  @override
  String get afternoon => 'Afternoon';

  @override
  String get evening => 'Evening';

  @override
  String get night => 'Night';

  @override
  String get searchMedicines => 'Search medicines...';

  @override
  String get noMedicines => 'No medicines added.';

  @override
  String get noPrescriptions => 'No prescriptions yet.';

  @override
  String get noReports => 'No reports yet.';

  @override
  String get noDoseLogs => 'No dose logs yet.';

  @override
  String get deleteConfirmTitle => 'Are you sure?';

  @override
  String get cancel => 'Cancel';

  @override
  String get yesDelete => 'Yes, Delete';

  @override
  String get colorLabel => 'Color';

  @override
  String get optional => 'Optional';

  @override
  String get required => 'Required';

  @override
  String get addTime => '+ Add Time';

  @override
  String get weeklyAdherence => 'Weekly Adherence';

  @override
  String get doseLog => 'Dose Log';

  @override
  String get healthInfo => 'Health Info';

  @override
  String get medicalConditions => 'Medical Conditions';

  @override
  String get age => 'Age';

  @override
  String get bloodGroup => 'Blood Group';

  @override
  String get weight => 'Weight';

  @override
  String get height => 'Height';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get fullName => 'Full Name';

  @override
  String get email => 'Email';

  @override
  String get conditionsHint => 'Conditions (comma separated)';

  @override
  String get save => 'Save';

  @override
  String get notifications => 'Notifications';

  @override
  String get medicineReminder => 'Medicine Reminder';

  @override
  String get missedDoseAlert => 'Missed Dose Alert';

  @override
  String get lowStockAlert => 'Low Stock Alert';

  @override
  String get nextVisitReminder => 'Next Visit Reminder';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get language => 'Language';

  @override
  String get data => 'Data';

  @override
  String get exportData => 'Export Data (JSON)';

  @override
  String get clearAllData => 'Clear All Data';

  @override
  String get clearDataWarning =>
      'All medicines, prescriptions, reports and dose history will be deleted. This cannot be undone.';

  @override
  String get dataCleared => 'All data has been cleared.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get beforeMeal => 'Before meal';

  @override
  String get afterMeal => 'After meal';

  @override
  String get withMeal => 'With meal';

  @override
  String get anyTime => 'Any time';

  @override
  String get tablet => 'Tablet';

  @override
  String get capsule => 'Capsule';

  @override
  String get syrup => 'Syrup';

  @override
  String get injection => 'Injection';

  @override
  String get drop => 'Drop';

  @override
  String get inhaler => 'Inhaler';

  @override
  String get cream => 'Cream';

  @override
  String notifMedicineBody(String name, String dose) {
    return 'Time to take $name $dose';
  }

  @override
  String notifMissedBody(String name) {
    return 'You missed $name. Please take care!';
  }

  @override
  String notifLowStockBody(String name, int count) {
    return '$name is running low — only $count left.';
  }

  @override
  String get todaySchedule => 'Today\'s Schedule';

  @override
  String get missedWarning2 =>
      '2 doses missed. Please take your medicines regularly.';

  @override
  String get missedAlert3 => 'doses missed! Please consult your doctor.';

  @override
  String lowStockWarning(int count) {
    return 'only $count left. Refill soon.';
  }

  @override
  String get days => 'days';

  @override
  String get doses => 'doses';

  @override
  String get noConditions => 'No conditions added.';

  @override
  String get selectPrescription => 'Select prescription...';

  @override
  String get none => 'None';

  @override
  String get status => 'Status';

  @override
  String get uploadHint => 'Camera · Gallery · File';

  @override
  String get fileSelected => 'File selected';

  @override
  String get pdfOrImageHint => 'Upload PDF or Image';

  @override
  String get atLeastOneTime => 'Please add at least one schedule time.';

  @override
  String get linkedMedicines => 'Linked medicines:';

  @override
  String get exportFeature => 'Export feature — coming soon';
}
