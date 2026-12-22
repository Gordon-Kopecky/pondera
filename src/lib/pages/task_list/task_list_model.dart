import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'task_list_widget.dart' show TaskListWidget;
import 'package:flutter/material.dart';

class TaskListModel extends FlutterFlowModel<TaskListWidget> {
  ///  Local state fields for this page.

  bool? selectionReady = false;

  bool? reverseTaskOrder = false;

  bool? estimating = false;

  bool? hasEstimate = false;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Firestore Query - Query a collection] action in TaskList widget.
  List<WeightEstimatesRecord>? existingEstimates;
  // Stores action output result for [Custom Action - estimateTaskWeights] action in EstimateWeightsButton widget.
  dynamic estimate;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
