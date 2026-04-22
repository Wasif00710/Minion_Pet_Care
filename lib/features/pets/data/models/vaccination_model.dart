class VaccinationModel {
  const VaccinationModel({
    required this.id,
    required this.petId,
    required this.vaccineName,
    required this.date,
    required this.nextDueDate,
    required this.providerName,
    required this.notes,
  });

  final String id;
  final String petId;
  final String vaccineName;
  final DateTime date;
  final DateTime? nextDueDate;
  final String providerName;
  final String notes;

  String formatDate(DateTime? value) {
    if (value == null) return '—';
    return '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
  }
}
