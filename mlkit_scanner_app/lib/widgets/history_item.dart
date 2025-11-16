import 'package:flutter/material.dart';
import '../models/scan_result.dart';

/// Widget pour afficher un élément de l'historique
class HistoryItem extends StatelessWidget {
  final ScanResult scan;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const HistoryItem({
    Key? key,
    required this.scan,
    required this.onTap,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Icône de type de scan
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getScanTypeColor(context),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getScanTypeIcon(),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              
              // Informations du scan
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getScanTypeLabel(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDateTime(scan.timestamp),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Bouton de suppression
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') {
                    onDelete?.call();
                  }
                },
                itemBuilder: (BuildContext context) => [
                  const PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Supprimer', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getScanTypeLabel() {
    switch (scan.type) {
      case ScanType.barcode:
        return 'Scan de code-barres';
      case ScanType.document:
        return 'Scan de document';
    }
  }

  IconData _getScanTypeIcon() {
    switch (scan.type) {
      case ScanType.barcode:
        return Icons.qr_code_2;
      case ScanType.document:
        return Icons.description;
    }
  }

  Color _getScanTypeColor(BuildContext context) {
    switch (scan.type) {
      case ScanType.barcode:
        return Colors.blue;
      case ScanType.document:
        return Colors.orange;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'À l\'instant';
    } else if (difference.inMinutes < 60) {
      return 'Il y a ${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return 'Il y a ${difference.inHours}h';
    } else if (difference.inDays == 1) {
      return 'Hier';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays}j';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
