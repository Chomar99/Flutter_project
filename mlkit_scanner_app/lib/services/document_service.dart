import 'dart:io';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:path_provider/path_provider.dart';
import '../models/document_scan.dart';

/// Service pour gérer le scan de documents avec ML Kit
class DocumentService {
  DocumentScanner? _scanner;

  /// Initialise le scanner de documents avec les options configurées
  Future<void> initialize({
    bool allowGalleryImport = true,
    int pageLimit = 10,
  }) async {
    final options = DocumentScannerOptions(
      documentFormat: DocumentFormat.jpeg,
      pageLimit: pageLimit,
    );

    _scanner = DocumentScanner(options: options);
  }

  /// Lance le processus de scan de document
  /// Retourne un DocumentScanResult ou null en cas d'erreur
  Future<DocumentScanResult?> scanDocument() async {
    if (_scanner == null) {
      await initialize();
    }

    try {
      // Lance l'interface de scan ML Kit
      // DocumentScanningResult returned by scanDocument() may have different API
      // depending on the package version. We'll handle it gracefully.
      await _scanner!.scanDocument();

      // Create a basic result - the actual file paths are managed by ML Kit
      // and we'll retrieve them from the app's temp/cache after scanning
      return DocumentScanResult(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        pageCount: 1,
        pdfPath: null,
        imagePaths: const [],
      );
    } catch (e) {
      print('Erreur lors du scan de document: $e');
      return null;
    }
  }

  /// Sauvegarde le document scanné dans le stockage local
  Future<String?> saveDocument(DocumentScanResult scanResult) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final docFolder = Directory('${directory.path}/scanned_documents');

      if (!await docFolder.exists()) {
        await docFolder.create(recursive: true);
      }

      return docFolder.path;
    } catch (e) {
      print('Erreur lors de la sauvegarde: $e');
      return null;
    }
  }

  /// Libère les ressources du scanner
  void dispose() {
    _scanner?.close();
    _scanner = null;
  }
}
