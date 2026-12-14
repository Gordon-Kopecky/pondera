import '/components/auth_header_widget.dart';
import '/components/button_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/form_field_controller.dart';
import '/index.dart';
import 'auth_portal_widget.dart' show AuthPortalWidget;
import 'package:flutter/material.dart';

class AuthPortalModel extends FlutterFlowModel<AuthPortalWidget> {
  ///  Local state fields for this page.

  bool showSignup = false;

  String? registrationNameValue = '';

  String? registrationEmailValue = '';

  String? registrationPasswordValue = '';

  String? registrationConfirmValue = '';

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // Model for AuthHeader.
  late AuthHeaderModel authHeaderModel;
  // State field(s) for emailSignIn widget.
  FocusNode? emailSignInFocusNode;
  TextEditingController? emailSignInTextController;
  String? Function(BuildContext, String?)? emailSignInTextControllerValidator;
  // State field(s) for passwordSignIn widget.
  late FocusNode passwordSignInPasswordVisibilityFocusNode;
  FocusNode? passwordSignInFocusNode;
  TextEditingController? passwordSignInTextController;
  late bool passwordSignInVisibility;
  String? Function(BuildContext, String?)?
      passwordSignInTextControllerValidator;
  // Model for Button.
  late ButtonModel buttonModel1;
  // Model for Button.
  late ButtonModel buttonModel2;
  // State field(s) for registrationName widget.
  FocusNode? registrationNameFocusNode;
  TextEditingController? registrationNameTextController;
  String? Function(BuildContext, String?)?
      registrationNameTextControllerValidator;
  String? _registrationNameTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Enter your full name';
    }

    return null;
  }

  // State field(s) for registrationEmail widget.
  FocusNode? registrationEmailFocusNode;
  TextEditingController? registrationEmailTextController;
  String? Function(BuildContext, String?)?
      registrationEmailTextControllerValidator;
  String? _registrationEmailTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Enter your email';
    }

    if (!RegExp(kTextValidatorEmailRegex).hasMatch(val)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  // State field(s) for registrationPassword widget.
  late FocusNode registrationPasswordPasswordVisibilityFocusNode;
  FocusNode? registrationPasswordFocusNode;
  TextEditingController? registrationPasswordTextController;
  late bool registrationPasswordVisibility;
  String? Function(BuildContext, String?)?
      registrationPasswordTextControllerValidator;
  String? _registrationPasswordTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Field is required';
    }

    if (val.length < 6) {
      return 'Use at least 6 characters';
    }

    return null;
  }

  // State field(s) for registrationConfirm widget.
  late FocusNode registrationConfirmPasswordVisibilityFocusNode;
  FocusNode? registrationConfirmFocusNode;
  TextEditingController? registrationConfirmTextController;
  late bool registrationConfirmVisibility;
  String? Function(BuildContext, String?)?
      registrationConfirmTextControllerValidator;
  String? _registrationConfirmTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Confirm your password';
    }

    return null;
  }

  // State field(s) for registrationRole widget.
  String? registrationRoleValue;
  FormFieldController<String>? registrationRoleValueController;

  @override
  void initState(BuildContext context) {
    authHeaderModel = createModel(context, () => AuthHeaderModel());
    passwordSignInPasswordVisibilityFocusNode = FocusNode();
    passwordSignInVisibility = false;
    buttonModel1 = createModel(context, () => ButtonModel());
    buttonModel2 = createModel(context, () => ButtonModel());
    registrationNameTextControllerValidator =
        _registrationNameTextControllerValidator;
    registrationEmailTextControllerValidator =
        _registrationEmailTextControllerValidator;
    registrationPasswordPasswordVisibilityFocusNode = FocusNode();
    registrationPasswordVisibility = false;
    registrationPasswordTextControllerValidator =
        _registrationPasswordTextControllerValidator;
    registrationConfirmPasswordVisibilityFocusNode = FocusNode();
    registrationConfirmVisibility = false;
    registrationConfirmTextControllerValidator =
        _registrationConfirmTextControllerValidator;
  }

  @override
  void dispose() {
    authHeaderModel.dispose();
    emailSignInFocusNode?.dispose();
    emailSignInTextController?.dispose();

    passwordSignInFocusNode?.dispose();
    passwordSignInTextController?.dispose();
    passwordSignInPasswordVisibilityFocusNode.dispose();
    buttonModel1.dispose();
    buttonModel2.dispose();
    registrationNameFocusNode?.dispose();
    registrationNameTextController?.dispose();

    registrationEmailFocusNode?.dispose();
    registrationEmailTextController?.dispose();

    registrationPasswordFocusNode?.dispose();
    registrationPasswordTextController?.dispose();
    registrationPasswordPasswordVisibilityFocusNode.dispose();
    registrationConfirmFocusNode?.dispose();
    registrationConfirmTextController?.dispose();
    registrationConfirmPasswordVisibilityFocusNode.dispose();
  }
}
