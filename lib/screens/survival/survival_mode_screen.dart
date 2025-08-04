import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/models/profile_settings_model.dart';
import 'package:security_alert_app_mobile/providers/profile_provider.dart';
import 'package:security_alert_app_mobile/providers/survival_mode_provider.dart';

class SurvivalModeScreen extends ConsumerWidget {
  const SurvivalModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final survivalState = ref.watch(survivalProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: profileAsync.when(
        data: (profile) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            StatusInfoCard(survivalState: survivalState, activeMode: profile.activeMode),
            const SizedBox(height: 20),
            _GuardianModeTile(profile: profile, survivalState: survivalState),
            const SizedBox(height: 16),
            _SentinelModeTile(profile: profile, survivalState: survivalState),
            const SizedBox(height: 16),
            _DistressCodeModeTile(profile: profile, survivalState: survivalState),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Erreur: ${e.toString()}')),
      ),
    );
  }
}

// --- WIDGETS DÉDIÉS ---

class StatusInfoCard extends StatelessWidget {
  final SurvivalScreenState survivalState;
  final SurveillanceMode activeMode;
  const StatusInfoCard({super.key, required this.survivalState, required this.activeMode});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = survivalState.isServiceRunning ? 'Mode Survie ACTIF' : 'Mode Survie INACTIF';
    final subtext = survivalState.isServiceRunning ? 'Scénario actif : ${activeMode.name}' : 'Sélectionnez un scénario.';
    final color = survivalState.isServiceRunning ? Colors.greenAccent[400]! : Colors.orangeAccent[400]!;

    return Card(elevation: 4, child: Padding(padding: const EdgeInsets.all(16.0), child: Column(children: [
      Text(text, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(subtext, style: TextStyle(color: Colors.grey[400])),
      if (survivalState.isServiceRunning) ...[
        const Divider(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('Activité: ', style: theme.textTheme.bodyMedium),
          Text(survivalState.currentActivity.type, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
          Text(' (${survivalState.currentActivity.confidence})', style: theme.textTheme.bodyMedium),
        ])
      ]
    ])));
  }
}

abstract class _ModeTile extends ConsumerWidget {
  final ProfileSettings profile;
  final SurvivalScreenState survivalState;
  const _ModeTile({required this.profile, required this.survivalState});

