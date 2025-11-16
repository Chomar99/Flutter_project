# 🚀 Commander pour Exécuter l'App Android avec Câble USB

## ✅ ÉTAPE 1 : Préparer le Téléphone Android

### 1.1 Activer le Mode Développeur
1. Allez à : **Paramètres** → **À propos du téléphone**
2. Trouvez **"Numéro de build"** et appuyez dessus **7 fois**
3. Un message "Mode développeur activé" apparaîtra

### 1.2 Activer le Débogage USB
1. Allez à : **Paramètres** → **Options pour les développeurs** (nouveau menu)
2. Activez **"Débogage USB"** ✓
3. Activez **"Installation depuis sources inconnues"** ✓

### 1.3 Connecter le Téléphone
1. Branchez le téléphone avec un **câble USB-C ou Micro USB**
2. Sélectionnez **"Transférer des fichiers (MTP)"** sur le téléphone
3. Appuyez sur **"Autoriser"** quand demandé

---

## ✅ ÉTAPE 2 : Commandes PowerShell Exactes

Ouvrez **PowerShell** et copiez-collez ces commandes une par une :

### 2.1 Vérifier la connexion du téléphone

```powershell
adb devices
```

**Résultat attendu :**
```
List of attached devices
SM1234567                      device
```

Si vous voyez `device` = ✅ Connecté  
Si vous voyez `offline` = ❌ Redémarrez le débogage USB

### 2.2 Se déplacer dans le projet

```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app"
```

### 2.3 Installer les dépendances

```powershell
flutter pub get
```

### 2.4 Exécuter l'application (Option Simple)

```powershell
flutter run
```

**Ou pour plus rapide (Release):**

```powershell
flutter run --release
```

---

## 📋 COMMANDES RAPIDES (Copier-Coller)

### ✨ Commande Complète en Une Seule Ligne

```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app" ; flutter pub get ; flutter run
```

### ⚡ Commande Rapide (Release)

```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app" ; flutter run --release
```

### 🔍 Voir les Logs en Temps Réel

```powershell
flutter logs
```

### 🔄 Hot Reload (Pendant l'exécution)

Appuyez sur **`r`** dans PowerShell pour recharger l'app  
Appuyez sur **`R`** pour redémarrer complètement

### ⛔ Arrêter l'application

Appuyez sur **`Ctrl+C`** dans PowerShell

---

## 🎯 RÉSUMÉ : 3 Étapes pour Exécuter

### Étape 1 : Vérifier la connexion
```powershell
adb devices
```

### Étape 2 : Aller au dossier
```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app"
```

### Étape 3 : Lancer l'app
```powershell
flutter run
```

**C'est tout ! L'app s'ouvrira automatiquement sur votre téléphone ! 🎉**

---

## 🚨 Dépannage

### ❌ Erreur : "adb: command not found"

**Solution :**
```powershell
flutter doctor
```

Si Flutter n'est pas configuré, téléchargez-le depuis https://flutter.dev

### ❌ Erreur : "No connected devices"

```powershell
adb kill-server
adb start-server
adb devices
```

Puis redémarrez le débogage USB sur le téléphone.

### ❌ Appareil en "offline"

1. Débranchez le câble USB
2. Attendez 2 secondes
3. Rebranchez le câble
4. Appuyez sur **Autoriser** sur le téléphone
5. Exécutez `adb devices` à nouveau

### ❌ Erreur de permission "Permission denied"

```powershell
flutter clean
flutter pub get
flutter run
```

### ❌ L'app ne démarre pas

Vérifiez les logs :
```powershell
flutter logs
```

---

## 📱 Après le Lancement

1. **L'app s'ouvrira automatiquement** sur le téléphone
2. **Acceptez les permissions** demandées (Caméra, Stockage, etc.)
3. Vous pouvez maintenant **scanner des codes-barres et documents** ! ✨

---

## 🎮 Contrôles Pendant l'Exécution

| Touche | Action |
|--------|--------|
| `r` | Hot Reload (recharge le code) |
| `R` | Hot Restart (redémarrage complet) |
| `q` | Quitter l'application |
| `Ctrl+C` | Arrêter complètement |

---

## 💾 Créer un APK (fichier d'installation)

Pour partager l'app ou l'installer ultérieurement :

```powershell
cd "c:\Users\Asus\Desktop\flutter\mlkit_scanner_app"
flutter build apk --release
```

**L'APK sera créé à :**
```
build/app/outputs/flutter-apk/app-release.apk
```

Vous pouvez alors l'installer avec :
```powershell
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## 📊 Vérifier l'État

```powershell
# Voir les infos du système Flutter
flutter doctor

# Voir les appareils connectés
flutter devices

# Voir les logs temps réel
flutter logs

# Voir la version de Flutter
flutter --version
```

---

## ✅ Checklist Avant de Lancer

- [ ] Mode Développeur activé sur le téléphone
- [ ] Débogage USB activé
- [ ] Téléphone connecté avec câble USB
- [ ] Appuyé sur "Autoriser" sur le téléphone
- [ ] Téléphone apparaît dans `adb devices`
- [ ] Dossier du projet correct : `c:\Users\Asus\Desktop\flutter\mlkit_scanner_app`

**Si tout est coché → Lancez `flutter run` ! ✨**

