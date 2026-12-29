import 'package:cash_client/auth/auth_session.dart';
import 'package:flutter_test/flutter_test.dart';

AuthSession _withRoles(List<String> roles) => AuthSession(
      staffId: 'STF001',
      staffName: 'KOFI MENSAH',
      roles: roles,
      accessToken: 'a',
      refreshToken: 'r',
    );

void main() {
  test('collectors, agents and managers may use the mobile app', () {
    expect(_withRoles(['COLLECTOR']).canUseMobileApp, isTrue);
    expect(_withRoles(['AGENT']).canUseMobileApp, isTrue);
    expect(_withRoles(['MANAGER']).canUseMobileApp, isTrue);
    expect(_withRoles(['ADMINISTRATOR']).canUseMobileApp, isFalse);
  });

  test('the role name prefers manager, then agent', () {
    expect(_withRoles(['COLLECTOR']).roleName, 'Collector');
    expect(_withRoles(['AGENT']).roleName, 'Agent');
    expect(_withRoles(['AGENT', 'MANAGER']).roleName, 'Manager');
  });
}
