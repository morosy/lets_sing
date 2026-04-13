import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../../domain/enums/sung_source_type.dart';
import '../../../../domain/models/selected_score_image_model.dart';

class SungImportCameraPage extends StatefulWidget {
  const SungImportCameraPage({super.key});

  @override
  State<SungImportCameraPage> createState() => _SungImportCameraPageState();
}

class _SungImportCameraPageState extends State<SungImportCameraPage> {
  CameraController? _controller;
  List<CameraDescription> _cameras = const <CameraDescription>[];
  FlashMode _flashMode = FlashMode.off;
  XFile? _previewFile;
  bool _isInitializing = true;
  bool _isCapturing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeCamera(preferredDirection: CameraLensDirection.back);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CameraController? controller = _controller;
    final bool canSwitchCamera =
        _cameras.where((CameraDescription camera) {
          return camera.lensDirection == CameraLensDirection.front ||
              camera.lensDirection == CameraLensDirection.back;
        }).length >
        1;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    color: Colors.white,
                    icon: const Icon(Icons.close_rounded),
                  ),
                  Expanded(
                    child: Text(
                      '採点結果を撮影する',
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: ColoredBox(
                    color: const Color(0xFF111111),
                    child: _buildBody(controller),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (_previewFile == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _RoundControlButton(
                      icon: _flashMode == FlashMode.torch
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      onPressed: controller == null ? null : _toggleFlash,
                    ),
                    GestureDetector(
                      onTap: _isCapturing || controller == null
                          ? null
                          : _capture,
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: Center(
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: _isCapturing
                                ? const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                    _RoundControlButton(
                      icon: Icons.cameraswitch_outlined,
                      onPressed: canSwitchCamera ? _switchCamera : null,
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _retake,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('撮り直す'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _useCapturedImage,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('この画像を使う'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(CameraController? controller) {
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.error_outline, color: Colors.white, size: 52),
              const SizedBox(height: 14),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () {
                  _initializeCamera(
                    preferredDirection: CameraLensDirection.back,
                  );
                },
                child: const Text('再試行'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('キャンセル'),
              ),
            ],
          ),
        ),
      );
    }

    if (_previewFile != null) {
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.file(File(_previewFile!.path), fit: BoxFit.cover),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  '内容を確認して、この画像を使うか撮り直すかを選んでください。',
                  style: TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (_isInitializing ||
        controller == null ||
        !controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return CameraPreview(controller);
  }

  Future<void> _initializeCamera({
    required CameraLensDirection preferredDirection,
  }) async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
      _previewFile = null;
    });

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw StateError('カメラを利用できませんでした。');
      }

      final CameraDescription selectedCamera = _pickCamera(preferredDirection);
      final CameraController nextController = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _controller?.dispose();
      await nextController.initialize();
      await nextController.setFlashMode(_flashMode);

      if (!mounted) {
        await nextController.dispose();
        return;
      }

      setState(() {
        _controller = nextController;
        _isInitializing = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'カメラの起動に失敗しました。再試行してください。';
        _isInitializing = false;
      });
    }
  }

  CameraDescription _pickCamera(CameraLensDirection preferredDirection) {
    for (final CameraDescription camera in _cameras) {
      if (camera.lensDirection == preferredDirection) {
        return camera;
      }
    }
    return _cameras.first;
  }

  Future<void> _toggleFlash() async {
    final CameraController? controller = _controller;
    if (controller == null) {
      return;
    }

    final FlashMode nextMode = _flashMode == FlashMode.torch
        ? FlashMode.off
        : FlashMode.torch;
    await controller.setFlashMode(nextMode);
    if (!mounted) {
      return;
    }
    setState(() {
      _flashMode = nextMode;
    });
  }

  Future<void> _switchCamera() async {
    final CameraController? controller = _controller;
    if (controller == null) {
      return;
    }

    final CameraLensDirection currentDirection =
        controller.description.lensDirection;
    final CameraLensDirection nextDirection =
        currentDirection == CameraLensDirection.back
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    await _initializeCamera(preferredDirection: nextDirection);
  }

  Future<void> _capture() async {
    final CameraController? controller = _controller;
    if (controller == null || _isCapturing) {
      return;
    }

    setState(() {
      _isCapturing = true;
    });

    try {
      final XFile file = await controller.takePicture();
      if (!mounted) {
        return;
      }
      setState(() {
        _previewFile = file;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('撮影に失敗しました。もう一度お試しください。')));
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
        });
      }
    }
  }

  void _retake() {
    setState(() {
      _previewFile = null;
    });
  }

  void _useCapturedImage() {
    final XFile? previewFile = _previewFile;
    if (previewFile == null) {
      return;
    }

    Navigator.of(context).pop(
      SelectedScoreImageModel(
        imagePath: previewFile.path,
        sourceType: SungSourceType.camera,
        capturedAt: DateTime.now(),
      ),
    );
  }
}

class _RoundControlButton extends StatelessWidget {
  const _RoundControlButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0x33000000),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: onPressed,
        color: Colors.white,
        iconSize: 30,
        icon: Icon(icon),
      ),
    );
  }
}
