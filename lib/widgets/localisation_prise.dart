import 'dart:js_interop';

import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// Fonction JavaScript déclarée dans index.html.
@JS('reverseGeocode')
external JSPromise<JSString> reverseGeocode(
  double latitude,
  double longitude,
);

class LocalisationPrise extends StatefulWidget {
  const LocalisationPrise({
    super.key,
    required this.onLocalisationSelectionnee,
  });

  final void Function(double lat, double lng, String adresse)
      onLocalisationSelectionnee;

  @override
  State<LocalisationPrise> createState() =>
      _LocalisationPriseState();
}

class _LocalisationPriseState extends State<LocalisationPrise> {
  double? _latitude;
  double? _longitude;
  String? _adresse;
  bool _chargement = false;

  Future<void> _obtenirLocalisation() async {
    setState(() => _chargement = true);
    debugPrint("1. Recherche de la position GPS...");
    try {
      final serviceActif =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceActif) {
        throw Exception("La localisation est désactivée.");
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception("Permission de localisation refusée.");
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      debugPrint("2. Position GPS récupérée !");
      final latitude = position.latitude;
      final longitude = position.longitude;
      debugPrint("3. Recherche de l'adresse Google...");
      // Transformer les coordonnées en adresse lisible.
      final adresse = (await reverseGeocode(
  latitude,
  longitude,
).toDart.timeout(
  const Duration(seconds: 15),
)).toDart;

      if (!mounted) return;

      setState(() {
        _latitude = latitude;
        _longitude = longitude;
        _adresse = adresse;
      });
      
      debugPrint("3. Adresse récupérée : $adresse");

      widget.onLocalisationSelectionnee(
        latitude,
        longitude,
        adresse,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur de localisation : $e"),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_latitude != null && _longitude != null) {
      return Column(
        children: [
          SizedBox(
            height: 150,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(_latitude!, _longitude!),
                zoom: 15,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId('endroit'),
                  position: LatLng(_latitude!, _longitude!),
                ),
              },
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _adresse ?? '',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );
    }

    return TextButton.icon(
      onPressed: _obtenirLocalisation,
      icon: const Icon(Icons.location_on),
      label: const Text('Obtenir ma localisation'),
    );
  }
}