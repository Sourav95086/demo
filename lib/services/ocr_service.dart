import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// OCR Service for extracting batch number and expiry date from medicine images
/// 
/// Uses Google ML Kit Text Recognition for on-device OCR processing.
class OCRService {
  final TextRecognizer _textRecognizer;

  OCRService() : _textRecognizer = TextRecognizer();

  /// Extract text from medicine image
  Future<String> extractText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizedText = await _textRecognizer.processImage(inputImage);
    
    return recognizedText.text;
  }

  /// Extract batch number from OCR text
  /// 
  /// Looks for patterns like: BATCH, BATCH NO, LOT, etc.
  String? extractBatchNumber(String ocrText) {
    final lines = ocrText.split('\n');
    
    for (var line in lines) {
      final upperLine = line.toUpperCase();
      
      // Look for batch patterns
      if (upperLine.contains('BATCH') || 
          upperLine.contains('LOT') ||
          upperLine.contains('BATCH NO')) {
        // Extract alphanumeric code after keyword
        final regex = RegExp(r'(?:BATCH|LOT|BATCH NO)[\s:]*([A-Z0-9]+)', caseSensitive: false);
        final match = regex.firstMatch(upperLine);
        if (match != null) {
          return match.group(1);
        }
      }
      
      // Alternative: look for alphanumeric codes (6-12 chars)
      final codeRegex = RegExp(r'[A-Z0-9]{6,12}');
      final codeMatch = codeRegex.firstMatch(line);
      if (codeMatch != null && !_isDate(codeMatch.group(0)!)) {
        return codeMatch.group(0);
      }
    }
    
    return null;
  }

  /// Extract expiry date from OCR text
  /// 
  /// Looks for date patterns: DD/MM/YYYY, MM/YYYY, etc.
  DateTime? extractExpiryDate(String ocrText) {
    final lines = ocrText.split('\n');
    
    for (var line in lines) {
      final upperLine = line.toUpperCase();
      
      // Look for expiry patterns
      if (upperLine.contains('EXP') || 
          upperLine.contains('EXPIRY') ||
          upperLine.contains('EXP DATE') ||
          upperLine.contains('USE BY')) {
        // Extract date after keyword
        final dateRegex = RegExp(
          r'(?:EXP|EXPIRY|EXP DATE|USE BY)[\s:]*(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})',
          caseSensitive: false,
        );
        final match = dateRegex.firstMatch(line);
        if (match != null) {
          return _parseDate(match.group(1)!);
        }
      }
      
      // Alternative: look for date patterns directly
      final datePatterns = [
        RegExp(r'\d{1,2}/\d{1,2}/\d{4}'), // DD/MM/YYYY
        RegExp(r'\d{1,2}-\d{1,2}-\d{4}'), // DD-MM-YYYY
        RegExp(r'\d{1,2}/\d{1,2}/\d{2}'), // DD/MM/YY
      ];
      
      for (var pattern in datePatterns) {
        final match = pattern.firstMatch(line);
        if (match != null) {
          final date = _parseDate(match.group(0)!);
          if (date != null && date.isAfter(DateTime.now())) {
            return date;
          }
        }
      }
    }
    
    return null;
  }

  DateTime? _parseDate(String dateStr) {
    try {
      // Try DD/MM/YYYY or DD-MM-YYYY
      final parts = dateStr.split(RegExp(r'[/-]'));
      if (parts.length == 3) {
        int day = int.parse(parts[0]);
        int month = int.parse(parts[1]);
        int year = int.parse(parts[2]);
        
        // Handle 2-digit years
        if (year < 100) {
          year += 2000;
        }
        
        return DateTime(year, month, day);
      }
    } catch (e) {
      // Parse failed
    }
    return null;
  }

  bool _isDate(String text) {
    return _parseDate(text) != null;
  }

  void dispose() {
    _textRecognizer.close();
  }
}
