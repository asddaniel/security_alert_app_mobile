import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/models/criminal_model.dart';
import 'package:security_alert_app_mobile/providers/criminal_provider.dart';
import 'package:security_alert_app_mobile/screens/criminals/criminal_detail_screen.dart';
import 'package:security_alert_app_mobile/widgets/criminal_card.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // On écoute le provider qui récupère la liste des criminels
    final criminalsAsyncValue = ref.watch(criminalsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent, // Le fond est géré par HomeScreen
      body: criminalsAsyncValue.when(
        data: (criminals) {
          if (criminals.isEmpty) {
            return const Center(child: Text('Aucune alerte active pour le moment.'));
          }
          // Utilisation d'un GridView pour une présentation moderne
          return RefreshIndicator(
            onRefresh: () => ref.refresh(criminalsProvider.future),
            child: GridView.builder(
              padding: const EdgeInsets.all(16.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 cartes par ligne
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                childAspectRatio: 0.75, // Ratio hauteur/largeur de la carte
              ),
              itemCount: criminals.length,
              itemBuilder: (context, index) {
                final criminal = criminals[index];
                return CriminalCard(
                  criminal: criminal,
                  onTap: () {
                    // Navigation vers l'écran de détail
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CriminalDetailScreen(criminalId: criminal.id),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text('Erreur: ${error.toString()}'),
        ),
      ),
    );
  }
}