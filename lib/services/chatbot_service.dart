import 'dart:math';

/// AI Chatbot Service for health and medicine queries
/// Uses rule-based AI with pattern matching and context awareness
class ChatbotService {
  static final ChatbotService _instance = ChatbotService._();
  factory ChatbotService() => _instance;
  ChatbotService._();

  final List<Map<String, dynamic>> _conversationHistory = [];

  /// Process user message and generate AI response
  Future<String> processMessage(String userMessage) async {
    final message = userMessage.toLowerCase().trim();
    _conversationHistory.add({'role': 'user', 'content': userMessage});

    String response = _generateResponse(message);
    
    _conversationHistory.add({'role': 'assistant', 'content': response});
    
    // Keep only last 10 messages
    if (_conversationHistory.length > 20) {
      _conversationHistory.removeRange(0, _conversationHistory.length - 20);
    }

    return response;
  }

  String _generateResponse(String message) {
    // Health score related queries
    if (_containsAny(message, ['health score', 'lifestyle', 'health', 'score'])) {
      return _handleHealthScoreQuery(message);
    }

    // Medicine related queries
    if (_containsAny(message, ['medicine', 'medication', 'drug', 'pill', 'tablet'])) {
      return _handleMedicineQuery(message);
    }

    // Disease related queries
    if (_containsAny(message, ['disease', 'illness', 'symptom', 'sick', 'fever', 'cold', 'cough'])) {
      return _handleDiseaseQuery(message);
    }

    // Eco/return related queries
    if (_containsAny(message, ['return', 'donate', 'dispose', 'waste', 'eco', 'environment'])) {
      return _handleEcoQuery(message);
    }

    // Greeting
    if (_containsAny(message, ['hello', 'hi', 'hey', 'greetings'])) {
      return "Hello! I'm your Health & Eco-Medical Assistant. I can help you with:\n"
          '• Lifestyle health tracking\n'
          '• Medicine quantity optimization\n'
          '• Medicine return/donation guidance\n'
          '• Health and wellness questions\n\n'
          'What would you like to know?';
    }

    // Help
    if (_containsAny(message, ['help', 'what can you do', 'features'])) {
      return 'I can assist you with:\n\n'
          '🏥 **Health & Wellness:**\n'
          '• Calculate your lifestyle health score\n'
          '• Provide personalized health recommendations\n'
          '• Answer health-related questions\n\n'
          '💊 **Medicine Management:**\n'
          '• Predict optimal medicine quantities\n'
          '• Help with medicine return/donation\n'
          '• Provide medicine information\n\n'
          '🌱 **Eco-Medical Solutions:**\n'
          '• Guide on reducing medical waste\n'
          '• Find nearby donation centers\n'
          '• Calculate environmental impact\n\n'
          'Ask me anything about health or medicines!';
    }

    // Default response
    return "I understand you're asking about: ${message.substring(0, message.length > 50 ? 50 : message.length)}...\n\n"
        'I can help you with:\n'
        '• Health score calculations and lifestyle advice\n'
        '• Medicine quantity predictions\n'
        '• Medicine return/donation processes\n'
        '• General health and wellness questions\n\n'
        'Could you rephrase your question or ask about one of these topics?';
  }

