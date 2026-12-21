import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../providers/documents_provider.dart';
import '../../services/document_attachment_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/brand_text.dart';
import '../../theme/brand_tokens.dart';
import '../../utils/file_download.dart';
import '../../widgets/animated_forward_arrow.dart';
import '../../widgets/brand_button.dart';
import '../../widgets/brand_expand_add_button.dart';
import '../../widgets/brand_page_header.dart';
import '../../widgets/parent_tab_scaffold.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

const _allCategoriesFilter = 'All';

const _documentCategoryValues = [
  'All',
  'Agreements',
  'School',
  'Medical',
  'Shared',
  'Private',
];

String _documentCategoryLabel(String category) {
  switch (category) {
    case 'All':
      return 'Wszystkie';
    case 'Agreements':
      return 'Umowy';
    case 'School':
      return 'Szkoła';
    case 'Medical':
      return 'Medyczne';
    case 'Shared':
      return 'Wspólne';
    case 'Private':
      return 'Prywatne';
    default:
      return category;
  }
}

class DocumentsScreen extends StatefulWidget {
  /// Strzałka ← w nagłówku (powrót do poprzedniej zakładki).
  final VoidCallback? onBack;

  /// Gdy false (IndexedStack), ukryj FAB — inaczej dubluje się z innymi zakładkami.
  final bool isTabActive;

