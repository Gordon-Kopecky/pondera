import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/nps_prompt_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'nps_prompt_gate_model.dart';
export 'nps_prompt_gate_model.dart';

/// Invisible helper on ProjectBoard: on load, shows the NPS prompt if the
/// account is 3+ days old and no prompt was shown in 14 days.
class NpsPromptGateWidget extends StatefulWidget {
  const NpsPromptGateWidget({super.key});

  @override
  State<NpsPromptGateWidget> createState() => _NpsPromptGateWidgetState();
}

class _NpsPromptGateWidgetState extends State<NpsPromptGateWidget> {
  late NpsPromptGateModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => NpsPromptGateModel());

    // On component load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      logFirebaseEvent('NPS_PROMPT_GATE_NpsPromptGate_ON_INIT_ST');
      logFirebaseEvent('NpsPromptGate_backend_call');
      _model.npsAccount =
          await UsersRecord.getDocumentOnce(currentUserReference!);
      logFirebaseEvent('NpsPromptGate_firestore_query');
      _model.npsHistory = await queryNpsResponsesRecordOnce(
        queryBuilder: (npsResponsesRecord) => npsResponsesRecord.where(
          'user_ref',
          isEqualTo: currentUserReference,
        ),
      );
      if (functions.shouldShowNpsPrompt(
          _model.npsAccount?.createdTime, _model.npsHistory?.toList())!) {
        logFirebaseEvent('NpsPromptGate_alert_dialog');
        await showDialog(
          context: context,
          builder: (dialogContext) {
            return Dialog(
              elevation: 0,
              insetPadding: EdgeInsets.zero,
              backgroundColor: Colors.transparent,
              alignment: AlignmentDirectional(0.0, 0.0)
                  .resolve(Directionality.of(context)),
              child: NpsPromptWidget(
                source: 'auto',
              ),
            );
          },
        );
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => Container(
        width: 0.0,
        height: 0.0,
      ),
    );
  }
}
