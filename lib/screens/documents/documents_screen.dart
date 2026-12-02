import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../providers/documents_provider.dart';
import '../../services/document_attachment_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/brand_tokens.dart';
import '../../utils/file_download.dart';
import '../../utils/layout_utils.dart';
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
  const DocumentsScreen({super.key});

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

    // Match Finanse / Kalendarz navy height (title row + second row).
    final titleRowHeight = parentTabResolvedHeaderHeight(
      context,
      ParentTabScaffold.toolbarHeight,
    );
    final secondRowHeight = parentTabResolvedTabBarHeight(context);

    return ParentTabScaffold(
      headerHeight: titleRowHeight + secondRowHeight,
      header: Column(
        children: [
          SizedBox(
            height: titleRowHeight,
            child: AppBar(
              primary: false,
              automaticallyImplyLeading: false,
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: Colors.transparent,
              foregroundColor: BrandTokens.ink,
              toolbarHeight: titleRowHeight,
              title: Text(
                context.tr('Dokumenty'),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: BrandTokens.ink),
              ),
              actions: [
                ParentHeaderActionButton(
                  label: context.tr('Dodaj dokument'),
                  onPressed: documentsProvider.isLoading
                      ? null
                      : () => _showUploadSheet(
                            context,
                            workspace,
                            viewerUserId,
                          ),
                ),
              ],
            ),
          ),
          SizedBox(height: secondRowHeight),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => documentsProvider.load(viewerUserId: viewerUserId),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E5F7),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFEBD3F2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Sejf rodzinny'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6A1B7A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.tr(
                      'Przechowuj umowy, dokumenty szkolne, medyczne i wspólne pliki — w jednym miejscu.',
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (documentsProvider.error != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDECEC),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: Color(0xFFB71C1C), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        documentsProvider.error!,
                        style: const TextStyle(
                          color: Color(0xFFB71C1C),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _documentCategoryValues
                  .map(
                    (category) => ChoiceChip(
                      label: Text(context.tr(_documentCategoryLabel(category))),
                      selected: _selectedCategory == category,
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                      },
                    ),
                  )
                  .toList(),
            ),
            if (_selectedCategory == FamilyDocument.privateCategory) ...[
              SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.purpleColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.purpleColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, size: 18, color: AppTheme.purpleColor),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(context.tr('Dokumenty prywatne widzi tylko osoba, która je dodała.'),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 16),
            if (documentsProvider.isLoading && documents.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (documents.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: AppTheme.softShadow,
                      ),
                      child: const Icon(
                        Icons.folder_open_outlined,
                        size: 32,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.tr(
                        'Brak dokumentów w tej kategorii. Dodaj pierwszy plik.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...documents.map(
                (document) {
                  final canDelete = document.isPrivate &&
                      viewerUserId != null &&
                      document.uploadedById == viewerUserId;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Icon(
                        document.isPrivate
                            ? Icons.lock_outline
                            : Icons.description_outlined,
                        color: document.isPrivate
                            ? AppTheme.purpleColor
                            : AppTheme.textSecondary,
                      ),
                      title: Text(document.title),
                      subtitle: Text(
                        '${context.tr(_documentCategoryLabel(document.category))} · ${document.childName ?? 'Rodzina'} · ${context.tr(_formatRelative(document.updatedAt))}',
                      ),
                      trailing: canDelete
                          ? IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppTheme.errorColor,
                              ),
                              tooltip: context.tr('Usuń'),
                              onPressed: () =>
                                  _confirmDeleteDocument(context, document),
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: () => _openDocument(context, document),
                    ),
                  );
                },
              ),
          ],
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

  Future<void> _openDocument(BuildContext context, FamilyDocument document) async {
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
      return diff.inDays == 1 ? context.tr('1 dzień temu') : '${diff.inDays} dni temu';
    }
    if (diff.inHours >= 1) {
      return diff.inHours == 1 ? '1 godz. temu' : '${diff.inHours} godz. temu';
    }
    return 'dziś';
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
          _titleController.text = defaultDocumentTitleFromFileName(picked.fileName);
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
            Text(context.tr('Dodaj dokument'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 16),
            if (_pendingFile == null) ...[
              if (_isPicking)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                )
              else ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _pickFile(DocumentCaptureSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: Text(context.tr('Zrób zdjęcie aparatem')),
                  ),
                ),
                SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _pickFile(DocumentCaptureSource.file),
                    icon: const Icon(Icons.attach_file),
                    label: Text(context.tr('Dodaj plik')),
                  ),
                ),
                SizedBox(height: 8),
                Text(context.tr('Obsługiwane formaty: JPG, PNG, PDF, DOC, DOCX, TXT (max 5 MB).'),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ] else ...[
              if (_pendingFile!.isImage) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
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
                    borderRadius: BorderRadius.circular(12),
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
                onPressed: _isSaving ? null : () => setState(() => _pendingFile = null),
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
                  decoration:
                      InputDecoration(labelText: context.tr('Dziecko (opcjonalnie)')),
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
