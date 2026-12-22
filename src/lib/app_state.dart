import 'package:flutter/material.dart'
    show ChangeNotifier, Color, Colors, VoidCallback;
import '/backend/backend.dart';
import 'flutter_flow/flutter_flow_util.dart';

class FFAppState extends ChangeNotifier {
  static FFAppState _instance = FFAppState._internal();

  factory FFAppState() {
    return _instance;
  }

  FFAppState._internal();

  static void reset() {
    _instance = FFAppState._internal();
  }

  Future initializePersistedState() async {}

  void update(VoidCallback callback) {
    callback();
    notifyListeners();
  }

  /// Project currently open across project screens.
  DocumentReference? _selectedProjectRef;
  DocumentReference? get selectedProjectRef => _selectedProjectRef;
  set selectedProjectRef(DocumentReference? value) {
    _selectedProjectRef = value;
  }

  /// Pauses project listeners during sign-out.
  bool _signingOut = false;
  bool get signingOut => _signingOut;
  set signingOut(bool value) {
    _signingOut = value;
  }

  /// App state contributionImages
  List<String> _contributionImages = [];
  List<String> get contributionImages => _contributionImages;
  set contributionImages(List<String> value) {
    _contributionImages = value;
  }

  void addToContributionImages(String value) {
    contributionImages.add(value);
  }

  void removeFromContributionImages(String value) {
    contributionImages.remove(value);
  }

  void removeAtIndexFromContributionImages(int index) {
    contributionImages.removeAt(index);
  }

  void updateContributionImagesAtIndex(
    int index,
    String Function(String) updateFn,
  ) {
    contributionImages[index] = updateFn(_contributionImages[index]);
  }

  void insertAtIndexInContributionImages(int index, String value) {
    contributionImages.insert(index, value);
  }

  /// App state chatReplyToRef
  DocumentReference? _chatReplyToRef;
  DocumentReference? get chatReplyToRef => _chatReplyToRef;
  set chatReplyToRef(DocumentReference? value) {
    _chatReplyToRef = value;
  }

  /// App state chatReplyToName
  String _chatReplyToName = '';
  String get chatReplyToName => _chatReplyToName;
  set chatReplyToName(String value) {
    _chatReplyToName = value;
  }

  /// App state chatReplyToText
  String _chatReplyToText = '';
  String get chatReplyToText => _chatReplyToText;
  set chatReplyToText(String value) {
    _chatReplyToText = value;
  }

  /// App state chatProjectRef
  DocumentReference? _chatProjectRef;
  DocumentReference? get chatProjectRef => _chatProjectRef;
  set chatProjectRef(DocumentReference? value) {
    _chatProjectRef = value;
  }
}
