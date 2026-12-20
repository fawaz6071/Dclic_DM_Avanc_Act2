
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/endroits_provider.dart';
import '../widgets/image_prise.dart';
import '../widgets/localisation_prise.dart';

class AjoutEndroit extends ConsumerStatefulWidget {
  const AjoutEndroit({super.key});

  @override
  ConsumerState<AjoutEndroit> createState() => _AjoutEndroitState();
}

class _AjoutEndroitState extends ConsumerState<AjoutEndroit> {
  Uint8List? _imageSelectionnee;

  double? _latitude;
  double? _longitude;

  String? _nomEndroit;
  String? _adresse;

  // Récupérer la photo
  void _surPhotoSelectionnee(Uint8List image) {
    setState(() {
      _imageSelectionnee = image;
    });
  }

  // Récupérer les informations du lieu
  void _surLocalisationSelectionnee(
  double lat,
  double lng,
  String adresse,
) {
  setState(() {
    _latitude = lat;
    _longitude = lng;
    _adresse = adresse;
    _nomEndroit = adresse;
  });
}

  // Enregistrer l'endroit
  void _enregistrerEndroit() {
    if (_imageSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez prendre une photo.'),
        ),
      );
      return;
    }

    if (_latitude == null || _longitude == null ||
        _nomEndroit == null || _nomEndroit!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez identifier la localisation de l’endroit.'),
        ),
      );
      return;
    }

    ref.read(endroitsProvider.notifier).ajouterEndroit(
      nom: _nomEndroit!,
      image: _imageSelectionnee!,
      latitude: _latitude,
      longitude: _longitude,
      adresse: _adresse,
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajout d'un nouvel endroit"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Photo',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ImagePrise(
              onPhotoSelectionnee: _surPhotoSelectionnee,
            ),

            const SizedBox(height: 20),

            const Text(
              'Localisation automatique',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            LocalisationPrise(
              onLocalisationSelectionnee:
                  _surLocalisationSelectionnee,
            ),

            if (_nomEndroit != null) ...[
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.place, color: Colors.green),
                title: Text(
                  _nomEndroit!,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(_adresse ?? ''),
              ),
            ],

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _enregistrerEndroit,
              icon: const Icon(Icons.save),
              label: const Text("Enregistrer l'endroit"),
            ),
          ],
        ),
      ),
    );
  }
}
