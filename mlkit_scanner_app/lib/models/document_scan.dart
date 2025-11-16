// ==================== document_scan.dart ====================

/// Modèle représentant le résultat d'un scan de document
class DocumentScanResult {
  final String id;
  final DateTime timestamp;
  final int pageCount;
  final String? pdfPath;
  final List<String> imagePaths;
  
  DocumentScanResult({
    required this.id,
    required this.timestamp,
    required this.pageCount,
    this.pdfPath,
    required this.imagePaths,
  });
  
  /// Convertit en Map pour la sauvegarde locale
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'pageCount': pageCount,
      'pdfPath': pdfPath,
      'imagePaths': imagePaths,
    };
  }
  
  /// Crée une instance depuis un Map
  factory DocumentScanResult.fromJson(Map<String, dynamic> json) {
    return DocumentScanResult(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      pageCount: json['pageCount'],
      pdfPath: json['pdfPath'],
      imagePaths: List<String>.from(json['imagePaths']),
    );
  }
}
