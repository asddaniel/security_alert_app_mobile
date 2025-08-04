import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/providers/auth_provider.dart';
import 'package:security_alert_app_mobile/screens/home/dashboard_page.dart';
import 'package:security_alert_app_mobile/screens/profile/profile_page.dart'; // Nous allons créer cette page
import 'package:security_alert_app_mobile/screens/survival/survival_mode_screen.dart';
import 'package:security_alert_app_mobile/widgets/sos_fab.dart';

// Provider pour gérer l'index de la page active
final pageIndexProvider = StateProvider<int>((ref) => 0);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // Liste des pages principales de l'application
  static const List<Widget> _pages = <Widget>[
    DashboardPage(),
    SurvivalModeScreen(),
    // On ajoute une 3ème page vide pour l'instant, pour l'équilibre
    PlaceholderWidget(pageName: 'Historique'), 
    ProfilePage(), // Et la page de profil
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(pageIndexProvider);
    final user = ref.watch(authProvider).user;
    final theme = Theme.of(context);

    return Scaffold(
      extendBody: true, // Permet au body de s'étendre derrière la BottomAppBar
      appBar: AppBar(
        title: Text(
          'Bonjour, ${user?.name ?? ''}',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.scaffoldBackgroundColor.withAlpha(200),
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Déconnexion',
            onPressed: () {
              // Ajout d'une confirmation de déconnexion
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Déconnexion'),
                  content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
                  actions: [
                    TextButton(
                      child: const Text('Annuler'),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                    FilledButton(
                      child: const Text('Confirmer'),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        ref.read(authProvider.notifier).logout();
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: _pages,
      ),
      floatingActionButton: const SosFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: theme.colorScheme.surface.withAlpha(240), // Un peu de transparence
        elevation: 10,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            _buildNavItem(
              context: context,
              ref: ref,
              icon: Icons.dashboard_rounded,
              label: 'Alertes',
              index: 0,
              selectedIndex: selectedIndex,
            ),
            _buildNavItem(
              context: context,
              ref: ref,
              icon: Icons.shield_rounded,
              label: 'Survie',
              index: 1,
              selectedIndex: selectedIndex,
            ),
            const SizedBox(width: 40), // Espace pour le FAB
            _buildNavItem(
              context: context,
              ref: ref,
              icon: Icons.history_rounded,
              label: 'Historique',
              index: 2,
              selectedIndex: selectedIndex,
            ),
            _buildNavItem(
              context: context,
              ref: ref,
              icon: Icons.person_rounded,
              label: 'Profil',
              index: 3,
              selectedIndex: selectedIndex,
            ),
          ],
        ),
      ),
    );
  }

  // Widget helper pour construire chaque item de navigation
  Widget _buildNavItem({
    required BuildContext context,
    required WidgetRef ref,
    required IconData icon,
    required String label,
    required int index,
    required int selectedIndex,
  }) {
    final isSelected = selectedIndex == index;
    final color = isSelected ? Theme.of(context).colorScheme.primary : Colors.grey;

    return Expanded(
      child: InkWell(
        onTap: () => ref.read(pageIndexProvider.notifier).state = index,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// Widget de remplacement temporaire pour les pages non encore créées
class PlaceholderWidget extends StatelessWidget {
  final String pageName;
  const PlaceholderWidget({super.key, required this.pageName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Page: $pageName',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}