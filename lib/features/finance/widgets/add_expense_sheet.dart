import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../data/api/app_api_client.dart';
import '../../../../models/models.dart';
import '../../../../providers/app_provider.dart';
import '../../../../theme/app_theme.dart';
import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../services/receipt_attachment_service.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

import 'expense_split_selector.dart';

class AddExpenseSheet extends StatefulWidget {
  final bool initialOcrMode;
  final ReceiptImageSource? autoLaunchSource;

  const AddExpenseSheet({
    this.initialOcrMode = false,
    this.autoLaunchSource,
  });

  @override
  State<AddExpenseSheet> createState() => AddExpenseSheetState();
}

class AddExpenseSheetState extends State<AddExpenseSheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedCategory = 'Szkoła';
  final List<String> _selectedChildIds = [];
  DateTime _selectedDate = DateTime.now();
  double _splitRatio = 0.5;
  late bool _ocrMode;
  PendingReceiptImage? _pendingReceipt;
  bool _isParsingReceipt = false;

  static const _categories = [
    'Szkoła',
    'Zdrowie',
    'Zajęcia',
    'Ubrania',
    'Jedzenie',
    'Transport',
    'Inne',
  ];

  static const _splitPresets = [
    (label: '50/50', ratio: 0.5),
    (label: '70/30', ratio: 0.7),
    (label: '80/20', ratio: 0.8),
    (label: '100/0', ratio: 1.0),
  ];

  @override
  void initState() {
    super.initState();
    _ocrMode = widget.initialOcrMode;
    _amountController.addListener(_onAmountEdited);
    if (widget.autoLaunchSource != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _pickAndParseReceipt(widget.autoLaunchSource!);
        }
      });
    }
  }

  void _onAmountEdited() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _amountController.removeListener(_onAmountEdited);
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// First name of the other parent (payer on create is always current user).
  /// Empty → [ExpenseSplitSelector] falls back to translated „drugi rodzic”.
  String _otherParentFirstName(AppProvider app) {
    final myId = app.currentUser?.id;
    final members = app.currentWorkspace?.members ?? const <AppUser>[];
    for (final member in members) {
      if (myId != null && member.id == myId) continue;
      if (member.role == UserRole.parentA || member.role == UserRole.parentB) {
        final first = member.name.split(' ').first.trim();
        if (first.isNotEmpty) return first;
      }
    }
    return '';
  }

  double? _parsedAmount() {
    final raw = _amountController.text.trim().replaceAll(',', '.');
    if (raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  String _normalizeCategory(String? category) {
    if (category == null || category.isEmpty) return 'Inne';
    if (_categories.contains(category)) return category;
    return 'Inne';
  }

  Future<void> _pickAndParseReceipt(ReceiptImageSource source) async {
    if (_isParsingReceipt) return;

    final app = context.read<AppProvider>();
    if (app.isDemoMode) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        const SnackBar(
          content: Text(
            'OCR paragonu wymaga konta produkcyjnego (nie trybu demo).',
          ),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    try {
      final picked = await ReceiptAttachmentPicker.pickReceiptImage(
        source: source,
      );
      if (picked == null || !mounted) return;

      setState(() {
        _isParsingReceipt = true;
        _pendingReceipt = picked;
      });

      final parsed = await context.read<FinanceProvider>().parseReceipt(
        contentBase64: picked.contentBase64,
        mimeType: picked.mimeType,
      );

      if (!mounted) return;

      setState(() {
        _ocrMode = false;
        _isParsingReceipt = false;
        if (parsed.title != null && parsed.title!.trim().isNotEmpty) {
          _titleController.text = parsed.title!.trim();
        }
        if (parsed.amount != null && parsed.amount! > 0) {
          _amountController.text = parsed.amount!.toStringAsFixed(2);
        }
        _selectedCategory = _normalizeCategory(parsed.category);
        if (parsed.date != null) {
          _selectedDate = parsed.date!;
        }
      });

      final confidenceLabel = parsed.confidence == 'medium'
          ? context.tr('Rozpoznano dane z paragonu. Sprawdź przed zapisem.') : context.tr('Rozpoznanie niepewne — uzupełnij brakujące pola ręcznie.');

      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(confidenceLabel),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isParsingReceipt = false);
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr(_receiptParseErrorMessage(error))),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  String _receiptParseErrorMessage(Object error) {
    if (error is StateError) {
      return error.message;
    }
    if (error is ApiException) {
      switch (error.message) {
        case 'receipt_invalid':
          return 'Nieobsługiwany format zdjęcia. Wybierz JPG lub PNG.';
        case 'receipt_unreadable':
          return 'Nie udało się odczytać tekstu z paragonu. Spróbuj jaśniejszego zdjęcia.';
        case 'receipt_too_large':
          return 'Zdjęcie jest za duże (max 512 KB). Zbliż paragon i spróbuj ponownie.';
        default:
          if (error.statusCode >= 500) {
            return 'Serwer OCR chwilowo niedostępny. Spróbuj za chwilę.';
          }
          return 'Nie udało się odczytać paragonu.';
      }
    }
    if (error is TimeoutException) {
      return 'OCR trwa zbyt długo. Spróbuj mniejszego zdjęcia lub poczekaj chwilę.';
    }
    return 'Nie udało się odczytać paragonu. Spróbuj jaśniejszego zdjęcia JPG.';
  }

  @override
  Widget build(BuildContext context) {
    final workspace = context.watch<AppProvider>().currentWorkspace;
    final children = workspace?.children ?? [];

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _ocrMode
                  ? context.tr('Wydatek z paragonu')
                  : context.tr('Nowy wydatek'),
              style: BrandText.eyebrow.copyWith(color: BrandTokens.gold),
            ),
            const SizedBox(height: 16),

            if (_ocrMode) ...[
              if (_pendingReceipt != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(BrandTokens.radius),
                  child: Image.memory(
                    _pendingReceipt!.bytes,
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: 12),
              ],
              if (_isParsingReceipt)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      CircularProgressIndicator(strokeWidth: 2),
                      SizedBox(height: 12),
                      Text(
                        context.tr('Odczytuję paragon…'),
                        style: BrandText.small.copyWith(color: BrandTokens.acqua),
                      ),
                    ],
                  ),
                )
              else ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _pickAndParseReceipt(ReceiptImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: Text(context.tr('Zrób zdjęcie aparatem')),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(44, 48),
                      backgroundColor: BrandTokens.action,
                      foregroundColor: BrandTokens.actionFg,
                      shape: const RoundedRectangleBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _pickAndParseReceipt(ReceiptImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(context.tr('Dodaj załącznik')),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(44, 48),
                      foregroundColor: BrandTokens.ink,
                      side: const BorderSide(color: BrandTokens.ink),
                      shape: const RoundedRectangleBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr(
                    'Po zrobieniu zdjęcia odczytamy kwotę, sklep i datę z paragonu.',
                  ),
                  style: BrandText.small.copyWith(color: BrandTokens.muted),
                ),
              ],
            ] else ...[
              if (_pendingReceipt != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(BrandTokens.radius),
                  child: Image.memory(
                    _pendingReceipt!.bytes,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '${context.tr('Paragon')}: ${_pendingReceipt!.fileName}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 12),
              ],
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: context.tr('Opis wydatku'),
                ),
              ),
              SizedBox(height: 12),
              Builder(
                builder: (context) {
                  final currencyCode =
                      context.watch<AppProvider>().currencyCode;
                  return TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: '${context.tr('Kwota')} ($currencyCode)',
                      suffixText: currencyCode,
                    ),
                  );
                },
              ),
              SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: context.tr('Data wydatku'),
                    labelStyle: const TextStyle(fontSize: 16),
                  ),
                  child: Text(
                    '${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}',
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),
              if (children.isNotEmpty) ...[
                SizedBox(height: 12),
                Text(
                  context.tr('Dziecko'),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: Text(
                        context.tr('Wszystkie dzieci'),
                        style: const TextStyle(fontSize: 15),
                      ),
                      selected: _selectedChildIds.isEmpty,
                      onSelected: (_) =>
                          setState(() => _selectedChildIds.clear()),
                      backgroundColor: Colors.white,
                      selectedColor:
                          AppTheme.primaryTeal.withValues(alpha: 0.15),
                      checkmarkColor: AppTheme.primaryTeal,
                      side: BorderSide(
                        color: _selectedChildIds.isEmpty
                            ? Colors.transparent
                            : AppTheme.dividerColor,
                      ),
                    ),
                    ...children.map(
                      (child) {
                        final selected =
                            _selectedChildIds.contains(child.id);
                        return ChoiceChip(
                          label: Text(
                            child.name.split(' ').first,
                            style: const TextStyle(fontSize: 15),
                          ),
                          selected: selected,
                          onSelected: (value) => setState(() {
                            if (value) {
                              _selectedChildIds.add(child.id);
                            } else {
                              _selectedChildIds.remove(child.id);
                            }
                          }),
                          backgroundColor: Colors.white,
                          selectedColor:
                              AppTheme.primaryTeal.withValues(alpha: 0.15),
                          checkmarkColor: AppTheme.primaryTeal,
                          side: BorderSide(
                            color: selected
                                ? Colors.transparent
                                : AppTheme.dividerColor,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
              SizedBox(height: 12),
              Text(
                context.tr('Kategoria'),
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.textSecondary,
                ),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _categories
                    .map(
                      (cat) => ChoiceChip(
                        label: Text(
                          context.tr(cat),
                          style: const TextStyle(fontSize: 15),
                        ),
                        selected: _selectedCategory == cat,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                        selectedColor:
                            AppTheme.primaryTeal.withValues(alpha: 0.15),
                        checkmarkColor: AppTheme.primaryTeal,
                      ),
                    )
                    .toList(),
              ),
              SizedBox(height: 12),
              Builder(
                builder: (context) {
                  final app = context.watch<AppProvider>();
                  return ExpenseSplitSelector(
                    splitRatio: _splitRatio,
                    onChanged: (ratio) => setState(() => _splitRatio = ratio),
                    amount: _parsedAmount(),
                    otherParentFirstName: _otherParentFirstName(app),
                    presets: _splitPresets,
                  );
                },
              ),
              SizedBox(height: 12),
              TextField(
                controller: _noteController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: context.tr('Notatka (opcjonalnie)'),
                ),
              ),
            ],

            SizedBox(height: 20),
            if (!_ocrMode)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveExpense,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(44, 48),
                    backgroundColor: BrandTokens.action,
                    foregroundColor: BrandTokens.actionFg,
                    shape: const RoundedRectangleBorder(),
                  ),
                  child: Text(context.tr('Zapisz wydatek')),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveExpense() async {
    final messenger = ScaffoldMessenger.of(context);
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));

    if (title.isEmpty || amount == null || amount <= 0) {
      messenger.showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Uzupełnij poprawnie opis i kwotę wydatku.')),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    if (amount > 1000000) {
      messenger.showTopSnackBar(
        SnackBar(
          content: Text(
            context.tr('Kwota nie może przekroczyć 1 000 000.'),
          ),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    final app = context.read<AppProvider>();
    final user = app.currentUser;
    final note = _noteController.text.trim();

    try {
      await context.read<FinanceProvider>().addExpense(
        Expense(
          id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
          title: title,
          amount: amount,
          currency: app.currencyCode,
          category: _selectedCategory,
          childIds: List<String>.from(_selectedChildIds),
          paidBy: user?.id ?? 'unknown',
          splitRatio: _splitRatio,
          date: _selectedDate,
          status: ExpenseStatus.pending,
          note: note.isEmpty ? null : note,
          hash: 'sha256_exp_${DateTime.now().millisecondsSinceEpoch}',
        ),
        receiptContentBase64: _pendingReceipt?.contentBase64,
        receiptMimeType: _pendingReceipt?.mimeType,
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Nie udało się zapisać wydatku.')),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (!mounted) return;
    Navigator.pop(context);
    messenger.showTopSnackBar(
      SnackBar(
        content: Text(
          _pendingReceipt != null
              ? context.tr('Wydatek z paragonem zapisany. Oczekuje na akceptację drugiego rodzica.') : context.tr('Wydatek zapisany. Oczekuje na akceptację drugiego rodzica.'),
        ),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }
}