  const DocumentsScreen({
    super.key,
    this.onBack,
    this.isTabActive = true,
  });

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  String _selectedCategory = _allCategoriesFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<DocumentsProvider>();
      final viewerUserId = context.read<AppProvider>().currentUser?.id;
      if (provider.documents.isEmpty && !provider.isLoading) {
        provider.load(viewerUserId: viewerUserId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final documentsProvider = context.watch<DocumentsProvider>();
    final viewerUserId = context.watch<AppProvider>().currentUser?.id;
    final workspace = context.watch<AppProvider>().currentWorkspace;
    final documents = _selectedCategory == _allCategoriesFilter
        ? documentsProvider.documents
        : documentsProvider.documents
            .where((document) => document.category == _selectedCategory)
            .toList();

    final eyebrow = (workspace?.name.trim() ?? '').toUpperCase();
    final onBack = widget.onBack;

    return ParentTabScaffold(
      headerColor: BrandTokens.bg,
      extraTopGap: kBrandPageHeaderTopGap,
      headerHeight: brandPageHeaderHeight(
        context,
        hasBack: onBack != null,
        hasEyebrow: eyebrow.isNotEmpty,
        hasMeta: false,
      ),
      header: BrandPageHeader(
        title: context.tr('Dokumenty'),
        eyebrow: eyebrow,
        onBack: onBack,
      ),
      floatingActionButton: widget.isTabActive
          ? BrandExpandAddButton.asFab(
              label: context.tr('Dodaj dokument'),
              onPressed: () {
                if (documentsProvider.isLoading) return;
                _showUploadSheet(context, workspace, viewerUserId);
              },
            )
          : null,
      body: ColoredBox(
        color: BrandTokens.bg,
        child: RefreshIndicator(
          color: BrandTokens.brand,
          onRefresh: () => documentsProvider.load(viewerUserId: viewerUserId),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              0,
              BrandTokens.space12,
              0,
              BrandExpandAddButton.listBottomPadding(context),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: BrandTokens.gutter,
                ),
                child: Text(
                  context.tr(
                    'Przechowuj umowy, dokumenty szkolne, medyczne i wspólne pliki — w jednym miejscu.',
                  ),
                  style: BrandText.s.copyWith(
                    color: BrandTokens.muted,
                    fontSize: 14,
                  ),
                ),
              ),
              if (documentsProvider.error != null) ...[
                const SizedBox(height: BrandTokens.space12),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BrandTokens.gutter,
                  ),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: BrandTokens.bg,
                      border: Border.fromBorderSide(
                        BorderSide(
                          color: BrandTokens.error,
                          width: BrandTokens.lineWidth,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(BrandTokens.space12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: BrandTokens.error,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              documentsProvider.error!,
                              style: BrandText.s.copyWith(
                                color: BrandTokens.error,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: BrandTokens.space16),
              SizedBox(
                height: BrandTokens.tap,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: BrandTokens.gutter,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0;
                          i < _documentCategoryValues.length;
                          i++) ...[
                        if (i > 0) const SizedBox(width: BrandTokens.space8),
                        _DocumentFilterChip(
                          label: context.tr(
                            _documentCategoryLabel(_documentCategoryValues[i]),
                          ),
                          selected:
                              _selectedCategory == _documentCategoryValues[i],
                          onTap: () => setState(
                            () =>
                                _selectedCategory = _documentCategoryValues[i],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_selectedCategory == FamilyDocument.privateCategory) ...[
                const SizedBox(height: BrandTokens.space12),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BrandTokens.gutter,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 3),
                        child: Icon(
                          Icons.lock_outline,
                          size: 18,
                          color: BrandTokens.ink,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr(
                            'Dokumenty prywatne widzi tylko osoba, która je dodała.',
                          ),
                          style: BrandText.s.copyWith(
                            color: BrandTokens.muted,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: BrandTokens.space16),
              if (documentsProvider.isLoading && documents.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(BrandTokens.space24),
                    child: CircularProgressIndicator(color: BrandTokens.brand),
                  ),
                )
              else if (documents.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BrandTokens.gutter,
                  ),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: BrandTokens.brand,
                          width: BrandTokens.lineWidth,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: BrandTokens.space24,
                      ),
                      child: Text(
                        context.tr(
                          'Brak dokumentów w tej kategorii. Dodaj pierwszy plik.',
                        ),
                        style: BrandText.s.copyWith(color: BrandTokens.muted),
                      ),
                    ),
                  ),
                )
              else
                for (var i = 0; i < documents.length; i++)
                  _DocumentRow(
                    document: documents[i],
                    isFirst: i == 0,
                    meta:
                        '${context.tr(_documentCategoryLabel(documents[i].category))} · ${documents[i].childName ?? 'Rodzina'} · ${context.tr(_formatRelative(documents[i].updatedAt))}',
                    canDelete: documents[i].isPrivate &&
                        viewerUserId != null &&
                        documents[i].uploadedById == viewerUserId,
                    onOpen: () => _openDocument(context, documents[i]),
                    onDelete: () =>
                        _confirmDeleteDocument(context, documents[i]),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUploadSheet(
    BuildContext context,
    Workspace? workspace,
    String? viewerUserId,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddDocumentSheet(
        workspace: workspace,
        viewerUserId: viewerUserId,
      ),
    );
  }

  Future<void> _confirmDeleteDocument(
    BuildContext context,
    FamilyDocument document,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('Usunąć dokument?')),
        content: Text(
          '${document.title}. ${context.tr('Ta operacja jest nieodwracalna.')}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('Anuluj')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: Text(context.tr('Usuń')),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final ok =
        await context.read<DocumentsProvider>().deleteDocument(document.id);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showTopSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            ok ? 'Dokument usunięty.' : 'Nie udało się usunąć dokumentu.',
          ),
        ),
        backgroundColor: ok ? AppTheme.successColor : AppTheme.errorColor,
      ),
    );
  }

