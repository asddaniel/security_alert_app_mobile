// lib/providers/auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/models/user_model.dart';
import 'package:security_alert_app_mobile/repositories/auth_repository.dart';

// L'état de l'authentification. Il n'a pas besoin de changer.
class AuthState {
  final User? user;
  final bool isLoading;

  AuthState({this.user, this.isLoading = false});
  
  bool get isAuthenticated => user != null;

  // Helper pour créer une copie de l'état, utile pour la lisibilité
  AuthState copyWith({User? user, bool? isLoading}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// ===================================================================
// ==             LE NOTIFIER AVEC LA LOGIQUE CORRIGÉE            ==
// ===================================================================
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;

  // L'état initial est "chargement en cours"
  AuthNotifier(this._authRepository) : super(AuthState(isLoading: true)) {
    // On appelle la fonction d'initialisation dès la création du notifier
    _tryAutoLogin();
  }

  // Fonction pour tenter une connexion automatique au démarrage
  Future<void> _tryAutoLogin() async {
    // On s'assure que l'état est bien "chargement"
    state = state.copyWith(isLoading: true);
    
    // On essaie de récupérer l'utilisateur via le token stocké
    final user = await _authRepository.getMe();

    // -- LA CORRECTION EST ICI --
    // Si un utilisateur est retourné, cela signifie que le token est valide.
    // On met à jour l'état avec cet utilisateur.
    // Sinon, on s'assure que l'état est "déconnecté".
    if (user != null) {
      state = AuthState(user: user, isLoading: false);
      print("Auto-login successful for ${user.name}");
    } else {
      // Pas de token valide, on passe à l'état déconnecté.
      state = AuthState(user: null, isLoading: false);
      print("Auto-login failed: No valid token found.");
    }
  }

  // La fonction de connexion manuelle
  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      // Le repository gère le stockage du token, on a juste besoin de l'utilisateur
      final (user, _) = await _authRepository.login(email, password);
      // On met à jour l'état avec le nouvel utilisateur connecté
      state = AuthState(user: user, isLoading: false);
    } catch (e) {
      // En cas d'erreur de connexion, on s'assure de revenir à un état déconnecté
      state = AuthState(user: null, isLoading: false);
      rethrow; // On propage l'erreur pour que l'UI puisse l'afficher
    }
  }

  // La fonction de déconnexion
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    // On demande au repository de supprimer le token
    await _authRepository.logout();
    // On met à jour l'état localement pour refléter la déconnexion
    state = AuthState(user: null, isLoading: false);
  }
}


// Le Provider global qui expose le Notifier (inchangé)
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  // Le repository est instancié ici
  return AuthNotifier(AuthRepository());
});