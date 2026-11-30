import 'package:flutter/material.dart';

import '../theme/brand_tokens.dart';
import 'app_color_scheme.dart';
import 'enums.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? avatarUrl;
  final bool twoFactorEnabled;
  final bool highConflictMode;
  final bool mustChangePassword;
  final ThemeMode themeMode;
  final AppColorScheme colorScheme;
  final BillingStatus billingStatus;
  final DateTime? trialStartedAt;
  final DateTime? trialEndsAt;
  final DateTime? currentPeriodEnd;
  final String? billingSource;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    this.twoFactorEnabled = false,
    this.highConflictMode = false,
    this.mustChangePassword = false,
    this.themeMode = ThemeMode.light,
    this.colorScheme = AppColorScheme.teal,
    this.billingStatus = BillingStatus.none,
    this.trialStartedAt,
    this.trialEndsAt,
    this.currentPeriodEnd,
    this.billingSource,
    required this.createdAt,
  });

  /// Local mirror of backend `hasMobileAppAccess` for parents (child always true).
  bool get hasMobileEntitlement {
    if (role == UserRole.child) {
      return true;
    }
    final now = DateTime.now();
    switch (billingStatus) {
      case BillingStatus.trialing:
        return trialEndsAt != null && trialEndsAt!.isAfter(now);
      case BillingStatus.active:
        if (currentPeriodEnd == null) {
          return true;
        }
        return currentPeriodEnd!.isAfter(now);
      case BillingStatus.none:
      case BillingStatus.expired:
      case BillingStatus.canceled:
        return false;
    }
  }

  /// True when mobile trial is active and ends within the next 3 days (D−3).
  bool get isTrialEndingSoon {
    if (role == UserRole.child || billingStatus != BillingStatus.trialing) {
      return false;
    }
    final ends = trialEndsAt;
    if (ends == null) {
      return false;
    }
    final now = DateTime.now();
    if (!ends.isAfter(now)) {
      return false;
    }
    return ends.difference(now).inDays <= 3;
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? avatarUrl,
    bool? twoFactorEnabled,
    bool? highConflictMode,
    bool? mustChangePassword,
    ThemeMode? themeMode,
    AppColorScheme? colorScheme,
    BillingStatus? billingStatus,
    DateTime? trialStartedAt,
    DateTime? trialEndsAt,
    DateTime? currentPeriodEnd,
    String? billingSource,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      highConflictMode: highConflictMode ?? this.highConflictMode,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      themeMode: themeMode ?? this.themeMode,
      colorScheme: colorScheme ?? this.colorScheme,
      billingStatus: billingStatus ?? this.billingStatus,
      trialStartedAt: trialStartedAt ?? this.trialStartedAt,
      trialEndsAt: trialEndsAt ?? this.trialEndsAt,
      currentPeriodEnd: currentPeriodEnd ?? this.currentPeriodEnd,
      billingSource: billingSource ?? this.billingSource,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Presentation only (matches [AppTheme] role accents). Not persisted / API.
  Color get roleColor {
    switch (role) {
      case UserRole.parentA:
        return BrandTokens.parentA;
      case UserRole.parentB:
        return BrandTokens.parentB;
      case UserRole.child:
        return BrandTokens.solace;
      case UserRole.observer:
        return BrandTokens.muted;
    }
  }

  String get roleLabel {
    switch (role) {
      case UserRole.parentA:
        return 'Parent A';
      case UserRole.parentB:
        return 'Parent B';
      case UserRole.child:
        return 'Child';
      case UserRole.observer:
        return 'Observer';
    }
  }

  IconData get roleIcon {
    switch (role) {
      case UserRole.parentA:
        return Icons.person;
      case UserRole.parentB:
        return Icons.person_outline;
      case UserRole.child:
        return Icons.child_care;
      case UserRole.observer:
        return Icons.visibility;
    }
  }
}

class Workspace {
  final String id;
  final String name;
  final String? inviteCode;
  final String? childInviteCode;
  final DateTime? inviteCodeExpiresAt;
  final List<AppUser> members;
  final List<ChildProfile> children;
  final DateTime createdAt;

  Workspace({
    required this.id,
    required this.name,
    this.inviteCode,
    this.childInviteCode,
    this.inviteCodeExpiresAt,
    required this.members,
    required this.children,
    required this.createdAt,
  });
}

class ChildProfile {
  final String id;
  final String name;
  final DateTime dateOfBirth;
  final String? school;

  /// Unique invite code for this child profile (join / re-entry).
  final String? inviteCode;

  /// Linked child [AppUser.id] after invite login; null if not joined yet.
  final String? linkedAccountId;

  ChildProfile({
    required this.id,
    required this.name,
    required this.dateOfBirth,
    this.school,
    this.inviteCode,
    this.linkedAccountId,
  });

  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }
}
