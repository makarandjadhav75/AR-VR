import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:vector_math/vector_math_64.dart';
import '../../../data/models/models.dart';
import '../../../data/services/services.dart';

class ARProvider extends ChangeNotifier {
  final StorageService _storageService;
  final _uuid = const Uuid();

  ARSessionState _sessionState = ARSessionState.initializing;
  List<ARPlane> _detectedPlanes = [];
  List<ARAnchor> _placedAnchors = [];
  ARAnchor? _selectedAnchor;
  LightEstimate? _lightEstimate;

  Product? _currentProduct;
  double _currentScale = 1.0;
  double _currentRotation = 0.0;

  bool _isPlaneDetectionEnabled = true;
  bool _showPlaneOverlay = true;
  PlaneType _preferredPlaneType = PlaneType.horizontal;

  List<ARSnapshot> _snapshots = [];

  ARProvider(this._storageService);

  // Getters
  ARSessionState get sessionState => _sessionState;
  List<ARPlane> get detectedPlanes => _detectedPlanes;
  List<ARAnchor> get placedAnchors => _placedAnchors;
  ARAnchor? get selectedAnchor => _selectedAnchor;
  LightEstimate? get lightEstimate => _lightEstimate;
  Product? get currentProduct => _currentProduct;
  double get currentScale => _currentScale;
  double get currentRotation => _currentRotation;
  bool get isPlaneDetectionEnabled => _isPlaneDetectionEnabled;
  bool get showPlaneOverlay => _showPlaneOverlay;
  PlaneType get preferredPlaneType => _preferredPlaneType;
  List<ARSnapshot> get snapshots => _snapshots;

  bool get isReady =>
      _sessionState == ARSessionState.ready ||
      _sessionState == ARSessionState.tracking;
  bool get hasPlacedProducts => _placedAnchors.isNotEmpty;

  Future<void> initializeSession() async {
    _sessionState = ARSessionState.initializing;
    notifyListeners();

    // Simulate AR initialization
    await Future.delayed(const Duration(milliseconds: 500));

    _sessionState = ARSessionState.ready;
    notifyListeners();
  }

  void setCurrentProduct(Product product) {
    _currentProduct = product;
    _currentScale = 1.0;
    _currentRotation = 0.0;
    notifyListeners();
  }

  void clearCurrentProduct() {
    _currentProduct = null;
    notifyListeners();
  }

  void updateSessionState(ARSessionState state) {
    _sessionState = state;
    notifyListeners();
  }

  void onPlaneDetected(ARPlane plane) {
    final existingIndex = _detectedPlanes.indexWhere((p) => p.id == plane.id);
    if (existingIndex >= 0) {
      _detectedPlanes[existingIndex] = plane;
    } else {
      _detectedPlanes.add(plane);
    }
    notifyListeners();
  }

  void onPlaneRemoved(String planeId) {
    _detectedPlanes.removeWhere((p) => p.id == planeId);
    notifyListeners();
  }

  Future<ARAnchor?> placeProduct(Matrix4 transform) async {
    if (_currentProduct == null) return null;

    final anchor = ARAnchor(
      id: _uuid.v4(),
      productId: _currentProduct!.id,
      transform: transform,
      scale: _currentScale,
      rotation: _currentRotation,
      createdAt: DateTime.now(),
    );

    _placedAnchors.add(anchor);
    _selectedAnchor = anchor;
    notifyListeners();

    return anchor;
  }

  void selectAnchor(String anchorId) {
    _selectedAnchor = _placedAnchors.where((a) => a.id == anchorId).firstOrNull;
    notifyListeners();
  }

  void deselectAnchor() {
    _selectedAnchor = null;
    notifyListeners();
  }

  void removeAnchor(String anchorId) {
    _placedAnchors.removeWhere((a) => a.id == anchorId);
    if (_selectedAnchor?.id == anchorId) {
      _selectedAnchor = null;
    }
    notifyListeners();
  }

  void clearAllAnchors() {
    _placedAnchors = [];
    _selectedAnchor = null;
    notifyListeners();
  }

  void updateScale(double scale) {
    _currentScale = scale.clamp(0.1, 3.0);
    if (_selectedAnchor != null) {
      final index =
          _placedAnchors.indexWhere((a) => a.id == _selectedAnchor!.id);
      if (index >= 0) {
        _placedAnchors[index] = _selectedAnchor!.copyWith(scale: _currentScale);
        _selectedAnchor = _placedAnchors[index];
      }
    }
    notifyListeners();
  }

  void updateRotation(double rotation) {
    _currentRotation = rotation % 360;
    if (_selectedAnchor != null) {
      final index =
          _placedAnchors.indexWhere((a) => a.id == _selectedAnchor!.id);
      if (index >= 0) {
        _placedAnchors[index] =
            _selectedAnchor!.copyWith(rotation: _currentRotation);
        _selectedAnchor = _placedAnchors[index];
      }
    }
    notifyListeners();
  }

  void resetTransform() {
    _currentScale = 1.0;
    _currentRotation = 0.0;
    if (_selectedAnchor != null) {
      final index =
          _placedAnchors.indexWhere((a) => a.id == _selectedAnchor!.id);
      if (index >= 0) {
        _placedAnchors[index] = _selectedAnchor!.copyWith(
          scale: 1.0,
          rotation: 0.0,
        );
        _selectedAnchor = _placedAnchors[index];
      }
    }
    notifyListeners();
  }

  void togglePlaneDetection() {
    _isPlaneDetectionEnabled = !_isPlaneDetectionEnabled;
    notifyListeners();
  }

  void togglePlaneOverlay() {
    _showPlaneOverlay = !_showPlaneOverlay;
    notifyListeners();
  }

  void setPreferredPlaneType(PlaneType type) {
    _preferredPlaneType = type;
    notifyListeners();
  }

  void updateLightEstimate(LightEstimate estimate) {
    _lightEstimate = estimate;
    notifyListeners();
  }

  Future<ARSnapshot?> captureSnapshot(String imagePath) async {
    final snapshot = ARSnapshot(
      id: _uuid.v4(),
      imagePath: imagePath,
      productId: _currentProduct?.id,
      productName: _currentProduct?.name,
      capturedAt: DateTime.now(),
    );

    await _storageService.saveARSnapshot(snapshot);
    _snapshots.insert(0, snapshot);
    notifyListeners();

    return snapshot;
  }

  Future<void> loadSnapshots() async {
    _snapshots = await _storageService.getARSnapshots();
    notifyListeners();
  }

  Future<void> deleteSnapshot(String id) async {
    await _storageService.deleteARSnapshot(id);
    _snapshots.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void endSession() {
    _sessionState = ARSessionState.paused;
    _detectedPlanes = [];
    _placedAnchors = [];
    _selectedAnchor = null;
    _currentProduct = null;
    _currentScale = 1.0;
    _currentRotation = 0.0;
    notifyListeners();
  }
}
