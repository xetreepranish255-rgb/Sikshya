import 'package:flutter/widgets.dart';

import '../data/backend.dart';
import '../data/models.dart';
import 'bs_date.dart';

/// App-wide state: language, the signed-in person and the data source.
class AppState extends ChangeNotifier {
  AppState(this.real, {Backend? guest, DateTime Function()? clock, this.isNepali = true})
      : guest = guest ?? real,
        _clock = clock ?? DateTime.now;

  /// Where people with an account sign in.
  final Backend real;

  /// Sample data for looking around. It never touches real data.
  final Backend guest;

  Backend get backend => exploring ? guest : real;
  final DateTime Function() _clock;

  bool isNepali;
  Session? session;

  /// True while someone looks around with the sample accounts. Only then does
  /// the home screen offer to change role: a real account has one role, set by
  /// its school.
  bool exploring = false;

  DateTime get now => nepalTime(_clock());

  /// Goes up when saved data changes, so open screens load it again.
  int dataVersion = 0;

  void dataChanged() {
    dataVersion++;
    notifyListeners();
  }

  void setNepali(bool value) {
    if (value == isNepali) return;
    isNepali = value;
    notifyListeners();
  }

  Future<void> signIn(String schoolCode, String loginId, String password) async {
    session = await real.signIn(
      schoolCode: schoolCode,
      loginId: loginId,
      password: password,
    );
    exploring = false;
    notifyListeners();
  }

  /// Opens a sample account.
  Future<void> explore(String schoolCode, String loginId, String password) async {
    session = await guest.signIn(
        schoolCode: schoolCode, loginId: loginId, password: password);
    exploring = true;
    notifyListeners();
  }

  Future<void> signOut() async {
    await backend.signOut();
    session = null;
    exploring = false;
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
