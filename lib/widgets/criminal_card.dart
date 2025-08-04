import 'package:flutter/material.dart';
import 'package:security_alert_app_mobile/models/criminal_model.dart';

class CriminalCard extends StatelessWidget {
  final Criminal criminal;
  final VoidCallback onTap;

  const CriminalCard({
    super.key,
    required this.criminal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    print(criminal.photos.first.path);
    final imageUrl = criminal.photos.isNotEmpty 
        ? criminal.photos.first.path
        : 'https://via.placeholder.com/300x400';

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 5,
      child: InkWell(
        onTap: onTap,
        child: GridTile(
          footer: GridTileBar(
            backgroundColor: Colors.black.withOpacity(0.6),
            title: Text(
              criminal.fullName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Niveau: ${criminal.securityLevel.toUpperCase()}',
              style: TextStyle(color: _getColorForLevel(criminal.securityLevel)),
            ),
          ),
          child: Ink.image(
            image: NetworkImage(imageUrl),
            fit: BoxFit.cover,
            child: Container(), // Nécessaire pour que InkWell fonctionne sur toute la surface
          ),
        ),
      ),
    );
  }
  
  Color _getColorForLevel(String level) {
    switch(level) {
      case 'critical': return Colors.red;
      case 'high': return Colors.orange;
      case 'medium': return Colors.yellow;
      case 'low': return Colors.greenAccent;
      default: return Colors.grey;
    }
  }
}