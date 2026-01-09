import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/models.dart';
import '../../../data/services/services.dart';
import '../../cart/providers/cart_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';

class VRShowroomScreen extends StatefulWidget {
  const VRShowroomScreen({super.key});

  @override
  State<VRShowroomScreen> createState() => _VRShowroomScreenState();
}

class _VRShowroomScreenState extends State<VRShowroomScreen>
    with SingleTickerProviderStateMixin {
  final MockDataService _dataService = MockDataService();
  late AnimationController _animationController;
  
  List<Product> _products = [];
  int _currentProductIndex = 0;
  bool _isLoading = true;
  double _rotationAngle = 0;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _animationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    _animationController.addListener(() {
      setState(() {
        _rotationAngle = _animationController.value * 360;
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _loadProducts() {
    setState(() {
      _products = _dataService.getARProducts(limit: 10);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: Stack(
        children: [
          // VR Environment Background
          _buildVREnvironment(),

          // Product Display
          if (!_isLoading && _products.isNotEmpty)
            _buildProductShowcase(),

          // Top Bar
          _buildTopBar(),

          // Bottom Navigation
          _buildBottomNavigation(),

          // Product Info Panel
          _buildProductInfoPanel(),
        ],
      ),
    );
  }

  Widget _buildVREnvironment() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.5,
          colors: [
            const Color(0xFF1A1A2E),
            const Color(0xFF0A0A1A),
          ],
        ),
      ),
      child: CustomPaint(
        size: Size.infinite,
        painter: _VRGridPainter(rotationAngle: _rotationAngle),
      ),
    );
  }

  Widget _buildProductShowcase() {
    final product = _products[_currentProductIndex];
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 3D Product Preview
          Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_rotationAngle * 0.01),
            alignment: Alignment.center,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Image.network(
                      product.imageUrl,
                      fit: BoxFit.cover,
                      width: 280,
                      height: 280,
                    ),
                    // Holographic overlay effect
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.cyan.withOpacity(0.1),
                            Colors.purple.withOpacity(0.1),
                          ],
                        ),
                      ),
                    ),
                    // AR/3D Badge
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: product.has3DModel
                              ? AppTheme.primaryColor
                              : AppTheme.accentColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              product.has3DModel
                                  ? LucideIcons.box
                                  : LucideIcons.image,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              product.has3DModel ? '3D' : 'AR',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Product Name
          Text(
            product.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 8),
          
          // Price
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: TextStyle(
              color: AppTheme.accentColor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _buildGlassButton(
              icon: LucideIcons.arrowLeft,
              onTap: () => Navigator.pop(context),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.glasses,
                    color: AppTheme.accentColor,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'VR Showroom',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            _buildGlassButton(
              icon: LucideIcons.settings,
              onTap: () => _showSettingsDialog(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildBottomNavigation() {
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
              Colors.black.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Product Carousel Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _products.length,
                  (index) => GestureDetector(
                    onTap: () => setState(() => _currentProductIndex = index),
                    child: Container(
                      width: _currentProductIndex == index ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: _currentProductIndex == index
                            ? AppTheme.accentColor
                            : Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Navigation Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavButton(
                    icon: LucideIcons.chevronLeft,
                    onTap: _previousProduct,
                  ),
                  _buildActionButton(
                    icon: LucideIcons.view,
                    label: 'View in AR',
                    onTap: () => _openARViewer(),
                    isPrimary: true,
                  ),
                  _buildNavButton(
                    icon: LucideIcons.chevronRight,
                    onTap: _nextProduct,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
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
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          gradient: isPrimary
              ? LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                )
              : null,
          color: isPrimary ? null : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(30),
          border: isPrimary
              ? null
              : Border.all(color: Colors.white.withOpacity(0.2)),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductInfoPanel() {
    if (_products.isEmpty) return const SizedBox.shrink();
    
    final product = _products[_currentProductIndex];
    
    return Positioned(
      right: 16,
      top: MediaQuery.of(context).size.height * 0.3,
      child: Container(
        width: 60,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildInfoButton(
              icon: LucideIcons.heart,
              onTap: () {
                context.read<WishlistProvider>().toggleWishlist(product);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${product.name} added to wishlist'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildInfoButton(
              icon: LucideIcons.shoppingCart,
              onTap: () {
                context.read<CartProvider>().addToCart(product);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${product.name} added to cart'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildInfoButton(
              icon: LucideIcons.info,
              onTap: () => Navigator.pushNamed(context, '/product/${product.id}'),
            ),
            const SizedBox(height: 12),
            _buildInfoButton(
              icon: LucideIcons.share2,
              onTap: () {
                // Share product
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  void _previousProduct() {
    setState(() {
      _currentProductIndex = (_currentProductIndex - 1 + _products.length) % _products.length;
    });
  }

  void _nextProduct() {
    setState(() {
      _currentProductIndex = (_currentProductIndex + 1) % _products.length;
    });
  }

  void _openARViewer() {
    if (_products.isNotEmpty) {
      Navigator.pushNamed(
        context,
        '/ar-viewer/${_products[_currentProductIndex].id}',
      );
    }
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text(
          'VR Settings',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSettingTile(
              icon: LucideIcons.rotateCw,
              title: 'Auto Rotate',
              trailing: Switch(
                value: _animationController.isAnimating,
                onChanged: (value) {
                  setState(() {
                    if (value) {
                      _animationController.repeat();
                    } else {
                      _animationController.stop();
                    }
                  });
                },
              ),
            ),
            _buildSettingTile(
              icon: LucideIcons.sun,
              title: 'Lighting',
              trailing: const Icon(
                LucideIcons.chevronRight,
                color: Colors.white54,
              ),
            ),
            _buildSettingTile(
              icon: LucideIcons.palette,
              title: 'Environment',
              trailing: const Icon(
                LucideIcons.chevronRight,
                color: Colors.white54,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required Widget trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      trailing: trailing,
      contentPadding: EdgeInsets.zero,
    );
  }
}

class _VRGridPainter extends CustomPainter {
  final double rotationAngle;

  _VRGridPainter({required this.rotationAngle});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.cyan.withOpacity(0.1)
      ..strokeWidth = 1;

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // Draw perspective grid
    const gridSize = 50.0;
    const gridCount = 20;

    for (int i = -gridCount; i <= gridCount; i++) {
      final offset = i * gridSize;
      
      // Horizontal lines with perspective
      final y1 = centerY + offset * 0.5;
      final y2 = centerY + offset * 0.5;
      
      if (y1 > 0 && y1 < size.height) {
        canvas.drawLine(
          Offset(0, y1),
          Offset(size.width, y2),
          paint..color = Colors.cyan.withOpacity(0.05 + (1 - (offset.abs() / (gridCount * gridSize))) * 0.1),
        );
      }
    }

    // Draw radial lines from center
    for (int i = 0; i < 36; i++) {
      final angle = (i * 10 + rotationAngle) * 3.14159 / 180;
      final endX = centerX + size.width * 0.8 * (angle.abs() % 1);
      final endY = centerY + size.height * 0.8 * (angle.abs() % 1);
      
      canvas.drawLine(
        Offset(centerX, centerY),
        Offset(
          centerX + 500 * (i % 2 == 0 ? 1 : -1) * (i / 36),
          size.height,
        ),
        paint..color = Colors.purple.withOpacity(0.03),
      );
    }

    // Draw center glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.cyan.withOpacity(0.2),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(centerX, centerY),
        radius: 200,
      ));

    canvas.drawCircle(Offset(centerX, centerY), 200, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _VRGridPainter oldDelegate) {
    return oldDelegate.rotationAngle != rotationAngle;
  }
}
