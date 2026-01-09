import 'package:flutter/foundation.dart';
import 'package:vector_math/vector_math_64.dart';

enum PlaneType {
  horizontal,
  vertical,
  unknown,
}

enum ARSessionState {
  initializing,
  ready,
  tracking,
  paused,
  error,
}

@immutable
class ARPlane {
  final String id;
  final PlaneType type;
  final Vector3 center;
  final Vector3 extent;
  final Matrix4 transform;

  const ARPlane({
    required this.id,
    required this.type,
    required this.center,
    required this.extent,
    required this.transform,
  });

  double get area => extent.x * extent.z;

  bool get isLargeEnough => area > 0.5;
}

@immutable
class ARAnchor {
  final String id;
  final String productId;
  final Matrix4 transform;
  final double scale;
  final double rotation;
  final DateTime createdAt;

  const ARAnchor({
    required this.id,
    required this.productId,
    required this.transform,
    this.scale = 1.0,
    this.rotation = 0.0,
    required this.createdAt,
  });

  Vector3 get position => transform.getTranslation();

  ARAnchor copyWith({
    String? id,
    String? productId,
    Matrix4? transform,
    double? scale,
    double? rotation,
    DateTime? createdAt,
  }) {
    return ARAnchor(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      transform: transform ?? this.transform,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@immutable
class ARSnapshot {
  final String id;
  final String imagePath;
  final String? productId;
  final String? productName;
  final DateTime capturedAt;

  const ARSnapshot({
    required this.id,
    required this.imagePath,
    this.productId,
    this.productName,
    required this.capturedAt,
  });

  factory ARSnapshot.fromJson(Map<String, dynamic> json) {
    return ARSnapshot(
      id: json['id'] as String,
      imagePath: json['image_path'] as String,
      productId: json['product_id'] as String?,
      productName: json['product_name'] as String?,
      capturedAt: DateTime.parse(json['captured_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_path': imagePath,
      'product_id': productId,
      'product_name': productName,
      'captured_at': capturedAt.toIso8601String(),
    };
  }
}

@immutable
class LightEstimate {
  final double ambientIntensity;
  final double ambientColorTemperature;
  final Vector3? mainLightDirection;
  final double? mainLightIntensity;

  const LightEstimate({
    required this.ambientIntensity,
    required this.ambientColorTemperature,
    this.mainLightDirection,
    this.mainLightIntensity,
  });
}
