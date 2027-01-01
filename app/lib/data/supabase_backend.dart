import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:supabase/supabase.dart' hide Session;

import '../core/bs_date.dart';
import 'backend.dart';
import 'models.dart';

/// The real database. Login and notices work; the other features still use
/// sample data and are hidden for real accounts (see ConnectedHome).
///
/// The address and the publishable key are meant to be public. They open
/// nothing by themselves: the access rules in the database decide, for the
/// signed-in person, what can be read or changed.
class SupabaseBackend implements Backend {
  SupabaseBackend({http.Client? httpClient})
      : _client = SupabaseClient(
          'https://fsfrhfdhywdghdbwzaqd.supabase.co',
          'sb_publishable_LQeXkj4hPW8dPdNFegitVw_scIuq0CJ',
          httpClient: httpClient,
          authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
        );

  final SupabaseClient _client;
  Session? _current;

  /// People sign in with a school code and an ID. The login service needs an
  /// email, so each account has one that is never written to: example.com is
  /// reserved and receives no mail.
  static String? emailFor(String schoolCode, String loginId) {
    final code = schoolCode.trim().toLowerCase();
    final id = loginId.trim().toLowerCase();
    final plain = RegExp(r'^[a-z0-9][a-z0-9-]{0,39}$');
    return plain.hasMatch(code) && plain.hasMatch(id) ? '$id@$code.example.com' : null;
  }

  /// Turns every failure into one the screens know.
  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(const Duration(seconds: 20));
    } on BackendException {
      rethrow;
    } on PostgrestException catch (e) {
      // 42501: refused by the access rules.
      throw BackendException(
          e.code == '42501' ? BackendError.notAllowed : BackendError.offline);
    } on Object {
      throw const BackendException(BackendError.offline);
    }
  }

  @override
  Future<Session> signIn({
    required String schoolCode,
    required String loginId,
    required String password,
  }) =>
      _run(() async {
        const wrong = BackendException(BackendError.wrongDetails);
        final email = emailFor(schoolCode, loginId);
        if (email == null) throw wrong;
        try {
          await _client.auth.signInWithPassword(email: email, password: password);
        } on AuthException catch (e) {
          if (e.statusCode == '400') throw wrong;
          rethrow;
        }
        try {
          return _current = await _loadSession(schoolCode.trim().toUpperCase());
        } on Object {
          await signOut();
          rethrow;
        }
      });

  Future<Session> _loadSession(String code) async {
    final userId = _client.auth.currentUser!.id;
    final person = await _client
        .from('profiles')
        .select('full_name, full_name_ne')
        .eq('id', userId)
        .single();
    final places = await _client
        .from('memberships')
        .select('role, schools!inner(id, code, name_en, name_ne, weekly_holidays)')
        .eq('user_id', userId)
        .eq('status', 'active')
        .eq('schools.code', code);
    // No place in this school, or the school is suspended.
    if (places.isEmpty) throw const BackendException(BackendError.wrongDetails);
    final school = places.first['schools'] as Map<String, dynamic>;
    final name = person['full_name'] as String;
    return Session(
      userId: userId,
      name: name,
      nameNe: person['full_name_ne'] as String? ?? name,
      role: switch (places.first['role']) {
        'school_admin' => AppRole.schoolAdmin,
        'teacher' => AppRole.teacher,
        'parent' => AppRole.parent,
        _ => AppRole.student,
      },
      schoolId: school['id'] as String,
      schoolName: school['name_en'] as String,
      schoolNameNe: school['name_ne'] as String,
      weeklyHolidays: {for (final d in school['weekly_holidays'] as List) d as int},
    );
  }

  @override
  Future<void> signOut() async {
    _current = null;
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } on Object {
      // Without a connection this phone still forgets the account.
    }
  }

  Session get _session =>
      _current ?? (throw const BackendException(BackendError.notAllowed));

  // ---------- Notices ----------

  @override
  Future<List<SchoolNotice>> notices() => _run(() async {
        final schoolId = _session.schoolId!;
        final rows = await _client
            .from('notices')
            .select('id, audience, title, body, created_at')
            .eq('school_id', schoolId)
            .order('created_at', ascending: false)
            .limit(100);
        return [
          for (final r in rows)
            SchoolNotice(
              id: r['id'] as String,
              schoolId: schoolId,
              audience: NoticeAudience.values.byName(r['audience'] as String),
              title: r['title'] as String,
              text: r['body'] as String,
              postedOn: dayOf(nepalTime(DateTime.parse(r['created_at'] as String))),
            ),
        ];
      });

  @override
  Future<void> postNotice({
    required NoticeAudience audience,
    required String title,
    required String text,
  }) =>
      _run(() async {
        await _client.from('notices').insert({
          'school_id': _session.schoolId,
          'audience': audience.name,
          'title': title.trim(),
          'body': text.trim(),
          'created_by': _session.userId,
        });
      });

  @override
  Future<void> deleteNotice(String id) => _run(() async {
        // Rows that the rules protect are skipped, so look at what was deleted.
        final gone = await _client.from('notices').delete().eq('id', id).select('id');
        if (gone.isEmpty) throw const BackendException(BackendError.notFound);
      });

  /// Everything that is not connected yet.
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw const BackendException(BackendError.notAllowed);
}
