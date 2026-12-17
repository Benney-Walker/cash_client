part of 'day_closure.dart';

@immutable
class SubmittedDay {
  const SubmittedDay({required this.staffId, required this.submissionId});

  final String staffId;
  final String submissionId;

  @override
  bool operator ==(Object other) =>
      other is SubmittedDay &&
      other.staffId == staffId &&
      other.submissionId == submissionId;

  @override
  int get hashCode => Object.hash(staffId, submissionId);
}
