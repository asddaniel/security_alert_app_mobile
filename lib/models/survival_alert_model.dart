// lib/models/survival_alert_model.dart

class EmergencyContact {
  String name;
  String? email;
  String? phone;

  EmergencyContact({required this.name, this.email, this.phone});

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name'],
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

class SurvivalAlertSettings {
  String message;
  List<EmergencyContact> contacts;

  SurvivalAlertSettings({required this.message, required this.contacts});

  factory SurvivalAlertSettings.fromJson(Map<String, dynamic> json) {
    var contactsList = (json['emergency_contacts'] as List? ?? [])
        .map((i) => EmergencyContact.fromJson(i))
        .toList();
        
    return SurvivalAlertSettings(
      message: json['message'] ?? "J'ai besoin d'aide d'urgence. C'est ma dernière position connue.",
      contacts: contactsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      // 'emergency_contacts' est le nom attendu par l'API Laravel
      'emergency_contacts': contacts.map((c) => c.toJson()).toList(),
    };
  }
}