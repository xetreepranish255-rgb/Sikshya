import 'package:flutter/widgets.dart';

import '../data/backend.dart';
import '../data/models.dart';
import 'bs_date.dart';

/// App-wide state: language, the signed-in person and the data source.
class AppState extends ChangeNotifier {
  AppState(this.backend, {DateTime Function()? clock, this.isNepali = true})
      : _clock = clock ?? DateTime.now;

  final Backend backend;
  final DateTime Function() _clock;

  bool isNepali;
  Session? session;

  DateTime get now => nepalTime(_clock());

  void setNepali(bool value) {
    if (value == isNepali) return;
    isNepali = value;
    notifyListeners();
  }

  Future<void> signIn(String schoolCode, String loginId, String password) async {
    session = await backend.signIn(
      schoolCode: schoolCode,
      loginId: loginId,
      password: password,
    );
    notifyListeners();
  }

  Future<void> signOut() async {
    await backend.signOut();
    session = null;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState super.notifier, required super.child});

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// For event handlers and initState, where rebuilding is not wanted.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
