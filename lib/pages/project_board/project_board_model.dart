import '/backend/backend.dart';
import '/components/nps_prompt_gate_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'project_board_widget.dart' show ProjectBoardWidget;
import 'package:flutter/material.dart';

class ProjectBoardModel extends FlutterFlowModel<ProjectBoardWidget> {
  ///  Local state fields for this page.

  bool? projectsReady = false;

  bool? isAdministrator = false;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Read Document] action in ProjectBoard widget.
  UsersRecord? projectsAccount;
  // Model for NpsPromptGate.
  late NpsPromptGateModel npsPromptGateModel;

  @override
  void initState(BuildContext context) {
    npsPromptGateModel = createModel(context, () => NpsPromptGateModel());
  }

  @override
  void dispose() {
    npsPromptGateModel.dispose();
  }
}
