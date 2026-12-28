import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/plant_service.dart';

class PlantCameraScreen extends StatefulWidget {
  final String plantId;
  final String cropName;
  final String? observationDate;

  const PlantCameraScreen({
    super.key,
    required this.plantId,
    required this.cropName,
    this.observationDate,
  });

  @override
  State<PlantCameraScreen> createState() => _PlantCameraScreenState();
}

class _PlantCameraScreenState extends State<PlantCameraScreen> {
  CameraController? _controller;
  bool _isInitializing = true;
  String? _cameraError;
  XFile? _capturedFile;
  bool _isUploading = false;
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    setState(() {
      _isInitializing = true;
      _cameraError = null;
    });
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _cameraError = 'No camera found on this device.';
          _isInitializing = false;
        });
        return;
      }
      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        backCamera,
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
        _isInitializing = false;
      });
    } on CameraException catch (e) {
      if (mounted) {
        setState(() {
          _cameraError = e.code == 'CameraAccessDenied'
              ? 'Camera permission denied. Please allow camera access in settings.'
              : 'Camera error: ${e.description ?? e.code}';
          _isInitializing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cameraError = 'Unable to open camera: $e';
          _isInitializing = false;
        });
      }
    }
  }

  Future<void> _capturePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    try {
      final file = await _controller!.takePicture();
      if (mounted) {
        setState(() => _capturedFile = file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Capture failed: $e')),
        );
      }
    }
  }

  Future<void> _uploadPhoto() async {
    if (_capturedFile == null) return;
    setState(() => _isUploading = true);
    try {
      final obs = await PlantService.uploadObservation(
        plantId: widget.plantId,
        filePath: _capturedFile!.path,
        observationDate: widget.observationDate,
        notes: _notesController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photograph uploaded successfully!'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
      Navigator.pop(context, obs);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('Capture ${widget.cropName}'),
      ),
      body: _isInitializing
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : _cameraError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.no_photography, size: 52, color: Colors.redAccent),
                        const SizedBox(height: 12),
                        Text(
                          _cameraError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _initCamera,
                          child: const Text('Retry Camera'),
                        ),
                      ],
                    ),
                  ),
                )
              : _capturedFile != null
                  ? Column(
                      children: [
                        Expanded(
                          child: Image.file(
                            File(_capturedFile!.path),
                            fit: BoxFit.contain,
                            width: double.infinity,
                          ),
                        ),
                        Container(
                          color: Colors.grey.shade900,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              TextField(
                                controller: _notesController,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  hintText: 'Optional farmer notes...',
                                  hintStyle: TextStyle(color: Colors.grey.shade400),
                                  filled: true,
                                  fillColor: Colors.grey.shade800,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (_isUploading)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  child: LinearProgressIndicator(color: AppColors.primaryGreen),
                                ),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _isUploading
                                          ? null
                                          : () => setState(() => _capturedFile = null),
                                      icon: const Icon(Icons.refresh, color: Colors.white),
                                      label: const Text('Retake', style: TextStyle(color: Colors.white)),
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(color: Colors.white54),
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: _isUploading ? null : _uploadPhoto,
                                      icon: const Icon(Icons.cloud_upload),
                                      label: const Text('Confirm & Upload'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryGreen,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        Center(child: CameraPreview(_controller!)),
                        Positioned(
                          bottom: 32,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: FloatingActionButton.large(
                              backgroundColor: AppColors.primaryGreen,
                              onPressed: _capturePhoto,
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 32),
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
}
