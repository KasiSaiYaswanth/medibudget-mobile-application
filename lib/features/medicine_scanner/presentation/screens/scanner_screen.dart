import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/config/router.dart';
import '../providers/medicine_provider.dart';

/// MediScan — Production-Grade AI Medicine Scanner
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with TickerProviderStateMixin {
  CameraController? _cameraController;
  late AnimationController _scanLineController;
  late AnimationController _pulseController;

  bool _isCameraInitialized = false;
  bool _isTorchOn = false;
  bool _isCapturing = false;
  ScannerMode _currentMode = ScannerMode.front;

  double _minZoom = 1.0;
  double _maxZoom = 1.0;
  double _currentZoom = 1.0;
  double _baseZoom = 1.0;

  @override
  void initState() {
    super.initState();
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();
    if (status.isDenied) {
      if (mounted) setState(() => _isCameraInitialized = false);
      return;
    }

    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _cameraController = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await _cameraController!.initialize();
      _minZoom = await _cameraController!.getMinZoomLevel();
      _maxZoom = await _cameraController!.getMaxZoomLevel();
      if (mounted) setState(() => _isCameraInitialized = true);
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  Future<void> _toggleTorch() async {
    if (_cameraController == null || !_isCameraInitialized) return;
    try {
      _isTorchOn = !_isTorchOn;
      await _cameraController!.setFlashMode(_isTorchOn ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Torch error: $e');
    }
  }

  void _handleScaleStart(ScaleStartDetails details) => _baseZoom = _currentZoom;

  Future<void> _handleScaleUpdate(ScaleUpdateDetails details) async {
    if (_cameraController == null || !_isCameraInitialized) return;
    double zoom = (_baseZoom * details.scale).clamp(_minZoom, _maxZoom);
    if (zoom != _currentZoom) {
      setState(() => _currentZoom = zoom);
      await _cameraController!.setZoomLevel(_currentZoom);
    }
  }

  Future<void> _captureAndScan() async {
    if (_cameraController == null || !_isCameraInitialized || _isCapturing) return;
    if (ref.read(medicineNotifierProvider).isLoading) return;

    setState(() => _isCapturing = true);
    try {
      final XFile image = await _cameraController!.takePicture();
      await _processScanResult(image);
    } catch (e) {
      debugPrint('Capture error: $e');
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    if (ref.read(medicineNotifierProvider).isLoading) return;
    try {
      final XFile? picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 95);
      if (picked != null) await _processScanResult(picked);
    } catch (e) {
      debugPrint('Gallery pick error: $e');
    }
  }

  Future<void> _processScanResult(XFile image) async {
    await ref.read(medicineNotifierProvider.notifier).processScan(image, mode: _currentMode);
    if (!mounted) return;
    final state = ref.read(medicineNotifierProvider);
    if (state.currentMedicine != null) {
      context.push(AppRoutes.medicineDetails);
    }
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _pulseController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final medicineState = ref.watch(medicineNotifierProvider);
    final isLoading = medicineState.isLoading;
    final statusMessage = medicineState.statusMessage;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Stack(
        children: [
          Positioned.fill(
            child: _isCameraInitialized
                ? GestureDetector(
                    onScaleStart: _handleScaleStart,
                    onScaleUpdate: _handleScaleUpdate,
                    child: CameraPreview(_cameraController!),
                  )
                : const _CameraLoadingView(),
          ),
          Positioned.fill(child: CustomPaint(painter: _ScanOverlayPainter())),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16, right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CircleIconButton(icon: Icons.arrow_back_ios_new_rounded, onTap: () => context.pop()),
                Image.asset('assets/images/logo_brand.png', height: 24, fit: BoxFit.contain),
                _CircleIconButton(
                  icon: _isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  onTap: _toggleTorch,
                  iconColor: _isTorchOn ? Colors.yellow : Colors.white,
                ),
              ],
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _GlassScannerFrame(
                  isLoading: isLoading,
                  scanLineController: _scanLineController,
                  pulseController: _pulseController,
                  corners: _buildCorners(),
                ),
                const SizedBox(height: 24),
                _StatusCard(isLoading: isLoading, statusMessage: statusMessage, currentMode: _currentMode),
              ],
            ),
          ),
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).padding.bottom + 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter, end: Alignment.topCenter,
                  colors: [isDark ? Colors.black : Colors.black87, Colors.transparent],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isCameraInitialized && _maxZoom > _minZoom)
                    _ZoomSlider(currentZoom: _currentZoom, minZoom: _minZoom, maxZoom: _maxZoom, onChanged: (val) async {
                      setState(() => _currentZoom = val);
                      await _cameraController!.setZoomLevel(val);
                    }),
                  _ModeSelector(currentMode: _currentMode, onModeChanged: (mode) => setState(() => _currentMode = mode)),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _ActionButton(icon: Icons.photo_library_rounded, label: 'Gallery', onTap: _pickFromGallery, isSecondary: true),
                      const SizedBox(width: 20),
                      _MainCaptureButton(isLoading: isLoading, isCapturing: _isCapturing, onTap: _captureAndScan),
                      const SizedBox(width: 20),
                      const SizedBox(width: 70),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const _MedicalWarning(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCorners() {
    const size = 28.0;
    const thickness = 3.5;
    const color = AppColors.primary;
    return [
      Positioned(top: 0, left: 0, child: _Corner(size: size, thickness: thickness, top: true, left: true, color: color)),
      Positioned(top: 0, right: 0, child: _Corner(size: size, thickness: thickness, top: true, left: false, color: color)),
      Positioned(bottom: 0, left: 0, child: _Corner(size: size, thickness: thickness, top: false, left: true, color: color)),
      Positioned(bottom: 0, right: 0, child: _Corner(size: size, thickness: thickness, top: false, left: false, color: color)),
    ];
  }
}

