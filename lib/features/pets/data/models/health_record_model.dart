class HealthRecordModel {
  const HealthRecordModel({
    required this.id,
    required this.petId,
    required this.title,
    required this.description,
    required this.date,
    required this.recordType,
    required this.vetName,
    required this.attachmentUrl,
  });

  final String id;
  final String petId;
  final String title;
  final String description;
  final DateTime date;
  final String recordType;
  final String vetName;
  final String attachmentUrl;

  String get formattedDate => '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
