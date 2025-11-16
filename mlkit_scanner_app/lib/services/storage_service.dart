import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scan_result.dart';

/// Service pour gérer le stockage local des résultats de scan
class StorageService {
  static const String _documentsKey = 'scanned_documents';
  static const String _barcodesKey = 'scanned_barcodes';
  static const String _settingsKey = 'app_settings';
  
  /// Sauvegarde un résultat de scan
  static Future<bool> saveScanResult(ScanResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = result.type == ScanType.document 
          ? _documentsKey 
          : _barcodesKey;
      
      // Récupère la liste existante
      final existing = await _getResults(key);
      
      // Ajoute le nouveau résultat
      existing.insert(0, result); // Ajoute au début
      
      // Limite à 50 résultats
      if (existing.length > 50) {
        existing.removeRange(50, existing.length);
      }
      
      // Sauvegarde
      final jsonList = existing.map((r) => r.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      
      return await prefs.setString(key, jsonString);
    } catch (e) {
      print('Erreur lors de la sauvegarde: $e');
      return false;
    }
  }
  
  /// Récupère tous les documents scannés
  static Future<List<ScanResult>> getDocuments() async {
    return await _getResults(_documentsKey);
  }
  
  /// Récupère tous les codes-barres scannés
  static Future<List<ScanResult>> getBarcodes() async {
    return await _getResults(_barcodesKey);
  }
  
  /// Récupère tous les résultats (documents + codes-barres)
  static Future<List<ScanResult>> getAllResults() async {
    final documents = await getDocuments();
    final barcodes = await getBarcodes();
    
    // Combine et trie par date
    final all = [...documents, ...barcodes];
    all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    return all;
  }
  
  /// Supprime un résultat spécifique
  static Future<bool> deleteResult(String id, ScanType type) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = type == ScanType.document ? _documentsKey : _barcodesKey;
      
      final results = await _getResults(key);
      results.removeWhere((r) => r.id == id);
      
      final jsonList = results.map((r) => r.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      
      return await prefs.setString(key, jsonString);
    } catch (e) {
      print('Erreur lors de la suppression: $e');
      return false;
    }
  }
  
  /// Efface tout l'historique
  static Future<bool> clearAllHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_documentsKey);
      await prefs.remove(_barcodesKey);
      return true;
    } catch (e) {
      print('Erreur lors de l\'effacement: $e');
      return false;
    }
  }
  
  /// Méthode privée pour récupérer les résultats
  static Future<List<ScanResult>> _getResults(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(key);
      
      if (jsonString == null) return [];
      
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => ScanResult.fromJson(json)).toList();
    } catch (e) {
      print('Erreur lors de la récupération: $e');
      return [];
    }
  }
  
  // ========== Paramètres de l'application ==========
  
  /// Sauvegarde les paramètres
  static Future<bool> saveSettings(Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(settings);
      return await prefs.setString(_settingsKey, jsonString);
    } catch (e) {
      print('Erreur lors de la sauvegarde des paramètres: $e');
      return false;
    }
  }
  
  /// Récupère les paramètres
  static Future<Map<String, dynamic>> getSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_settingsKey);
      
      if (jsonString == null) {
        return _defaultSettings();
      }
      
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      print('Erreur lors de la récupération des paramètres: $e');
      return _defaultSettings();
    }
  }
  
  /// Paramètres par défaut
  static Map<String, dynamic> _defaultSettings() {
    return {
      'sound_enabled': true,
      'vibration_enabled': true,
      'notifications_enabled': true,
      'theme_mode': 'system', // 'light', 'dark', 'system'
      'language': 'fr', // 'fr', 'en'
    };
  }
  
  /// Met à jour un paramètre spécifique
  static Future<bool> updateSetting(String key, dynamic value) async {
    final settings = await getSettings();
    settings[key] = value;
    return await saveSettings(settings);
  }
}