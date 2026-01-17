import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/health_data.dart';

/// Data Service for loading and managing CSV datasets
class DataService {
  static DataService? _instance;
  static DataService get instance => _instance ??= DataService._();
  
  DataService._();

  // Cached data
  List<Map<String, dynamic>>? _diseaseMedicineMapping;
  List<Map<String, dynamic>>? _healthCenters;
  List<Map<String, dynamic>>? _medicineMetadata;
  List<Map<String, dynamic>>? _lifestyleHealthData;
  List<Map<String, dynamic>>? _ocrDataset;
  Map<String, dynamic>? _ecoImpactScores;

  /// Load disease-medicine mapping
  Future<List<Map<String, dynamic>>> getDiseaseMedicineMapping() async {
    if (_diseaseMedicineMapping != null) return _diseaseMedicineMapping!;
    
    try {
      final data = await rootBundle.loadString('assets/data/disease_medicine_mapping.csv');
      _diseaseMedicineMapping = _parseCSV(data);
      return _diseaseMedicineMapping!;
    } catch (e) {
      // Fallback to hardcoded data
      _diseaseMedicineMapping = _getDefaultDiseaseMapping();
      return _diseaseMedicineMapping!;
    }
  }
      _diseaseMedicineMapping = _parseCSV(data);
      return _diseaseMedicineMapping!;
    } catch (e) {
      // Fallback to hardcoded data
      return _getDefaultDiseaseMapping();
    }
  }

  /// Load health centers locations
  Future<List<Map<String, dynamic>>> getHealthCenters() async {
    if (_healthCenters != null) return _healthCenters!;
    
    try {
      final data = await rootBundle.loadString('assets/data/health_centers_locations.csv');
      _healthCenters = _parseCSV(data);
      return _healthCenters!;
    } catch (e) {
      return [];
    }
  }

  /// Load medicine metadata
  Future<List<Map<String, dynamic>>> getMedicineMetadata() async {
    if (_medicineMetadata != null) return _medicineMetadata!;
    
    try {
      final data = await rootBundle.loadString('assets/data/medicine_metadata.csv');
      _medicineMetadata = _parseCSV(data);
      return _medicineMetadata!;
    } catch (e) {
      return [];
    }
  }

  /// Load lifestyle health dataset for training
  Future<List<Map<String, dynamic>>> getLifestyleHealthData() async {
    if (_lifestyleHealthData != null) return _lifestyleHealthData!;
    
    try {
      final data = await rootBundle.loadString('assets/data/lifestyle_health_dataset.csv');
      _lifestyleHealthData = _parseCSV(data);
      return _lifestyleHealthData!;
    } catch (e) {
      return [];
    }
  }

  /// Load OCR dataset
  Future<List<Map<String, dynamic>>> getOCRDataset() async {
    if (_ocrDataset != null) return _ocrDataset!;
    
    try {
      final data = await rootBundle.loadString('assets/data/medicine_ocr_dataset.csv');
      _ocrDataset = _parseCSV(data);
      return _ocrDataset!;
    } catch (e) {
      return [];
    }
  }

  /// Get eco impact scores
  Future<Map<String, dynamic>> getEcoImpactScores() async {
    if (_ecoImpactScores != null) return _ecoImpactScores!;
    
    try {
      final data = await rootBundle.loadString('assets/data/eco_impact_scores.csv');
      final rows = _parseCSV(data);
      if (rows.isNotEmpty) {
        _ecoImpactScores = rows.first;
      }
      return _ecoImpactScores ?? {};
    } catch (e) {
      return {};
    }
  }

  /// Parse CSV string to list of maps
  List<Map<String, dynamic>> _parseCSV(String csvData) {
    final lines = csvData.split('\n').where((line) => line.trim().isNotEmpty).toList();
    if (lines.isEmpty) return [];

    final headers = lines[0].split(',').map((h) => h.trim()).toList();
    final result = <Map<String, dynamic>>[];

      for (int i = 1; i < lines.length; i++) {
        final values = lines[i].split(',');
        if (values.length >= headers.length) {
          final row = <String, dynamic>{};
          for (int j = 0; j < headers.length; j++) {
            final value = j < values.length ? values[j].trim() : '';
            row[headers[j]] = _parseValue(value);
          }
          result.add(row);
        }
      }

    return result;
  }

  dynamic _parseValue(String value) {
    if (value.isEmpty) return '';
    // Try to parse as number
    if (value.contains('.')) {
      final doubleVal = double.tryParse(value);
      if (doubleVal != null) return doubleVal;
    }
    final intVal = int.tryParse(value);
    if (intVal != null) return intVal;
    return value;
  }

  List<Map<String, dynamic>> _getDefaultDiseaseMapping() {
    return [
      {'disease': 'Fever', 'medicine_name': 'Paracetamol', 'typical_duration_days': 6, 'daily_dose_units': 1},
      {'disease': 'Cold', 'medicine_name': 'Paracetamol', 'typical_duration_days': 18, 'daily_dose_units': 3},
      {'disease': 'Cough', 'medicine_name': 'Salbutamol', 'typical_duration_days': 7, 'daily_dose_units': 2},
    ];
  }
}
