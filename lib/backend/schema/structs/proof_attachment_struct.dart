// ignore_for_file: unnecessary_getters_setters

import 'package:cloud_firestore/cloud_firestore.dart' hide Type;

import '/backend/schema/util/firestore_util.dart';

import '/flutter_flow/flutter_flow_util.dart';

/// Metadata for a file stored in Firebase Storage.
class ProofAttachmentStruct extends FFFirebaseStruct {
  ProofAttachmentStruct({
    /// ProofAttachment.attachment_id
    String? attachmentId,

    /// ProofAttachment.file_name
    String? fileName,

    /// ProofAttachment.file_url
    String? fileUrl,

    /// ProofAttachment.storage_path
    String? storagePath,

    /// ProofAttachment.file_type
    String? fileType,

    /// ProofAttachment.uploaded_by_ref
    DocumentReference? uploadedByRef,

    /// ProofAttachment.uploaded_at
    DateTime? uploadedAt,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _attachmentId = attachmentId,
        _fileName = fileName,
        _fileUrl = fileUrl,
        _storagePath = storagePath,
        _fileType = fileType,
        _uploadedByRef = uploadedByRef,
        _uploadedAt = uploadedAt,
        super(firestoreUtilData);

  // "attachment_id" field.
  String? _attachmentId;
  String get attachmentId => _attachmentId ?? '';
  set attachmentId(String? val) => _attachmentId = val;

  bool hasAttachmentId() => _attachmentId != null;

  // "file_name" field.
  String? _fileName;
  String get fileName => _fileName ?? '';
  set fileName(String? val) => _fileName = val;

  bool hasFileName() => _fileName != null;

  // "file_url" field.
  String? _fileUrl;
  String get fileUrl => _fileUrl ?? '';
  set fileUrl(String? val) => _fileUrl = val;

  bool hasFileUrl() => _fileUrl != null;

  // "storage_path" field.
  String? _storagePath;
  String get storagePath => _storagePath ?? '';
  set storagePath(String? val) => _storagePath = val;

  bool hasStoragePath() => _storagePath != null;

  // "file_type" field.
  String? _fileType;
  String get fileType => _fileType ?? '';
  set fileType(String? val) => _fileType = val;

  bool hasFileType() => _fileType != null;

  // "uploaded_by_ref" field.
  DocumentReference? _uploadedByRef;
  DocumentReference? get uploadedByRef => _uploadedByRef;
  set uploadedByRef(DocumentReference? val) => _uploadedByRef = val;

  bool hasUploadedByRef() => _uploadedByRef != null;

  // "uploaded_at" field.
  DateTime? _uploadedAt;
  DateTime? get uploadedAt => _uploadedAt;
  set uploadedAt(DateTime? val) => _uploadedAt = val;

  bool hasUploadedAt() => _uploadedAt != null;

  static ProofAttachmentStruct fromMap(Map<String, dynamic> data) =>
      ProofAttachmentStruct(
        attachmentId: data['attachment_id'] as String?,
        fileName: data['file_name'] as String?,
        fileUrl: data['file_url'] as String?,
        storagePath: data['storage_path'] as String?,
        fileType: data['file_type'] as String?,
        uploadedByRef: data['uploaded_by_ref'] as DocumentReference?,
        uploadedAt: data['uploaded_at'] as DateTime?,
      );

  static ProofAttachmentStruct? maybeFromMap(dynamic data) => data is Map
      ? ProofAttachmentStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'attachment_id': _attachmentId,
        'file_name': _fileName,
        'file_url': _fileUrl,
        'storage_path': _storagePath,
        'file_type': _fileType,
        'uploaded_by_ref': _uploadedByRef,
        'uploaded_at': _uploadedAt,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'attachment_id': serializeParam(
          _attachmentId,
          ParamType.String,
        ),
        'file_name': serializeParam(
          _fileName,
          ParamType.String,
        ),
        'file_url': serializeParam(
          _fileUrl,
          ParamType.String,
        ),
        'storage_path': serializeParam(
          _storagePath,
          ParamType.String,
        ),
        'file_type': serializeParam(
          _fileType,
          ParamType.String,
        ),
        'uploaded_by_ref': serializeParam(
          _uploadedByRef,
          ParamType.DocumentReference,
        ),
        'uploaded_at': serializeParam(
          _uploadedAt,
          ParamType.DateTime,
        ),
      }.withoutNulls;

  static ProofAttachmentStruct fromSerializableMap(Map<String, dynamic> data) =>
      ProofAttachmentStruct(
        attachmentId: deserializeParam(
          data['attachment_id'],
          ParamType.String,
          false,
        ),
        fileName: deserializeParam(
          data['file_name'],
          ParamType.String,
          false,
        ),
        fileUrl: deserializeParam(
          data['file_url'],
          ParamType.String,
          false,
        ),
        storagePath: deserializeParam(
          data['storage_path'],
          ParamType.String,
          false,
        ),
        fileType: deserializeParam(
          data['file_type'],
          ParamType.String,
          false,
        ),
        uploadedByRef: deserializeParam(
          data['uploaded_by_ref'],
          ParamType.DocumentReference,
          false,
          collectionNamePath: ['users'],
        ),
        uploadedAt: deserializeParam(
          data['uploaded_at'],
          ParamType.DateTime,
          false,
        ),
      );

  @override
  String toString() => 'ProofAttachmentStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is ProofAttachmentStruct &&
        attachmentId == other.attachmentId &&
        fileName == other.fileName &&
        fileUrl == other.fileUrl &&
        storagePath == other.storagePath &&
        fileType == other.fileType &&
        uploadedByRef == other.uploadedByRef &&
        uploadedAt == other.uploadedAt;
  }

  @override
  int get hashCode => const ListEquality().hash([
        attachmentId,
        fileName,
        fileUrl,
        storagePath,
        fileType,
        uploadedByRef,
        uploadedAt
      ]);
}

ProofAttachmentStruct createProofAttachmentStruct({
  String? attachmentId,
  String? fileName,
  String? fileUrl,
  String? storagePath,
  String? fileType,
  DocumentReference? uploadedByRef,
  DateTime? uploadedAt,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    ProofAttachmentStruct(
      attachmentId: attachmentId,
      fileName: fileName,
      fileUrl: fileUrl,
      storagePath: storagePath,
      fileType: fileType,
      uploadedByRef: uploadedByRef,
      uploadedAt: uploadedAt,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

ProofAttachmentStruct? updateProofAttachmentStruct(
  ProofAttachmentStruct? proofAttachment, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    proofAttachment
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addProofAttachmentStructData(
  Map<String, dynamic> firestoreData,
  ProofAttachmentStruct? proofAttachment,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (proofAttachment == null) {
    return;
  }
  if (proofAttachment.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && proofAttachment.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final proofAttachmentData =
      getProofAttachmentFirestoreData(proofAttachment, forFieldValue);
  final nestedData =
      proofAttachmentData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = proofAttachment.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getProofAttachmentFirestoreData(
  ProofAttachmentStruct? proofAttachment, [
  bool forFieldValue = false,
]) {
  if (proofAttachment == null) {
    return {};
  }
  final firestoreData = mapToFirestore(proofAttachment.toMap());

  // Add any Firestore field values
  mapToFirestore(proofAttachment.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getProofAttachmentListFirestoreData(
  List<ProofAttachmentStruct>? proofAttachments,
) =>
    proofAttachments
        ?.map((e) => getProofAttachmentFirestoreData(e, true))
        .toList() ??
    [];
