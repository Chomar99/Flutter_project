import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:image_picker/image_picker.dart';
import '../models/barcode_scan.dart';

/// Service pour gérer le scan de codes-barres avec ML Kit
class BarcodeService {
  BarcodeScanner? _scanner;
  final ImagePicker _picker = ImagePicker();
  
  /// Initialise le scanner de codes-barres
  /// Peut être configuré pour des formats spécifiques ou tous les formats
  Future<void> initialize({
    List<BarcodeFormat>? formats,
  }) async {
    _scanner = BarcodeScanner();
  }
  
  /// Lance le scan depuis la caméra
  Future<List<BarcodeScanResult>> scanFromCamera() async {
    if (_scanner == null) {
      await initialize();
    }
    
    try {
      // Capture une image depuis la caméra
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (photo == null) return [];
      
      // Analyse l'image
      return await _processImage(photo.path);
      
    } catch (e) {
      print('Erreur lors du scan caméra: $e');
      return [];
    }
  }
  
  /// Lance le scan depuis la galerie
  Future<List<BarcodeScanResult>> scanFromGallery() async {
    if (_scanner == null) {
      await initialize();
    }
    
    try {
      // Sélectionne une image depuis la galerie
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
      );
      
      if (image == null) return [];
      
      // Analyse l'image
      return await _processImage(image.path);
      
    } catch (e) {
      print('Erreur lors du scan galerie: $e');
      return [];
    }
  }
  
  /// Traite une image et détecte les codes-barres
  Future<List<BarcodeScanResult>> _processImage(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final List<Barcode> barcodes = await _scanner!.processImage(inputImage);
      
      if (barcodes.isEmpty) {
        return [];
      }
      
      // Convertit les barcodes ML Kit en modèle personnalisé
      return barcodes.map((barcode) {
        return BarcodeScanResult(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          timestamp: DateTime.now(),
          rawValue: barcode.rawValue ?? '',
          displayValue: barcode.displayValue ?? '',
          format: _getBarcodeFormatName(barcode.format),
          valueType: _getBarcodeTypeName(barcode.type),
          imagePath: imagePath,
        );
      }).toList();
      
    } catch (e) {
      print('Erreur lors du traitement de l\'image: $e');
      return [];
    }
  }
  
  /// Convertit le format de barcode en nom lisible
  String _getBarcodeFormatName(BarcodeFormat format) {
    switch (format) {
      case BarcodeFormat.qrCode:
        return 'QR Code';
      case BarcodeFormat.ean13:
        return 'EAN-13';
      case BarcodeFormat.ean8:
        return 'EAN-8';
      case BarcodeFormat.upca:
        return 'UPC-A';
      case BarcodeFormat.upce:
        return 'UPC-E';
      case BarcodeFormat.code128:
        return 'Code 128';
      case BarcodeFormat.code39:
        return 'Code 39';
      case BarcodeFormat.code93:
        return 'Code 93';
      case BarcodeFormat.pdf417:
        return 'PDF417';
      case BarcodeFormat.aztec:
        return 'Aztec';
      case BarcodeFormat.dataMatrix:
        return 'Data Matrix';
      case BarcodeFormat.codabar:
        return 'Codabar';
      case BarcodeFormat.itf:
        return 'ITF';
      default:
        return 'Unknown';
    }
  }
  
  /// Convertit le type de données du barcode
  String _getBarcodeTypeName(BarcodeType type) {
    switch (type) {
      case BarcodeType.url:
        return 'URL';
      case BarcodeType.email:
        return 'Email';
      case BarcodeType.phone:
        return 'Téléphone';
      case BarcodeType.wifi:
        return 'WiFi';
      case BarcodeType.text:
        return 'Texte';
      case BarcodeType.contactInfo:
        return 'Contact';
      case BarcodeType.sms:
        return 'SMS';
      case BarcodeType.product:
        return 'Produit';
      default:
        return 'Autre';
    }
  }
  
  /// Libère les ressources
  void dispose() {
    _scanner?.close();
    _scanner = null;
  }
}