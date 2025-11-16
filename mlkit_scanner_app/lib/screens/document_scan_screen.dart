import 'package:flutter/material.dart';
import '../models/scan_result.dart';
import '../services/document_service.dart';
import '../services/storage_service.dart';
import 'results_screen.dart';

class DocumentScanScreen extends StatefulWidget {
  const DocumentScanScreen({Key? key}) : super(key: key);

  @override
  State<DocumentScanScreen> createState() => _DocumentScanScreenState();
}

class _DocumentScanScreenState extends State<DocumentScanScreen> {
  final DocumentService _documentService = DocumentService();
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _documentService.initialize(
      allowGalleryImport: true,
      pageLimit: 10,
    );
  }

  @override
  void dispose() {
    _documentService.dispose();
    super.dispose();
  }

  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
    });

    try {
      // Lance le scanner ML Kit
      final result = await _documentService.scanDocument();

      if (result != null && mounted) {
        // Sauvegarde le document en galerie
        await _documentService.saveDocument(result);

        // Crée un ScanResult et le sauvegarde dans l'historique
        final scanResult = ScanResult(
          id: result.id,
          type: ScanType.document,
          timestamp: result.timestamp,
          data: result.imagePaths.join(','),
        );

        // Sauvegarde dans l'historique
        await StorageService.saveScanResult(scanResult);

        // Navigation vers l'écran de résultats
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ResultsScreen(
                scanType: ScanResultType.document,
                documentResult: result,
              ),
            ),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scan annulé ou aucun document détecté'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner un Document'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icône centrale
              Icon(
                Icons.description,
                size: 120,
                color: Colors.blue.withOpacity(0.7),
              ),
              const SizedBox(height: 30),

              Text(
                'Scan de Documents',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              Text(
                'Positionnez votre document dans le cadre.\nML Kit optimisera automatiquement la capture.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Conseils
              _InfoCard(
                icon: Icons.lightbulb_outline,
                title: 'Conseils',
                items: const [
                  'Assurez-vous d\'avoir un bon éclairage',
                  'Placez le document sur une surface plane',
                  'Évitez les ombres et reflets',
                  'Le document doit être bien visible',
                ],
              ),
              const SizedBox(height: 30),

              // Bouton de scan
              ElevatedButton.icon(
                onPressed: _isScanning ? null : _startScan,
                icon: _isScanning
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.camera_alt),
                label:
                    Text(_isScanning ? 'Scan en cours...' : 'Lancer le Scan'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget pour afficher des informations utiles
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> items;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items
                .map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(fontSize: 16)),
                          Expanded(
                            child: Text(
                              item,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ))
                .toList(),
          ],
        ),
      ),
    );
  }
}
