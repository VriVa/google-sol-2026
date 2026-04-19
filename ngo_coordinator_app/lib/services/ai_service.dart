// AI & OCR Service stubs
// TODO: Integrate Google Cloud Vision, Gemini, and custom ML models

class AIService {
  /// Classify report category from image using Google Cloud Vision API
  /// TODO: POST image bytes to Vision API
  /// API: https://vision.googleapis.com/v1/images:annotate
  Future<String?> classifyReportFromImage(List<int> imageBytes) async {
    // TODO: Send to Cloud Vision for label detection
    // Parse response to determine category: food, medical, flood, etc.
    await Future.delayed(const Duration(milliseconds: 1000));
    return null;
  }

  /// Suggest urgency level using Gemini from description text
  /// TODO: POST to Gemini API with prompt engineering
  Future<String?> suggestUrgencyFromText(String description) async {
    // TODO: POST to Gemini: "Based on this report: $description, what is the urgency: low/medium/high/critical?"
    await Future.delayed(const Duration(milliseconds: 800));
    return null;
  }

  /// Match best volunteer to a task based on skills and location
  /// TODO: Implement ML-based matching or use Gemini reranking
  Future<List<String>> matchVolunteersToTask({
    required String taskId,
    required List<String> requiredSkills,
    required double taskLat,
    required double taskLng,
  }) async {
    // TODO: Fetch available volunteers from Firestore
    // TODO: Score each volunteer based on skill match + proximity + score
    // Return sorted list of volunteer IDs
    await Future.delayed(const Duration(milliseconds: 1200));
    return [];
  }

  /// OCR: Extract text from uploaded image
  /// TODO: Use Google Cloud Vision Document Text Detection
  Future<String?> extractTextFromImage(List<int> imageBytes) async {
    // TODO: Send to Cloud Vision textAnnotations API
    await Future.delayed(const Duration(milliseconds: 800));
    return null;
  }
}
