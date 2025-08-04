// lib/providers/criminal_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/models/criminal_model.dart';
import 'package:security_alert_app_mobile/repositories/criminal_repository.dart';

// Provider pour instancier le repository
final criminalRepositoryProvider = Provider((ref) => CriminalRepository());

// Provider pour récupérer la liste des criminels.
// `FutureProvider` est parfait pour un appel API unique.
final criminalsProvider = FutureProvider<List<Criminal>>((ref) {
  return ref.watch(criminalRepositoryProvider).getCriminals();
});

// Provider pour récupérer les détails d'un criminel.
// On utilise .family pour pouvoir passer l'ID en paramètre.
final criminalDetailProvider = FutureProvider.family<Criminal, int>((ref, id) {
  return ref.watch(criminalRepositoryProvider).getCriminalById(id);
});