  Future<void> _openDocument(
      BuildContext context, FamilyDocument document) async {
    if (document.fileUrl != null && document.fileUrl!.isNotEmpty) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(content: Text('Link: ${document.fileUrl}')),
      );
      return;
    }

    if (!document.hasFile) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(content: Text(context.tr('Brak pliku do tego dokumentu.'))),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.showTopSnackBar(
      SnackBar(content: Text(context.tr('Pobieram dokument…'))),
    );

    final payload =
        await context.read<DocumentsProvider>().downloadDocument(document.id);
    if (!context.mounted) {
      return;
    }

    if (payload == null) {
      messenger.showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Nie udało się pobrać dokumentu.')),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final contentBase64 = payload['contentBase64'] as String?;
    if (contentBase64 == null || contentBase64.isEmpty) {
      messenger.showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Brak danych pliku.')),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    try {
      await saveBytesAsFile(
        fileName: payload['fileName'] as String? ??
            document.fileName ??
            document.title,
        mimeType: payload['mimeType'] as String? ??
            document.mimeType ??
            'application/octet-stream',
        bytes: decodeDocumentBase64(contentBase64),
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      messenger.showTopSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  String _formatRelative(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays >= 1) {
      return diff.inDays == 1
          ? context.tr('1 dzień temu')
          : '${diff.inDays} dni temu';
    }
    if (diff.inHours >= 1) {
      return diff.inHours == 1 ? '1 godz. temu' : '${diff.inHours} godz. temu';
    }
    return 'dziś';
  }
}

/// Filtr kategorii — osobny kwadratowy prostokąt jak filtry Czatu.
class _DocumentFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DocumentFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? BrandTokens.onBrand : BrandTokens.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? BrandTokens.brand : BrandTokens.bg,
        shape: RoundedRectangleBorder(
          borderRadius: BrandTokens.buttonBorderRadius,
          side: const BorderSide(
            color: BrandTokens.lineColor,
            width: BrandTokens.lineWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BrandTokens.buttonBorderRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: BrandTokens.tap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: BrandText.s.copyWith(
                    color: fg,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wiersz dokumentu na tle strony: linia marki 1 px u dołu (i u góry nad
/// pierwszym), ikona pliku, tytuł Newsreader, meta Hanken, strzałka →.
class _DocumentRow extends StatefulWidget {
  final FamilyDocument document;
  final bool isFirst;
  final String meta;
  final bool canDelete;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _DocumentRow({
    required this.document,
    required this.isFirst,
    required this.meta,
    required this.canDelete,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  State<_DocumentRow> createState() => _DocumentRowState();
}

class _DocumentRowState extends State<_DocumentRow> {
  int _arrowPlay = 0;

  @override
  Widget build(BuildContext context) {
    // isFirst kept for call-site compatibility (was brand hairline on first row).
    final _ = widget.isFirst;
    return BrandListRowSurface(
      onTap: () {
        if (!widget.canDelete) {
          setState(() => _arrowPlay++);
        }
        widget.onOpen();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: BrandTokens.tap),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BrandTokens.space12,
            vertical: BrandTokens.space12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                widget.document.isPrivate
                    ? Icons.lock_outline
                    : Icons.description_outlined,
                size: 22,
                color: BrandTokens.ink,
              ),
              const SizedBox(width: BrandTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.document.title,
                      style: BrandText.hero.copyWith(
                        color: BrandTokens.ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w400,
                        fontVariations: const [
                          FontVariation('opsz', 22),
                          FontVariation('wght', 400),
                        ],
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.meta,
                      style: BrandText.s.copyWith(
                        color: BrandTokens.muted,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: BrandTokens.space8),
              if (widget.canDelete)
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: BrandTokens.error,
                  ),
                  tooltip: context.tr('Usuń'),
                  onPressed: widget.onDelete,
                )
              else
                ExcludeSemantics(
                  child: AnimatedForwardArrow(
                    color: BrandTokens.brand,
                    playToken: _arrowPlay,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddDocumentSheet extends StatefulWidget {
  final Workspace? workspace;
  final String? viewerUserId;

  const _AddDocumentSheet({
    this.workspace,
    this.viewerUserId,
  });

  @override
  State<_AddDocumentSheet> createState() => _AddDocumentSheetState();
}

class _AddDocumentSheetState extends State<_AddDocumentSheet> {
  final _titleController = TextEditingController();
  PendingDocumentAttachment? _pendingFile;
  var _category = 'Agreements';
  String? _childId;
  bool _isPicking = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickFile(DocumentCaptureSource source) async {
    if (_isPicking) {
      return;
    }

    setState(() => _isPicking = true);
    try {
      final picked = await DocumentAttachmentPicker.pick(source: source);
      if (!mounted || picked == null) {
        return;
      }

      setState(() {
        _pendingFile = picked;
        if (_titleController.text.trim().isEmpty) {
          _titleController.text =
              defaultDocumentTitleFromFileName(picked.fileName);
        }
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  Future<void> _save() async {
    if (_pendingFile == null) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(content: Text(context.tr('Najpierw dodaj zdjęcie lub plik.'))),
      );
      return;
    }

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(content: Text(context.tr('Podaj tytuł dokumentu.'))),
      );
      return;
    }

    setState(() => _isSaving = true);
    final provider = context.read<DocumentsProvider>();
    final created = await provider.uploadDocument(
      title: title,
      category: _category,
      childId: _childId,
      fileName: _pendingFile!.fileName,
      mimeType: _pendingFile!.mimeType,
      contentBase64: _pendingFile!.contentBase64,
      uploadedById: widget.viewerUserId,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isSaving = false);

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showTopSnackBar(
      SnackBar(
        content: Text(
          created == null
              ? context.tr(
                  provider.error ?? 'Nie udało się dodać dokumentu.',
                )
              : 'Dokument zapisany ✓',
        ),
        backgroundColor:
            created == null ? AppTheme.errorColor : AppTheme.successColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset + 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr('Dodaj dokument'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 16),
            if (_pendingFile == null) ...[
              if (_isPicking)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child:
                      Center(child: CircularProgressIndicator(strokeWidth: 2)),
                )
              else ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _pickFile(DocumentCaptureSource.camera),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BrandTokens.buttonBorderRadius,
                      ),
                    ),
                    icon: const Icon(Icons.camera_alt),
                    label: Text(context.tr('Zrób zdjęcie aparatem')),
                  ),
                ),
                SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _pickFile(DocumentCaptureSource.file),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BrandTokens.buttonBorderRadius,
                      ),
                    ),
                    icon: const Icon(Icons.attach_file),
                    label: Text(context.tr('Dodaj plik')),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  context.tr(
                      'Obsługiwane formaty: JPG, PNG, PDF, DOC, DOCX, TXT (max 5 MB).'),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ] else ...[
              if (_pendingFile!.isImage) ...[
                ClipRRect(
                  borderRadius: BrandTokens.buttonBorderRadius,
                  child: Image.memory(
                    _pendingFile!.bytes,
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: 12),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BrandTokens.buttonBorderRadius,
                    border: Border.all(color: AppTheme.dividerColor),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.insert_drive_file_outlined,
                        color: AppTheme.primaryTeal,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _pendingFile!.fileName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12),
              ],
              TextButton.icon(
                onPressed: _isSaving
                    ? null
                    : () => setState(() => _pendingFile = null),
                style: TextButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BrandTokens.buttonBorderRadius,
                  ),
                ),
                icon: const Icon(Icons.refresh),
                label: Text(context.tr('Wybierz inny plik')),
              ),
              SizedBox(height: 8),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: context.tr('Tytuł'),
                  hintText: context.tr('np. Projekt umowy wychowawczej'),
                ),
              ),
              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(labelText: context.tr('Kategoria')),
                items: _documentCategoryValues
                    .where((value) => value != _allCategoriesFilter)
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(context.tr(_documentCategoryLabel(value))),
                      ),
                    )
                    .toList(),
                onChanged: _isSaving
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _category = value);
                        }
                      },
              ),
              if (widget.workspace != null &&
                  widget.workspace!.children.isNotEmpty) ...[
                SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: _childId,
                  decoration: InputDecoration(
                      labelText: context.tr('Dziecko (opcjonalnie)')),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(context.tr('Rodzina')),
                    ),
                    ...widget.workspace!.children.map(
                      (child) => DropdownMenuItem<String?>(
                        value: child.id,
                        child: Text(child.name),
                      ),
                    ),
                  ],
                  onChanged: _isSaving
                      ? null
                      : (value) => setState(() => _childId = value),
                ),
              ],
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BrandTokens.buttonBorderRadius,
                    ),
                  ),
                  child: _isSaving
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(context.tr('Zapisz dokument')),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
