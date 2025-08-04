// lib/models/profile_settings_model.dart

class EmergencyContact {
  String name;
  String? email;
  String? phone;

  EmergencyContact({required this.name, this.email, this.phone});

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name'] ?? '',
      email: json['email'],
      phone: json['phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
    };
  }
}

enum SurveillanceMode { none, guardian, sentinel, distressCode }

class ProfileSettings {
  final String alertMessage;
  final List<EmergencyContact> emergencyContacts;
  final SurveillanceMode activeMode;
  final bool guardianDetectFall;
  final bool guardianDetectShake;
  final int sentinelInactivityDurationMinutes;
  final int distressCodeTapCount;

  ProfileSettings({
    this.alertMessage = "J'ai besoin d'aide d'urgence. C'est ma dernière position connue.",
    this.emergencyContacts = const [],
    this.activeMode = SurveillanceMode.none,
    this.guardianDetectFall = true,
    this.guardianDetectShake = true,
    this.sentinelInactivityDurationMinutes = 5,
    this.distressCodeTapCount = 3,
  });

  ProfileSettings copyWith({
    String? alertMessage,
    List<EmergencyContact>? emergencyContacts,
    SurveillanceMode? activeMode,
    bool? guardianDetectFall,
    bool? guardianDetectShake,
    int? sentinelInactivityDurationMinutes,
    int? distressCodeTapCount,
  }) {
    return ProfileSettings(
      alertMessage: alertMessage ?? this.alertMessage,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
      activeMode: activeMode ?? this.activeMode,
      guardianDetectFall: guardianDetectFall ?? this.guardianDetectFall,
      guardianDetectShake: guardianDetectShake ?? this.guardianDetectShake,
      sentinelInactivityDurationMinutes: sentinelInactivityDurationMinutes ?? this.sentinelInactivityDurationMinutes,
      distressCodeTapCount: distressCodeTapCount ?? this.distressCodeTapCount,
    );
  }
}