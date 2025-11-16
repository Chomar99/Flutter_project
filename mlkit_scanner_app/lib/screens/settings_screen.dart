import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';

/// Écran des paramètres
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Paramètres d'affichage
            _buildSectionTitle(context, 'Affichage'),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  // Thème
                  Consumer<ThemeProvider>(
                    builder: (context, themeProvider, _) {
                      return ListTile(
                        title: const Text('Thème'),
                        subtitle: Text(_getThemeName(themeProvider.themeMode)),
                        trailing: PopupMenuButton<ThemeMode>(
                          initialValue: themeProvider.themeMode,
                          onSelected: (ThemeMode mode) {
                            themeProvider.setThemeMode(mode);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Thème changé en ${_getThemeName(mode)}')),
                            );
                          },
                          itemBuilder: (BuildContext context) =>
                              const <PopupMenuEntry<ThemeMode>>[
                            PopupMenuItem<ThemeMode>(
                              value: ThemeMode.system,
                              child: Text('Système'),
                            ),
                            PopupMenuItem<ThemeMode>(
                              value: ThemeMode.light,
                              child: Text('Clair'),
                            ),
                            PopupMenuItem<ThemeMode>(
                              value: ThemeMode.dark,
                              child: Text('Sombre'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),

                  // Langue
                  Consumer<LocaleProvider>(
                    builder: (context, localeProvider, _) {
                      return ListTile(
                        title: const Text('Langue'),
                        subtitle: Text(
                            localeProvider.locale.languageCode == 'fr'
                                ? 'Français'
                                : 'English'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (String value) {
                            if (value == 'fr') {
                              localeProvider
                                  .setLocale(const Locale('fr', 'FR'));
                            } else {
                              localeProvider
                                  .setLocale(const Locale('en', 'US'));
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Langue changée')),
                            );
                          },
                          itemBuilder: (BuildContext context) =>
                              const <PopupMenuEntry<String>>[
                            PopupMenuItem<String>(
                              value: 'fr',
                              child: Text('Français'),
                            ),
                            PopupMenuItem<String>(
                              value: 'en',
                              child: Text('English'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Paramètres de notification et sons
            _buildSectionTitle(context, 'Notifications et sons'),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Notifications'),
                    subtitle: const Text('Recevoir les notifications'),
                    value: true,
                    onChanged: (value) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(value
                                ? 'Notifications activées'
                                : 'Notifications désactivées')),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Vibration'),
                    subtitle: const Text('Retour haptique'),
                    value: true,
                    onChanged: (value) {},
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Sons'),
                    subtitle: const Text('Sons de feedback'),
                    value: true,
                    onChanged: (value) {},
                  ),
                ],
              ),
            ),

            // Paramètres de stockage
            _buildSectionTitle(context, 'Stockage'),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  const ListTile(
                    title: Text('Espace utilisé'),
                    subtitle: Text('0 MB'),
                    trailing: Icon(Icons.storage),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Nettoyer le cache'),
                    subtitle: const Text('Supprimer les fichiers temporaires'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showClearCacheDialog(context),
                  ),
                ],
              ),
            ),

            // À propos et support
            _buildSectionTitle(context, 'À propos'),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  const ListTile(
                    title: Text('Version'),
                    subtitle: Text('1.0.0'),
                    trailing: Icon(Icons.info, size: 16),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Conditions d\'utilisation'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showDialog(
                      context,
                      'Conditions d\'utilisation',
                      'Veuillez consulter notre site web pour les conditions d\'utilisation complètes.',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
        ),
      ),
    );
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Clair';
      case ThemeMode.dark:
        return 'Sombre';
      case ThemeMode.system:
        return 'Système';
    }
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nettoyer le cache'),
        content: const Text('Êtes-vous sûr de vouloir supprimer le cache ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache nettoyé')),
              );
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _showDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
