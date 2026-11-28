import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_colors.dart';
import '../../controllers/navigation_controller.dart';
import '../../models/campus_location.dart';

class ArCameraGuidanceScreen extends StatefulWidget {
  final CampusLocation location;

  const ArCameraGuidanceScreen({super.key, required this.location});

  @override
  State<ArCameraGuidanceScreen> createState() => _ArCameraGuidanceScreenState();
}

class _ArCameraGuidanceScreenState extends State<ArCameraGuidanceScreen> {
  final NavigationController controller = Get.find<NavigationController>();
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isSimulatedCamera = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(
          cameras.first,
          ResolutionPreset.medium,
          enableAudio: false,
        );
        await _cameraController!.initialize();
        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });
        }
      } else {
        setState(() => _isSimulatedCamera = true);
      }
    } catch (e) {
      debugPrint('Camera initialization error (using simulation mode): $e');
      setState(() => _isSimulatedCamera = true);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  double _getArrowRotation(int stepIndex, int totalSteps) {
    if (stepIndex == totalSteps - 1) return 0; // Final arrival
    switch (stepIndex % 4) {
      case 0:
        return 0; // Straight (0 rads)
      case 1:
        return 1.2; // Turn Right (~70 deg)
      case 2:
        return 0; // Straight
      case 3:
        return -1.2; // Turn Left (~-70 deg)
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = controller.routeSteps;
    final currentStepIdx = controller.currentStepIndex.value;
    final currentInstruction = steps.isNotEmpty && currentStepIdx < steps.length
        ? steps[currentStepIdx].instruction
        : 'Proceed towards ${widget.location.name}';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Camera View or Simulation Feed
          if (_isCameraInitialized && _cameraController != null)
            CameraPreview(_cameraController!)
          else
            _buildSimulatedCameraFeed(),

          // Dark Gradient Overlay for Legibility
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black87,
                  Colors.transparent,
                  Colors.transparent,
                  Colors.black87,
                ],
                stops: [0.0, 0.25, 0.7, 1.0],
              ),
            ),
          ),

          // 2. Top Header Bar
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Get.back(),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.headerDeepNavy.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.videocam_outlined, color: AppColors.secondary, size: 18),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'AR Camera View: ${widget.location.name}',
                                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.explore_outlined, color: Colors.amber, size: 16),
                          SizedBox(width: 4),
                          Text('NW 32°', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. Center AR Directional Arrow & Overlay
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Instruction Banner Floating
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.secondary, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.secondary.withValues(alpha: 0.3),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.directions, color: AppColors.secondary, size: 24),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          currentInstruction,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.2, end: 0),

                const SizedBox(height: 36),

                // Rotating AR Arrow Overlay
                Transform.rotate(
                  angle: _getArrowRotation(currentStepIdx, steps.length),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer Pulse Circle
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.5), width: 2),
                        ),
                      ).animate(onPlay: (c) => c.repeat()).scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2)).fadeOut(),

                      // Arrow Badge
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.secondary.withValues(alpha: 0.5),
                              blurRadius: 20,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.navigation,
                          color: Colors.white,
                          size: 52,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Distance Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.straighten, color: Colors.white70, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        currentStepIdx == steps.length - 1 ? 'Arriving' : '${(steps.length - currentStepIdx) * 15}m remaining',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 4. Bottom Controls & Step Navigation
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Step Progress Card
                    Card(
                      color: AppColors.surface.withValues(alpha: 0.95),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Step ${currentStepIdx + 1} of ${steps.isEmpty ? 1 : steps.length}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.softGreen,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'AR Guidance Active',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.secondary),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: steps.isEmpty ? 1.0 : (currentStepIdx + 1) / steps.length,
                              backgroundColor: AppColors.border,
                              color: AppColors.secondary,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.black87,
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white30),
                              minimumSize: const Size(0, 48),
                            ),
                            onPressed: currentStepIdx > 0 ? () => setState(() => controller.previousStep()) : null,
                            icon: const Icon(Icons.arrow_back, size: 18),
                            label: const Text('Prev Step'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.secondary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 48),
                            ),
                            onPressed: currentStepIdx < steps.length - 1 ? () => setState(() => controller.nextStep()) : () => Get.back(),
                            icon: Icon(currentStepIdx == steps.length - 1 ? Icons.check_circle : Icons.arrow_forward, size: 18),
                            label: Text(currentStepIdx == steps.length - 1 ? 'Finish' : 'Next Step'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimulatedCameraFeed() {
    return Container(
      color: const Color(0xFF121E28),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Grid lines to simulate camera spatial view
          CustomPaint(
            painter: _CameraGridPainter(),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.camera_enhance_outlined,
                  size: 64,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                const SizedBox(height: 12),
                if (_isSimulatedCamera)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Live Camera Overlay Mode',
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.0;

    const step = 60.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
