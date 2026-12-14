import '/components/button2_widget.dart';
import '/components/readonly_field_widget.dart';
import '/components/text_field2_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'edit_profile_widget.dart' show EditProfileWidget;
import 'package:flutter/material.dart';

class EditProfileModel extends FlutterFlowModel<EditProfileWidget> {
  ///  State fields for stateful widgets in this page.

  // Model for Button.
  late Button2Model buttonModel1;
  bool isDataUploading_profilePhoto = false;
  FFUploadedFile uploadedLocalFile_profilePhoto =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_profilePhoto = '';

  // Model for TextField.
  late TextField2Model textFieldModel1;
  // Model for TextField.
  late TextField2Model textFieldModel2;
  // Model for TextField.
  late TextField2Model textFieldModel3;
  // Model for TextField.
  late TextField2Model textFieldModel4;
  // Model for ReadonlyField.
  late ReadonlyFieldModel readonlyFieldModel1;
  // Model for ReadonlyField.
  late ReadonlyFieldModel readonlyFieldModel2;
  // Model for Button.
  late Button2Model buttonModel2;

  @override
  void initState(BuildContext context) {
    buttonModel1 = createModel(context, () => Button2Model());
    textFieldModel1 = createModel(context, () => TextField2Model());
    textFieldModel2 = createModel(context, () => TextField2Model());
    textFieldModel3 = createModel(context, () => TextField2Model());
    textFieldModel4 = createModel(context, () => TextField2Model());
    readonlyFieldModel1 = createModel(context, () => ReadonlyFieldModel());
    readonlyFieldModel2 = createModel(context, () => ReadonlyFieldModel());
    buttonModel2 = createModel(context, () => Button2Model());
  }

  @override
  void dispose() {
    buttonModel1.dispose();
    textFieldModel1.dispose();
    textFieldModel2.dispose();
    textFieldModel3.dispose();
    textFieldModel4.dispose();
    readonlyFieldModel1.dispose();
    readonlyFieldModel2.dispose();
    buttonModel2.dispose();
  }
}
