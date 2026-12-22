import '/components/setting_row_widget.dart';
import '/components/switch_component_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'settings_widget.dart' show SettingsWidget;
import 'package:flutter/material.dart';

class SettingsModel extends FlutterFlowModel<SettingsWidget> {
  ///  State fields for stateful widgets in this page.

  // Model for Switch.
  late SwitchComponentModel switchModel1;
  // Model for Switch.
  late SwitchComponentModel switchModel2;
  // Model for SettingRow.
  late SettingRowModel settingRowModel;

  @override
  void initState(BuildContext context) {
    switchModel1 = createModel(context, () => SwitchComponentModel());
    switchModel2 = createModel(context, () => SwitchComponentModel());
    settingRowModel = createModel(context, () => SettingRowModel());
  }

  @override
  void dispose() {
    switchModel1.dispose();
    switchModel2.dispose();
    settingRowModel.dispose();
  }
}
