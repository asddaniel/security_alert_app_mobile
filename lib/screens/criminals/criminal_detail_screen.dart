// lib/screens/criminals/criminal_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/models/criminal_model.dart';
import 'package:security_alert_app_mobile/providers/criminal_provider.dart';

class CriminalDetailScreen extends ConsumerWidget {
  final int criminalId;
  final String baseUrl="https://alert.danielassani.com/storage/";

  const CriminalDetailScreen({super.key, required this.criminalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final criminalAsyncValue = ref.watch(criminalDetailProvider(criminalId));
    final theme = Theme.of(context);

    return Scaffold(
      body: criminalAsyncValue.when(
        data: (criminal) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 300.0,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  criminal.fullName, 
                  style: const TextStyle(shadows: [Shadow(blurRadius: 10)]),
                ),
                background: criminal.photos.isNotEmpty
                    ? Image.network(
                        baseUrl+criminal.photos.first.path,
                        fit: BoxFit.cover,
                        color: Colors.black.withOpacity(0.3),
                        colorBlendMode: BlendMode.darken,
                      )
                    : Container(color: Colors.grey),
              ),
            ),
            SliverList(
              delegate: SliverChildListDelegate([
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoSection(theme, 'Fiche d\'Identité', {
                        'Alias': criminal.alias,
                        'Statut': criminal.status,
                        'Niveau de Sécurité': criminal.securityLevel,
                      }),
                      const SizedBox(height: 24),
                      _buildDescriptionSection(theme, 'Description', criminal.description),
                      const SizedBox(height: 24),
                      _buildDescriptionSection(theme, 'Chefs d\'Accusation', criminal.crimesCommitted),
                      const SizedBox(height: 24),
                      _buildReportButton(context),
                    ],
                  ),
                ),
              ]),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Erreur: $err')),
      ),
    );
  }

  Widget _buildInfoSection(ThemeData theme, String title, Map<String, String?> details) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.headlineSmall),
        const Divider(height: 16),
        ...details.entries.map((entry) {
          if (entry.value == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              children: [
                Text('${entry.key}: ', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[400])),
                Expanded(child: Text(entry.value!, style: theme.textTheme.titleMedium)),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDescriptionSection(ThemeData theme, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.headlineSmall),
        const Divider(height: 16),
        Text(content, style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
      ],
    );
  }

  Widget _buildReportButton(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        icon: const Icon(Icons.report_problem_outlined),
        label: const Text('Faire un Signalement'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.secondary,
          foregroundColor: Colors.white,
        ),
        onPressed: () {
          // TODO: Implémenter la logique de la modale de signalement
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Formulaire de signalement à implémenter.')),
          );
        },
      ),
    );
  }
}