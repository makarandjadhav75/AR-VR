import 'package:flutter/foundation.dart';

@immutable
class User {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final UserPreferences preferences;

  const User({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.createdAt,
    required this.preferences,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['display_name'] as String?,
      photoUrl: json['photo_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      preferences: json['preferences'] != null
          ? UserPreferences.fromJson(json['preferences'])
          : const UserPreferences(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'display_name': displayName,
      'photo_url': photoUrl,
      'created_at': createdAt.toIso8601String(),
      'preferences': preferences.toJson(),
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? createdAt,
    UserPreferences? preferences,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      preferences: preferences ?? this.preferences,
    );
  }
}

@immutable
class UserPreferences {
  final bool darkMode;
  final bool arTutorialShown;
  final String preferredCurrency;
  final String measurementUnit;
  final bool notificationsEnabled;

  const UserPreferences({
    this.darkMode = false,
    this.arTutorialShown = false,
    this.preferredCurrency = 'INR',
    this.measurementUnit = 'metric',
    this.notificationsEnabled = true,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      darkMode: json['dark_mode'] as bool? ?? false,
      arTutorialShown: json['ar_tutorial_shown'] as bool? ?? false,
      preferredCurrency: json['preferred_currency'] as String? ?? 'INR',
      measurementUnit: json['measurement_unit'] as String? ?? 'metric',
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dark_mode': darkMode,
      'ar_tutorial_shown': arTutorialShown,
      'preferred_currency': preferredCurrency,
      'measurement_unit': measurementUnit,
      'notifications_enabled': notificationsEnabled,
    };
  }

  UserPreferences copyWith({
    bool? darkMode,
    bool? arTutorialShown,
    String? preferredCurrency,
    String? measurementUnit,
    bool? notificationsEnabled,
  }) {
    return UserPreferences(
      darkMode: darkMode ?? this.darkMode,
      arTutorialShown: arTutorialShown ?? this.arTutorialShown,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
      measurementUnit: measurementUnit ?? this.measurementUnit,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
