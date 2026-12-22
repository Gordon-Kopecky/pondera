import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'weight_estimate_widget.dart' show WeightEstimateWidget;
import 'package:flutter/material.dart';

class WeightEstimateModel extends FlutterFlowModel<WeightEstimateWidget> {
  ///  Local state fields for this page.

  WeightEstimatesRecord? estimate;

  bool? loaded = false;

  bool? estimating = false;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Firestore Query - Query a collection] action in WeightEstimate widget.
  WeightEstimatesRecord? latest;
  // Stores action output result for [Custom Action - estimateTaskWeights] action in RerunEstimateButton widget.
  dynamic rerun;
  // Stores action output result for [Firestore Query - Query a collection] action in RerunEstimateButton widget.
  WeightEstimatesRecord? refreshed;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
