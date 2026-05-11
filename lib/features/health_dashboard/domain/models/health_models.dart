import 'package:equatable/equatable.dart';
import '../../../symptom_ai/domain/models/symptom_models.dart';

class HealthRecord extends Equatable {
  final String id;
  final String title;
  final DateTime date;
  final String severity;
  final List<Symptom> symptoms;
  final List<PredictedCondition> predictions;

  const HealthRecord({
    required this.id,
    required this.title,
    required this.date,
    required this.severity,
    this.symptoms = const [],
    this.predictions = const [],
  });

  @override
  List<Object?> get props => [id, title, date, severity];
}
