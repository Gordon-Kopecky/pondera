// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// One evidence submission event.
class ProofSubmissionStruct extends FFFirebaseStruct {
  ProofSubmissionStruct({
    /// ProofSubmission.submission_id
    String? submissionId,

    /// ProofSubmission.submitted_by_ref
    DocumentReference? submittedByRef,

    /// ProofSubmission.contributor_refs
    List<DocumentReference>? contributorRefs,

    /// ProofSubmission.attachment_ids
    List<String>? attachmentIds,

    /// ProofSubmission.submitted_at
    DateTime? submittedAt,

    /// ProofSubmission.note
    String? note,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _submissionId = submissionId,
        _submittedByRef = submittedByRef,
        _contributorRefs = contributorRefs,
        _attachmentIds = attachmentIds,
        _submittedAt = submittedAt,
        _note = note,
        super(firestoreUtilData);

  // "submission_id" field.
  String? _submissionId;
  String get submissionId => _submissionId ?? '';
  set submissionId(String? val) => _submissionId = val;

  bool hasSubmissionId() => _submissionId != null;

  // "submitted_by_ref" field.
  DocumentReference? _submittedByRef;
  DocumentReference? get submittedByRef => _submittedByRef;
  set submittedByRef(DocumentReference? val) => _submittedByRef = val;

  bool hasSubmittedByRef() => _submittedByRef != null;

  // "contributor_refs" field.
  List<DocumentReference>? _contributorRefs;
  List<DocumentReference> get contributorRefs => _contributorRefs ?? const [];
  set contributorRefs(List<DocumentReference>? val) => _contributorRefs = val;

  void updateContributorRefs(Function(List<DocumentReference>) updateFn) {
    updateFn(_contributorRefs ??= []);
  }

  bool hasContributorRefs() => _contributorRefs != null;

  // "attachment_ids" field.
  List<String>? _attachmentIds;
  List<String> get attachmentIds => _attachmentIds ?? const [];
  set attachmentIds(List<String>? val) => _attachmentIds = val;

  void updateAttachmentIds(Function(List<String>) updateFn) {
    updateFn(_attachmentIds ??= []);
  }

  bool hasAttachmentIds() => _attachmentIds != null;

  // "submitted_at" field.
  DateTime? _submittedAt;
  DateTime? get submittedAt => _submittedAt;
  set submittedAt(DateTime? val) => _submittedAt = val;

  bool hasSubmittedAt() => _submittedAt != null;

  // "note" field.
  String? _note;
  String get note => _note ?? '';
  set note(String? val) => _note = val;

  bool hasNote() => _note != null;

  static ProofSubmissionStruct fromMap(Map<String, dynamic> data) =>
      ProofSubmissionStruct(
        submissionId: data['submission_id'] as String?,
        submittedByRef: data['submitted_by_ref'] as DocumentReference?,
        contributorRefs: getDataList(data['contributor_refs']),
        attachmentIds: getDataList(data['attachment_ids']),
        submittedAt: data['submitted_at'] as DateTime?,
        note: data['note'] as String?,
      );

  static ProofSubmissionStruct? maybeFromMap(dynamic data) => data is Map
      ? ProofSubmissionStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'submission_id': _submissionId,
        'submitted_by_ref': _submittedByRef,
        'contributor_refs': _contributorRefs,
        'attachment_ids': _attachmentIds,
        'submitted_at': _submittedAt,
        'note': _note,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'submission_id': serializeParam(
          _submissionId,
          ParamType.String,
        ),
        'submitted_by_ref': serializeParam(
          _submittedByRef,
          ParamType.DocumentReference,
        ),
        'contributor_refs': serializeParam(
          _contributorRefs,
          ParamType.DocumentReference,
          isList: true,
        ),
        'attachment_ids': serializeParam(
          _attachmentIds,
          ParamType.String,
          isList: true,
        ),
        'submitted_at': serializeParam(
          _submittedAt,
          ParamType.DateTime,
        ),
        'note': serializeParam(
          _note,
          ParamType.String,
        ),
      }.withoutNulls;

  static ProofSubmissionStruct fromSerializableMap(Map<String, dynamic> data) =>
      ProofSubmissionStruct(
        submissionId: deserializeParam(
          data['submission_id'],
          ParamType.String,
          false,
        ),
        submittedByRef: deserializeParam(
          data['submitted_by_ref'],
          ParamType.DocumentReference,
          false,
          collectionNamePath: ['users'],
        ),
        contributorRefs: deserializeParam<DocumentReference>(
          data['contributor_refs'],
          ParamType.DocumentReference,
          true,
          collectionNamePath: ['users'],
        ),
        attachmentIds: deserializeParam<String>(
          data['attachment_ids'],
          ParamType.String,
          true,
        ),
        submittedAt: deserializeParam(
          data['submitted_at'],
          ParamType.DateTime,
          false,
        ),
        note: deserializeParam(
          data['note'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'ProofSubmissionStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    const listEquality = ListEquality();
    return other is ProofSubmissionStruct &&
        submissionId == other.submissionId &&
        submittedByRef == other.submittedByRef &&
        listEquality.equals(contributorRefs, other.contributorRefs) &&
        listEquality.equals(attachmentIds, other.attachmentIds) &&
        submittedAt == other.submittedAt &&
        note == other.note;
  }

  @override
  int get hashCode => const ListEquality().hash([
        submissionId,
        submittedByRef,
        const ListEquality().hash(contributorRefs),
        const ListEquality().hash(attachmentIds),
        submittedAt,
        note
      ]);
}

ProofSubmissionStruct createProofSubmissionStruct({
  String? submissionId,
  DocumentReference? submittedByRef,
  DateTime? submittedAt,
  String? note,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    ProofSubmissionStruct(
      submissionId: submissionId,
      submittedByRef: submittedByRef,
      submittedAt: submittedAt,
      note: note,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

ProofSubmissionStruct? updateProofSubmissionStruct(
  ProofSubmissionStruct? proofSubmission, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    proofSubmission
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addProofSubmissionStructData(
  Map<String, dynamic> firestoreData,
  ProofSubmissionStruct? proofSubmission,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (proofSubmission == null) {
    return;
  }
  if (proofSubmission.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && proofSubmission.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final proofSubmissionData =
      getProofSubmissionFirestoreData(proofSubmission, forFieldValue);
  final nestedData =
      proofSubmissionData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = proofSubmission.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getProofSubmissionFirestoreData(
  ProofSubmissionStruct? proofSubmission, [
  bool forFieldValue = false,
]) {
  if (proofSubmission == null) {
    return {};
  }
  final firestoreData = mapToFirestore(proofSubmission.toMap());

  // Add any Firestore field values
  mapToFirestore(proofSubmission.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getProofSubmissionListFirestoreData(
  List<ProofSubmissionStruct>? proofSubmissions,
) =>
    proofSubmissions
        ?.map((e) => getProofSubmissionFirestoreData(e, true))
        .toList() ??
    [];
