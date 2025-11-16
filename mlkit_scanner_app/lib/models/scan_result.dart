// ==================== scan_result.dart ====================

import 'barcode_scan.dart';
import 'document_scan.dart';

/// Modèle générique pour stocker tous types de résultats
class ScanResult {
  final String id;
  final DateTime timestamp;
  final ScanType type;
  final dynamic data; // DocumentScanResult ou BarcodeScanResult
  
  ScanResult({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.data,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'type': type.toString(),
      'data': data.toJson(),
    };
  }
  
  factory ScanResult.fromJson(Map<String, dynamic> json) {
    final typeString = json['type'];
    final ScanType type = typeString == 'ScanType.document'
        ? ScanType.document
        : ScanType.barcode;
    
    final dynamic data = type == ScanType.document
        ? DocumentScanResult.fromJson(json['data'])
        : BarcodeScanResult.fromJson(json['data']);
    
    return ScanResult(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      type: type,
      data: data,
    );
  }
}

enum ScanType {
  document,
  barcode,
}