import 'package:flutter/material.dart';
import '../models/scan_result.dart';
import '../services/storage_service.dart';
import '../widgets/history_item.dart';

/// Écran pour afficher l'historique des scans
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<ScanResult>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    _historyFuture = StorageService.getAllResults();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _showClearHistoryDialog,
            tooltip: 'Effacer l\'historique',
          ),
        ],
      ),
      body: FutureBuilder<List<ScanResult>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Erreur: ${snapshot.error}'),
            );
          }

          final scanHistory = snapshot.data ?? [];
          return _buildBody(scanHistory);
        },
      ),
    );
  }

  Widget _buildBody(List<ScanResult> scanHistory) {
    if (scanHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Pas d\'historique',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Les scans apparaîtront ici',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[400],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: scanHistory.length,
      itemBuilder: (context, index) {
        final scan = scanHistory[index];
        return GestureDetector(
          onTap: () => _showScanDetails(scan),
          child: HistoryItem(
            scan: scan,
            onTap: () => _showScanDetails(scan),
            onDelete: () => _deleteScan(scan.id, scan.type),
          ),
        );
      },
    );
  }

  void _showScanDetails(ScanResult scan) {
    // Afficher les détails du scan
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Détails du scan'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Type: ${scan.type.name}'),
              const SizedBox(height: 8),
              Text('Date: ${scan.timestamp}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _deleteScan(String id, ScanType type) async {
    await StorageService.deleteResult(id, type);
    setState(() {
      _loadHistory();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Scan supprimé')),
    );
  }

  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Effacer l\'historique'),
        content: const Text('Êtes-vous sûr de vouloir supprimer tout l\'historique ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await StorageService.clearAllHistory();
              if (mounted) {
                setState(() {
                  _loadHistory();
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Historique effacé')),
                );
              }
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
