import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Independent or class-associated projects.
class ProjectsRecord extends FirestoreRecord {
  ProjectsRecord._(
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

  // "member_refs" field.
  List<DocumentReference>? _memberRefs;
  List<DocumentReference> get memberRefs => _memberRefs ?? const [];
  bool hasMemberRefs() => _memberRefs != null;

  // "created_by_ref" field.
  DocumentReference? _createdByRef;
  DocumentReference? get createdByRef => _createdByRef;
  bool hasCreatedByRef() => _createdByRef != null;

  // "owner_ref" field.
  DocumentReference? _ownerRef;
  DocumentReference? get ownerRef => _ownerRef;
  bool hasOwnerRef() => _ownerRef != null;

  // "class_ref" field.
  DocumentReference? _classRef;
  DocumentReference? get classRef => _classRef;
  bool hasClassRef() => _classRef != null;

  // "instructor_refs" field.
  List<DocumentReference>? _instructorRefs;
  List<DocumentReference> get instructorRefs => _instructorRefs ?? const [];
  bool hasInstructorRefs() => _instructorRefs != null;

  // "status" field.
  String? _status;
  String get status => _status ?? '';
  bool hasStatus() => _status != null;

  // "created_at" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  // "updated_at" field.
  DateTime? _updatedAt;
  DateTime? get updatedAt => _updatedAt;
  bool hasUpdatedAt() => _updatedAt != null;

  // "due_date" field.
  DateTime? _dueDate;
  DateTime? get dueDate => _dueDate;
  bool hasDueDate() => _dueDate != null;

  // "join_code" field.
  String? _joinCode;
  String get joinCode => _joinCode ?? '';
  bool hasJoinCode() => _joinCode != null;

  // "max_students" field.
  int? _maxStudents;
  int get maxStudents => _maxStudents ?? 0;
  bool hasMaxStudents() => _maxStudents != null;

  // "student_count" field.
  int? _studentCount;
  int get studentCount => _studentCount ?? 0;
  bool hasStudentCount() => _studentCount != null;

  // "allow_student_task_creation" field.
  bool? _allowStudentTaskCreation;
  bool get allowStudentTaskCreation => _allowStudentTaskCreation ?? false;
  bool hasAllowStudentTaskCreation() => _allowStudentTaskCreation != null;

  // "member_names" field.
  dynamic _memberNames;
  dynamic get memberNames => _memberNames;
  bool hasMemberNames() => _memberNames != null;

  // "member_photo_urls" field.
  dynamic _memberPhotoUrls;
  dynamic get memberPhotoUrls => _memberPhotoUrls;
  bool hasMemberPhotoUrls() => _memberPhotoUrls != null;

  // "final_submission_url" field.
  String? _finalSubmissionUrl;
  String get finalSubmissionUrl => _finalSubmissionUrl ?? '';
  bool hasFinalSubmissionUrl() => _finalSubmissionUrl != null;

  // "final_submission_mime_type" field.
  String? _finalSubmissionMimeType;
  String get finalSubmissionMimeType => _finalSubmissionMimeType ?? '';
  bool hasFinalSubmissionMimeType() => _finalSubmissionMimeType != null;

  // "final_submission_name" field.
  String? _finalSubmissionName;
  String get finalSubmissionName => _finalSubmissionName ?? '';
  bool hasFinalSubmissionName() => _finalSubmissionName != null;

  // "final_submission_uploaded_at" field.
  DateTime? _finalSubmissionUploadedAt;
  DateTime? get finalSubmissionUploadedAt => _finalSubmissionUploadedAt;
  bool hasFinalSubmissionUploadedAt() => _finalSubmissionUploadedAt != null;

  // "final_submission_uploaded_by_ref" field.
  DocumentReference? _finalSubmissionUploadedByRef;
  DocumentReference? get finalSubmissionUploadedByRef =>
      _finalSubmissionUploadedByRef;
  bool hasFinalSubmissionUploadedByRef() =>
      _finalSubmissionUploadedByRef != null;

  // "assignment_brief_url" field.
  String? _assignmentBriefUrl;
  String get assignmentBriefUrl => _assignmentBriefUrl ?? '';
  bool hasAssignmentBriefUrl() => _assignmentBriefUrl != null;

  // "assignment_brief_mime_type" field.
  String? _assignmentBriefMimeType;
  String get assignmentBriefMimeType => _assignmentBriefMimeType ?? '';
  bool hasAssignmentBriefMimeType() => _assignmentBriefMimeType != null;

  // "assignment_brief_name" field.
  String? _assignmentBriefName;
  String get assignmentBriefName => _assignmentBriefName ?? '';
  bool hasAssignmentBriefName() => _assignmentBriefName != null;

  // "assignment_brief_uploaded_at" field.
  DateTime? _assignmentBriefUploadedAt;
  DateTime? get assignmentBriefUploadedAt => _assignmentBriefUploadedAt;
  bool hasAssignmentBriefUploadedAt() => _assignmentBriefUploadedAt != null;

  // "assignment_brief_uploaded_by_ref" field.
  DocumentReference? _assignmentBriefUploadedByRef;
  DocumentReference? get assignmentBriefUploadedByRef =>
      _assignmentBriefUploadedByRef;
  bool hasAssignmentBriefUploadedByRef() =>
      _assignmentBriefUploadedByRef != null;

  void _initializeFields() {
    _name = snapshotData['name'] as String?;
    _description = snapshotData['description'] as String?;
    _memberRefs = getDataList(snapshotData['member_refs']);
    _createdByRef = snapshotData['created_by_ref'] as DocumentReference?;
    _ownerRef = snapshotData['owner_ref'] as DocumentReference?;
    _classRef = snapshotData['class_ref'] as DocumentReference?;
    _instructorRefs = getDataList(snapshotData['instructor_refs']);
    _status = snapshotData['status'] as String?;
    _createdAt = snapshotData['created_at'] as DateTime?;
    _updatedAt = snapshotData['updated_at'] as DateTime?;
    _dueDate = snapshotData['due_date'] as DateTime?;
    _joinCode = snapshotData['join_code'] as String?;
    _maxStudents = castToType<int>(snapshotData['max_students']);
    _studentCount = castToType<int>(snapshotData['student_count']);
    _allowStudentTaskCreation =
        snapshotData['allow_student_task_creation'] as bool?;
    _memberNames = snapshotData['member_names'] as dynamic;
    _memberPhotoUrls = snapshotData['member_photo_urls'] as dynamic;
    _finalSubmissionUrl = snapshotData['final_submission_url'] as String?;
    _finalSubmissionMimeType =
        snapshotData['final_submission_mime_type'] as String?;
    _finalSubmissionName = snapshotData['final_submission_name'] as String?;
    _finalSubmissionUploadedAt =
        snapshotData['final_submission_uploaded_at'] as DateTime?;
    _finalSubmissionUploadedByRef =
        snapshotData['final_submission_uploaded_by_ref'] as DocumentReference?;
    _assignmentBriefUrl = snapshotData['assignment_brief_url'] as String?;
    _assignmentBriefMimeType =
        snapshotData['assignment_brief_mime_type'] as String?;
    _assignmentBriefName = snapshotData['assignment_brief_name'] as String?;
    _assignmentBriefUploadedAt =
        snapshotData['assignment_brief_uploaded_at'] as DateTime?;
    _assignmentBriefUploadedByRef =
        snapshotData['assignment_brief_uploaded_by_ref'] as DocumentReference?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('projects');

  static Stream<ProjectsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ProjectsRecord.fromSnapshot(s));

  static Future<ProjectsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ProjectsRecord.fromSnapshot(s));

