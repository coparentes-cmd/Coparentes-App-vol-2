import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/offline_sync_provider.dart';
import '../theme/brand_tokens.dart';

class OfflineStatusBanner extends StatelessWidget {
  const OfflineStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final offline = context.watch<OfflineSyncProvider>();
    if (!offline.showBanner) {
      return const SizedBox.shrink();
    }

    final background = offline.isOnline
        ? BrandTokens.plus.withValues(alpha: 0.96)
        : BrandTokens.olive.withValues(alpha: 0.96);
    final foreground = BrandTokens.creamLight;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BrandTokens.buttonBorderRadius,
              border: const Border.fromBorderSide(BrandTokens.hairline),
            ),
            child: Row(
              children: [
                Icon(
                  offline.isOnline ? Icons.cloud_done : Icons.cloud_off,
                  color: foreground,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    offline.statusLabel,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: offline.isSyncing
                      ? null
                      : () => context.read<OfflineSyncProvider>().syncNow(),
                  style: TextButton.styleFrom(
                    foregroundColor: foreground,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BrandTokens.nestedButtonBorderRadius(
                        outerRadius: BrandTokens.radiusButton,
                        border: BrandTokens.lineWidth,
                        padding: 10,
                      ),
                    ),
                  ),
                  child: Text(offline.isSyncing ? 'Trwa…' : 'Synchronizuj'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
