import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/document_scan.dart';
import '../models/barcode_scan.dart';

enum ScanResultType { document, barcode }

class ResultsScreen extends StatelessWidget {
  final ScanResultType scanType;
  final DocumentScanResult? documentResult;
  final List<BarcodeScanResult>? barcodeResults;

  const ResultsScreen({
    Key? key,
    required this.scanType,
    this.documentResult,
    this.barcodeResults,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          scanType == ScanResultType.document
              ? 'Résultat du Document'
              : 'Résultat du Code-Barres',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareResult(),
          ),
        ],
      ),
      body: SafeArea(
        child: scanType == ScanResultType.document
            ? _buildDocumentResult(context)
            : _buildBarcodeResult(context),
      ),
    );
  }

  Widget _buildDocumentResult(BuildContext context) {
    if (documentResult == null) {
      return const Center(child: Text('Aucun résultat'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Carte récapitulative
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 64,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Document Scanné avec Succès',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  _InfoRow(
                    icon: Icons.description,
                    label: 'Pages',
                    value: '${documentResult!.pageCount}',
                  ),
                  const Divider(height: 24),
                  _InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Date',
                    value: _formatDate(documentResult!.timestamp),
                  ),
                  const Divider(height: 24),
                  _InfoRow(
                    icon: Icons.folder,
                    label: 'Format',
                    value: documentResult!.pdfPath != null ? 'PDF + JPEG' : 'JPEG',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Aperçu des images
          if (documentResult!.imagePaths.isNotEmpty) ...[
            Text(
              'Aperçu des Pages',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: documentResult!.imagePaths.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(documentResult!.imagePaths[index]),
                        width: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
          
          // Boutons d'action
          ElevatedButton.icon(
            // Disable the button when there is no PDF path
            onPressed: documentResult?.pdfPath != null ? () => _openDocument(context) : null,
            icon: const Icon(Icons.open_in_new),
            label: const Text('Ouvrir le PDF'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _saveToGallery(context),
            icon: const Icon(Icons.save_alt),
            label: const Text('Sauvegarder dans la Galerie'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarcodeResult(BuildContext context) {
    if (barcodeResults == null || barcodeResults!.isEmpty) {
      return const Center(child: Text('Aucun code-barres détecté'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20.0),
      itemCount: barcodeResults!.length,
      itemBuilder: (context, index) {
        final barcode = barcodeResults![index];
        return _BarcodeCard(barcode: barcode);
      },
    );
  }

  void _shareResult() {
    if (scanType == ScanResultType.document && documentResult?.pdfPath != null) {
      Share.shareXFiles(
        [XFile(documentResult!.pdfPath!)],
        text: 'Document scanné le ${_formatDate(documentResult!.timestamp)}',
      );
    } else if (scanType == ScanResultType.barcode && barcodeResults != null) {
      final text = barcodeResults!
          .map((b) => '${b.format}: ${b.displayValue}')
          .join('\n');
      Share.share(text);
    }
  }

  void _openDocument(BuildContext context) async {
    final path = documentResult?.pdfPath;
    if (path == null) return;

    final uri = Uri.file(path);
    try {
      final can = await canLaunchUrl(uri);
      if (!can) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aucune application disponible pour ouvrir le PDF')),
        );
        return;
      }

      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'ouverture: $e')),
      );
    }
  }

  void _saveToGallery(BuildContext context) async {
    // If there are images, we would save them to gallery. If not, inform the user.
    if (documentResult == null || documentResult!.imagePaths.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucune image disponible à sauvegarder')),
      );
      return;
    }

    // Placeholder: saving is platform-specific and may require additional packages.
    // For now, inform the user that images exist and should be saved.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Images prêtes à être sauvegardées (fonctionnalité à implémenter)')),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blue),
        const SizedBox(width: 12),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _BarcodeCard extends StatelessWidget {
  final BarcodeScanResult barcode;

  const _BarcodeCard({required this.barcode});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    barcode.format,
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: barcode.displayValue));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copié dans le presse-papiers')),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              barcode.displayValue,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Type: ${barcode.valueType}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            if (barcode.url != null) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => launchUrl(Uri.parse(barcode.url!)),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Ouvrir le lien'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}