  Future<void> _toggleMode(BuildContext context, WidgetRef ref, SurveillanceMode mode) async {
    final survivalNotifier = ref.read(survivalProvider.notifier);
    final profileNotifier = ref.read(profileProvider.notifier);
    
    if (survivalState.isServiceRunning && profile.activeMode == mode) {
      survivalNotifier.stopService();
      await profileNotifier.updateProfile(profile.copyWith(activeMode: SurveillanceMode.none));
      return;
    }
    
    final newProfile = profile.copyWith(activeMode: mode);
    await profileNotifier.updateProfile(newProfile);
    
    final bool started = await survivalNotifier.startService();
    if (started && context.mounted) {
      FlutterBackgroundService().invoke('setProfile', {
        'activeMode': newProfile.activeMode.name,
        'guardianDetectFall': newProfile.guardianDetectFall,
        'guardianDetectShake': newProfile.guardianDetectShake,
        'sentinelInactivityDurationMinutes': newProfile.sentinelInactivityDurationMinutes,
        'distressCodeTapCount': newProfile.distressCodeTapCount,
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Mode ${mode.name} activé !'), backgroundColor: Colors.green));
    } else if (context.mounted) {
      await profileNotifier.updateProfile(profile.copyWith(activeMode: SurveillanceMode.none));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permissions refusées. Activation annulée.'), backgroundColor: Colors.red));
    }
  }
}

class _GuardianModeTile extends _ModeTile {
  const _GuardianModeTile({required super.profile, required super.survivalState});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isThisModeActive = survivalState.isServiceRunning && profile.activeMode == SurveillanceMode.guardian;
    return Card(child: ExpansionTile(
        leading: Icon(Icons.directions_walk_rounded, color: isThisModeActive ? Colors.greenAccent : null),
        title: const Text('Mode Gardien', style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('Détection d\'incidents'),
        children: [
          SwitchListTile(title: const Text('Détecter les courses (panique)'), value: profile.guardianDetectShake, onChanged: (v) => ref.read(profileProvider.notifier).updateProfile(profile.copyWith(guardianDetectShake: v))),
          Padding(padding: const EdgeInsets.all(16.0), child: ElevatedButton(onPressed: survivalState.isLoading ? null : () => _toggleMode(context, ref, SurveillanceMode.guardian), child: Text(isThisModeActive ? 'Désactiver' : 'Activer ce Mode'))),
        ]));
  }
}

// ===================================================================
// ==          TRANSFORMATION EN CONSUMERSTATEFULWIDGET             ==
// ===================================================================

class _SentinelModeTile extends ConsumerStatefulWidget {
  final ProfileSettings profile;
  final SurvivalScreenState survivalState;
  const _SentinelModeTile({required this.profile, required this.survivalState});

  @override
  ConsumerState<_SentinelModeTile> createState() => _SentinelModeTileState();
}

class _SentinelModeTileState extends ConsumerState<_SentinelModeTile> {
  late double _currentSliderValue;

  @override
  void initState() {
    super.initState();
    // Initialise la valeur locale du slider avec celle du profil
    _currentSliderValue = widget.profile.sentinelInactivityDurationMinutes.toDouble();
  }
  
  // Met à jour la valeur locale si le profil externe change
  @override
  void didUpdateWidget(covariant _SentinelModeTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile.sentinelInactivityDurationMinutes != oldWidget.profile.sentinelInactivityDurationMinutes) {
      setState(() {
        _currentSliderValue = widget.profile.sentinelInactivityDurationMinutes.toDouble();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isThisModeActive = widget.survivalState.isServiceRunning && widget.profile.activeMode == SurveillanceMode.sentinel;
    return Card(child: ExpansionTile(
        leading: Icon(Icons.timer_off_outlined, color: isThisModeActive ? Colors.greenAccent : null),
        title: const Text('Mode Sentinelle', style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('Détection d\'inactivité'),
        children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16.0), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Alerte après ${_currentSliderValue.round()} minutes d\'inactivité'),
              Slider(
                value: _currentSliderValue,
                min: 1, max: 60, divisions: 59,
                label: '${_currentSliderValue.round()} min',
                // Met à jour l'état local PENDANT que l'utilisateur glisse
                onChanged: (value) {
                  setState(() {
                    _currentSliderValue = value;
                  });
                },
                // Met à jour le provider QUAND l'utilisateur a fini de glisser
                onChangeEnd: (value) {
                  ref.read(profileProvider.notifier).updateProfile(widget.profile.copyWith(sentinelInactivityDurationMinutes: value.round()));
                },
              ),
            ],
          )),
          Padding(padding: const EdgeInsets.all(16.0), child: ElevatedButton(onPressed: widget.survivalState.isLoading ? null : () => _toggleMode(context, ref, SurveillanceMode.sentinel), child: Text(isThisModeActive ? 'Désactiver' : 'Activer ce Mode'))),
        ]));
  }
  
  // On déplace la méthode _toggleMode ici pour qu'elle soit accessible
  Future<void> _toggleMode(BuildContext context, WidgetRef ref, SurveillanceMode mode) async {
    final survivalNotifier = ref.read(survivalProvider.notifier);
    final profileNotifier = ref.read(profileProvider.notifier);
    
    if (widget.survivalState.isServiceRunning && widget.profile.activeMode == mode) {
      survivalNotifier.stopService();
      await profileNotifier.updateProfile(widget.profile.copyWith(activeMode: SurveillanceMode.none));
      return;
    }
    
    // S'assure que la dernière valeur du slider est bien enregistrée avant d'activer
    final newProfile = widget.profile.copyWith(
      activeMode: mode,
      sentinelInactivityDurationMinutes: _currentSliderValue.round()
    );
    await profileNotifier.updateProfile(newProfile);
    
    final bool started = await survivalNotifier.startService();
    if (started && context.mounted) {
      FlutterBackgroundService().invoke('setProfile', {
        'activeMode': newProfile.activeMode.name,
        'guardianDetectFall': newProfile.guardianDetectFall,
        'guardianDetectShake': newProfile.guardianDetectShake,
        'sentinelInactivityDurationMinutes': newProfile.sentinelInactivityDurationMinutes,
        'distressCodeTapCount': newProfile.distressCodeTapCount,
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Mode ${mode.name} activé !'), backgroundColor: Colors.green));
    } else if (context.mounted) {
      await profileNotifier.updateProfile(widget.profile.copyWith(activeMode: SurveillanceMode.none));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permissions refusées. Activation annulée.'), backgroundColor: Colors.red));
    }
  }
}


class _DistressCodeModeTile extends ConsumerStatefulWidget {
  final ProfileSettings profile;
  final SurvivalScreenState survivalState;
  const _DistressCodeModeTile({required this.profile, required this.survivalState});

  @override
  ConsumerState<_DistressCodeModeTile> createState() => _DistressCodeModeTileState();
}

class _DistressCodeModeTileState extends ConsumerState<_DistressCodeModeTile> {
  late double _currentSliderValue;

  @override
  void initState() {
    super.initState();
    _currentSliderValue = widget.profile.distressCodeTapCount.toDouble();
  }

  @override
  void didUpdateWidget(covariant _DistressCodeModeTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile.distressCodeTapCount != oldWidget.profile.distressCodeTapCount) {
      setState(() {
        _currentSliderValue = widget.profile.distressCodeTapCount.toDouble();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isThisModeActive = widget.survivalState.isServiceRunning && widget.profile.activeMode == SurveillanceMode.distressCode;
    return Card(child: ExpansionTile(
        leading: Icon(Icons.touch_app_outlined, color: isThisModeActive ? Colors.greenAccent : null),
        title: const Text('Code de Détresse', style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('Déclencher par gestes secrets'),
        children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16.0), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${_currentSliderValue.round()} "taps" rapides pour déclencher'),
              Slider(
                value: _currentSliderValue,
                min: 2, max: 7, divisions: 5,
                label: '${_currentSliderValue.round()}',
                onChanged: (value) {
                  setState(() {
                    _currentSliderValue = value;
                  });
                },
                onChangeEnd: (value) {
                  ref.read(profileProvider.notifier).updateProfile(widget.profile.copyWith(distressCodeTapCount: value.round()));
                },
              ),
            ],
          )),
          Padding(padding: const EdgeInsets.all(16.0), child: ElevatedButton(onPressed: widget.survivalState.isLoading ? null : () => _toggleMode(context, ref, SurveillanceMode.distressCode), child: Text(isThisModeActive ? 'Désactiver' : 'Activer ce Mode'))),
        ]));
  }

  Future<void> _toggleMode(BuildContext context, WidgetRef ref, SurveillanceMode mode) async {
    final survivalNotifier = ref.read(survivalProvider.notifier);
    final profileNotifier = ref.read(profileProvider.notifier);
    
    if (widget.survivalState.isServiceRunning && widget.profile.activeMode == mode) {
      survivalNotifier.stopService();
      await profileNotifier.updateProfile(widget.profile.copyWith(activeMode: SurveillanceMode.none));
      return;
    }
    
    final newProfile = widget.profile.copyWith(
      activeMode: mode,
      distressCodeTapCount: _currentSliderValue.round()
    );
    await profileNotifier.updateProfile(newProfile);
    
    final bool started = await survivalNotifier.startService();
    if (started && context.mounted) {
      FlutterBackgroundService().invoke('setProfile', {
        'activeMode': newProfile.activeMode.name,
        'guardianDetectFall': newProfile.guardianDetectFall,
        'guardianDetectShake': newProfile.guardianDetectShake,
        'sentinelInactivityDurationMinutes': newProfile.sentinelInactivityDurationMinutes,
        'distressCodeTapCount': newProfile.distressCodeTapCount,
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Mode ${mode.name} activé !'), backgroundColor: Colors.green));
    } else if (context.mounted) {
      await profileNotifier.updateProfile(widget.profile.copyWith(activeMode: SurveillanceMode.none));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permissions refusées. Activation annulée.'), backgroundColor: Colors.red));
    }
  }
}