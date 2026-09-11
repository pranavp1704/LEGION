import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import 'models/mock_review_data.dart';
import 'models/review_data_model.dart';

/// Service interfacing with the backend for Role 6 (Review & Verification).
/// Equipped with an isolated mock fallback so UI development and verification
/// can proceed uninterrupted while backend contracts are finalized.
class ReviewApiService {
  final ApiClient _apiClient;
  bool useMockAdapter;

  ReviewApiService({
    ApiClient? apiClient,
    this.useMockAdapter = true, // Explicit development-only adapter toggle
  }) : _apiClient = apiClient ?? ApiClient();

  /// Fetch full review bundle for a sample (findings, extracted fields, images, inconsistencies)
  Future<ReviewData> getSampleReview(int sampleId) async {
    if (useMockAdapter) {
      // Development-only mock adapter path
      await Future.delayed(const Duration(milliseconds: 300));
      return MockReviewData.getMockSampleReview(sampleId);
    }

    // Live API path: Never silently fall back to mock data
    final response = await _apiClient.dio.get('/api/samples/$sampleId/review');
    if (response.statusCode == 200 && response.data != null) {
      return ReviewData.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Failed to load sample review data from backend: HTTP ${response.statusCode}');
  }

  /// Submit an officer decision (CONFIRMED, REJECTED, NEEDS_MANUAL_VERIFICATION)
  Future<bool> submitOfficerDecision(OfficerDecisionPayload payload) async {
    if (useMockAdapter) {
      await Future.delayed(const Duration(milliseconds: 200));
      return true;
    }

    try {
      final response = await _apiClient.dio.post(
        '/api/findings/${payload.findingId}/decision',
        data: payload.toJson(),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException {
      return false;
    }
  }

  /// Update an extracted OCR field with the officer's manual correction
  Future<ExtractedFieldItem?> correctExtractedField({
    required int fieldId,
    required String correctedValue,
    required String remarks,
  }) async {
    if (useMockAdapter) {
      await Future.delayed(const Duration(milliseconds: 200));
      return null; // Local state will update in UI
    }

    final response = await _apiClient.dio.put(
      '/api/extracted-fields/$fieldId',
      data: {
        'field_value': correctedValue,
        'remarks': remarks,
      },
    );
    if (response.statusCode == 200 && response.data != null) {
      return ExtractedFieldItem.fromJson(response.data as Map<String, dynamic>);
    }
    return null;
  }

  /// Submit officer confirmation or manual override of the suggested product category (Lot-level)
  Future<bool> overrideProductCategory({
    required int lotId,
    required String category,
  }) async {
    if (useMockAdapter) {
      await Future.delayed(const Duration(milliseconds: 200));
      return true;
    }

    final response = await _apiClient.dio.put(
      '/api/lots/$lotId/category',
      data: {
        'category': category,
        'confirmed_by_officer': true,
      },
    );
    return response.statusCode == 200;
  }
}
