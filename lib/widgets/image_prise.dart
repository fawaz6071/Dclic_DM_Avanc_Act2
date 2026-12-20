
// ignore_for_file: use_build_context_synchronously

import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:camera/camera.dart';

class ImagePrise extends StatefulWidget {
  const ImagePrise({
    super.key,
    required this.onPhotoSelectionnee,
  });

  // Transmet les données de la photo au widget parent
  final void Function(Uint8List image) onPhotoSelectionnee;

  @override
  State<ImagePrise> createState() => _ImagePriseState();
}

class _ImagePriseState extends State<ImagePrise> {
  CameraController? _controller;
  Uint8List? _photoSelectionnee;

  bool _chargement = false;

  // Ouvrir la webcam
  Future<void> _ouvrirCamera() async {
    setState(() => _chargement = true);

    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('Aucune caméra détectée.');
      }

      final camera = cameras.first;

      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _chargement = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _chargement = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible de prendre la photo : $e'),
        ),
      );
    }
  }

  // Capturer une photo
  Future<void> _prendrePhoto() async {
    if (_controller == null ||
        !_controller!.value.isInitialized) {
      return;
    }

    try {
      final XFile photo = await _controller!.takePicture();

      final bytes = await photo.readAsBytes();

      setState(() {
        _photoSelectionnee = bytes;
      });

      widget.onPhotoSelectionnee(bytes);

      await _controller!.dispose();
      _controller = null;

      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la capture : $e')),
      );
    }
  }

  // Reprendre une photo
  Future<void> _reprendrePhoto() async {
    setState(() {
      _photoSelectionnee = null;
    });

    await _ouvrirCamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Une photo a déjà été prise
    if (_photoSelectionnee != null) {
      return Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              _photoSelectionnee!,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),
          TextButton.icon(
            onPressed: _reprendrePhoto,
            icon: const Icon(Icons.refresh),
            label: const Text('Reprendre une photo'),
          ),
        ],
      );
    }

    // Chargement de la webcam
    if (_chargement) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Webcam ouverte : afficher la vidéo
    if (_controller != null &&
        _controller!.value.isInitialized) {
      return Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: CameraPreview(_controller!),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _prendrePhoto,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Capturer la photo'),
          ),
        ],
      );
    }

    // Webcam non encore ouverte
    return TextButton.icon(
      onPressed: _ouvrirCamera,
      icon: const Icon(Icons.camera_alt),
      label: const Text('Prendre une photo'),
    );
  }
}
