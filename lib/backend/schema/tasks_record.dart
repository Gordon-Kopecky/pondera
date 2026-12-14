import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Project tasks, evidence, and weighted credit.
class TasksRecord extends FirestoreRecord {
  TasksRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "name" field.
  String? _name;
  String get name => _name ?? '';
  bool hasName() => _name != null;

  // "description" field.
  String? _description;
  String get description => _description ?? '';
  bool hasDescription() => _description != null;

  // "project_ref" field.
  DocumentReference? _projectRef;
  DocumentReference? get projectRef => _projectRef;
  bool hasProjectRef() => _projectRef != null;

  // "assigned_user_refs" field.
  List<DocumentReference>? _assignedUserRefs;
  List<DocumentReference> get assignedUserRefs => _assignedUserRefs ?? const [];
  bool hasAssignedUserRefs() => _assignedUserRefs != null;

  // "status" field.
  String? _status;
  String get status => _status ?? '';
  bool hasStatus() => _status != null;

  // "created_by_ref" field.
  DocumentReference? _createdByRef;
  DocumentReference? get createdByRef => _createdByRef;
  bool hasCreatedByRef() => _createdByRef != null;

  // "created_at" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  // "due_date" field.
  DateTime? _dueDate;
  DateTime? get dueDate => _dueDate;
  bool hasDueDate() => _dueDate != null;

  // "completed_at" field.
  DateTime? _completedAt;
  DateTime? get completedAt => _completedAt;
  bool hasCompletedAt() => _completedAt != null;

  // "ai_weight" field.
  double? _aiWeight;
  double get aiWeight => _aiWeight ?? 0.0;
  bool hasAiWeight() => _aiWeight != null;

  // "estimated_hours" field.
  double? _estimatedHours;
  double get estimatedHours => _estimatedHours ?? 0.0;
  bool hasEstimatedHours() => _estimatedHours != null;

  // "weight_reasoning" field.
  String? _weightReasoning;
  String get weightReasoning => _weightReasoning ?? '';
  bool hasWeightReasoning() => _weightReasoning != null;

  // "weight_override" field.
  double? _weightOverride;
  double get weightOverride => _weightOverride ?? 0.0;
  bool hasWeightOverride() => _weightOverride != null;

  // "weight_overridden_by_ref" field.
  DocumentReference? _weightOverriddenByRef;
  DocumentReference? get weightOverriddenByRef => _weightOverriddenByRef;
  bool hasWeightOverriddenByRef() => _weightOverriddenByRef != null;

  // "weight_overridden_at" field.
  DateTime? _weightOverriddenAt;
  DateTime? get weightOverriddenAt => _weightOverriddenAt;
  bool hasWeightOverriddenAt() => _weightOverriddenAt != null;

  // "completed_by_refs" field.
  List<DocumentReference>? _completedByRefs;
  List<DocumentReference> get completedByRefs => _completedByRefs ?? const [];
  bool hasCompletedByRefs() => _completedByRefs != null;

  // "proof_attachments" field.
  List<ProofAttachmentStruct>? _proofAttachments;
  List<ProofAttachmentStruct> get proofAttachments =>
      _proofAttachments ?? const [];
  bool hasProofAttachments() => _proofAttachments != null;

  // "proof_submissions" field.
  List<ProofSubmissionStruct>? _proofSubmissions;
  List<ProofSubmissionStruct> get proofSubmissions =>
      _proofSubmissions ?? const [];
  bool hasProofSubmissions() => _proofSubmissions != null;

  // "submitted_at" field.
  DateTime? _submittedAt;
  DateTime? get submittedAt => _submittedAt;
  bool hasSubmittedAt() => _submittedAt != null;

  // "estimated_weight" field.
  double? _estimatedWeight;
  double get estimatedWeight => _estimatedWeight ?? 0.0;
  bool hasEstimatedWeight() => _estimatedWeight != null;

  // "estimated_weight_reasoning" field.
  String? _estimatedWeightReasoning;
  String get estimatedWeightReasoning => _estimatedWeightReasoning ?? '';
  bool hasEstimatedWeightReasoning() => _estimatedWeightReasoning != null;

  // "estimated_criteria" field.
  List<String>? _estimatedCriteria;
  List<String> get estimatedCriteria => _estimatedCriteria ?? const [];
  bool hasEstimatedCriteria() => _estimatedCriteria != null;

  // "estimated_at" field.
  DateTime? _estimatedAt;
  DateTime? get estimatedAt => _estimatedAt;
  bool hasEstimatedAt() => _estimatedAt != null;

