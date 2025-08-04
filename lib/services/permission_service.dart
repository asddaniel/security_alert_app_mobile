
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  
  // Liste des permissions requises pour le mode survie
  static final List<Permission> _requiredPermissions = [
    Permission.location,
    Permission.notification,
    Permission.activityRecognition,
  ];

  /// Vérifie et demande les permissions nécessaires de manière intelligente.
  /// Renvoie `true` si toutes les permissions sont accordées, `false` sinon.
  Future<bool> requestSurvivalModePermissions() async {
    for (final permission in _requiredPermissions) {
      final status = await permission.status;

      // Si la permission est déjà accordée, on passe à la suivante.
      if (status.isGranted) {
        print('Permission ${permission.toString()} déjà accordée.');
        continue;
      }

      // Si la permission est refusée, on la demande.
      if (status.isDenied) {
        print('Permission ${permission.toString()} est refusée. Demande en cours...');
        final newStatus = await permission.request();
        if (!newStatus.isGranted) {
          // L'utilisateur a refusé la demande. On arrête tout.
          print('Permission ${permission.toString()} a été refusée par l\'utilisateur.');
          return false;
        }
      }

      // Si la permission est définitivement refusée (l'utilisateur a coché "Ne plus demander"),
      // on ne peut plus rien faire, sauf informer l'utilisateur. On considère cela comme un échec.
      if (status.isPermanentlyDenied) {
        print('Permission ${permission.toString()} est définitivement refusée.');
        return false;
      }

      // Gère les autres cas comme .restricted ou .limited (surtout sur iOS)
      if (status.isRestricted || status.isLimited) {
          print('Permission ${permission.toString()} a un statut limité/restreint.');
          // Selon le cas, on peut considérer cela comme un échec ou tenter d'ouvrir les paramètres.
          // Pour la simplicité, on le considère comme un échec pour le moment.
          return false;
      }
    }

    // Si on a traversé toute la boucle sans retourner 'false', alors tout est OK.
    print('Toutes les permissions nécessaires sont accordées.');
    return true;
  }
}