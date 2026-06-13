/// Traduction des erreurs techniques (Supabase, réseau…) en messages
/// clairs et actionnables pour l'utilisateur.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

/// Construit un message d'erreur lisible : "Impossible de {action} : {raison}".
///
/// Contrairement aux anciens messages génériques ("Veuillez réessayer"),
/// la raison réelle est exposée pour que l'utilisateur (ou le support)
/// comprenne immédiatement le problème.
String friendlyError(Object error, String action) {
  return 'Impossible de $action : ${_reason(error)}';
}

String _reason(Object error) {
  if (error is PostgrestException) {
    switch (error.code) {
      case '42501':
        return 'votre compte n\'a pas accès à ces données. '
            'Vérifiez qu\'une entreprise est bien configurée dans votre profil '
            '(Paramètres → Entreprise).';
      case '23505':
        return 'cet élément existe déjà (doublon détecté).';
      case '23503':
        return 'cet élément est lié à d\'autres données et ne peut pas être '
            'modifié ou supprimé ainsi.';
      case '23502':
        return 'un champ obligatoire est manquant '
            '(${_columnFromMessage(error.message) ?? 'champ inconnu'}).';
      case '22P02':
        return 'une valeur saisie a un format invalide.';
      case 'PGRST204':
      case '42703':
        return 'l\'application et la base de données sont désynchronisées '
            '(${_columnFromMessage(error.message) ?? error.message}). '
            'Contactez le support.';
      case 'PGRST116':
        return 'donnée introuvable. Elle a peut-être été supprimée, ou votre '
            'profil n\'est pas encore relié à une entreprise.';
    }
    return error.message;
  }
  if (error is AuthException) {
    return error.message;
  }

  final text = error.toString().toLowerCase();
  if (text.contains('socketexception') ||
      text.contains('failed to fetch') ||
      text.contains('clientexception') ||
      text.contains('network')) {
    return 'pas de connexion au serveur. Vérifiez votre accès Internet '
        'et réessayez.';
  }
  if (text.contains('timeout')) {
    return 'le serveur met trop de temps à répondre. Réessayez dans un '
        'instant.';
  }
  if (text.contains("type 'null' is not a subtype") ||
      text.contains('null check operator')) {
    return 'une donnée attendue est absente. Votre profil n\'est peut-être '
        'pas encore relié à une entreprise (Paramètres → Entreprise).';
  }
  return 'erreur inattendue (${error.runtimeType}). Réessayez, et contactez '
      'le support si le problème persiste.';
}

/// Extrait le nom de colonne des messages PostgREST du type
/// "Could not find the 'xyz' column..." ou "null value in column \"xyz\"".
String? _columnFromMessage(String message) {
  final quoted = RegExp("'([^']+)'|\"([^\"]+)\"").firstMatch(message);
  return quoted?.group(1) ?? quoted?.group(2);
}
