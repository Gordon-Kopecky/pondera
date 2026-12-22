import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// NPS prompt log: one doc each time the "How likely are you to recommend"
/// prompt is shown; score 1-5 once answered, 0 if dismissed.
class NpsResponsesRecord extends FirestoreRecord {
  NpsResponsesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "user_ref" field.
  DocumentReference? _userRef;
  DocumentReference? get userRef => _userRef;
  bool hasUserRef() => _userRef != null;

  // "score" field.
  int? _score;
  int get score => _score ?? 0;
  bool hasScore() => _score != null;

  // "prompted_at" field.
  DateTime? _promptedAt;
  DateTime? get promptedAt => _promptedAt;
  bool hasPromptedAt() => _promptedAt != null;

  // "answered_at" field.
  DateTime? _answeredAt;
  DateTime? get answeredAt => _answeredAt;
  bool hasAnsweredAt() => _answeredAt != null;

  // "source" field.
  String? _source;
  String get source => _source ?? '';
  bool hasSource() => _source != null;

  void _initializeFields() {
    _userRef = snapshotData['user_ref'] as DocumentReference?;
    _score = castToType<int>(snapshotData['score']);
    _promptedAt = snapshotData['prompted_at'] as DateTime?;
    _answeredAt = snapshotData['answered_at'] as DateTime?;
    _source = snapshotData['source'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('nps_responses');

  static Stream<NpsResponsesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => NpsResponsesRecord.fromSnapshot(s));

  static Future<NpsResponsesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => NpsResponsesRecord.fromSnapshot(s));

  static NpsResponsesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      NpsResponsesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static NpsResponsesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      NpsResponsesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'NpsResponsesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is NpsResponsesRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createNpsResponsesRecordData({
  DocumentReference? userRef,
  int? score,
  DateTime? promptedAt,
  DateTime? answeredAt,
  String? source,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'user_ref': userRef,
      'score': score,
      'prompted_at': promptedAt,
      'answered_at': answeredAt,
      'source': source,
    }.withoutNulls,
  );

  return firestoreData;
}

class NpsResponsesRecordDocumentEquality
    implements Equality<NpsResponsesRecord> {
  const NpsResponsesRecordDocumentEquality();

  @override
  bool equals(NpsResponsesRecord? e1, NpsResponsesRecord? e2) {
    return e1?.userRef == e2?.userRef &&
        e1?.score == e2?.score &&
        e1?.promptedAt == e2?.promptedAt &&
        e1?.answeredAt == e2?.answeredAt &&
        e1?.source == e2?.source;
  }

  @override
  int hash(NpsResponsesRecord? e) => const ListEquality()
      .hash([e?.userRef, e?.score, e?.promptedAt, e?.answeredAt, e?.source]);

  @override
  bool isValidKey(Object? o) => o is NpsResponsesRecord;
}
