import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/models.dart';
import '../../../data/services/services.dart';
import '../providers/ar_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';
import '../widgets/ar_product_info_overlay.dart';

class ARViewerScreen extends StatefulWidget {
  final String productId;

  const ARViewerScreen({super.key, required this.productId});

  @override
  State<ARViewerScreen> createState() => _ARViewerScreenState();
}

class _ARViewerScreenState extends State<ARViewerScreen> {
  final GlobalKey _arViewKey = GlobalKey();
  final MockDataService _dataService = MockDataService();
  
  Product? _product;
  bool _showProductInfo = false;
  bool _isARMode = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  @override
  void dispose() {
    context.read<ARProvider>().endSession();
    super.dispose();
  }

  void _loadProduct() {
    _product = _dataService.getProductById(widget.productId);
    if (_product != null) {
      context.read<ARProvider>().setCurrentProduct(_product!);
      // Give WebView time to initialize
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Product not found';
      });
    }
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
      body: Stack(
        children: [
          // 3D Model Viewer with AR support
          RepaintBoundary(
            key: _arViewKey,
            child: _build3DModelViewer(),
          ),

          // Loading Overlay
          if (_isLoading)
            Container(
              color: const Color(0xFF1a1a2e),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppTheme.primaryColor),
                    SizedBox(height: 16),
                    Text(
                      'Loading 3D Model...',
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Please ensure you have internet connection',
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

          // Top Bar
          _buildTopBar(),

          // Product Info Overlay
          if (_showProductInfo)
            ARProductInfoOverlay(
              product: _product!,
              onClose: () => setState(() => _showProductInfo = false),
              onAddToCart: _addToCart,
              onAddToWishlist: _addToWishlist,
            ),

          // Bottom Controls
          _buildBottomControls(),
        ],
      ),
    );
  }

  Widget _build3DModelViewer() {
    // Use model_viewer_plus which has built-in AR via WebXR
    final modelUrl = _product!.arAssetUrl ?? 
        'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
    
    return Container(
      color: const Color(0xFF1a1a2e),
      child: ModelViewer(
        src: modelUrl,
        alt: _product!.name,
        ar: true,
        arModes: const ['scene-viewer', 'webxr', 'quick-look'],
        autoRotate: true,
        cameraControls: true,
        disableZoom: false,
        backgroundColor: const Color(0xFF1a1a2e),
        loading: Loading.eager,
        arScale: ArScale.auto,
        iosSrc: modelUrl,
        arPlacement: ArPlacement.floor,
        touchAction: TouchAction.panY,
        xrEnvironment: true,
        relatedCss: '''
          #ar-button {
            background: linear-gradient(135deg, #6366F1, #8B5CF6);
            border-radius: 24px;
            padding: 14px 24px;
            font-weight: bold;
            font-size: 16px;
            color: white;
            border: none;
            box-shadow: 0 4px 15px rgba(99, 102, 241, 0.4);
            position: absolute;
            bottom: 120px;
            left: 50%;
            transform: translateX(-50%);
          }
          #ar-button:active {
            background: linear-gradient(135deg, #4F46E5, #7C3AED);
          }
        ''',
        relatedJs: '''
          const modelViewer = document.querySelector('model-viewer');
          modelViewer.addEventListener('ar-status', (event) => {
            if (event.detail.status === 'session-started') {
              console.log('AR session started - scanning for surfaces');
            }
          });
        ''',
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
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_product!.has3DModel)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      margin: const EdgeInsets.only(right: 8),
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
                  Text(
                    _product!.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),

            // Info Button
            _buildCircularButton(
              icon: LucideIcons.info,
              onTap: () => setState(() => _showProductInfo = !_showProductInfo),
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
          color: backgroundColor ?? Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Instructions
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.hand,
                      color: Colors.white.withValues(alpha: 0.8),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Drag to rotate • Pinch to zoom • Tap AR button to scan surfaces and place in your space',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    icon: LucideIcons.camera,
                    label: 'Capture',
                    onTap: _captureSnapshot,
                  ),
                  _buildActionButton(
                    icon: LucideIcons.shoppingCart,
                    label: 'Add to Cart',
                    onTap: _addToCart,
                    isPrimary: true,
                  ),
                  _buildActionButton(
                    icon: LucideIcons.heart,
                    label: 'Wishlist',
                    onTap: _addToWishlist,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: isPrimary
              ? const LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                )
              : null,
          color: isPrimary ? null : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _captureSnapshot() async {
    try {
      // Capture the view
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
