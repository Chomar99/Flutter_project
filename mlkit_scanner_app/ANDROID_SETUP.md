# Guide d'exécution du projet ML Kit Scanner sur Android

## Étape 1 : Préparation du téléphone Android

### 1.1 Activer le mode Développeur
1. Allez dans **Paramètres** → **À propos du téléphone**
2. Trouvez **Numéro de build** et appuyez dessus 7 fois
3. Un message "Mode développeur activé" apparaîtra

### 1.2 Activer le débogage USB
1. Allez dans **Paramètres** → **Options pour les développeurs**
2. Activez **Débogage USB**
3. Activez aussi **Installation à partir de sources inconnues** (si demandé)

### 1.3 Connecter le téléphone
1. Connectez votre téléphone à l'ordinateur avec un câble USB
2. Sélectionnez **Transférer des fichiers** ou **Appareil Android**
3. Une notification de débogage apparaîtra sur le téléphone - appuyez sur **Autoriser**

---

## Étape 2 : Vérifier la connexion du dispositif

Ouvrez PowerShell et exécutez :

```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app"
flutter devices
```

Vous devriez voir votre appareil listé. Exemple :
```
SM1234567 (mobile) • • android-arm64 • Android 12 (API 31)
```

---

## Étape 3 : Installer les dépendances

```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app"
flutter pub get
```

---

## Étape 4 : Exécuter l'application

### Option A : Exécution simple

```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app"
flutter run
```

### Option B : Exécution avec mode Release (plus rapide)

```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app"
flutter run --release
```

---

## Étape 5 : Vérifier les logs

Si vous voulez voir les logs en détail :

```powershell
flutter logs
```

---

## Dépannage

### ❌ L'appareil n'est pas détecté

1. **Vérifier la connexion USB :**
   ```powershell
   adb devices
   ```

2. **Si l'appareil est en "offline" :**
   ```powershell
   adb kill-server
   adb start-server
   adb devices
   ```

3. **Redémarrer le débogage USB :**
   - Désactivez et réactivez "Débogage USB" dans les options développeur

### ❌ Erreur de permissions

Si vous avez des erreurs de permissions Android :

1. Vérifiez `android/app/src/main/AndroidManifest.xml` (permissions configurées ✅)
2. Accordez les permissions manuellement sur le téléphone quand demandé

### ❌ Erreur : "flutter: command not found"

1. Vérifiez que Flutter est installé :
   ```powershell
   flutter --version
   ```

2. Si non, téléchargez-le depuis [flutter.dev](https://flutter.dev)

### ❌ Erreur de build gradle

```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app"
flutter clean
flutter pub get
flutter run
```

---

## Commandes utiles

| Commande | Action |
|----------|--------|
| `flutter run` | Lancer l'app en mode debug |
| `flutter run --release` | Lancer l'app en mode release |
| `flutter devices` | Lister les appareils connectés |
| `flutter logs` | Afficher les logs |
| `flutter clean` | Nettoyer le cache |
| `adb devices` | Lister les appareils Android |
| `adb kill-server` | Redémarrer le serveur ADB |

---

## Après le lancement

1. **L'application s'ouvrira automatiquement** sur votre téléphone
2. Acceptez les **permissions de caméra** et **stockage** quand demandées
3. Vous pouvez maintenant scanner des codes-barres et des documents !

---

## Construire un APK pour distribution

```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app"
flutter build apk --release
```

L'APK sera créé dans :
`build/app/outputs/flutter-apk/app-release.apk`

Vous pouvez installer manuellement avec :
```powershell
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## Questions fréquentes

**Q : Comment arrêter l'application ?**
A : Appuyez sur `Ctrl+C` dans PowerShell

**Q : Comment recharger l'application pendant le développement ?**
A : Appuyez sur `r` pour un hot-reload ou `R` pour un hot-restart

**Q : Où sont les logs de l'application ?**
A : Utilisez `flutter logs` pour les voir en temps réel

**Q : Comment installer sur plusieurs téléphones ?**
A : Connectez plusieurs téléphones et utilisez `flutter run -d <device_id>`
