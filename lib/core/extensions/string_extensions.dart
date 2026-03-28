/// Useful string extensions.
library;

extension StringExtensions on String {
  /// Capitalize the first letter of the string.
  String get capitalized {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalize the first letter of each word.
  String get titleCase {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalized).join(' ');
  }

  /// Check whether the string is a valid email address.
  bool get isValidEmail {
    if (isEmpty) return false;
    final regex = RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$',
    );
    return regex.hasMatch(this);
  }

  /// Check whether the string is a valid phone number.
  /// Accepts international formats: +237 6XX XX XX XX, 06 XX XX XX XX, etc.
  bool get isValidPhone {
    if (isEmpty) return false;
    final cleaned = replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
    final regex = RegExp(r'^\+?[0-9]{7,15}$');
    return regex.hasMatch(cleaned);
  }

  /// Check whether the string contains only digits.
  bool get isNumeric {
    if (isEmpty) return false;
    return RegExp(r'^[0-9]+$').hasMatch(this);
  }

  /// Check whether the string is a valid decimal number.
  bool get isDecimal {
    if (isEmpty) return false;
    return double.tryParse(replaceAll(',', '.')) != null;
  }

  /// Check whether the string is a valid URL.
  bool get isValidUrl {
    if (isEmpty) return false;
    return Uri.tryParse(this)?.hasAbsolutePath ?? false;
  }

  /// Check whether the string is a valid SIREN (9 digits).
  bool get isValidSiren {
    final cleaned = replaceAll(' ', '');
    return RegExp(r'^[0-9]{9}$').hasMatch(cleaned);
  }

  /// Check whether the string is a valid SIRET (14 digits).
  bool get isValidSiret {
    final cleaned = replaceAll(' ', '');
    return RegExp(r'^[0-9]{14}$').hasMatch(cleaned);
  }

  /// Return the string or null if it is empty or whitespace only.
  String? get nullIfEmpty {
    final trimmed = trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Truncate the string to [maxLength] and append [ellipsis] if needed.
  String truncate(int maxLength, {String ellipsis = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - ellipsis.length)}$ellipsis';
  }

  /// Return initials from a full name. "Jean-Pierre Dupont" -> "JD".
  String get initials {
    if (isEmpty) return '';
    final parts = trim().split(RegExp(r'[\s\-]+'));
    if (parts.length == 1) {
      return parts[0].isNotEmpty ? parts[0][0].toUpperCase() : '';
    }
    return parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
  }

  /// Remove diacritics (accents) for search/comparison purposes.
  String get removeDiacritics {
    var result = this;
    const map = {
      '\u00E0': 'a', '\u00E1': 'a', '\u00E2': 'a', '\u00E3': 'a',
      '\u00E4': 'a', '\u00E5': 'a',
      '\u00C0': 'A', '\u00C1': 'A', '\u00C2': 'A', '\u00C3': 'A',
      '\u00C4': 'A', '\u00C5': 'A',
      '\u00E8': 'e', '\u00E9': 'e', '\u00EA': 'e', '\u00EB': 'e',
      '\u00C8': 'E', '\u00C9': 'E', '\u00CA': 'E', '\u00CB': 'E',
      '\u00EC': 'i', '\u00ED': 'i', '\u00EE': 'i', '\u00EF': 'i',
      '\u00CC': 'I', '\u00CD': 'I', '\u00CE': 'I', '\u00CF': 'I',
      '\u00F2': 'o', '\u00F3': 'o', '\u00F4': 'o', '\u00F5': 'o',
      '\u00F6': 'o',
      '\u00D2': 'O', '\u00D3': 'O', '\u00D4': 'O', '\u00D5': 'O',
      '\u00D6': 'O',
      '\u00F9': 'u', '\u00FA': 'u', '\u00FB': 'u', '\u00FC': 'u',
      '\u00D9': 'U', '\u00DA': 'U', '\u00DB': 'U', '\u00DC': 'U',
      '\u00E7': 'c', '\u00C7': 'C',
      '\u00F1': 'n', '\u00D1': 'N',
      '\u00FF': 'y', '\u00FD': 'y',
    };
    for (final entry in map.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result;
  }

  /// Normalize the string for search: lowercase, no accents, trimmed.
  String get searchNormalized => trim().toLowerCase().removeDiacritics;

  /// Format as a phone number with spaces: 6XXXXXXXX -> 6XX XX XX XX.
  String get formattedPhone {
    final cleaned = replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
    if (cleaned.length < 9) return this;

    // Handle Cameroon numbers
    if (cleaned.startsWith('+237') && cleaned.length == 13) {
      final local = cleaned.substring(4);
      return '+237 ${local.substring(0, 3)} ${local.substring(3, 5)} ${local.substring(5, 7)} ${local.substring(7)}';
    }

    if (cleaned.length == 9 && (cleaned.startsWith('6') || cleaned.startsWith('2'))) {
      return '${cleaned.substring(0, 3)} ${cleaned.substring(3, 5)} ${cleaned.substring(5, 7)} ${cleaned.substring(7)}';
    }

    return this;
  }
}

extension NullableStringExtensions on String? {
  /// Returns true if the string is null or empty (after trimming).
  bool get isNullOrEmpty => this == null || this!.trim().isEmpty;

  /// Returns true if the string is not null and not empty (after trimming).
  bool get isNotNullOrEmpty => !isNullOrEmpty;

  /// Returns the string or a default value.
  String orDefault([String defaultValue = '']) => isNullOrEmpty ? defaultValue : this!;
}
