import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shiksha_setu/app.dart';
import 'package:shiksha_setu/core/app_state.dart';
import 'package:shiksha_setu/data/backend.dart';
import 'package:shiksha_setu/data/mock_backend.dart';
import 'package:shiksha_setu/data/models.dart';
import 'package:shiksha_setu/data/supabase_backend.dart';

/// Stands in for the real server, which the tests never call.
class FakeServer {
  final requests = <http.Request>[];
  final notices = <Map<String, Object?>>[
    {
      'id': 'n-1',
      'audience': 'everyone',
      'title': 'Old notice',
      'body': 'Text',
      // Already 31 December in Nepal.
      'created_at': '2026-12-30T18:30:00+00:00',
    },
  ];
  bool memberOfSchool = true;
  bool refuseWrites = false;
  bool down = false;

  late final client = MockClient((request) async {
    requests.add(request);
    if (down) throw http.ClientException('no network');
    final path = request.url.path;
    http.Response json(Object body, [int status = 200]) => http.Response(
        jsonEncode(body), status,
        headers: {'content-type': 'application/json; charset=utf-8'}, request: request);
    if (path == '/auth/v1/token') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body['password'] != 'right') {
        return json({'code': 400, 'error_code': 'invalid_credentials', 'msg': 'Invalid'}, 400);
      }
      String part(Object o) =>
          base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
      final expiry = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
      return json({
        'access_token': '${part({'alg': 'HS256'})}.${part({'exp': expiry, 'sub': 'u-1'})}.x',
        'token_type': 'bearer',
        'expires_in': 3600,
        'expires_at': expiry,
        'refresh_token': 'r',
        'user': {
          'id': 'u-1',
          'aud': 'authenticated',
          'app_metadata': <String, Object>{},
          'user_metadata': <String, Object>{},
          'created_at': '2026-12-30T00:00:00Z',
        },
      });
    }
    if (path == '/auth/v1/logout') return http.Response('', 204, request: request);
    if (path == '/rest/v1/profiles') {
      return json({'full_name': 'Test Head', 'full_name_ne': 'परीक्षण प्रमुख'});
    }
    if (path == '/rest/v1/memberships') {
      return json([
        if (memberOfSchool)
          {
            'role': 'school_admin',
            'schools': {
              'id': 's-1',
              'code': 'SETU01',
              'name_en': 'Setu Test School',
              'name_ne': 'सेतु परीक्षण विद्यालय',
              'weekly_holidays': [6],
            },
          },
      ]);
    }
    if (path == '/rest/v1/notices') {
      switch (request.method) {
        case 'POST':
          if (refuseWrites) return json({'code': '42501', 'message': 'refused'}, 403);
          final row = jsonDecode(request.body) as Map<String, dynamic>;
          notices.insert(0, {...row, 'id': 'n-2', 'created_at': '2026-12-31T05:00:00+00:00'});
          return http.Response('', 201, request: request);
        case 'DELETE':
          final id = request.url.queryParameters['id']!.substring(3);
          final gone = notices.where((n) => n['id'] == id).toList();
          notices.removeWhere((n) => n['id'] == id);
          return json([for (final n in gone) {'id': n['id']}]);
        default:
          return json(notices);
      }
    }
    return json({'message': 'unknown path $path'}, 404);
  });
}

