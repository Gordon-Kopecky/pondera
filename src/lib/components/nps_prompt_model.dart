import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'nps_prompt_widget.dart' show NpsPromptWidget;
import 'package:flutter/material.dart';

class NpsPromptModel extends FlutterFlowModel<NpsPromptWidget> {
  ///  Local state fields for this component.

  double? rating = 0.0;

  DocumentReference? responseRef;

  ///  State fields for stateful widgets in this component.

  // Stores action output result for [Backend Call - Create Document] action in NpsPrompt widget.
  NpsResponsesRecord? npsShown;
  // Stores action output result for [Backend Call - Create Document] action in NpsSubmitButton widget.
  NpsResponsesRecord? document;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
