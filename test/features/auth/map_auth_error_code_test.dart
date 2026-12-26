import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/features/auth/data/supabase_auth_repository.dart';
import 'package:kantong_kita/features/auth/domain/app_user.dart';

void main() {
  group('mapAuthErrorCode', () {
    test('kode yang dikenal', () {
      expect(
        mapAuthErrorCode('invalid_credentials', '400'),
        SignInFailure.invalidCredentials,
      );
      expect(
        mapAuthErrorCode('email_not_confirmed', '400'),
        SignInFailure.emailNotConfirmed,
      );
      expect(
        mapAuthErrorCode('over_request_rate_limit', '429'),
        SignInFailure.rateLimited,
      );
    });

    test('status 429 tanpa kode → rateLimited', () {
      expect(mapAuthErrorCode(null, '429'), SignInFailure.rateLimited);
    });

    test('kode lain → unknown', () {
      expect(mapAuthErrorCode('something_new', '500'), SignInFailure.unknown);
      expect(mapAuthErrorCode(null, null), SignInFailure.unknown);
    });
  });
}
