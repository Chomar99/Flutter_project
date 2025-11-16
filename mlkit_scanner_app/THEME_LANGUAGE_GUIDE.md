# Guide Thème et Langue - ML Kit Scanner

## 🎨 Gestion du Thème

### Comment ça marche

L'application utilise **Provider** pour gérer le thème globalement. Vous pouvez changer le thème à tout moment dans l'écran **Paramètres**.

### Thèmes disponibles

1. **Système** : Suit les paramètres du système (Android/iOS)
2. **Clair** : Force le thème clair (blanc, bleue)
3. **Sombre** : Force le thème sombre (noir, gris)

### Où changer le thème

1. Ouvrez l'application
2. Allez dans **≡ Menu** → **Paramètres**
3. Sous **Affichage**, cliquez sur **Thème**
4. Sélectionnez le thème souhaité

### Code - Comment utiliser le thème

```dart
// Accéder au couleur primaire
Color primaryColor = Theme.of(context).primaryColor;

// Accéder au texte
TextStyle titleStyle = Theme.of(context).textTheme.titleMedium;

// Vérifier si mode sombre
bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
```

### Fichier de configuration

Les couleurs sont définies dans : `lib/utils/app_theme.dart`

---

## 🌍 Gestion de la Langue

### Comment ça marche

L'application utilise **LocaleProvider** pour gérer la langue. Actuellement, deux langues sont supportées :
- **Français** (FR)
- **English** (EN)

### Où changer la langue

1. Ouvrez l'application
2. Allez dans **≡ Menu** → **Paramètres**
3. Sous **Affichage**, cliquez sur **Langue**
4. Sélectionnez la langue souhaitée

### Code - Comment utiliser la langue

```dart
// Accéder à la locale actuelle
Locale currentLocale = Provider.of<LocaleProvider>(context).locale;

// Changer la langue
Provider.of<LocaleProvider>(context, listen: false)
  .setLocale(const Locale('en', 'US'));

// Vérifier la langue actuelle
bool isFrench = currentLocale.languageCode == 'fr';
```

### Ajouter une nouvelle langue

1. **Créer un fichier de traduction** dans `lib/l10n/app_fr.arb` (ou autre langue)
2. **Ajouter la locale** dans `main.dart` :

```dart
supportedLocales: const [
  Locale('fr', 'FR'),
  Locale('en', 'US'),
  Locale('es', 'ES'), // Nouvelle langue
],
```

3. **Utiliser des textes traduits** avec `AppLocalizations` ou `Intl`

---

## 🔧 Structure du Code

### Provider (Gestion d'état)

**Fichier** : `lib/main.dart`

```dart
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners(); // Notifie tous les listeners
  }
}

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('fr', 'FR');
  
  void setLocale(Locale locale) {
    _locale = locale;
    notifyListeners();
  }
}
```

### Utiliser les Providers

**Avec Consumer** (recommandé) :

```dart
Consumer<ThemeProvider>(
  builder: (context, themeProvider, _) {
    return Text(
      'Mode: ${themeProvider.themeMode.name}',
    );
  },
)
```

**Avec read()** :

```dart
context.read<ThemeProvider>().setThemeMode(ThemeMode.dark);
```

---

## 📱 Fonctionnement sur Android

### Thème Système

Sur Android, si vous choisissez **Système** :
- L'app suit le thème du système (Paramètres → Affichage → Thème sombre)
- Si Android est en thème clair → app clair
- Si Android est en thème sombre → app sombre

### Persister les préférences

Pour **sauvegarder** le thème et la langue même après fermeture :

Ajoutez `shared_preferences` dans `pubspec.yaml` (déjà ajouté ✓)

```dart
import 'package:shared_preferences/shared_preferences.dart';

// Sauvegarder
final prefs = await SharedPreferences.getInstance();
await prefs.setString('theme_mode', 'dark');

// Charger
final themeName = prefs.getString('theme_mode') ?? 'system';
```

---

## ✨ Bonnes Pratiques

### 1. Toujours utiliser le thème du context

```dart
// ✅ Bon
Color color = Theme.of(context).primaryColor;

// ❌ Mauvais
Color color = Colors.blue; // Hardcodé
```

### 2. Utiliser Consumer pour les changements

```dart
// ✅ Bon - Rebuilds seulement le widget
Consumer<ThemeProvider>(
  builder: (context, provider, child) {
    return Container(
      color: provider.isDarkMode ? Colors.black : Colors.white,
    );
  },
)

// ❌ Mauvais - Rebuilds tout
if (Provider.of<ThemeProvider>(context).isDarkMode) {
  // ...
}
```

### 3. Internationalization (i18n)

Pour ajouter plusieurs traductions :

```dart
// lib/l10n/app_en.arb
{
  "hello": "Hello",
  "settings": "Settings"
}

// lib/l10n/app_fr.arb
{
  "hello": "Bonjour",
  "settings": "Paramètres"
}
```

---

## 🐛 Dépannage

### Le thème ne change pas
- Vérifier que `ThemeProvider` est correctement iniciatisé dans `main.dart`
- Vérifier que le `MultiProvider` est utilisé

### La langue ne change pas
- Vérifier que `LocaleProvider` est dans le `MultiProvider`
- Vérifier que la locale est dans `supportedLocales`

### Les couleurs ne s'appliquent pas
- Vérifier que vous utilisez `Theme.of(context)` et non les couleurs hardcodées
- Utiliser `Consumer` plutôt que `read()`

---

## 📚 Ressources

- **Provider Package** : https://pub.dev/packages/provider
- **Flutter Theme** : https://api.flutter.dev/flutter/material/ThemeData-class.html
- **Locale & i18n** : https://docs.flutter.dev/development/accessibility-and-localization/internationalization

