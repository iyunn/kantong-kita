import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

void main() {
  test('kode PostgreSQL/PostgREST → jenis kegagalan', () {
    expect(mapPostgresCode('23505'), RepositoryFailure.duplicate);
    for (final code in ['23514', '23503', '23502', '22P02', '22001']) {
      expect(mapPostgresCode(code), RepositoryFailure.invalid, reason: code);
    }
    expect(mapPostgresCode('42501'), RepositoryFailure.forbidden);
    expect(mapPostgresCode('PGRST301'), RepositoryFailure.forbidden);
    expect(mapPostgresCode('PGRST116'), RepositoryFailure.notFound);
    expect(mapPostgresCode('P0002'), RepositoryFailure.notFound);
    expect(mapPostgresCode('XX000'), RepositoryFailure.unknown);
    expect(mapPostgresCode(null), RepositoryFailure.unknown);
  });

  test('error Supabase & jaringan diterjemahkan', () {
    expect(
      toRepositoryException(
        const PostgrestException(message: 'cek', code: '23514'),
      ).failure,
      RepositoryFailure.invalid,
    );
    expect(
      toRepositoryException(ClientException('offline')).failure,
      RepositoryFailure.network,
    );
    expect(
      toRepositoryException(TimeoutException('lama')).failure,
      RepositoryFailure.network,
    );
    expect(
      toRepositoryException(StateError('aneh')).failure,
      RepositoryFailure.unknown,
    );
    const existing = RepositoryException(RepositoryFailure.notFound);
    expect(toRepositoryException(existing), same(existing));
  });

  test('guardRepository meneruskan hasil & mengubah error', () async {
    expect(await guardRepository(() async => 42), 42);
    await expectLater(
      guardRepository<void>(
        () async => throw const PostgrestException(message: 'x', code: '23505'),
      ),
      throwsA(
        isA<RepositoryException>().having(
          (e) => e.failure,
          'failure',
          RepositoryFailure.duplicate,
        ),
      ),
    );
  });
}
