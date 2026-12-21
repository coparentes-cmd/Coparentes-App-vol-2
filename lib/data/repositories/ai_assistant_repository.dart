import '../api/app_api_client.dart';

class AiAssistantState {
  final bool available;
  final bool enabled;
  final DateTime? grantedAt;
  final DateTime? revokedAt;

  const AiAssistantState({
    required this.available,
    required this.enabled,
    this.grantedAt,
    this.revokedAt,
  });

  const AiAssistantState.unavailable()
      : available = false,
        enabled = false,
        grantedAt = null,
        revokedAt = null;

  factory AiAssistantState.fromJson(Map<String, dynamic> json) {
    return AiAssistantState(
      available: true,
      enabled: json['enabled'] == true,
      grantedAt: json['grantedAt'] is String
          ? DateTime.tryParse(json['grantedAt'] as String)
          : null,
      revokedAt: json['revokedAt'] is String
          ? DateTime.tryParse(json['revokedAt'] as String)
          : null,
    );
  }
}

class AiAssistantRepository {
  final AppApiClient _apiClient;

  AiAssistantRepository({required AppApiClient apiClient})
      : _apiClient = apiClient;

  Future<AiAssistantState> fetchState() async {
    try {
      final payload = await _apiClient.getJson('/ai/assistant');
      return AiAssistantState.fromJson(payload);
    } on ApiException catch (error) {
      if (error.statusCode == 404 || error.statusCode == 403) {
        return const AiAssistantState.unavailable();
      }
      rethrow;
    }
  }

  Future<AiAssistantState> setEnabled(bool granted) async {
    final payload = await _apiClient.patchJson('/ai/assistant', {
      'granted': granted,
    });
    return AiAssistantState.fromJson(payload);
  }

  Future<String> rewrite(String text) async {
    final payload = await _apiClient.postJson(
      '/ai/rewrite',
      {'text': text},
      timeout: const Duration(seconds: 25),
    );
    final suggestion = payload['suggestion'];
    if (suggestion is! String || suggestion.trim().isEmpty) {
      throw const ApiException(503, 'ai_unavailable');
    }
    return suggestion.trim();
  }
}
