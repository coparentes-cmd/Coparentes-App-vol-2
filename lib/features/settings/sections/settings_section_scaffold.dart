import 'package:flutter/material.dart';

import '../../../theme/brand_tokens.dart';
import '../widgets/settings_olive_header.dart';

class SettingsSectionScaffold extends StatelessWidget {
  final String groupName;
  final Widget body;
  final String? subtitle;
  final String? eyebrow;

  const SettingsSectionScaffold({
    super.key,
    required this.groupName,
    required this.body,
    this.subtitle,
    this.eyebrow,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrandTokens.paper,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsOliveHeader(
            backLabel: settingsBackToSettingsLabel(context),
            onBack: () => Navigator.pop(context),
            eyebrow: eyebrow ?? 'USTAWIENIA · ${groupName.toUpperCase()}',
            title: groupName,
            subtitle: subtitle,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