class _GlassScannerFrame extends StatelessWidget {
  final bool isLoading;
  final AnimationController scanLineController;
  final AnimationController pulseController;
  final List<Widget> corners;

  const _GlassScannerFrame({required this.isLoading, required this.scanLineController, required this.pulseController, required this.corners});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280, height: 280,
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(24)),
      child: Stack(
        children: [
          ...corners,
          if (!isLoading)
            AnimatedBuilder(
              animation: scanLineController,
              builder: (context, _) => Positioned(
                top: scanLineController.value * 260,
                left: 12, right: 12,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [AppColors.primary.withOpacity(0), AppColors.primary, AppColors.primary.withOpacity(0)]),
                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.6), blurRadius: 10, spreadRadius: 2)],
                  ),
                ),
              ),
            ),
          if (isLoading)
            AnimatedBuilder(
              animation: pulseController,
              builder: (_, __) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: AppColors.primary.withOpacity(0.05 + pulseController.value * 0.1),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final bool isLoading;
  final String? statusMessage;
  final ScannerMode currentMode;

  const _StatusCard({required this.isLoading, required this.statusMessage, required this.currentMode});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: Container(
        key: ValueKey(statusMessage ?? 'idle'),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading) ...[
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2.5)),
              const SizedBox(width: 14),
            ],
            Text(
              isLoading ? (statusMessage ?? 'Analyzing Medicine…') : currentMode == ScannerMode.barcode ? 'Scan Barcode or QR' : 'Capture Medicine Label',
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomSlider extends StatelessWidget {
  final double currentZoom;
  final double minZoom;
  final double maxZoom;
  final ValueChanged<double> onChanged;

  const _ZoomSlider({required this.currentZoom, required this.minZoom, required this.maxZoom, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      width: 280,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const Icon(Icons.zoom_out_rounded, color: Colors.white60, size: 18),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(trackHeight: 3, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7)),
              child: Slider(value: currentZoom, min: minZoom, max: maxZoom, activeColor: AppColors.primary, inactiveColor: Colors.white12, onChanged: onChanged),
            ),
          ),
          const Icon(Icons.zoom_in_rounded, color: Colors.white60, size: 18),
        ],
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  final ScannerMode currentMode;
  final ValueChanged<ScannerMode> onModeChanged;

  const _ModeSelector({required this.currentMode, required this.onModeChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withOpacity(0.05))),
      child: Row(
        children: [
          _ModeTab(label: 'Front', icon: Icons.label_important_outline_rounded, isSelected: currentMode == ScannerMode.front, onTap: () => onModeChanged(ScannerMode.front)),
          _ModeTab(label: 'Back', icon: Icons.info_outline_rounded, isSelected: currentMode == ScannerMode.back, onTap: () => onModeChanged(ScannerMode.back)),
          _ModeTab(label: 'Barcode', icon: Icons.qr_code_scanner_rounded, isSelected: currentMode == ScannerMode.barcode, onTap: () => onModeChanged(ScannerMode.barcode)),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeTab({required this.label, required this.icon, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10)] : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.white60, size: 16),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.white60, fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isSecondary;

  const _ActionButton({required this.icon, required this.label, required this.onTap, this.isSecondary = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58, height: 58,
            decoration: BoxDecoration(color: isSecondary ? Colors.white.withOpacity(0.1) : AppColors.primary, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.1))),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _MainCaptureButton extends StatelessWidget {
  final bool isLoading;
  final bool isCapturing;
  final VoidCallback onTap;

  const _MainCaptureButton({required this.isLoading, required this.isCapturing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool active = !isLoading && !isCapturing;
    return GestureDetector(
      onTap: active ? onTap : null,
      child: Container(
        width: 80, height: 80, padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(shape: BoxShape.circle, color: active ? Colors.white : Colors.white24, boxShadow: active ? [BoxShadow(color: Colors.white.withOpacity(0.5), blurRadius: 20)] : null),
          child: Center(
            child: isLoading
                ? const CircularProgressIndicator(color: AppColors.primary)
                : Icon(Icons.camera_alt_rounded, color: active ? Colors.black : Colors.white30, size: 32),
          ),
        ),
      ),
    );
  }
}

class _MedicalWarning extends StatelessWidget {
  const _MedicalWarning();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.withOpacity(0.2))),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 16),
          SizedBox(width: 12),
          Expanded(child: Text('AI-generated medicine information should not replace professional medical advice.', style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;
  const _CircleIconButton({required this.icon, required this.onTap, this.iconColor = Colors.white});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle, border: Border.all(color: Colors.white12)),
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }
}

class _CameraLoadingView extends StatelessWidget {
  const _CameraLoadingView();
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text('Initializing Vision Engine…', style: TextStyle(color: Colors.white54, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  final double size;
  final double thickness;
  final bool top;
  final bool left;
  final Color color;

  const _Corner({required this.size, required this.thickness, required this.top, required this.left, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        border: Border(
          top: top ? BorderSide(width: thickness, color: color) : BorderSide.none,
          bottom: !top ? BorderSide(width: thickness, color: color) : BorderSide.none,
          left: left ? BorderSide(width: thickness, color: color) : BorderSide.none,
          right: !left ? BorderSide(width: thickness, color: color) : BorderSide.none,
        ),
      ),
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black54;
    final rect = Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 280, height: 280);
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)), Path()..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(24)))),
      paint,
    );
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