void main() {
  late FakeServer server;
  late SupabaseBackend backend;
  setUp(() {
    server = FakeServer();
    backend = SupabaseBackend(httpClient: server.client);
  });

  Future<Session> signIn({String code = 'setu01', String id = 'ADMIN-1', String pass = 'right'}) =>
      backend.signIn(schoolCode: code, loginId: id, password: pass);

  Matcher refused(BackendError error) =>
      throwsA(isA<BackendException>().having((e) => e.error, 'error', error));

  test('the school code and ID become a private login address', () {
    expect(SupabaseBackend.emailFor(' SETU01 ', 'T-1'), 't-1@setu01.example.com');
    for (final bad in ['', 'a b', 'x@y', 'a.b', 'क']) {
      expect(SupabaseBackend.emailFor('SETU01', bad), isNull, reason: bad);
      expect(SupabaseBackend.emailFor(bad, 'T-1'), isNull, reason: bad);
    }
  });

  test('sign-in loads the person, role and school', () async {
    final session = await signIn();
    expect(session.role, AppRole.schoolAdmin);
    expect(session.displayName(true), 'परीक्षण प्रमुख');
    expect(session.schoolName, 'Setu Test School');
    expect(session.weeklyHolidays, {DateTime.saturday});
    final sent = jsonDecode(server.requests.first.body) as Map<String, dynamic>;
    expect(sent['email'], 'admin-1@setu01.example.com');
  });

  test('sign-in failures are told apart', () async {
    await expectLater(signIn(pass: 'wrong'), refused(BackendError.wrongDetails));
    await expectLater(signIn(id: 'a b'), refused(BackendError.wrongDetails));
    server.memberOfSchool = false;
    await expectLater(signIn(), refused(BackendError.wrongDetails));
    // Someone without a place in the school is not left signed in.
    await expectLater(backend.notices(), refused(BackendError.notAllowed));
    server.down = true;
    await expectLater(signIn(), refused(BackendError.offline));
  });

  test('notices are read, posted and deleted', () async {
    await expectLater(backend.notices(), refused(BackendError.notAllowed));
    await signIn();
    expect((await backend.notices()).single.postedOn, DateTime.utc(2026, 12, 31));
    await backend.postNotice(
        audience: NoticeAudience.teachers, title: ' Meeting ', text: 'At 3');
    final sent = jsonDecode(server.requests.last.body) as Map<String, dynamic>;
    expect(sent, {
      'school_id': 's-1',
      'audience': 'teachers',
      'title': 'Meeting',
      'body': 'At 3',
      'created_by': 'u-1',
    });
    expect((await backend.notices()).first.audience, NoticeAudience.teachers);
    await backend.deleteNotice('n-2');
    await expectLater(backend.deleteNotice('n-2'), refused(BackendError.notFound));
    server.refuseWrites = true;
    await expectLater(
        backend.postNotice(audience: NoticeAudience.everyone, title: 'x', text: 'x'),
        refused(BackendError.notAllowed));
    server.down = true;
    await expectLater(backend.notices(), refused(BackendError.offline));
    await backend.signOut();
    await expectLater(backend.notices(), refused(BackendError.notAllowed));
  });

  testWidgets('login uses the database, and a guest only sees samples', (tester) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    DateTime clock() => DateTime.utc(2026, 12, 31, 5, 30);
    await tester.pumpWidget(ShikshaSetuApp(
      state: AppState(backend,
          guest: MockBackend(latency: Duration.zero, clock: clock), clock: clock),
    ));
    await tester.pumpAndSettle();
    Future<void> tap(String key) async {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    await tap('guest');
    await tap('demo-schoolAdmin');
    expect(find.text('नमुना माध्यमिक विद्यालय'), findsOneWidget);
    expect(server.requests, isEmpty);
    await tap('menu');
    await tap('sign-out');

    await tap('login');
    await tester.enterText(find.byKey(const Key('school-code')), 'SETU01');
    await tester.enterText(find.byKey(const Key('login-id')), 'ADMIN-1');
    await tester.enterText(find.byKey(const Key('password')), 'right');
    await tap('sign-in');
    expect(find.text('सेतु परीक्षण विद्यालय'), findsOneWidget);
    expect(find.text('Old notice'), findsOneWidget);
    // No role buttons and no sample features for a real account.
    expect(find.byKey(const Key('role-teacher')), findsNothing);
    expect(find.byKey(const Key('open-marksheets')), findsNothing);
    await tap('home-write-notice');
    await tester.enterText(find.byKey(const Key('notice-title')), 'New notice');
    await tester.enterText(find.byKey(const Key('notice-text')), 'Hello');
    await tap('post-notice');
    expect(find.text('New notice'), findsOneWidget);
    await tap('menu');
    await tap('sign-out');
    expect(find.byKey(const Key('login')), findsOneWidget);
  });
}
