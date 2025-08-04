// lib/models/criminal_model.dart

// Modèle pour une photo, utilisé dans le modèle Criminal
class Photo {
  final int id;
  final String path;
  final String? label;

  Photo({required this.id, required this.path, this.label});

  factory Photo.fromJson(Map<String, dynamic> json) {
    // On ajoute l'URL de base du backend au chemin de la photo
    const String storageBaseUrl = 'https://alert.danielassani.com/storage/';
    return Photo(
      id: json['id'],
      path: '$storageBaseUrl${json['path']}',
      label: json['label'],
    );
  }
}

// Modèle principal pour un criminel
class Criminal {
  final int id;
  final String fullName;
  final String? alias;
  final String? dateOfBirth;
  final String description;
  final String crimesCommitted;
  final String securityLevel;
  final String? lastKnownLocation;
  final String status;
  final List<Photo> photos;

  Criminal({
    required this.id,
    required this.fullName,
    this.alias,
    this.dateOfBirth,
    required this.description,
    required this.crimesCommitted,
    required this.securityLevel,
    this.lastKnownLocation,
    required this.status,
    required this.photos,
  });

  factory Criminal.fromJson(Map<String, dynamic> json) {
    var photoList = json['photos'] as List;
    List<Photo> photos = photoList.map((i) => Photo.fromJson(i)).toList();
  // print(json);
    return Criminal(
      id: json['id'],
      fullName: json['full_name'],
      alias: json['alias'],
      dateOfBirth: json['date_of_birth'],
      description: json['description'],
      crimesCommitted: json['crimes_committed'],
      securityLevel: json['security_level'],
      lastKnownLocation: json['last_known_location'],
      status: json['status'],
      photos: photos,
    );
  }
}