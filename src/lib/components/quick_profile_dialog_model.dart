import '/flutter_flow/flutter_flow_util.dart';
import 'quick_profile_dialog_widget.dart' show QuickProfileDialogWidget;
import 'package:flutter/material.dart';

class QuickProfileDialogModel
    extends FlutterFlowModel<QuickProfileDialogWidget> {
  ///  State fields for stateful widgets in this component.

  bool isDataUploading_quickProfilePhoto = false;
  FFUploadedFile uploadedLocalFile_quickProfilePhoto =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_quickProfilePhoto = '';

  // State field(s) for QuickProfileName widget.
  FocusNode? quickProfileNameFocusNode;
  TextEditingController? quickProfileNameTextController;
  String? Function(BuildContext, String?)?
      quickProfileNameTextControllerValidator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    quickProfileNameFocusNode?.dispose();
    quickProfileNameTextController?.dispose();
  }
}
