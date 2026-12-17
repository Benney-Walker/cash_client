import 'package:cash_client/provisioning/setup_code_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('upper case, letters and digits only, a dash after every 4', () {
    expect(SetupCodeFormatter.format('k7mq3xwp9hda'), 'K7MQ-3XWP-9HDA');
    expect(SetupCodeFormatter.format('k7mq 3xwp-9hda'), 'K7MQ-3XWP-9HDA');
    expect(SetupCodeFormatter.format('k7m'), 'K7M');
    expect(SetupCodeFormatter.format('k7mq3'), 'K7MQ-3');
  });

  test('stops at 12 characters', () {
    expect(SetupCodeFormatter.format('K7MQ3XWP9HDAEXTRA'), 'K7MQ-3XWP-9HDA');
  });

  test('normalize drops case, spaces and dashes', () {
    expect(SetupCodeFormatter.normalize(' k7mq-3xwp 9hda '), 'K7MQ3XWP9HDA');
  });
}
