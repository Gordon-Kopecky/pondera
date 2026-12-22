import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Collection weightEstimates
class WeightEstimatesRecord extends FirestoreRecord {
  WeightEstimatesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "status" field.
  String? _status;
  String get status => _status ?? '';
  bool hasStatus() => _status != null;

  // "confidence" field.
  String? _confidence;
  String get confidence => _confidence ?? '';
  bool hasConfidence() => _confidence != null;

  // "flags" field.
  List<String>? _flags;
  List<String> get flags => _flags ?? const [];
  bool hasFlags() => _flags != null;

  // "uncovered_requirements" field.
  List<String>? _uncoveredRequirements;
  List<String> get uncoveredRequirements => _uncoveredRequirements ?? const [];
  bool hasUncoveredRequirements() => _uncoveredRequirements != null;

  // "uncovered_weight" field.
  double? _uncoveredWeight;
  double get uncoveredWeight => _uncoveredWeight ?? 0.0;
  bool hasUncoveredWeight() => _uncoveredWeight != null;

  // "unassigned_weight" field.
  double? _unassignedWeight;
  double get unassignedWeight => _unassignedWeight ?? 0.0;
  bool hasUnassignedWeight() => _unassignedWeight != null;

  // "imbalance_user_ids" field.
  List<String>? _imbalanceUserIds;
  List<String> get imbalanceUserIds => _imbalanceUserIds ?? const [];
  bool hasImbalanceUserIds() => _imbalanceUserIds != null;

  // "used_description" field.
  bool? _usedDescription;
  bool get usedDescription => _usedDescription ?? false;
  bool hasUsedDescription() => _usedDescription != null;

  // "used_assignment_file" field.
  bool? _usedAssignmentFile;
  bool get usedAssignmentFile => _usedAssignmentFile ?? false;
  bool hasUsedAssignmentFile() => _usedAssignmentFile != null;

  // "task_count" field.
  int? _taskCount;
  int get taskCount => _taskCount ?? 0;
  bool hasTaskCount() => _taskCount != null;

  // "created_at" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _status = snapshotData['status'] as String?;
    _confidence = snapshotData['confidence'] as String?;
    _flags = getDataList(snapshotData['flags']);
    _uncoveredRequirements =
        getDataList(snapshotData['uncovered_requirements']);
    _uncoveredWeight = castToType<double>(snapshotData['uncovered_weight']);
    _unassignedWeight = castToType<double>(snapshotData['unassigned_weight']);
    _imbalanceUserIds = getDataList(snapshotData['imbalance_user_ids']);
    _usedDescription = snapshotData['used_description'] as bool?;
    _usedAssignmentFile = snapshotData['used_assignment_file'] as bool?;
    _taskCount = castToType<int>(snapshotData['task_count']);
    _createdAt = snapshotData['created_at'] as DateTime?;
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('weightEstimates')
          : FirebaseFirestore.instance.collectionGroup('weightEstimates');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('weightEstimates').doc(id);

  static Stream<WeightEstimatesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => WeightEstimatesRecord.fromSnapshot(s));

  static Future<WeightEstimatesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => WeightEstimatesRecord.fromSnapshot(s));

  static WeightEstimatesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      WeightEstimatesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static WeightEstimatesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      WeightEstimatesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'WeightEstimatesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is WeightEstimatesRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createWeightEstimatesRecordData({
  String? status,
  String? confidence,
  double? uncoveredWeight,
  double? unassignedWeight,
  bool? usedDescription,
  bool? usedAssignmentFile,
  int? taskCount,
  DateTime? createdAt,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'status': status,
      'confidence': confidence,
      'uncovered_weight': uncoveredWeight,
      'unassigned_weight': unassignedWeight,
      'used_description': usedDescription,
      'used_assignment_file': usedAssignmentFile,
      'task_count': taskCount,
      'created_at': createdAt,
    }.withoutNulls,
  );

  return firestoreData;
}

class WeightEstimatesRecordDocumentEquality
    implements Equality<WeightEstimatesRecord> {
  const WeightEstimatesRecordDocumentEquality();

  @override
  bool equals(WeightEstimatesRecord? e1, WeightEstimatesRecord? e2) {
    const listEquality = ListEquality();
    return e1?.status == e2?.status &&
        e1?.confidence == e2?.confidence &&
        listEquality.equals(e1?.flags, e2?.flags) &&
        listEquality.equals(
            e1?.uncoveredRequirements, e2?.uncoveredRequirements) &&
        e1?.uncoveredWeight == e2?.uncoveredWeight &&
        e1?.unassignedWeight == e2?.unassignedWeight &&
        listEquality.equals(e1?.imbalanceUserIds, e2?.imbalanceUserIds) &&
        e1?.usedDescription == e2?.usedDescription &&
        e1?.usedAssignmentFile == e2?.usedAssignmentFile &&
        e1?.taskCount == e2?.taskCount &&
        e1?.createdAt == e2?.createdAt;
  }

  @override
  int hash(WeightEstimatesRecord? e) => const ListEquality().hash([
        e?.status,
        e?.confidence,
        const ListEquality().hash(e?.flags),
        const ListEquality().hash(e?.uncoveredRequirements),
        e?.uncoveredWeight,
        e?.unassignedWeight,
        const ListEquality().hash(e?.imbalanceUserIds),
        e?.usedDescription,
        e?.usedAssignmentFile,
        e?.taskCount,
        e?.createdAt
      ]);

  @override
  bool isValidKey(Object? o) => o is WeightEstimatesRecord;
}
