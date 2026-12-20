import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/messaging_categories.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/messaging_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

class NewThreadSheet extends StatefulWidget {
  const NewThreadSheet({super.key});

  @override
  State<NewThreadSheet> createState() => NewThreadSheetState();
}

class NewThreadSheetState extends State<NewThreadSheet> {
  final _subjectController = TextEditingController();
  String? _selectedChildId;
  bool _creating = false;

  @override
  void dispose() {
    _subjectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workspace = context.watch<AppProvider>().currentWorkspace;
    final children = workspace?.children ?? const [];

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Nowy wątek'),
            style: BrandText.h1.copyWith(color: BrandTokens.ink),
          ),
          SizedBox(height: 8),
          Text(
            context.tr(
              'Wątek pojawi się w zakładce Wszystkie. Możesz oznaczać wiadomości prywatnymi etykietami (np. szkoła, zdrowie, finanse).',
            ),
            style: BrandText.s.copyWith(color: BrandTokens.muted),
          ),
          SizedBox(height: 16),
          TextField(
            controller: _subjectController,
            enabled: !_creating,
            decoration: InputDecoration(
              labelText: context.tr('Temat wątku'),
              hintText: context.tr('np. Angielski – zmiana terminu'),
            ),
            onSubmitted: (_) => _createThread(),
          ),
          if (children.length > 1) ...[
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedChildId ?? children.first.id,
              decoration: InputDecoration(
                labelText: context.tr('Dotyczy dziecka'),
              ),
              items: children
                  .map(
                    (child) => DropdownMenuItem(
                      value: child.id,
                      child: Text(child.name),
                    ),
                  )
                  .toList(),
              onChanged:
                  _creating ? null : (value) => setState(() => _selectedChildId = value),
            ),
          ],
          SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _creating ? null : _createThread,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BrandTokens.buttonBorderRadius,
                ),
              ),
              child: _creating
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.tr('Utwórz wątek')),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createThread() async {
    final subject = _subjectController.text.trim();
    if (subject.isEmpty || _creating) {
      return;
    }
    if (messagingCategoryChannels.contains(subject)) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Ten temat jest zarezerwowany dla kanału systemowego.'),
          ),
        ),
      );
      return;
    }

    final workspace = context.read<AppProvider>().currentWorkspace;
    final children = workspace?.children ?? const [];
    final childId = children.isEmpty
        ? null
        : (_selectedChildId ?? children.first.id);

    setState(() => _creating = true);
    final app = context.read<AppProvider>();
    final messaging = context.read<MessagingProvider>();
    final thread = await messaging.createThread(
      subject: subject,
      category: 'Ogólne',
      childId: childId,
      localOnly: app.isDemoMode,
      parentUserIds: app.parentMemberIds,
    );
    if (!mounted) {
      return;
    }
    setState(() => _creating = false);

    if (thread == null) {
      final detail = messaging.error ??
          'Nie udało się utworzyć wątku.';
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr(detail)),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    Navigator.pop(context, thread);
  }
}
