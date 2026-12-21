import 'package:flutter/material.dart';

import '../config/consent_config.dart';
import '../data/models/user_consent.dart';
import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';
import '../utils/open_url.dart';
import 'mobile_onboarding_chrome.dart';
import 'package:coparentes/l10n/app_strings.dart';

/// Mobile registration consents: action tiles + checkbox list (6 consents).
class RegistrationConsentPanel extends StatelessWidget {
  final Map<ConsentType, bool> selections;
  final ValueChanged<Map<ConsentType, bool>> onChanged;
  final bool settingsExpanded;
  final VoidCallback onExpandSettings;
  final List<ConsentDefinition>? consents;

  const RegistrationConsentPanel({
    super.key,
    required this.selections,
    required this.onChanged,
    required this.settingsExpanded,
    required this.onExpandSettings,
    this.consents,
  });

  List<ConsentDefinition> get _defs =>
      consents ?? ConsentConfig.registrationConsents;

  void _acceptAll() {
    onChanged({
      for (final type in ConsentType.values) type: true,
    });
  }

  void _rejectOptional() {
    onChanged({
      for (final type in ConsentType.values) type: type.isRequired,
    });
  }

  void _toggle(ConsentType type, bool value) {
    final next = Map<ConsentType, bool>.from(selections);
    next[type] = value;
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mock-up: full-width Accept all, then two secondary actions.
        _ConsentTile(
          label: context.tr('Akceptuj wszystkie'),
          filled: true,
          onTap: _acceptAll,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _ConsentTile(
                label: context.tr('Odrzuć opcjonalne'),
                onTap: _rejectOptional,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ConsentTile(
                label: context.tr('Ustawienia zgód'),
                onTap: onExpandSettings,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (settingsExpanded)
          ..._defs.map((definition) {
            final value = selections[definition.type] ?? false;
            return _ConsentCheckboxRow(
              definition: definition,
              value: value,
              onChanged: (v) => _toggle(definition.type, v),
            );
          }),
      ],
    );
  }
}

class _ConsentTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled;

  const _ConsentTile({
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BrandTokens.nestedButtonBorderRadius(
      outerRadius: BrandTokens.radiusButton,
      padding: 16,
    );
    return Material(
      color: filled ? BrandTokens.action : BrandTokens.paper,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: filled ? BrandTokens.action : BrandTokens.olive,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: BrandText.button.copyWith(
              fontSize: filled ? 15 : 13,
              color: filled ? BrandTokens.actionFg : BrandTokens.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsentCheckboxRow extends StatelessWidget {
  final ConsentDefinition definition;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ConsentCheckboxRow({
    required this.definition,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final required = definition.type.isRequired;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: BrandTokens.tap,
            height: BrandTokens.tap,
            child: Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: BrandTokens.olive,
              side: const BorderSide(color: BrandTokens.olive, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BrandTokens.buttonBorderRadius,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      context.tr(definition.title),
                      style: BrandText.bodyStrong.copyWith(
                        color: BrandTokens.ink,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: required
                            ? BrandTokens.action.withValues(alpha: 0.12)
                            : MobileOnboarding.greenSoft,
                        borderRadius:
                            BrandTokens.buttonBorderRadius,
                      ),
                      child: Text(
                        context.tr(required ? 'Wymagane' : 'Opcjonalne'),
                        style: BrandText.tag.copyWith(
                          color: required
                              ? BrandTokens.action
                              : MobileOnboarding.greenFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(definition.description),
                  style: BrandText.small.copyWith(color: BrandTokens.muted),
                ),
                ...definition.expandBlocks.where((b) => b.linkUrl != null).map(
                  (block) {
                    return TextButton(
                      onPressed: () => openExternalUrl(block.linkUrl!),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(48, BrandTokens.tap),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        alignment: Alignment.centerLeft,
                        foregroundColor: BrandTokens.action,
                        shape: RoundedRectangleBorder(
                          borderRadius: BrandTokens.nestedButtonBorderRadius(
                            outerRadius: BrandTokens.radiusButton,
                            padding: 16,
                          ),
                        ),
                      ),
                      child: Text(
                        context.tr(block.linkLabel ?? 'Czytaj więcej'),
                        style: BrandText.bodyStrong.copyWith(
                          fontSize: 13,
                          color: BrandTokens.action,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