  String _handleHealthScoreQuery(String message) {
    if (_containsAny(message, ['improve', 'better', 'increase', 'raise'])) {
      return 'To improve your health score, focus on:\n\n'
          '😴 **Sleep:** Aim for 7-9 hours of quality sleep\n'
          '🏃 **Activity:** Get at least 30 minutes of daily exercise\n'
          '🥗 **Diet:** Choose balanced meals with fruits and vegetables\n'
          '💧 **Hydration:** Drink 2-3 liters of water daily\n'
          '🧘 **Stress:** Practice meditation or deep breathing\n'
          '📱 **Screen Time:** Limit to 2-4 hours per day\n'
          '🚭 **Habits:** Reduce or quit smoking and limit alcohol\n\n'
          'Track your progress in the Health Score section!';
    }

    if (_containsAny(message, ['calculate', 'how', 'what is'])) {
      return 'Your health score is calculated using AI (Logistic Regression) based on:\n\n'
          '• Sleep hours (20% weight)\n'
          '• Physical activity (25% weight)\n'
          '• Diet type (15% weight)\n'
          '• Water intake (10% weight)\n'
          '• Stress level (15% weight)\n'
          '• Screen time (10% weight)\n'
          '• Smoking status (3% weight)\n'
          '• Alcohol consumption (2% weight)\n\n'
          'Go to the Health Score section to calculate yours!';
    }

    return 'I can help you understand and improve your health score. '
        'The score ranges from 0-100 and is based on your lifestyle factors. '
        'Would you like to calculate your score or get tips to improve it?';
  }

  String _handleMedicineQuery(String message) {
    if (_containsAny(message, ['quantity', 'how much', 'dose', 'dosage'])) {
      return 'I can help predict the optimal medicine quantity based on:\n'
          '• Disease/condition type\n'
          '• Treatment duration\n'
          '• Typical dosage patterns\n\n'
          'This helps avoid overbuying and reduces waste. '
          'Go to Medicine Optimization to get AI predictions!';
    }

    if (_containsAny(message, ['return', 'donate', 'unused'])) {
      return 'For unused medicines:\n\n'
          '1. **Return to Pharmacy:** Get refund if within return period\n'
          '2. **Donate to NGO/Clinic:** Help others in need\n'
          '3. **Safe Disposal:** Proper disposal to prevent environmental harm\n\n'
          'Use the Return/Donate Medicine feature to process your unused medicines!';
    }

    return 'I can help with medicine-related questions. '
        'I can predict optimal quantities, help with returns/donations, '
        'or provide general medicine information. What would you like to know?';
  }

  String _handleDiseaseQuery(String message) {
    if (_containsAny(message, ['fever'])) {
      return 'For fever, common treatments include:\n'
          '• Paracetamol (6 days, 1 dose/day)\n'
          '• Amoxicillin (4 days, 1 dose/day)\n'
          '• Rest and hydration\n\n'
          '⚠️ Always consult a doctor for proper diagnosis and treatment.';
    }

    if (_containsAny(message, ['cold'])) {
      return 'For cold symptoms:\n'
          '• Paracetamol (18 days, 3 doses/day)\n'
          '• Salbutamol (24 days, 2 doses/day)\n'
          '• Rest and warm fluids\n\n'
          '⚠️ This is general information. Consult a healthcare professional.';
    }

    if (_containsAny(message, ['cough'])) {
      return 'For cough:\n'
          '• Salbutamol (7 days, 2 doses/day)\n'
          '• Rest and stay hydrated\n\n'
          '⚠️ Persistent cough may need medical attention.';
    }

    return 'I can provide general information about common conditions, '
        "but I'm not a replacement for medical diagnosis. "
        'Always consult healthcare professionals for proper treatment. '
        'What specific condition would you like to know about?';
  }

  String _handleEcoQuery(String message) {
    return 'Eco-Medical Solutions help reduce medical waste:\n\n'
        '🌱 **Impact:**\n'
        '• Reduce plastic waste from medicine packaging\n'
        '• Lower carbon footprint\n'
        '• Prevent environmental contamination\n\n'
        '💡 **How to Help:**\n'
        '• Buy only needed medicine quantities\n'
        '• Return unused medicines\n'
        '• Donate to NGOs/clinics\n'
        '• Proper disposal of expired medicines\n\n'
        'Check your Eco-Impact Dashboard to see your contribution!';
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  List<Map<String, dynamic>> getConversationHistory() => List.unmodifiable(_conversationHistory);

  void clearHistory() {
    _conversationHistory.clear();
  }
}
