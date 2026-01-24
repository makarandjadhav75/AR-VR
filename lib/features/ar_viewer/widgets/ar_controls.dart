import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/models.dart';
import '../providers/ar_provider.dart';

class ARControls extends StatelessWidget {
  final Product product;
  final bool isPlacementMode;
  final VoidCallback onPlaceProduct;
  final VoidCallback onCapture;
  final VoidCallback onToggleInfo;
  final VoidCallback onReset;

  const ARControls({
    super.key,
    required this.product,
    required this.isPlacementMode,
    required this.onPlaceProduct,
    required this.onCapture,
    required this.onToggleInfo,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
            // Transform Controls (when product is placed)
            if (!isPlacementMode) ...[
              _buildTransformControls(context),
              const SizedBox(height: 20),
            ],

            // Main Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Info Button
                _buildActionButton(
                  icon: LucideIcons.info,
                  label: 'Info',
                  onTap: onToggleInfo,
                ),

                // Place/Capture Button
                _buildMainActionButton(
                  context,
                  isPlacementMode: isPlacementMode,
                  onPlace: onPlaceProduct,
                  onCapture: onCapture,
                ),

                // Reset Button
                _buildActionButton(
                  icon: LucideIcons.rotateCcw,
                  label: 'Reset',
                  onTap: onReset,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransformControls(BuildContext context) {
    return Consumer<ARProvider>(
      builder: (context, arProvider, _) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              // Scale Control
              Row(
                children: [
                  const Icon(LucideIcons.maximize2,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 12),
                  const Text(
                    'Scale',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppTheme.primaryColor,
                        inactiveTrackColor: Colors.white.withOpacity(0.3),
                        thumbColor: AppTheme.primaryColor,
                        overlayColor: AppTheme.primaryColor.withOpacity(0.2),
                      ),
                      child: Slider(
                        value: arProvider.currentScale,
                        min: 0.1,
                        max: 3.0,
                        onChanged: (value) => arProvider.updateScale(value),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 45,
                    child: Text(
                      '${(arProvider.currentScale * 100).toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Rotation Control
              Row(
                children: [
                  const Icon(LucideIcons.rotateCw,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 12),
                  const Text(
                    'Rotate',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppTheme.accentColor,
                        inactiveTrackColor: Colors.white.withOpacity(0.3),
                        thumbColor: AppTheme.accentColor,
                        overlayColor: AppTheme.accentColor.withOpacity(0.2),
                      ),
                      child: Slider(
                        value: arProvider.currentRotation,
                        min: 0,
                        max: 360,
                        onChanged: (value) => arProvider.updateRotation(value),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 45,
                    child: Text(
                      '${arProvider.currentRotation.toInt()}°',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Quick Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildQuickAction(
                    icon: LucideIcons.flipHorizontal,
                    label: 'Flip',
                    onTap: () => arProvider
                        .updateRotation(arProvider.currentRotation + 180),
                  ),
                  const SizedBox(width: 16),
                  _buildQuickAction(
                    icon: LucideIcons.refreshCw,
                    label: 'Reset',
                    onTap: () => arProvider.resetTransform(),
                  ),
                  const SizedBox(width: 16),
                  _buildQuickAction(
                    icon: LucideIcons.move,
                    label: 'Move',
                    onTap: () {
                      // Enable move mode
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainActionButton(
    BuildContext context, {
    required bool isPlacementMode,
    required VoidCallback onPlace,
    required VoidCallback onCapture,
  }) {
    return GestureDetector(
      onTap: isPlacementMode ? onPlace : onCapture,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isPlacementMode
                ? [AppTheme.primaryColor, AppTheme.secondaryColor]
                : [AppTheme.accentColor, AppTheme.primaryColor],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isPlacementMode
                      ? AppTheme.primaryColor
                      : AppTheme.accentColor)
                  .withOpacity(0.4),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          isPlacementMode ? LucideIcons.plus : LucideIcons.camera,
          color: Colors.white,
          size: 32,
        ),
      ),
    );
  }
}

class ARPlaneTypeSelector extends StatelessWidget {
  final PlaneType selectedType;
  final ValueChanged<PlaneType> onTypeChanged;

  const ARPlaneTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTypeButton(
            icon: LucideIcons.alignHorizontalDistributeCenter,
            label: 'Floor',
            type: PlaneType.horizontal,
          ),
          const SizedBox(width: 8),
          _buildTypeButton(
            icon: LucideIcons.alignVerticalDistributeCenter,
            label: 'Wall',
            type: PlaneType.vertical,
          ),
        ],
      ),
    );
  }

  Widget _buildTypeButton({
    required IconData icon,
    required String label,
    required PlaneType type,
  }) {
    final isSelected = selectedType == type;
    return GestureDetector(
      onTap: () => onTypeChanged(type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
