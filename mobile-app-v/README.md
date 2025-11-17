# 📝 Notes Suite – Mobile App

Application Flutter moderne de prise de notes avec un système **offline-first**, une synchronisation intelligente, et une résolution de conflits basée sur **Last-Write-Wins (LWW)**.

---

## ✨ Fonctionnalités Principales

* 📄 CRUD complet (créer, lire, modifier, supprimer)
* 📵 **Mode hors-ligne robuste**

  * Cache local automatique (SQLite)
  * File d’opérations offline (CREATE/UPDATE/DELETE)
  * Sync automatique à la reconnexion
* 🤝 Partage de notes entre utilisateurs
* 🔗 Liens publics pour lecture externe
* 🔍 Recherche + filtres de visibilité
* ⚡ UI fluide & gestion d’état via Riverpod

---

## 🛠️ Stack Technique

* **Flutter / Dart**
* **Riverpod** – state management
* **Dio** – client HTTP
* **SQLite (sqflite)** – cache offline
* **flutter_secure_storage** – stockage JWT
* **connectivity_plus** – détection réseau
* Backend REST Spring Boot

---

## 📦 Installation

```bash
flutter pub get
flutter run
```

---

## ⚙️ Configuration Backend

Vérifiez que votre API expose :

* `GET /api/v1/notes`
* `POST /api/v1/notes`
* `PUT /api/v1/notes/{id}`
* `DELETE /api/v1/notes/{id}`
* Partage : `/share/user`, `/share/{id}`
* Public links : `/public/create`, `/public/{token}`

Configurer la base URL dans :

```
lib/core/api/endpoints.dart
```

---

# 📡 Mode Hors-Ligne (Offline-First)

L’app reste totalement fonctionnelle même sans Internet.

### 🔒 1. Cache local SQLite (`notes_local`)

Chaque note est stockée localement avec :

* id
* title
* content_md
* visibility
* tags
* updated_at
* can_manage
* public_link
* is_dirty
* status

### 📥 2. File d’attente (`offline_ops`)

Lorsqu’une action est effectuée hors ligne :

* elle est exécutée dans le cache
* enregistrée dans `offline_ops`
* synchronisée dès le retour Internet

Actions supportées :

* `CREATE`
* `UPDATE`
* `DELETE`

---

# 🔄 Synchronisation automatique

Assurée par `SyncService` :

1. Détection réseau
2. Lecture de `offline_ops`
3. Exécution des opérations dans l’ordre
4. Mise à jour du cache local
5. Nettoyage de la file d’attente

La sync est **silencieuse et transparente**.

---

# ⚔️ Résolution de Conflits – Last-Write-Wins (LWW)

Quand la note locale et celle du serveur diffèrent :

> 🏆 **La version la plus récente (updatedAt) gagne.**

### 🔍 Règles

| Comparaison                        | Décision                              |
| ---------------------------------- | ------------------------------------- |
| local.updatedAt > server.updatedAt | La version locale remplace le serveur |
| server.updatedAt > local.updatedAt | Le serveur remplace le cache local    |

### 📘 Exemple

* Offline → modif à **10:05**
* Serveur → modif à **10:08**

→ 10:08 gagne → version serveur conservée.

### 📍 LWW appliqué dans :

* `fetchNotes()`
* `fetchNoteById()`
* `SyncService._syncUpdate()`
* `NoteLocalDB.upsertNote()`

---

# 📁 Structure du Projet

```
lib/
 ├─ core/
 │   ├─ api/
 │   ├─ offline/
 │   │    ├─ database_helper.dart
 │   │    ├─ note_local_db.dart
 │   │    ├─ offline_queue_db.dart
 │   │    └─ sync_service.dart
 │   ├─ providers/
 │   └─ services/
 ├─ features/
 │   ├─ notes/
 │   ├─ public/
 │   ├─ share/
 │   └─ auth/
 ├─ models/
 ├─ router/
 └─ theme/
```

---

# 💡 UX / UI

* Pull-to-refresh
* Empty states
* Icônes de statut hors-ligne
* Feedback visu léger et cohérent Material 3

---

# 🧪 Tests Recommandés

## ✔ Mode Offline

* Désactiver Internet
* Créer / éditer / supprimer des notes
* Vérifier la présence des opérations dans `offline_ops`

## ✔ Mode Online

* Rétablir Internet
* Vérifier :

  * la synchronisation
  * l'application de LWW
  * les suppressions côté serveur

---

# 🔐 Sécurité

* JWT stocké via **flutter_secure_storage**
* Jamais loggé en clair
* Requête sécurisée via `Authorization: Bearer <token>`

---

# 🏗️ Build & Scripts (Android Emulateur ou Device Physique)

Le projet inclut un script pour exécuter automatiquement l’application sur **un téléphone Android branché en USB**.

## 📂 Emplacement

```
/scripts/run_device.bat
```

## ▶️ Utilisation

Dans un terminal :

```bash
cd scripts
.\run_device.bat
```

Le script :

✔ détecte ton téléphone Android
✔ récupère son ID automatiquement
✔ lance : `flutter run -d <device_id>`

## 📄 Contenu du script

```bat
@echo off
chcp 1252 >nul

echo Detecting Android physical device...

set DEVICE_ID=

for /f "tokens=1,2,3,4,5 delims= " %%a in ('flutter devices ^| findstr /i "android-arm64"') do (
    set DEVICE_ID=%%d
)

if "%DEVICE_ID%"=="" (
    echo No Android device detected!
    echo Make sure your phone is connected and USB debugging is enabled.
    pause
    exit /b
)

echo Device detected: %DEVICE_ID%
echo Launching Flutter app...
cd ..

flutter run -d %DEVICE_ID%

pause
```

## 📱 Prérequis

* Mode développeur Android activé
* Debug USB activé
* Appareil visible par ADB (`adb devices`)

---

