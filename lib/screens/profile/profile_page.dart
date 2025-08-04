import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/providers/auth_provider.dart';
import 'package:security_alert_app_mobile/screens/profile/survival_alert_settings_screen.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      // On retire l'AppBar ici car HomeScreen en a déjà une
      backgroundColor: Colors.transparent, // Pour voir le fond du Scaffold principal
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 50,
            backgroundColor: Theme.of(context).colorScheme.surface,
            child: Text(
              user?.name.substring(0, 1).toUpperCase() ?? 'U',
              style: TextStyle(
                fontSize: 40,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user?.name ?? 'Utilisateur',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            user?.email ?? 'email@example.com',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 32),
         ListTile(
            leading: const Icon(Icons.security_update_warning),
            title: const Text('Configurer mon Alerte de Survie'),
            subtitle: const Text('Message et contacts d\'urgence'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // NAVIGATION VERS LE NOUVEL ÉCRAN
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SurvivalAlertSettingsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.admin_panel_settings),
            title: const Text('Générer un Token API'),
            subtitle: const Text('Pour les appareils externes'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
               // TODO: Naviguer vers l'écran de gestion des tokens
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Écran de gestion des tokens à implémenter.')),
              );
            },
          ),
        ],
      ),
    );
  }
}