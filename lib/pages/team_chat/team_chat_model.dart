import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'team_chat_widget.dart' show TeamChatWidget;
import 'package:flutter/material.dart';

class TeamChatModel extends FlutterFlowModel<TeamChatWidget> {
  ///  Local state fields for this page.

  ProjectsRecord? chatProject;

  String? chatRole = 'none';

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Read Document] action in TeamChat widget.
  ProjectsRecord? chatProjectOnLoad;
  // Stores action output result for [Custom Action - chatAccess] action in TeamChat widget.
  String? chatRoleOnLoad;
  // State field(s) for MessageInput widget.
  FocusNode? messageInputFocusNode;
  TextEditingController? messageInputTextController;
  String? Function(BuildContext, String?)? messageInputTextControllerValidator;
  // Stores action output result for [Backend Call - Read Document] action in Container widget.
  ProjectsRecord? chatProjectBeforeSend;
  // Stores action output result for [Backend Call - Create Document] action in Container widget.
  ProjectMessagesRecord? sentChatMessage;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    messageInputFocusNode?.dispose();
    messageInputTextController?.dispose();
  }
}
