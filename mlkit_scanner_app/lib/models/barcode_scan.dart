// ==================== barcode_scan.dart ====================

/// Modèle représentant le résultat d'un scan de code-barres
class BarcodeScanResult {
  final String id;
  final DateTime timestamp;
  final String rawValue;
  final String displayValue;
  final String format;
  final String valueType;
  final String imagePath;
  
  // Données spécifiques selon le type
  final String? url;
  final String? email;
  final String? phone;
  final String? wifi;
  
  BarcodeScanResult({
    required this.id,
    required this.timestamp,
    required this.rawValue,
    required this.displayValue,
    required this.format,
    required this.valueType,
    required this.imagePath,
    this.url,
    this.email,
    this.phone,
    this.wifi,
  });
  
  /// Convertit en Map pour la sauvegarde
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'rawValue': rawValue,
      'displayValue': displayValue,
      'format': format,
      'valueType': valueType,
      'imagePath': imagePath,
      'url': url,
      'email': email,
      'phone': phone,
      'wifi': wifi,
    };
  }
  
  /// Crée une instance depuis un Map
  factory BarcodeScanResult.fromJson(Map<String, dynamic> json) {
    return BarcodeScanResult(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      rawValue: json['rawValue'],
      displayValue: json['displayValue'],
      format: json['format'],
      valueType: json['valueType'],
      imagePath: json['imagePath'],
      url: json['url'],
      email: json['email'],
      phone: json['phone'],
      wifi: json['wifi'],
    );
  }
}
