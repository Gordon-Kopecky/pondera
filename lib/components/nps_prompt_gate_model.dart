import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'nps_prompt_gate_widget.dart' show NpsPromptGateWidget;
import 'package:flutter/material.dart';

class NpsPromptGateModel extends FlutterFlowModel<NpsPromptGateWidget> {
  ///  State fields for stateful widgets in this component.

  // Stores action output result for [Backend Call - Read Document] action in NpsPromptGate widget.
  UsersRecord? npsAccount;
  // Stores action output result for [Firestore Query - Query a collection] action in NpsPromptGate widget.
  List<NpsResponsesRecord>? npsHistory;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
