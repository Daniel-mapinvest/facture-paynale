/// Form validation utilities.
///
/// Each validator returns `null` if valid, or an error message string if invalid.
library;

import '../constants/app_constants.dart';

typedef Validator = String? Function(String? value);

class Validators {
  Validators._();

  // ── Basic validators ──────────────────────────────────────────────────

  /// Field must not be empty.
  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null ? '$fieldName est requis' : 'Ce champ est requis';
    }
    return null;
  }

  /// Field must be a valid email.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return null; // use with required
    final regex = RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$',
    );
    if (!regex.hasMatch(value.trim())) {
      return 'Adresse e-mail invalide';
    }
    if (value.trim().length > AppConstants.maxEmailLength) {
      return 'L\'adresse e-mail est trop longue';
    }
    return null;
  }

  /// Field must be a valid phone number.
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(cleaned)) {
      return 'Num\u00E9ro de t\u00E9l\u00E9phone invalide';
    }
    return null;
  }

  /// Field must have at least [length] characters.
  static Validator minLength(int length) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) return null;
      if (value.trim().length < length) {
        return 'Minimum $length caract\u00E8res requis';
      }
      return null;
    };
  }

  /// Field must have at most [length] characters.
  static Validator maxLength(int length) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) return null;
      if (value.trim().length > length) {
        return 'Maximum $length caract\u00E8res autoris\u00E9s';
      }
      return null;
    };
  }

  // ── Number validators ─────────────────────────────────────────────────

  /// Field must be a valid number.
  static String? number(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.trim().replaceAll(',', '.').replaceAll(' ', '');
    if (double.tryParse(cleaned) == null) {
      return 'Veuillez entrer un nombre valide';
    }
    return null;
  }

  /// Field must be a valid positive number.
  static String? positiveNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.trim().replaceAll(',', '.').replaceAll(' ', '');
    final parsed = double.tryParse(cleaned);
    if (parsed == null) {
      return 'Veuillez entrer un nombre valide';
    }
    if (parsed <= 0) {
      return 'Le nombre doit \u00EAtre sup\u00E9rieur \u00E0 0';
    }
    return null;
  }

  /// Field must be a number >= 0.
  static String? nonNegativeNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.trim().replaceAll(',', '.').replaceAll(' ', '');
    final parsed = double.tryParse(cleaned);
    if (parsed == null) {
      return 'Veuillez entrer un nombre valide';
    }
    if (parsed < 0) {
      return 'Le nombre ne peut pas \u00EAtre n\u00E9gatif';
    }
    return null;
  }

  /// Field must be a number within [min] and [max].
  static Validator numberRange(double min, double max) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) return null;
      final cleaned = value.trim().replaceAll(',', '.').replaceAll(' ', '');
      final parsed = double.tryParse(cleaned);
      if (parsed == null) {
        return 'Veuillez entrer un nombre valide';
      }
      if (parsed < min || parsed > max) {
        return 'Le nombre doit \u00EAtre entre ${min.toStringAsFixed(0)} et ${max.toStringAsFixed(0)}';
      }
      return null;
    };
  }

  /// Field must be a valid percentage (0-100).
  static String? percentage(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.trim().replaceAll(',', '.').replaceAll('%', '').replaceAll(' ', '');
    final parsed = double.tryParse(cleaned);
    if (parsed == null) {
      return 'Veuillez entrer un pourcentage valide';
    }
    if (parsed < 0 || parsed > 100) {
      return 'Le pourcentage doit \u00EAtre entre 0 et 100';
    }
    return null;
  }

  // ── Password validators ───────────────────────────────────────────────

  /// Password must meet minimum requirements.
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est requis';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return 'Le mot de passe doit contenir au moins ${AppConstants.minPasswordLength} caract\u00E8res';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Le mot de passe doit contenir au moins une majuscule';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Le mot de passe doit contenir au moins une minuscule';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Le mot de passe doit contenir au moins un chiffre';
    }
    return null;
  }

  /// Confirm password must match the original.
  static Validator confirmPassword(String password) {
    return (String? value) {
      if (value == null || value.isEmpty) {
        return 'Veuillez confirmer le mot de passe';
      }
      if (value != password) {
        return 'Les mots de passe ne correspondent pas';
      }
      return null;
    };
  }

  // ── Business validators ───────────────────────────────────────────────

  /// Validate a SIREN number (9 digits).
  static String? siren(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.replaceAll(' ', '');
    if (!RegExp(r'^[0-9]{9}$').hasMatch(cleaned)) {
      return 'Le SIREN doit contenir 9 chiffres';
    }
    return null;
  }

  /// Validate a SIRET number (14 digits).
  static String? siret(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.replaceAll(' ', '');
    if (!RegExp(r'^[0-9]{14}$').hasMatch(cleaned)) {
      return 'Le SIRET doit contenir 14 chiffres';
    }
    return null;
  }

  /// Validate a French VAT number (FR + 2 digits + SIREN).
  static String? vatNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.replaceAll(' ', '').toUpperCase();
    if (!RegExp(r'^[A-Z]{2}[0-9A-Z]{2,13}$').hasMatch(cleaned)) {
      return 'Num\u00E9ro de TVA invalide';
    }
    return null;
  }

  // ── Compose validators ────────────────────────────────────────────────

  /// Combine multiple validators. Returns the first error found.
  static Validator compose(List<Validator> validators) {
    return (String? value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }

  /// Make any validator also require a value (non-empty).
  static Validator requiredWith(Validator validator, [String? fieldName]) {
    return compose([
      (value) => Validators.required(value, fieldName),
      validator,
    ]);
  }
}
