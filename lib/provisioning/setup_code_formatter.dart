import 'package:flutter/services.dart';

/// Formats the setup code as it's typed: upper case, letters and digits
/// only, a dash after every 4 (`K7MQ-3XWP-9HDA`). The backend ignores case,
/// spaces and dashes anyway.
class SetupCodeFormatter extends TextInputFormatter {
  static const codeLength = 12;
  static const _groupLength = 4;
  static const _separator = '-';
  static final _notCodeCharacter = RegExp('[^A-Z0-9]');

  /// The code's letters and digits only, upper case.
  static String normalize(String text) =>
      text.toUpperCase().replaceAll(_notCodeCharacter, '');

  static String format(String text) {
    final characters = normalize(text);
    final limited = characters.length > codeLength
        ? characters.substring(0, codeLength)
        : characters;
    final groups = <String>[
      for (var start = 0; start < limited.length; start += _groupLength)
        limited.substring(
          start,
          start + _groupLength > limited.length
              ? limited.length
              : start + _groupLength,
        ),
    ];
    return groups.join(_separator);
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = format(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