  void _initializeFields() {
    _name = snapshotData['name'] as String?;
    _description = snapshotData['description'] as String?;
    _projectRef = snapshotData['project_ref'] as DocumentReference?;
    _assignedUserRefs = getDataList(snapshotData['assigned_user_refs']);
    _status = snapshotData['status'] as String?;
    _createdByRef = snapshotData['created_by_ref'] as DocumentReference?;
    _createdAt = snapshotData['created_at'] as DateTime?;
    _dueDate = snapshotData['due_date'] as DateTime?;
    _completedAt = snapshotData['completed_at'] as DateTime?;
    _aiWeight = castToType<double>(snapshotData['ai_weight']);
    _estimatedHours = castToType<double>(snapshotData['estimated_hours']);
    _weightReasoning = snapshotData['weight_reasoning'] as String?;
    _weightOverride = castToType<double>(snapshotData['weight_override']);
    _weightOverriddenByRef =
        snapshotData['weight_overridden_by_ref'] as DocumentReference?;
    _weightOverriddenAt = snapshotData['weight_overridden_at'] as DateTime?;
    _completedByRefs = getDataList(snapshotData['completed_by_refs']);
    _proofAttachments = getStructList(
      snapshotData['proof_attachments'],
      ProofAttachmentStruct.fromMap,
    );
    _proofSubmissions = getStructList(
      snapshotData['proof_submissions'],
      ProofSubmissionStruct.fromMap,
    );
    _submittedAt = snapshotData['submitted_at'] as DateTime?;
    _estimatedWeight = castToType<double>(snapshotData['estimated_weight']);
    _estimatedWeightReasoning =
        snapshotData['estimated_weight_reasoning'] as String?;
    _estimatedCriteria = getDataList(snapshotData['estimated_criteria']);
    _estimatedAt = snapshotData['estimated_at'] as DateTime?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('tasks');

  static Stream<TasksRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => TasksRecord.fromSnapshot(s));

  static Future<TasksRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => TasksRecord.fromSnapshot(s));

  static TasksRecord fromSnapshot(DocumentSnapshot snapshot) => TasksRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static TasksRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      TasksRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'TasksRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is TasksRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createTasksRecordData({
  String? name,
  String? description,
  DocumentReference? projectRef,
  String? status,
  DocumentReference? createdByRef,
  DateTime? createdAt,
  DateTime? dueDate,
  DateTime? completedAt,
  double? aiWeight,
  double? estimatedHours,
  String? weightReasoning,
  double? weightOverride,
  DocumentReference? weightOverriddenByRef,
  DateTime? weightOverriddenAt,
  DateTime? submittedAt,
  double? estimatedWeight,
  String? estimatedWeightReasoning,
  DateTime? estimatedAt,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'name': name,
      'description': description,
      'project_ref': projectRef,
      'status': status,
      'created_by_ref': createdByRef,
      'created_at': createdAt,
      'due_date': dueDate,
      'completed_at': completedAt,
      'ai_weight': aiWeight,
      'estimated_hours': estimatedHours,
      'weight_reasoning': weightReasoning,
      'weight_override': weightOverride,
      'weight_overridden_by_ref': weightOverriddenByRef,
      'weight_overridden_at': weightOverriddenAt,
      'submitted_at': submittedAt,
      'estimated_weight': estimatedWeight,
      'estimated_weight_reasoning': estimatedWeightReasoning,
      'estimated_at': estimatedAt,
    }.withoutNulls,
  );

  return firestoreData;
}

class TasksRecordDocumentEquality implements Equality<TasksRecord> {
  const TasksRecordDocumentEquality();

  @override
  bool equals(TasksRecord? e1, TasksRecord? e2) {
    const listEquality = ListEquality();
    return e1?.name == e2?.name &&
        e1?.description == e2?.description &&
        e1?.projectRef == e2?.projectRef &&
        listEquality.equals(e1?.assignedUserRefs, e2?.assignedUserRefs) &&
        e1?.status == e2?.status &&
        e1?.createdByRef == e2?.createdByRef &&
        e1?.createdAt == e2?.createdAt &&
        e1?.dueDate == e2?.dueDate &&
        e1?.completedAt == e2?.completedAt &&
        e1?.aiWeight == e2?.aiWeight &&
        e1?.estimatedHours == e2?.estimatedHours &&
        e1?.weightReasoning == e2?.weightReasoning &&
        e1?.weightOverride == e2?.weightOverride &&
        e1?.weightOverriddenByRef == e2?.weightOverriddenByRef &&
        e1?.weightOverriddenAt == e2?.weightOverriddenAt &&
        listEquality.equals(e1?.completedByRefs, e2?.completedByRefs) &&
        listEquality.equals(e1?.proofAttachments, e2?.proofAttachments) &&
        listEquality.equals(e1?.proofSubmissions, e2?.proofSubmissions) &&
        e1?.submittedAt == e2?.submittedAt &&
        e1?.estimatedWeight == e2?.estimatedWeight &&
        e1?.estimatedWeightReasoning == e2?.estimatedWeightReasoning &&
        listEquality.equals(e1?.estimatedCriteria, e2?.estimatedCriteria) &&
        e1?.estimatedAt == e2?.estimatedAt;
  }

  @override
  int hash(TasksRecord? e) => const ListEquality().hash([
        e?.name,
        e?.description,
        e?.projectRef,
        const ListEquality().hash(e?.assignedUserRefs),
        e?.status,
        e?.createdByRef,
        e?.createdAt,
        e?.dueDate,
        e?.completedAt,
        e?.aiWeight,
        e?.estimatedHours,
        e?.weightReasoning,
        e?.weightOverride,
        e?.weightOverriddenByRef,
        e?.weightOverriddenAt,
        const ListEquality().hash(e?.completedByRefs),
        const ListEquality().hash(e?.proofAttachments),
        const ListEquality().hash(e?.proofSubmissions),
        e?.submittedAt,
        e?.estimatedWeight,
        e?.estimatedWeightReasoning,
        const ListEquality().hash(e?.estimatedCriteria),
        e?.estimatedAt
      ]);

  @override
  bool isValidKey(Object? o) => o is TasksRecord;
}
