import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/image_preprocessor.dart';
import '../bloc/scanner_bloc.dart';
import '../bloc/scanner_event.dart';
import '../bloc/scanner_state.dart';
import '../widgets/scanner_overlay.dart';

class ScannerScreen extends StatefulWidget {
  final DocumentType documentType;

  const ScannerScreen({super.key, required this.documentType});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  late AnimationController _animationController;
  late Animation<double> _scanLineAnimation;
  bool _isCameraInitialized = false;
  bool _isFlashOn = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _initCamera();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _scanLineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint("Camera Error: $e");
    }
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null) return;
    try {
      _isFlashOn = !_isFlashOn;
      await _cameraController!.setFlashMode(
        _isFlashOn ? FlashMode.torch : FlashMode.off,
      );
      setState(() {});
    } catch (e) {
      debugPrint("Flash Error: $e");
    }
  }

  Future<void> _takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    
    try {
      final image = await _cameraController!.takePicture();
      _processImage(File(image.path));
    } catch (e) {
      debugPrint("Take Picture Error: $e");
    }
  }

  Future<void> _pickGalleryImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _processImage(File(pickedFile.path));
    }
  }

  void _processImage(File file) {
    if (mounted) {
      context.read<ScannerBloc>().add(ScanDocumentEvent(file, widget.documentType));
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<ScannerBloc, ScannerState>(
        listener: (context, state) {
          if (state is ScannerCardSuccess || state is ScannerPassbookSuccess) {
            context.replace('/result', extra: state);
          } else if (state is ScannerFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: AppColors.error),
            );
            context.read<ScannerBloc>().add(ResetScannerEvent());
          }
        },
        builder: (context, state) {
          if (state is ScannerLoading) {
            return _buildLoadingState(state.message);
          }
          return _buildScannerUI();
        },
      ),
    );
  }

  Widget _buildLoadingState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 24),
          Text(message, style: AppTextStyles.bodyLarge),
        ],
      ),
    );
  }

  Widget _buildScannerUI() {
    if (!_isCameraInitialized || _cameraController == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    final size = MediaQuery.of(context).size;
    
    // Calculate aspect ratio for card vs passbook
    final double overlayWidth = size.width * 0.85;
    final double overlayHeight = widget.documentType == DocumentType.card 
        ? overlayWidth * 0.63 // Credit card aspect ratio
        : overlayWidth * 1.4; // Passbook aspect ratio
        
    final Rect scanWindow = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: overlayWidth,
      height: overlayHeight,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera Preview
        CameraPreview(_cameraController!),
        
        // Dark Overlay with Cutout
        CustomPaint(
          painter: ScannerOverlayPainter(scanWindow: scanWindow),
        ),

        // Animated Scan Line
        AnimatedBuilder(
          animation: _scanLineAnimation,
          builder: (context, child) {
            final lineY = scanWindow.top + (scanWindow.height * _scanLineAnimation.value);
            return Positioned(
              top: lineY,
              left: scanWindow.left,
              right: size.width - scanWindow.right,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: 2),
                  ],
                ),
              ),
            );
          },
        ),

        // Top Controls
        Positioned(
          top: 60,
          left: 20,
          right: 20,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 32),
                onPressed: () => context.go('/'),
              ),
              IconButton(
                icon: Icon(
                  _isFlashOn ? Icons.flash_on : Icons.flash_off,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: _toggleFlash,
              ),
            ],
          ),
        ),
        
        // Guidance Text
        Positioned(
          top: scanWindow.top - 50,
          left: 0,
          right: 0,
          child: Text(
            widget.documentType == DocumentType.card ? 'Align Card within frame' : 'Align Passbook within frame',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),

        // Bottom Controls
        Positioned(
          bottom: 50,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.photo_library, color: Colors.white, size: 32),
                onPressed: _pickGalleryImage,
              ),
              GestureDetector(
                onTap: _takePicture,
                child: Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: Center(
                    child: Container(
                      height: 60,
                      width: 60,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 48), // Balance spacing
            ],
          ),
        ),
      ],
    );
  }
}
