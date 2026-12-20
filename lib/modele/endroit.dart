
import 'dart:typed_data';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class Endroit {
  Endroit({
    required this.nom,
    required this.image,
    this.latitude,
    this.longitude,
    this.adresse,
  }) : id = uuid.v4();

  final String id;
  final String nom;
  final Uint8List image;
  final double? latitude;
  final double? longitude;
  final String? adresse;

  bool get aLocalisation => latitude != null && longitude != null;
}
