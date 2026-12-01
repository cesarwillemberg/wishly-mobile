import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quero/api.dart';

typedef _Seen = ({String method, String path, String? body, String? authorization});

QueroApi _api(List<_Seen> seen, http.Response Function(http.Request request) respond) {
  final client = MockClient((request) async {
    seen.add((
      method: request.method,
      path: request.url.path,
      body: request.body.isEmpty ? null : request.body,
      authorization: request.headers['authorization'],
    ));
    return respond(request);
  });
  return QueroApi(client: client, root: 'http://api.test')..token = 'jwt-token';
}

http.Response _json(Object body, [int status = 200]) {
  return http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});
}

const _member = {
  'user_id': 'u-1',
  'email': 'bia@example.com',
  'label': 'Bia',
  'initials': 'B',
  'role': 'editor',
  'has_avatar': false,
  'avatar_at': null,
};

const _invite = {
  'id': 'inv-1',
  'email': 'novo@example.com',
  'role': 'viewer',
  'status': 'pending',
  'expires_at': '2026-12-08T12:00:00+00:00',
  'created_at': '2026-12-01T12:00:00+00:00',
};

void main() {
  test('envia convite por e-mail e entende o resultado de endereço novo', () async {
    final seen = <_Seen>[];
    final api = _api(seen, (_) => _json({'kind': 'invite', 'invite': _invite}));

    final result = await api.sendEmailInvite('list-1', 'novo@example.com', 'viewer');

    expect(seen.single.method, 'POST');
    expect(seen.single.path, '/api/lists/list-1/email-invites');
    expect(jsonDecode(seen.single.body!), {'email': 'novo@example.com', 'role': 'viewer'});
    expect(seen.single.authorization, 'Bearer jwt-token');
    expect(result.addedMember, isFalse);
    expect(result.invite!.id, 'inv-1');
    expect(result.invite!.role, 'viewer');
    expect(result.invite!.failed, isFalse);
    expect(result.invite!.expiresAt, DateTime.parse('2026-12-08T12:00:00+00:00'));
  });

  test('conta existente vira membro na hora', () async {
    final api = _api([], (_) => _json({'kind': 'member', 'members': [_member]}));

    final result = await api.sendEmailInvite('list-1', 'bia@example.com', 'editor');

    expect(result.addedMember, isTrue);
    expect(result.invite, isNull);
    expect(result.members!.single.userId, 'u-1');
    expect(result.members!.single.role, 'editor');
  });

  test('resposta de convite sem o campo kind é tratada como erro do servidor', () async {
    final api = _api([], (_) => _json({'invite': _invite}));

    expect(
      () => api.sendEmailInvite('list-1', 'novo@example.com', 'viewer'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Resposta inesperada do servidor.')),
    );
  });

  test('lista convites pendentes e com falha de entrega', () async {
    final seen = <_Seen>[];
    final api = _api(seen, (_) {
      return _json({
        'invites': [
          _invite,
          {..._invite, 'id': 'inv-2', 'status': 'failed', 'role': 'editor'},
        ],
      });
    });

    final invites = await api.emailInvites('list-1');

    expect(seen.single.method, 'GET');
    expect(seen.single.path, '/api/lists/list-1/email-invites');
    expect(invites.map((invite) => invite.id), ['inv-1', 'inv-2']);
    expect(invites.map((invite) => invite.failed), [false, true]);
    expect(invites.last.role, 'editor');
  });

  test('reenvia e cancela um convite pelo id', () async {
    final seen = <_Seen>[];
    final api = _api(seen, (request) {
      if (request.method == 'DELETE') return http.Response('', 204);
      return _json({'invite': _invite});
    });

    final resent = await api.resendEmailInvite('list-1', 'inv-1');
    await api.cancelEmailInvite('list-1', 'inv-1');

    expect(resent.id, 'inv-1');
    expect(seen[0].method, 'POST');
    expect(seen[0].path, '/api/lists/list-1/email-invites/inv-1/resend');
    expect(seen[1].method, 'DELETE');
    expect(seen[1].path, '/api/lists/list-1/email-invites/inv-1');
  });

  test('prévia de convite diferencia link genérico e convite individual', () async {
    final seen = <_Seen>[];
    final api = _api(seen, (request) {
      if (request.url.path.contains('email-token')) {
        return _json({
          'kind': 'email',
          'list_id': 'list-1',
          'list_name': 'Casa nova',
          'role': 'editor',
          'expires_at': '2026-12-08T12:00:00+00:00',
        });
      }
      return _json({
        'kind': 'link',
        'list_id': 'list-1',
        'list_name': 'Casa nova',
        'role': 'viewer',
        'expires_at': null,
      });
    });

    final individual = await api.previewInvite('email-token');
    final generic = await api.previewInvite('Ab12cD3');

    expect(seen[0].path, '/api/invites/email-token/preview');
    expect(seen[1].path, '/api/invites/Ab12cD3/preview');
    expect(individual.isEmailInvite, isTrue);
    expect(individual.role, 'editor');
    expect(individual.expiresAt, DateTime.parse('2026-12-08T12:00:00+00:00'));
    expect(generic.isEmailInvite, isFalse);
    expect(generic.listName, 'Casa nova');
    expect(generic.expiresAt, isNull);
  });

  test('papel desconhecido na prévia nunca vira mais que leitor', () async {
    final api = _api([], (_) {
      return _json({'kind': 'link', 'list_id': 'list-1', 'list_name': 'X', 'role': 'owner', 'expires_at': null});
    });

    expect((await api.previewInvite('Ab12cD3')).role, 'viewer');
  });

  test('aceitar convite continua usando o endpoint genérico', () async {
    final seen = <_Seen>[];
    final api = _api(seen, (_) => _json({'id': 'list-1', 'name': 'Casa nova', 'role': 'editor'}));

    final list = await api.acceptInvite('email-token');

    expect(seen.single.method, 'POST');
    expect(seen.single.path, '/api/invites/email-token/accept');
    expect(list.id, 'list-1');
  });
}
