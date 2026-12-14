import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/nps_prompt_gate_widget.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'project_board_model.dart';
export 'project_board_model.dart';

class ProjectBoardWidget extends StatefulWidget {
  const ProjectBoardWidget({super.key});

  static String routeName = 'ProjectBoard';
  static String routePath = '/projectBoard';

  @override
  State<ProjectBoardWidget> createState() => _ProjectBoardWidgetState();
}

class _ProjectBoardWidgetState extends State<ProjectBoardWidget> {
  late ProjectBoardModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ProjectBoardModel());

    logFirebaseEvent('screen_view',
        parameters: {'screen_name': 'ProjectBoard'});
    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      logFirebaseEvent('PROJECT_BOARD_ProjectBoard_ON_INIT_STATE');
      logFirebaseEvent('ProjectBoard_update_app_state');
      FFAppState().signingOut = false;
      safeSetState(() {});
      logFirebaseEvent('ProjectBoard_backend_call');
      _model.projectsAccount =
          await UsersRecord.getDocumentOnce(currentUserReference!);
      logFirebaseEvent('ProjectBoard_update_page_state');
      _model.isAdministrator = _model.projectsAccount?.role == 'Administrator';
      safeSetState(() {});
      logFirebaseEvent('ProjectBoard_update_page_state');
      _model.projectsReady = true;
      safeSetState(() {});
      logFirebaseEvent('ProjectBoard_custom_action');
      await actions.ensureSelectedProject();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: Visibility(
          visible: _model.projectsReady ?? true,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1E1B4B), Color(0xFF0B0A10)],
                          stops: [0.0, 1.0],
                          begin: AlignmentDirectional(0.0, -1.0),
                          end: AlignmentDirectional(0, 1.0),
                        ),
                        shape: BoxShape.rectangle,
                      ),
                      child: Container(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        (FFCrossAxisAlignment.start)
                                            .flutterValue,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Align(
                                        alignment:
                                            AlignmentDirectional(0.0, 0.0),
                                        child: Text(
                                          'Pondera',
                                          style: FlutterFlowTheme.of(context)
                                              .headlineMedium
                                              .override(
                                                font: GoogleFonts.spaceGrotesk(
                                                  fontWeight: FontWeight.w900,
                                                  fontStyle:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .headlineMedium
                                                          .fontStyle,
                                                ),
                                                color: Color(0xFFA78BFA),
                                                letterSpacing: 0.0,
                                                fontWeight: FontWeight.w900,
                                                fontStyle:
                                                    FlutterFlowTheme.of(context)
                                                        .headlineMedium
                                                        .fontStyle,
                                                lineHeight: 1.25,
                                              ),
                                        ),
                                      ),
                                    ].divide(SizedBox(height: 4.0)),
                                  ),
                                  FlutterFlowIconButton(
                                    borderRadius: 9999.0,
                                    buttonSize: 40.0,
                                    fillColor:
                                        FlutterFlowTheme.of(context).surface20,
                                    icon: Icon(
                                      Icons.settings_rounded,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryText,
                                      size: 24.0,
                                    ),
                                    onPressed: () async {
                                      logFirebaseEvent(
                                          'PROJECT_BOARD_PAGE_IconButton_ON_TAP');
                                      logFirebaseEvent(
                                          'IconButton_navigate_to');

                                      context
                                          .pushNamed(SettingsWidget.routeName);
                                    },
                                  ),
                                ],
                              ),
                            ].divide(SizedBox(height: 24.0)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 1,
                child: Container(
                  child: custom_widgets.ClassWorkspace(),
                ),
              ),
              wrapWithModel(
                model: _model.npsPromptGateModel,
                updateCallback: () => safeSetState(() {}),
                child: NpsPromptGateWidget(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
