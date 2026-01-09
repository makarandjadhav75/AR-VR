import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/models.dart';
import '../../../data/services/services.dart';
import '../providers/ar_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';
import '../widgets/ar_controls.dart';
import '../widgets/ar_product_info_overlay.dart';

class ARViewerScreen extends StatefulWidget {
  final String productId;

  const ARViewerScreen({super.key, required this.productId});

  @override
  State<ARViewerScreen> createState() => _ARViewerScreenState();
}

class _ARViewerScreenState extends State<ARViewerScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey _arViewKey = GlobalKey();
  final MockDataService _dataService = MockDataService();
  
  Product? _product;
  bool _isPlacementMode = true;
  bool _showControls = true;
  bool _showProductInfo = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _loadProduct();
    _initializeAR();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    context.read<ARProvider>().endSession();
    super.dispose();
  }

  void _loadProduct() {
    _product = _dataService.getProductById(widget.productId);
    if (_product != null) {
      context.read<ARProvider>().setCurrentProduct(_product!);
    }
  }

  Future<void> _initializeAR() async {
    await context.read<ARProvider>().initializeSession();
  }

  @override
  Widget build(BuildContext context) {
    if (_product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('AR View')),
        body: const Center(child: Text('Product not found')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Consumer<ARProvider>(
        builder: (context, arProvider, _) {
          return Stack(
            children: [
              // AR View / Camera Preview Placeholder
              RepaintBoundary(
                key: _arViewKey,
                child: _buildARView(arProvider),
              ),

              // Top Bar
              _buildTopBar(),

              // Plane Detection Indicator
              if (arProvider.isReady && _isPlacementMode)
                _buildPlaneDetectionIndicator(arProvider),

              // Product Info Overlay
              if (_showProductInfo)
                ARProductInfoOverlay(
                  product: _product!,
                  onClose: () => setState(() => _showProductInfo = false),
                  onAddToCart: _addToCart,
                  onAddToWishlist: _addToWishlist,
                ),

              // Bottom Controls
              if (_showControls)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: ARControls(
                      product: _product!,
                      isPlacementMode: _isPlacementMode,
                      onPlaceProduct: _placeProduct,
                      onCapture: _captureSnapshot,
                      onToggleInfo: () => setState(() => _showProductInfo = !_showProductInfo),
                      onReset: _resetScene,
                    ),
                  ),
                ),

              // Instructions Overlay
              if (arProvider.isReady && _isPlacementMode && arProvider.placedAnchors.isEmpty)
                _buildInstructionsOverlay(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildARView(ARProvider arProvider) {
    // This is a placeholder for the actual AR view
    // In production, this would be replaced with ar_flutter_plugin's ARView
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.grey[900]!,
            Colors.grey[800]!,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Simulated camera view with grid
          CustomPaint(
            size: Size.infinite,
            painter: _ARGridPainter(),
          ),

          // Placed products visualization
          if (arProvider.placedAnchors.isNotEmpty)
            Center(
              child: _buildPlacedProductPreview(arProvider),
            ),

          // Session state indicator
          if (arProvider.sessionState == ARSessionState.initializing)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'Initializing AR...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlacedProductPreview(ARProvider arProvider) {
    final anchor = arProvider.selectedAnchor ?? arProvider.placedAnchors.last;
    
    return Transform.scale(
      scale: anchor.scale,
      child: Transform.rotate(
        angle: anchor.rotation * 3.14159 / 180,
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Image.network(
                  _product!.imageUrl,
                  fit: BoxFit.cover,
                  width: 200,
                  height: 200,
                ),
                if (_product!.has3DModel)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '3D',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Back Button
            _buildCircularButton(
              icon: LucideIcons.arrowLeft,
              onTap: () => Navigator.pop(context),
            ),
            const Spacer(),

            // Product Name
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _product!.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Spacer(),

            // Toggle Controls
            _buildCircularButton(
              icon: _showControls ? LucideIcons.eyeOff : LucideIcons.eye,
              onTap: () => setState(() => _showControls = !_showControls),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircularButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? backgroundColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.black.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildPlaneDetectionIndicator(ARProvider arProvider) {
    final hasPlanes = arProvider.detectedPlanes.isNotEmpty;
    
    return Positioned(
      top: 100,
      left: 0,
      right: 0,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: hasPlanes
                ? AppTheme.successColor.withOpacity(0.8)
                : Colors.orange.withOpacity(0.8),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasPlanes ? LucideIcons.checkCircle : LucideIcons.scan,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                hasPlanes ? 'Surface detected' : 'Scanning for surfaces...',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionsOverlay() {
    return Positioned(
      left: 40,
      right: 40,
      bottom: 200,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              LucideIcons.move3d,
              color: Colors.white,
              size: 40,
            ),
            const SizedBox(height: 12),
            const Text(
              'Point your camera at a flat surface',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Move slowly to help detect ${_product!.has3DModel ? "floor or table" : "wall"} surfaces',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _placeProduct() {
    final arProvider = context.read<ARProvider>();
    
    // Simulate placing product at center
    arProvider.placeProduct(Matrix4.identity());
    
    setState(() {
      _isPlacementMode = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Product placed! Use gestures to adjust.'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _captureSnapshot() async {
    try {
      // Request storage permission
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Storage permission required to save snapshots'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      // Capture the AR view
      final boundary = _arViewKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      // Save to temporary directory
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${tempDir.path}/ar_snapshot_$timestamp.png';
      final file = File(filePath);
      await file.writeAsBytes(byteData.buffer.asUint8List());

      // Save snapshot record
      final arProvider = context.read<ARProvider>();
      await arProvider.captureSnapshot(filePath);

      if (mounted) {
        _showSnapshotDialog(filePath);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to capture snapshot: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showSnapshotDialog(String filePath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Snapshot Saved!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(filePath),
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            const Text('What would you like to do?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Share.shareXFiles(
                [XFile(filePath)],
                text: 'Check out this ${_product!.name} in AR!',
              );
            },
            icon: const Icon(LucideIcons.share2, size: 18),
            label: const Text('Share'),
          ),
        ],
      ),
    );
  }

  void _resetScene() {
    final arProvider = context.read<ARProvider>();
    arProvider.clearAllAnchors();
    arProvider.resetTransform();
    
    setState(() {
      _isPlacementMode = true;
    });
  }

  void _addToCart() {
    if (_product == null) return;
    context.read<CartProvider>().addToCart(_product!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_product!.name} added to cart'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'View Cart',
          onPressed: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/cart');
          },
        ),
      ),
    );
  }

  void _addToWishlist() {
    if (_product == null) return;
    context.read<WishlistProvider>().toggleWishlist(_product!);
    final isInWishlist = context.read<WishlistProvider>().isInWishlist(_product!.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isInWishlist
              ? '${_product!.name} added to wishlist'
              : '${_product!.name} removed from wishlist',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _ARGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 1;

    const spacing = 50.0;

    // Draw vertical lines
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Draw horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw center crosshair
    final centerPaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.5)
      ..strokeWidth = 2;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    const crosshairSize = 30.0;

    canvas.drawLine(
      Offset(centerX - crosshairSize, centerY),
      Offset(centerX + crosshairSize, centerY),
      centerPaint,
    );
    canvas.drawLine(
      Offset(centerX, centerY - crosshairSize),
      Offset(centerX, centerY + crosshairSize),
      centerPaint,
    );

    // Draw center circle
    canvas.drawCircle(
      Offset(centerX, centerY),
      8,
      centerPaint..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