  static ProjectsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ProjectsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ProjectsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ProjectsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ProjectsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ProjectsRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createProjectsRecordData({
  String? name,
  String? description,
  DocumentReference? createdByRef,
  DocumentReference? ownerRef,
  DocumentReference? classRef,
  String? status,
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? dueDate,
  String? joinCode,
  int? maxStudents,
  int? studentCount,
  bool? allowStudentTaskCreation,
  dynamic memberNames,
  dynamic memberPhotoUrls,
  String? finalSubmissionUrl,
  String? finalSubmissionMimeType,
  String? finalSubmissionName,
  DateTime? finalSubmissionUploadedAt,
  DocumentReference? finalSubmissionUploadedByRef,
  String? assignmentBriefUrl,
  String? assignmentBriefMimeType,
  String? assignmentBriefName,
  DateTime? assignmentBriefUploadedAt,
  DocumentReference? assignmentBriefUploadedByRef,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'name': name,
      'description': description,
      'created_by_ref': createdByRef,
      'owner_ref': ownerRef,
      'class_ref': classRef,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'due_date': dueDate,
      'join_code': joinCode,
      'max_students': maxStudents,
      'student_count': studentCount,
      'allow_student_task_creation': allowStudentTaskCreation,
      'member_names': memberNames,
      'member_photo_urls': memberPhotoUrls,
      'final_submission_url': finalSubmissionUrl,
      'final_submission_mime_type': finalSubmissionMimeType,
      'final_submission_name': finalSubmissionName,
      'final_submission_uploaded_at': finalSubmissionUploadedAt,
      'final_submission_uploaded_by_ref': finalSubmissionUploadedByRef,
      'assignment_brief_url': assignmentBriefUrl,
      'assignment_brief_mime_type': assignmentBriefMimeType,
      'assignment_brief_name': assignmentBriefName,
      'assignment_brief_uploaded_at': assignmentBriefUploadedAt,
      'assignment_brief_uploaded_by_ref': assignmentBriefUploadedByRef,
    }.withoutNulls,
  );

