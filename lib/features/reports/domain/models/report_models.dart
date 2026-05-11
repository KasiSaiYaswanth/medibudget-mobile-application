import 'package:equatable/equatable.dart';

enum ReportType { symptom, cost, insurance, fullHealth, unknown }

class MedicalReport extends Equatable {
  final String id;
  final String title;
  final DateTime date;
  final String fileType; // PDF, XLS, IMG
  final String? fileUrl;
  final ReportType type;

  const MedicalReport({
    required this.id,
    required this.title,
    required this.date,
    required this.fileType,
    this.fileUrl,
    required this.type,
  });

  @override
  List<Object?> get props => [id, title, date, fileType, type];
}
