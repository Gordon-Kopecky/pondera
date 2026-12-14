import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Permanent project team chat messages.
class ProjectMessagesRecord extends FirestoreRecord {
  ProjectMessagesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "project_ref" field.
  DocumentReference? _projectRef;
  DocumentReference? get projectRef => _projectRef;
  bool hasProjectRef() => _projectRef != null;

  // "sender_ref" field.
  DocumentReference? _senderRef;
  DocumentReference? get senderRef => _senderRef;
  bool hasSenderRef() => _senderRef != null;

  // "sender_name" field.
  String? _senderName;
  String get senderName => _senderName ?? '';
  bool hasSenderName() => _senderName != null;

  // "text" field.
  String? _text;
  String get text => _text ?? '';
  bool hasText() => _text != null;

  // "sent_at" field.
  DateTime? _sentAt;
  DateTime? get sentAt => _sentAt;
  bool hasSentAt() => _sentAt != null;

  // "attachment_url" field.
  String? _attachmentUrl;
  String get attachmentUrl => _attachmentUrl ?? '';
  bool hasAttachmentUrl() => _attachmentUrl != null;

  // "attachment_name" field.
  String? _attachmentName;
  String get attachmentName => _attachmentName ?? '';
  bool hasAttachmentName() => _attachmentName != null;

  // "attachment_is_image" field.
  bool? _attachmentIsImage;
  bool get attachmentIsImage => _attachmentIsImage ?? false;
  bool hasAttachmentIsImage() => _attachmentIsImage != null;

  // "sender_photo_url" field.
  String? _senderPhotoUrl;
  String get senderPhotoUrl => _senderPhotoUrl ?? '';
  bool hasSenderPhotoUrl() => _senderPhotoUrl != null;

  // "deleted" field.
  bool? _deleted;
  bool get deleted => _deleted ?? false;
  bool hasDeleted() => _deleted != null;

  // "deleted_at" field.
  DateTime? _deletedAt;
  DateTime? get deletedAt => _deletedAt;
  bool hasDeletedAt() => _deletedAt != null;

  // "reply_to_ref" field.
  DocumentReference? _replyToRef;
  DocumentReference? get replyToRef => _replyToRef;
  bool hasReplyToRef() => _replyToRef != null;

  void _initializeFields() {
    _projectRef = snapshotData['project_ref'] as DocumentReference?;
    _senderRef = snapshotData['sender_ref'] as DocumentReference?;
    _senderName = snapshotData['sender_name'] as String?;
    _text = snapshotData['text'] as String?;
    _sentAt = snapshotData['sent_at'] as DateTime?;
    _attachmentUrl = snapshotData['attachment_url'] as String?;
    _attachmentName = snapshotData['attachment_name'] as String?;
    _attachmentIsImage = snapshotData['attachment_is_image'] as bool?;
    _senderPhotoUrl = snapshotData['sender_photo_url'] as String?;
    _deleted = snapshotData['deleted'] as bool?;
    _deletedAt = snapshotData['deleted_at'] as DateTime?;
    _replyToRef = snapshotData['reply_to_ref'] as DocumentReference?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('project_messages');

  static Stream<ProjectMessagesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ProjectMessagesRecord.fromSnapshot(s));

  static Future<ProjectMessagesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ProjectMessagesRecord.fromSnapshot(s));

  static ProjectMessagesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ProjectMessagesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ProjectMessagesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ProjectMessagesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ProjectMessagesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ProjectMessagesRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createProjectMessagesRecordData({
  DocumentReference? projectRef,
  DocumentReference? senderRef,
  String? senderName,
  String? text,
  DateTime? sentAt,
  String? attachmentUrl,
  String? attachmentName,
  bool? attachmentIsImage,
  String? senderPhotoUrl,
  bool? deleted,
  DateTime? deletedAt,
  DocumentReference? replyToRef,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'project_ref': projectRef,
      'sender_ref': senderRef,
      'sender_name': senderName,
      'text': text,
      'sent_at': sentAt,
      'attachment_url': attachmentUrl,
      'attachment_name': attachmentName,
      'attachment_is_image': attachmentIsImage,
      'sender_photo_url': senderPhotoUrl,
      'deleted': deleted,
      'deleted_at': deletedAt,
      'reply_to_ref': replyToRef,
    }.withoutNulls,
  );

  return firestoreData;
}

class ProjectMessagesRecordDocumentEquality
    implements Equality<ProjectMessagesRecord> {
  const ProjectMessagesRecordDocumentEquality();

  @override
  bool equals(ProjectMessagesRecord? e1, ProjectMessagesRecord? e2) {
    return e1?.projectRef == e2?.projectRef &&
        e1?.senderRef == e2?.senderRef &&
        e1?.senderName == e2?.senderName &&
        e1?.text == e2?.text &&
        e1?.sentAt == e2?.sentAt &&
        e1?.attachmentUrl == e2?.attachmentUrl &&
        e1?.attachmentName == e2?.attachmentName &&
        e1?.attachmentIsImage == e2?.attachmentIsImage &&
        e1?.senderPhotoUrl == e2?.senderPhotoUrl &&
        e1?.deleted == e2?.deleted &&
        e1?.deletedAt == e2?.deletedAt &&
        e1?.replyToRef == e2?.replyToRef;
  }

  @override
  int hash(ProjectMessagesRecord? e) => const ListEquality().hash([
        e?.projectRef,
        e?.senderRef,
        e?.senderName,
        e?.text,
        e?.sentAt,
        e?.attachmentUrl,
        e?.attachmentName,
        e?.attachmentIsImage,
        e?.senderPhotoUrl,
        e?.deleted,
        e?.deletedAt,
        e?.replyToRef
      ]);

  @override
  bool isValidKey(Object? o) => o is ProjectMessagesRecord;
}