  return firestoreData;
}

class ProjectsRecordDocumentEquality implements Equality<ProjectsRecord> {
  const ProjectsRecordDocumentEquality();

  @override
  bool equals(ProjectsRecord? e1, ProjectsRecord? e2) {
    const listEquality = ListEquality();
    return e1?.name == e2?.name &&
        e1?.description == e2?.description &&
        listEquality.equals(e1?.memberRefs, e2?.memberRefs) &&
        e1?.createdByRef == e2?.createdByRef &&
        e1?.ownerRef == e2?.ownerRef &&
        e1?.classRef == e2?.classRef &&
        listEquality.equals(e1?.instructorRefs, e2?.instructorRefs) &&
        e1?.status == e2?.status &&
        e1?.createdAt == e2?.createdAt &&
        e1?.updatedAt == e2?.updatedAt &&
        e1?.dueDate == e2?.dueDate &&
        e1?.joinCode == e2?.joinCode &&
        e1?.maxStudents == e2?.maxStudents &&
        e1?.studentCount == e2?.studentCount &&
        e1?.allowStudentTaskCreation == e2?.allowStudentTaskCreation &&
        e1?.memberNames == e2?.memberNames &&
        e1?.memberPhotoUrls == e2?.memberPhotoUrls &&
        e1?.finalSubmissionUrl == e2?.finalSubmissionUrl &&
        e1?.finalSubmissionMimeType == e2?.finalSubmissionMimeType &&
        e1?.finalSubmissionName == e2?.finalSubmissionName &&
        e1?.finalSubmissionUploadedAt == e2?.finalSubmissionUploadedAt &&
        e1?.finalSubmissionUploadedByRef == e2?.finalSubmissionUploadedByRef &&
        e1?.assignmentBriefUrl == e2?.assignmentBriefUrl &&
        e1?.assignmentBriefMimeType == e2?.assignmentBriefMimeType &&
        e1?.assignmentBriefName == e2?.assignmentBriefName &&
        e1?.assignmentBriefUploadedAt == e2?.assignmentBriefUploadedAt &&
        e1?.assignmentBriefUploadedByRef == e2?.assignmentBriefUploadedByRef;
  }

  @override
  int hash(ProjectsRecord? e) => const ListEquality().hash([
        e?.name,
        e?.description,
        const ListEquality().hash(e?.memberRefs),
        e?.createdByRef,
        e?.ownerRef,
        e?.classRef,
        const ListEquality().hash(e?.instructorRefs),
        e?.status,
        e?.createdAt,
        e?.updatedAt,
        e?.dueDate,
        e?.joinCode,
        e?.maxStudents,
        e?.studentCount,
        e?.allowStudentTaskCreation,
        e?.memberNames,
        e?.memberPhotoUrls,
        e?.finalSubmissionUrl,
        e?.finalSubmissionMimeType,
        e?.finalSubmissionName,
        e?.finalSubmissionUploadedAt,
        e?.finalSubmissionUploadedByRef,
        e?.assignmentBriefUrl,
        e?.assignmentBriefMimeType,
        e?.assignmentBriefName,
        e?.assignmentBriefUploadedAt,
        e?.assignmentBriefUploadedByRef
      ]);

  @override
  bool isValidKey(Object? o) => o is ProjectsRecord;
}
