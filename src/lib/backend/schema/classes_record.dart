import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Classes and their instructors and enrolled students.
class ClassesRecord extends FirestoreRecord {
  ClassesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "name" field.
  String? _name;
  String get name => _name ?? '';
  bool hasName() => _name != null;

  // "course_code" field.
  String? _courseCode;
  String get courseCode => _courseCode ?? '';
  bool hasCourseCode() => _courseCode != null;

  // "description" field.
  String? _description;
  String get description => _description ?? '';
  bool hasDescription() => _description != null;

  // "instructor_refs" field.
  List<DocumentReference>? _instructorRefs;
  List<DocumentReference> get instructorRefs => _instructorRefs ?? const [];
  bool hasInstructorRefs() => _instructorRefs != null;

  // "student_refs" field.
  List<DocumentReference>? _studentRefs;
  List<DocumentReference> get studentRefs => _studentRefs ?? const [];
  bool hasStudentRefs() => _studentRefs != null;

  // "join_code" field.
  String? _joinCode;
  String get joinCode => _joinCode ?? '';
  bool hasJoinCode() => _joinCode != null;

  // "created_at" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  // "term" field.
  String? _term;
  String get term => _term ?? '';
  bool hasTerm() => _term != null;

  // "status" field.
  String? _status;
  String get status => _status ?? '';
  bool hasStatus() => _status != null;

  void _initializeFields() {
    _name = snapshotData['name'] as String?;
    _courseCode = snapshotData['course_code'] as String?;
    _description = snapshotData['description'] as String?;
    _instructorRefs = getDataList(snapshotData['instructor_refs']);
    _studentRefs = getDataList(snapshotData['student_refs']);
    _joinCode = snapshotData['join_code'] as String?;
    _createdAt = snapshotData['created_at'] as DateTime?;
    _term = snapshotData['term'] as String?;
    _status = snapshotData['status'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('classes');

  static Stream<ClassesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ClassesRecord.fromSnapshot(s));

  static Future<ClassesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ClassesRecord.fromSnapshot(s));

  static ClassesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ClassesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ClassesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ClassesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ClassesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ClassesRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createClassesRecordData({
  String? name,
  String? courseCode,
  String? description,
  String? joinCode,
  DateTime? createdAt,
  String? term,
  String? status,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'name': name,
      'course_code': courseCode,
      'description': description,
      'join_code': joinCode,
      'created_at': createdAt,
      'term': term,
      'status': status,
    }.withoutNulls,
  );

  return firestoreData;
}

class ClassesRecordDocumentEquality implements Equality<ClassesRecord> {
  const ClassesRecordDocumentEquality();

  @override
  bool equals(ClassesRecord? e1, ClassesRecord? e2) {
    const listEquality = ListEquality();
    return e1?.name == e2?.name &&
        e1?.courseCode == e2?.courseCode &&
        e1?.description == e2?.description &&
        listEquality.equals(e1?.instructorRefs, e2?.instructorRefs) &&
        listEquality.equals(e1?.studentRefs, e2?.studentRefs) &&
        e1?.joinCode == e2?.joinCode &&
        e1?.createdAt == e2?.createdAt &&
        e1?.term == e2?.term &&
        e1?.status == e2?.status;
  }

  @override
  int hash(ClassesRecord? e) => const ListEquality().hash([
        e?.name,
        e?.courseCode,
        e?.description,
        const ListEquality().hash(e?.instructorRefs),
        const ListEquality().hash(e?.studentRefs),
        e?.joinCode,
        e?.createdAt,
        e?.term,
        e?.status
      ]);

  @override
  bool isValidKey(Object? o) => o is ClassesRecord;
}
