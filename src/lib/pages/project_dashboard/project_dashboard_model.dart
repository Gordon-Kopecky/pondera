import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'project_dashboard_widget.dart' show ProjectDashboardWidget;
import 'package:flutter/material.dart';

class ProjectDashboardModel extends FlutterFlowModel<ProjectDashboardWidget> {
  ///  Local state fields for this page.

  ProjectsRecord? selectedProject;

  bool? selectionReady = false;

  bool? uploadingSubmission = false;

  bool? analyzing = false;

  bool? uploadingBrief = false;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - Read Document] action in ProjectDashboard widget.
  ProjectsRecord? loadedProject;
  // Stores action output result for [Backend Call - Read Document] action in UploadBriefButton widget.
  ProjectsRecord? briefProject;
  // Stores action output result for [Backend Call - Read Document] action in ReplaceBriefButton widget.
  ProjectsRecord? replacedProject;
  // Stores action output result for [Backend Call - Read Document] action in RemoveBriefButton widget.
  ProjectsRecord? clearedProject;
  // Stores action output result for [Backend Call - Read Document] action in UploadSubmissionButton widget.
  ProjectsRecord? refreshedProject;
  // Stores action output result for [Custom Action - analyzeContributions] action in AnalyzeContributionsButton widget.
  dynamic analysis;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
