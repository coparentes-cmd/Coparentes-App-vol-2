import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../data/api/app_api_client.dart';
import '../../../../models/models.dart';
import '../../../../providers/app_provider.dart';
import '../../../../theme/app_theme.dart';
import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

class DisputeExpenseSheet extends StatefulWidget {
  final Expense expense;

  const DisputeExpenseSheet({required this.expense});

  @override
  State<DisputeExpenseSheet> createState() => DisputeExpenseSheetState();
}

class DisputeExpenseSheetState extends State<DisputeExpenseSheet> {
  final _noteController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _noteController.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Podaj powód sporu.')),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await context.read<FinanceProvider>().updateExpenseStatus(
        widget.expense.id,
        ExpenseStatus.disputed,
        note: reason,
      );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showTopSnackBar(
          SnackBar(
            content: Text(context.tr('Wydatek oznaczony jako sporny. Drugi rodzic zobaczy zmianę automatycznie.'),
            ),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showTopSnackBar(
          SnackBar(
            content: Text(context.tr(
              error is ApiException &&
                      error.statusCode == 403 &&
                      error.message == 'forbidden_status_transition'
                  ? 'Ta zmiana statusu wydatku nie jest dozwolona.'
                  : 'Nie udało się zgłosić sporu.',
            )),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            context.tr('Zgłoś spór'),
            style: BrandText.eyebrow.copyWith(color: BrandTokens.gold),
          ),
          const SizedBox(height: 8),
          Text(
            widget.expense.title,
            style: BrandText.small.copyWith(color: BrandTokens.muted),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: context.tr('Powód sporu'),
              hintText: context.tr('Np. kwota przekracza uzgodniony limit'),
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: BrandTokens.olive),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(44, 48),
                backgroundColor: BrandTokens.action,
                foregroundColor: BrandTokens.actionFg,
                shape: RoundedRectangleBorder(
                  borderRadius: BrandTokens.buttonBorderRadius,
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.tr('Zgłoś spór')),
            ),
          ),
        ],
      ),
    );
  }
}
