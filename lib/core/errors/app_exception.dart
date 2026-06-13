/// Custom exception classes for Paynala Facture.
library;

/// Base exception class for the application.
sealed class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppException({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => '$runtimeType: $message${code != null ? ' [$code]' : ''}';

  /// User-friendly message suitable for display in the UI.
  String get userMessage => message;
}

/// Authentication-related exceptions.
class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory AuthException.invalidCredentials() => const AuthException(
        message: 'Identifiants incorrects. V\u00E9rifiez votre e-mail et mot de passe.',
        code: 'invalid_credentials',
      );

  factory AuthException.emailNotVerified() => const AuthException(
        message: 'Veuillez v\u00E9rifier votre adresse e-mail avant de vous connecter.',
        code: 'email_not_verified',
      );

  factory AuthException.userNotFound() => const AuthException(
        message: 'Aucun compte associ\u00E9 \u00E0 cette adresse e-mail.',
        code: 'user_not_found',
      );

  factory AuthException.emailAlreadyInUse() => const AuthException(
        message: 'Cette adresse e-mail est d\u00E9j\u00E0 utilis\u00E9e.',
        code: 'email_already_in_use',
      );

  factory AuthException.weakPassword() => const AuthException(
        message: 'Le mot de passe est trop faible. Utilisez au moins 8 caract\u00E8res avec majuscules, minuscules et chiffres.',
        code: 'weak_password',
      );

  factory AuthException.sessionExpired() => const AuthException(
        message: 'Votre session a expir\u00E9. Veuillez vous reconnecter.',
        code: 'session_expired',
      );

  factory AuthException.unauthorized() => const AuthException(
        message: 'Acc\u00E8s non autoris\u00E9.',
        code: 'unauthorized',
      );

  factory AuthException.tooManyRequests() => const AuthException(
        message: 'Trop de tentatives. Veuillez r\u00E9essayer dans quelques minutes.',
        code: 'too_many_requests',
      );
}

/// Network and connectivity exceptions.
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory NetworkException.noConnection() => const NetworkException(
        message: 'Pas de connexion Internet. V\u00E9rifiez votre r\u00E9seau.',
        code: 'no_connection',
      );

  factory NetworkException.timeout() => const NetworkException(
        message: 'La requ\u00EAte a expir\u00E9. V\u00E9rifiez votre connexion et r\u00E9essayez.',
        code: 'timeout',
      );

  factory NetworkException.serverError([String? details]) => NetworkException(
        message: details ?? 'Erreur serveur. Veuillez r\u00E9essayer plus tard.',
        code: 'server_error',
      );

  factory NetworkException.unknown([dynamic error]) => NetworkException(
        message: 'Une erreur r\u00E9seau est survenue.',
        code: 'unknown_network_error',
        originalError: error,
      );
}

/// Data validation exceptions.
class ValidationException extends AppException {
  final Map<String, String> fieldErrors;

  const ValidationException({
    required super.message,
    this.fieldErrors = const {},
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory ValidationException.field(String field, String error) =>
      ValidationException(
        message: error,
        fieldErrors: {field: error},
        code: 'validation_error',
      );

  factory ValidationException.fields(Map<String, String> errors) =>
      ValidationException(
        message: 'Veuillez corriger les erreurs dans le formulaire.',
        fieldErrors: errors,
        code: 'validation_error',
      );
}

/// Database / storage exceptions.
class StorageException extends AppException {
  const StorageException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory StorageException.notFound(String entity) => StorageException(
        message: '$entity introuvable.',
        code: 'not_found',
      );

  factory StorageException.conflict(String entity) => StorageException(
        message: '$entity existe d\u00E9j\u00E0.',
        code: 'conflict',
      );

  factory StorageException.readError([dynamic error]) => StorageException(
        message: 'Erreur de lecture des donn\u00E9es.',
        code: 'read_error',
        originalError: error,
      );

  factory StorageException.writeError([dynamic error]) => StorageException(
        message: 'Erreur d\'\u00E9criture des donn\u00E9es.',
        code: 'write_error',
        originalError: error,
      );

  factory StorageException.deleteError([dynamic error]) => StorageException(
        message: 'Erreur de suppression des donn\u00E9es.',
        code: 'delete_error',
        originalError: error,
      );
}

/// File operation exceptions.
class FileException extends AppException {
  const FileException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory FileException.uploadFailed() => const FileException(
        message: '\u00C9chec du t\u00E9l\u00E9versement du fichier.',
        code: 'upload_failed',
      );

  factory FileException.downloadFailed() => const FileException(
        message: '\u00C9chec du t\u00E9l\u00E9chargement du fichier.',
        code: 'download_failed',
      );

  factory FileException.tooLarge(int maxSizeMB) => FileException(
        message: 'Le fichier est trop volumineux. Taille maximale : $maxSizeMB Mo.',
        code: 'file_too_large',
      );

  factory FileException.invalidFormat(List<String> allowed) => FileException(
        message: 'Format de fichier non support\u00E9. Formats accept\u00E9s : ${allowed.join(", ")}.',
        code: 'invalid_format',
      );
}

/// PDF generation exceptions.
class PdfException extends AppException {
  const PdfException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory PdfException.generationFailed() => const PdfException(
        message: '\u00C9chec de la g\u00E9n\u00E9ration du PDF.',
        code: 'pdf_generation_failed',
      );
}

/// Permission / access control exceptions.
class PermissionException extends AppException {
  const PermissionException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory PermissionException.denied([String? action]) => PermissionException(
        message: action != null
            ? 'Vous n\'avez pas la permission de $action.'
            : 'Action non autoris\u00E9e.',
        code: 'permission_denied',
      );
}

/// General / unknown exceptions.
class UnknownException extends AppException {
  const UnknownException({
    super.message = 'Une erreur inattendue est survenue.',
    super.code,
    super.originalError,
    super.stackTrace,
  });
}
