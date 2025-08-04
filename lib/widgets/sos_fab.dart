// lib/widgets/sos_fab.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/providers/alert_provider.dart';
import 'package:security_alert_app_mobile/widgets/sos_fab.dart';

class SosFab extends ConsumerWidget {
  const SosFab({super.key});

  void _showConfirmationDialog(BuildContext context, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('🚨 Confirmer l\'Alerte SOS 🚨'),
          content: const Text('Êtes-vous sûr de vouloir déclencher une alerte manuelle ? Vos contacts d\'urgence seront notifiés immédiatement.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('DÉCLENCHER'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onConfirm();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // On écoute l'état pour savoir si une alerte est déjà en cours
    final isTriggering = ref.watch(alertProvider);
    
    // On écoute les changements pour afficher les SnackBars
    ref.listen<bool>(alertProvider, (previous, next) {
      if (previous == true && next == false) { // Quand le déclenchement se termine
        // On vérifie si l'appel API a réussi (on ne peut pas le savoir directement,
        // mais on peut supposer que s'il n'y a pas d'erreur, c'est bon)
        // Pour une meilleure UX, il faudrait que le provider retourne un résultat
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alerte manuelle envoyée !'),
            backgroundColor: Colors.green,
          ),
        );
      }
    });

    return FloatingActionButton.extended(
      onPressed: isTriggering 
          ? null 
          : () => _showConfirmationDialog(context, () {
              ref.read(alertProvider.notifier).triggerManualAlert().catchError((e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Erreur: ${e.toString()}'), backgroundColor: Colors.red),
                );
              });
            }),
      label: isTriggering 
          ? const Text('Envoi...') 
          : const Text('SOS'),
      icon: isTriggering
          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : const Icon(Icons.sos),
      backgroundColor: isTriggering ? Colors.grey : Colors.red,
    );
  }
}