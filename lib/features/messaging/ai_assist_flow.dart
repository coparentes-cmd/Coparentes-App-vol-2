import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/api/app_api_client.dart';
import '../../l10n/app_strings.dart';
import '../../providers/app_provider.dart';
import '../../theme/brand_tokens.dart';
import '../../utils/app_snackbar.dart';
import 'widgets/ai_assist_sheet.dart';

Future<void> runAiAssistFlow({
  required BuildContext context,
  required AppProvider app,
  required TextEditingController controller,
}) async {
  final original = controller.text.trim();
  if (original.isEmpty || !app.aiAssistantAvailable) {
    return;
  }

  final loading = _AiLoadingController();
  unawaited(loading.show(context));
  await loading.ready;

  try {
    final suggestion = await app.rewriteDraftWithAi(original);
    loading.close();
    if (!context.mounted) {
      return;
    }
    final result = await showAiAssistSheet(
      context: context,
      original: original,
      suggestion: suggestion,
    );
    if (result == AiAssistSheetResult.use) {
      controller.text = suggestion;
      controller.selection = TextSelection.collapsed(offset: suggestion.length);
    }
  } on TimeoutException {
    loading.close();
    if (context.mounted) {
      _showUnavailable(context);
    }
  } on ApiException {
    loading.close();
    if (context.mounted) {
      _showUnavailable(context);
    }
  } catch (_) {
    loading.close();
    if (context.mounted) {
      _showUnavailable(context);
    }
  }
}

void _showUnavailable(BuildContext context) {
  ScaffoldMessenger.of(context).showTopSnackBar(
    SnackBar(content: Text(context.tr('Asystent jest teraz niedostępny'))),
  );
}

class _AiLoadingController {
  bool _closed = false;
  Timer? _slowTimer;
  final ValueNotifier<bool> _slow = ValueNotifier<bool>(false);
  BuildContext? _dialogContext;
  final Completer<void> _ready = Completer<void>();

  Future<void> get ready => _ready.future;

  Future<void> show(BuildContext context) async {
    _slowTimer = Timer(const Duration(seconds: 8), () {
      if (!_closed) {
        _slow.value = true;
      }
    });
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        _dialogContext = dialogContext;
        if (!_ready.isCompleted) {
          _ready.complete();
        }
        if (_closed) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (dialogContext.mounted) {
              Navigator.of(dialogContext).pop();
            }
          });
        }
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: BrandTokens.bg,
            content: ValueListenableBuilder<bool>(
              valueListenable: _slow,
              builder: (_, slow, __) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    if (slow) ...[
                      const SizedBox(height: BrandTokens.space12),
                      Text(dialogContext.tr('Odpowiedź się ładuje')),
                    ],
                  ],
                );
              },
            ),
          ),
        );
      },
    );
    _slow.dispose();
  }

  void close() {
    if (_closed) {
      return;
    }
    _closed = true;
    _slowTimer?.cancel();
    final dialogContext = _dialogContext;
    if (dialogContext != null && dialogContext.mounted) {
      Navigator.of(dialogContext).pop();
    }
  }
}
