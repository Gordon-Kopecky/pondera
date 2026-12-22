import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'msg_bubble_model.dart';
export 'msg_bubble_model.dart';

class MsgBubbleWidget extends StatefulWidget {
  const MsgBubbleWidget({
    super.key,
    String? text,
    String? time,
    Color? tint,
    String? user,
    bool? isMe,
    String? attachmentUrl,
    String? attachmentName,
    bool? attachmentIsImage,
  })  : this.text = text ??
            'I\'ve uploaded the Lean Canvas draft to the shared workspace.',
        this.time = time ?? '10:15 AM',
        this.tint = tint ?? const Color(0xFF03DAC6),
        this.user = user ?? 'Jordan',
        this.isMe = isMe ?? false,
        this.attachmentUrl = attachmentUrl ?? '',
        this.attachmentName = attachmentName ?? '',
        this.attachmentIsImage = attachmentIsImage ?? false;

  final String text;
  final String time;
  final Color tint;
  final String user;
  final bool isMe;
  final String attachmentUrl;
  final String attachmentName;
  final bool attachmentIsImage;

  @override
  State<MsgBubbleWidget> createState() => _MsgBubbleWidgetState();
}

class _MsgBubbleWidgetState extends State<MsgBubbleWidget> {
  late MsgBubbleModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MsgBubbleModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional(
          valueOrDefault<double>(
            () {
              if (widget.isMe) {
                return 1.0;
              } else if (widget.isMe) {
                return 1.0;
              } else {
                return -1.0;
              }
            }(),
            0.0,
          ),
          0.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    valueOrDefault<String>(
                      widget.user,
                      'Jordan',
                    ),
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          font: GoogleFonts.jetBrainsMono(
                            fontWeight: FlutterFlowTheme.of(context)
                                .labelSmall
                                .fontWeight,
                            fontStyle: FlutterFlowTheme.of(context)
                                .labelSmall
                                .fontStyle,
                          ),
                          color: valueOrDefault<Color>(
                            widget.tint,
                            Color(0xFF03DAC6),
                          ),
                          letterSpacing: 0.0,
                          fontWeight: FlutterFlowTheme.of(context)
                              .labelSmall
                              .fontWeight,
                          fontStyle:
                              FlutterFlowTheme.of(context).labelSmall.fontStyle,
                          lineHeight: 1.2,
                        ),
                  ),
                ].divide(SizedBox(width: 4.0)),
              ),
              if ((widget.text != '') &&
                  (widget.text != ''))
                Container(
                  constraints: BoxConstraints(
                    maxWidth: 300.0,
                  ),
                  decoration: BoxDecoration(
                    color: valueOrDefault<Color>(
                      valueOrDefault<bool>(
                        widget.isMe,
                        false,
                      )
                          ? Color(0xFF6200EE)
                          : FlutterFlowTheme.of(context).secondaryBackground,
                      FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.0),
                      topRight: Radius.circular(16.0),
                    ),
                    shape: BoxShape.rectangle,
                    border: Border.all(
                      color: valueOrDefault<Color>(
                        valueOrDefault<bool>(
                          widget.isMe,
                          false,
                        )
                            ? Colors.transparent
                            : FlutterFlowTheme.of(context).alternate,
                        FlutterFlowTheme.of(context).alternate,
                      ),
                      width: valueOrDefault<double>(
                        valueOrDefault<bool>(
                          widget.isMe,
                          false,
                        )
                            ? 1.0
                            : 1.0,
                        1.0,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Container(
                      child: Text(
                        valueOrDefault<String>(
                          widget.text,
                          'I\'ve uploaded the Lean Canvas draft to the shared workspace.',
                        ),
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              font: GoogleFonts.inter(
                                fontWeight: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .fontWeight,
                                fontStyle: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .fontStyle,
                              ),
                              color: valueOrDefault<Color>(
                                valueOrDefault<bool>(
                                  widget.isMe,
                                  false,
                                )
                                    ? FlutterFlowTheme.of(context).onPrimary
                                    : FlutterFlowTheme.of(context).primaryText,
                                FlutterFlowTheme.of(context).primaryText,
                              ),
                              letterSpacing: 0.0,
                              fontWeight: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .fontWeight,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .fontStyle,
                              lineHeight: 1.5,
                            ),
                      ),
                    ),
                  ),
                ),
              if (valueOrDefault<bool>(
                widget.attachmentIsImage,
                false,
              ))
                InkWell(
                  splashColor: Colors.transparent,
                  focusColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onTap: () async {
                    logFirebaseEvent('MSG_BUBBLE_COMP_Image_ON_TAP');
                    logFirebaseEvent('Image_launch_u_r_l');
                    await launchURL(widget.attachmentUrl);
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.0),
                    child: CachedNetworkImage(
                      fadeInDuration: Duration(milliseconds: 500),
                      fadeOutDuration: Duration(milliseconds: 500),
                      imageUrl: widget.attachmentUrl,
                      width: 220.0,
                      height: 180.0,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              if ((widget.attachmentUrl != '') &&
                  (widget.attachmentUrl != ''))
                FFButtonWidget(
                  onPressed: () async {
                    logFirebaseEvent('MSG_BUBBLE_COMP_Button_ON_TAP');
                    logFirebaseEvent('Button_launch_u_r_l');
                    await launchURL(widget.attachmentUrl);
                  },
                  text: valueOrDefault<String>(
                    widget.attachmentName,
                    'Open attachment',
                  ),
                  options: FFButtonOptions(
                    width: 220.0,
                    height: 48.0,
                    padding: EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                    iconPadding:
                        EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                    color: FlutterFlowTheme.of(context).primary,
                    textStyle: TextStyle(
                      color: FlutterFlowTheme.of(context).onPrimary,
                    ),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              Text(
                valueOrDefault<String>(
                  widget.time,
                  '10:15 AM',
                ),
                style: FlutterFlowTheme.of(context).labelSmall.override(
                      font: GoogleFonts.jetBrainsMono(
                        fontWeight:
                            FlutterFlowTheme.of(context).labelSmall.fontWeight,
                        fontStyle:
                            FlutterFlowTheme.of(context).labelSmall.fontStyle,
                      ),
                      color: FlutterFlowTheme.of(context).secondaryText,
                      letterSpacing: 0.0,
                      fontWeight:
                          FlutterFlowTheme.of(context).labelSmall.fontWeight,
                      fontStyle:
                          FlutterFlowTheme.of(context).labelSmall.fontStyle,
                      lineHeight: 1.2,
                    ),
              ),
            ].divide(SizedBox(height: 4.0)),
          ),
        ].divide(SizedBox(width: 16.0)),
      ),
    );
  }
}
