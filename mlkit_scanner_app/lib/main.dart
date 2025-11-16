import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/home_screen.dart';
import 'utils/app_theme.dart';
import 'services/notification_service.dart';
import 'services/permission_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configuration de l'orientation (portrait uniquement)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Initialisation des services
  await _initializeServices();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: const MLKitScannerApp(),
    ),
  );
}

Future<void> _initializeServices() async {
  try {
    // Initialise les notifications
    await NotificationService.initialize();
    
    // Demande les permissions nécessaires
    await PermissionService.requestAllPermissions();
  } catch (e) {
    debugPrint('Erreur d\'initialisation des services: $e');
  }
}

class MLKitScannerApp extends StatelessWidget {
  const MLKitScannerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, themeProvider, localeProvider, child) {
        return MaterialApp(
          title: 'ML Kit Scanner',
          debugShowCheckedModeBanner: false,
          
          // Thème
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          
          // Localisation
          locale: localeProvider.locale,
          supportedLocales: const [
            Locale('fr', 'FR'), // Français
            Locale('en', 'US'), // Anglais
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          
          // Page d'accueil
          home: const HomeScreen(),
        );
      },
    );
  }
}

/// Provider pour gérer le thème de l'application
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  
  ThemeMode get themeMode => _themeMode;
  
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }
  
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light 
        ? ThemeMode.dark 
        : ThemeMode.light;
    notifyListeners();
  }
}

/// Provider pour gérer la langue de l'application
class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('fr', 'FR');
  
  Locale get locale => _locale;
  
  void setLocale(Locale locale) {
    if (!_isSupported(locale)) return;
    _locale = locale;
    // Optionnel : persister la préférence
    _saveLocalePreference(locale);
    notifyListeners();
  }
  
  bool _isSupported(Locale locale) {
    return ['fr', 'en'].contains(locale.languageCode);
  }
  
  void toggleLocale() {
    _locale = _locale.languageCode == 'fr'
        ? const Locale('en', 'US')
        : const Locale('fr', 'FR');
    _saveLocalePreference(_locale);
    notifyListeners();
  }
  
  Future<void> _saveLocalePreference(Locale locale) async {
    // Cette méthode peut être utilisée pour persister la préférence
    // (optionnel - actuellement juste un placeholder)
  }
}