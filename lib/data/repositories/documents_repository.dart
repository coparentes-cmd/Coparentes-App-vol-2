import 'dart:async';

import '../../models/models.dart';
import '../../services/document_attachment_service.dart';
import '../api/app_api_client.dart';
import '../local/offline_store.dart';
import '../serializers/document_serializers.dart';

class DocumentsRepository {
  final AppApiClient _apiClient;
  final OfflineStore _offlineStore;

  DocumentsRepository({
    required AppApiClient apiClient,
    required OfflineStore offlineStore,
  })  : _apiClient = apiClient,
        _offlineStore = offlineStore;

  Future<List<FamilyDocument>> getDocuments({String? viewerUserId}) async {
    await _offlineStore.runExclusivePendingSync(syncPendingActions);

    try {
      final payload = await _apiClient.getJson('/documents');
      final documents = filterDocumentsForViewer(
        (payload['documents'] as List<dynamic>)
            .map(
              (item) => familyDocumentFromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
        viewerUserId,
      );
      await _saveDocuments(documents);
      return documents;
    } catch (error) {
      final cached = _getCachedDocuments(viewerUserId: viewerUserId);
      if (cached.isNotEmpty) {
        return cached;
      }
      rethrow;
    }
  }

  Future<FamilyDocument> createDocument({
    required String title,
    required String category,
    String? childId,
    String? fileName,
    String? mimeType,
    String? contentBase64,
    String? uploadedById,
  }) async {
    final now = DateTime.now();
    final clientDocumentId = 'local_doc_${now.microsecondsSinceEpoch}';
    try {
      // fileUrl is not sent — server rejects create-by-URL; contentBase64 only.
      final payload = await _apiClient.postJson(
        '/documents',
        {
          'title': title,
          'category': category,
          'childId': childId,
          'fileName': fileName,
          'mimeType': mimeType,
          'contentBase64': contentBase64,
          'clientDocumentId': clientDocumentId,
        },
        timeout: AppApiClient.uploadTimeout,
      );
      final created = familyDocumentFromJson(payload);
      await _upsertDocument(created);
      return created;
    } on TimeoutException {
      try {
        await getDocuments();
      } catch (_) {}
      throw const AmbiguousWriteException();
    } catch (error) {
      if (!_apiClient.isNetworkError(error)) {
        rethrow;
      }

      final fileBytesLength = contentBase64 == null
          ? 0
          : decodeDocumentBase64(contentBase64).length;
      final local = FamilyDocument(
        id: clientDocumentId,
        title: title,
        category: category,
        childId: childId,
        fileName: fileName,
        mimeType: mimeType,
        uploadedById: uploadedById,
        sizeBytes: fileBytesLength,
        hasFile: contentBase64 != null,
        createdAt: now,
        updatedAt: now,
      );
      await _upsertDocument(local);
      await _offlineStore.appendPendingAction({
        'type': 'documents.createDocument',
        'createdAt': now.toIso8601String(),
        'payload': {
          'clientDocumentId': local.id,
          'title': title,
          'category': category,
          'childId': childId,
          'fileName': fileName,
          'mimeType': mimeType,
          'contentBase64': contentBase64,
        },
      });
      return local;
    }
  }

  Future<Map<String, dynamic>> downloadDocument(String documentId) async {
    return _apiClient.getJson('/documents/$documentId/download');
  }

  Future<void> deleteDocument(String documentId) async {
    await _apiClient.deleteJson('/documents/$documentId');
    final cached = _offlineStore.getDocuments().map(familyDocumentFromJson).toList();
    cached.removeWhere((document) => document.id == documentId);
    await _saveDocuments(cached);
  }

  Future<void> syncPendingActions() async {
    final actions = await _offlineStore.ensurePendingActionIds();
    if (actions.isEmpty) {
      return;
    }

    final cachedDocuments = _offlineStore
        .getDocuments()
        .map(familyDocumentFromJson)
        .toList();
    final handledActionIds = <String>{};
    var networkFailed = false;

    for (final action in actions) {
      final type = action['type'] as String? ?? '';
      if (!type.startsWith('documents.')) {
        continue;
      }

      final actionId = action['actionId'] as String? ?? '';
      if (actionId.isEmpty) {
        continue;
      }

      if (networkFailed) {
        break;
      }

      try {
        switch (type) {
          case 'documents.createDocument':
            final payload = Map<String, dynamic>.from(action['payload'] as Map);
            final response = await _apiClient.postJson(
              '/documents',
              {
                'title': payload['title'],
                'category': payload['category'],
                'childId': payload['childId'],
                'fileName': payload['fileName'],
                'mimeType': payload['mimeType'],
                'contentBase64': payload['contentBase64'],
                'clientDocumentId': payload['clientDocumentId'],
              },
              timeout: AppApiClient.uploadTimeout,
            );
            final created = familyDocumentFromJson(response);
            final clientDocumentId = payload['clientDocumentId'] as String;
            _replaceDocumentId(cachedDocuments, clientDocumentId, created);
            handledActionIds.add(actionId);
            break;
          default:
            break;
        }
      } on ApiException catch (error) {
        if (error.statusCode >= 500) {
          networkFailed = true;
        } else {
          handledActionIds.add(actionId);
        }
      } catch (_) {
        networkFailed = true;
      }
    }

    await _saveDocuments(cachedDocuments);
    await _offlineStore.removeHandledPendingActions(handledActionIds);
  }

  List<FamilyDocument> _getCachedDocuments({String? viewerUserId}) {
    return filterDocumentsForViewer(
      _offlineStore
          .getDocuments()
          .map(familyDocumentFromJson)
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
      viewerUserId,
    );
  }

  Future<void> _saveDocuments(List<FamilyDocument> documents) {
    return _offlineStore.saveDocuments(
      documents.map(familyDocumentToJson).toList(),
    );
  }

  Future<void> _upsertDocument(FamilyDocument document) async {
    final cached = _offlineStore
        .getDocuments()
        .map(familyDocumentFromJson)
        .toList();
    final index = cached.indexWhere((item) => item.id == document.id);
    if (index >= 0) {
      cached[index] = document;
    } else {
      cached.insert(0, document);
    }
    cached.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await _saveDocuments(cached);
  }

  void _replaceDocumentId(
    List<FamilyDocument> documents,
    String oldId,
    FamilyDocument replacement,
  ) {
    final index = documents.indexWhere((document) => document.id == oldId);
    if (index >= 0) {
      documents[index] = replacement;
    } else {
      documents.insert(0, replacement);
    }
  }
}
