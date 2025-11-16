import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

/// Service pour gérer les permissions de l'application
class PermissionService {
  /// Demande toutes les permissions nécessaires au démarrage
  static Future<Map<Permission, PermissionStatus>> requestAllPermissions() async {
    Map<Permission, PermissionStatus> statuses = {};
    
    // Liste des permissions nécessaires
    final permissions = [
      Permission.camera,
      Permission.storage,
      Permission.photos, // iOS
      Permission.notification,
    ];
    
    for (var permission in permissions) {
      final status = await permission.request();
      statuses[permission] = status;
    }
    
    return statuses;
  }
  
  /// Vérifie si la permission caméra est accordée
  static Future<bool> isCameraGranted() async {
    return await Permission.camera.isGranted;
  }
  
  /// Demande la permission caméra
  static Future<bool> requestCamera() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }
  
  /// Vérifie si la permission stockage est accordée
  static Future<bool> isStorageGranted() async {
    if (await Permission.storage.isGranted) {
      return true;
    }
    if (await Permission.photos.isGranted) {
      return true;
    }
    return false;
  }
  
  /// Demande la permission stockage
  static Future<bool> requestStorage() async {
    final storageStatus = await Permission.storage.request();
    final photosStatus = await Permission.photos.request();
    
    return storageStatus.isGranted || photosStatus.isGranted;
  }
  
  /// Vérifie si la permission notification est accordée
  static Future<bool> isNotificationGranted() async {
    return await Permission.notification.isGranted;
  }
  
  /// Demande la permission notification
  static Future<bool> requestNotification() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }
  
  /// Ouvre les paramètres de l'application
  static Future<void> openAppSettings() async {
    await openAppSettings();
  }
  
  /// Affiche un dialogue pour demander la permission caméra
  static Future<bool> showCameraPermissionDialog(BuildContext context) async {
    final isGranted = await isCameraGranted();
    
    if (isGranted) return true;
    
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Caméra'),
        content: const Text(
          'L\'application a besoin d\'accéder à la caméra pour scanner '
          'les documents et codes-barres. Voulez-vous autoriser l\'accès ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Refuser'),
          ),
          ElevatedButton(
            onPressed: () async {
              final granted = await requestCamera();
              if (!granted && context.mounted) {
                // Si refusé, proposer d'ouvrir les paramètres
                _showSettingsDialog(context);
              }
              if (context.mounted) {
                Navigator.of(context).pop(granted);
              }
            },
            child: const Text('Autoriser'),
          ),
        ],
      ),
    ) ?? false;
  }
  
  /// Affiche un dialogue pour ouvrir les paramètres
  static Future<void> _showSettingsDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Requise'),
        content: const Text(
          'La permission a été refusée. Vous pouvez l\'activer '
          'manuellement dans les paramètres de l\'application.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              openAppSettings();
              Navigator.of(context).pop();
            },
            child: const Text('Ouvrir les Paramètres'),
          ),
        ],
      ),
    );
  }
  
  /// Vérifie le statut de toutes les permissions importantes
  static Future<PermissionCheckResult> checkAllPermissions() async {
    final camera = await isCameraGranted();
    final storage = await isStorageGranted();
    final notification = await isNotificationGranted();
    
    return PermissionCheckResult(
      camera: camera,
      storage: storage,
      notification: notification,
    );
  }
}

/// Résultat de la vérification des permissions
class PermissionCheckResult {
  final bool camera;
  final bool storage;
  final bool notification;
  
  PermissionCheckResult({
    required this.camera,
    required this.storage,
    required this.notification,
  });
  
  bool get allGranted => camera && storage && notification;
  bool get essentialGranted => camera && storage;
  
  List<String> get missingPermissions {
    List<String> missing = [];
    if (!camera) missing.add('Caméra');
    if (!storage) missing.add('Stockage');
    if (!notification) missing.add('Notifications');
    return missing;
  }
}