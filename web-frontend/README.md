# Notes Suite — Frontend Angular

Application web de gestion de notes développée avec **Angular**.
Elle propose une interface moderne pour consulter, créer et organiser des notes, avec une architecture modulaire et un packaging prêt pour la production (**Docker + Nginx**).

---

## Sommaire

* Aperçu
* Architecture
* Prérequis
* Installation
* Démarrage (développement)
* Scripts NPM
* Tests & qualité
* Build & déploiement
* Structure du projet
* Contribuer
* FAQ

---

## 1. Aperçu

* Frontend **Angular** basé sur des **standalone components**, prêt à être connecté à une API REST (ex: backend Notes Suite).
* Routage, **guards** et **interceptors** pour gérer :

  * la navigation,
  * l’authentification,
  * les requêtes HTTP et erreurs.
* Build optimisé pour la production, empaqueté dans une **image Docker** et servi via **Nginx**.

---

## 2. Architecture

Organisation principale de l’application :

* `src/app/app.ts` & `src/app/app.html`
  → Point d’entrée de l’application et template racine.

* `src/app/app.routes.ts`
  → Définition des routes et configuration du **lazy loading**.

* `src/app/app.config.ts`
  → Configuration globale (providers, initialisation, etc.).

* `src/app/components/`
  → Composants UI réutilisables (boutons, modals, listes, etc.).

* `src/app/pages/`
  → Pages de l’application (routées) : liste de notes, détail, login, etc.

* `src/app/core/`
  → Services transverses :

  * appels API,
  * gestion du stockage (localStorage, etc.),
  * utilitaires divers.

* `src/app/guards/`
  → **Route guards** (auth, permissions, résolveurs si nécessaires).

* `src/app/interceptors/`
  → Interceptors HTTP (headers d’authentification, gestion centralisée des erreurs).

* `src/app/models/`
  → Types et interfaces métier (Note, User, etc.).

* `src/styles.css`
  → Styles globaux de l’application.

* `Dockerfile` & `nginx.conf`
  → Configuration pour le build Docker et le serveur web de production.

**Principes clés :**

* Utilisation des **standalone components** et d’un routing modulaire.
* **Injection de dépendances** pour les services (API, gestion d’état).
* Interceptors pour centraliser l’authentification et la gestion des erreurs réseau.
* Séparation claire entre :

  * la **UI** (`components`, `pages`)
  * la **logique métier** (`core`, `models`).

---

## 3. Prérequis

* **Node.js LTS** et `npm` installés.
* *(Optionnel)* **Angular CLI** pour faciliter les commandes locales.
* *(Optionnel)* **Docker** pour un déploiement conteneurisé.

Vérifier la version Node :

```bash
node -v
```

---

## 4. Installation

Installer les dépendances du projet :

```bash
npm install
```

---

## 5. Démarrage en développement

Lancer le serveur de développement :

```bash
npm start
```

Par défaut, l’application est accessible sur :
👉 `http://localhost:4200/`

Si tu utilises Angular CLI, tu peux aussi démarrer avec :

```bash
ng serve
```

(selon ta configuration locale).

---

## 6. Scripts NPM

Les scripts exacts sont définis dans `package.json`.
Scripts courants attendus :

* `start` : lance l’application en mode développement.
* `build` : génère le bundle de production dans `dist/`.
* `test` : exécute les tests unitaires (si configurés).
* `e2e` : exécute les tests end-to-end (dossier `e2e/`).
* `lint` : vérifie la qualité du code (linting).

Exemple de build :

```bash
npm run build
```

---

## 7. Tests & qualité

* **Tests end-to-end (E2E)**

  * Localisation : `e2e/happy-path.spec.ts`
  * Exécution (si script configuré) :

    ```bash
    npm run e2e
    ```

* **Tests unitaires**

  * Localisation : `src/app/**/*.spec.ts`
  * Runner et configuration : voir `package.json`.

* **Linting & conventions**

  * Références : fichier `.editorconfig` et script `lint` dans `package.json`.

---

## 8. Build & déploiement

### Build de production

Le build de production génère les fichiers dans le dossier `dist/`.

```bash
npm run build
```

### Image Docker

Construire l’image Docker :

```bash
docker build -t notes-web .
```

Lancer le conteneur avec Nginx (port 80 exposé sur 8080 en local) :

```bash
docker run -p 8080:80 notes-web
```

L’application sera alors disponible sur :
👉 `http://localhost:8080/`

Le serveur **Nginx** est configuré via `nginx.conf`.
Tu peux y adapter :

* les headers,
* la politique de cache,
* la redirection des routes (SPA), etc.

---

## 9. Structure du projet (vue d’ensemble)

```text
.
├── src
│   ├── app
│   │   ├── app.ts
│   │   ├── app.html
│   │   ├── app.routes.ts
│   │   ├── app.config.ts
│   │   ├── components/
│   │   ├── pages/
│   │   ├── core/
│   │   ├── guards/
│   │   ├── interceptors/
│   │   └── models/
│   └── styles.css
├── e2e/
├── Dockerfile
├── nginx.conf
└── package.json
```

---

## 10. Contribuer

1. Forker le dépôt
2. Créer une branche de fonctionnalité :

   ```bash
   git checkout -b feature/ma-fonctionnalite
   ```
3. Développer, tester et lint :

   ```bash
   npm run lint
   npm run test
   ```
4. Soumettre une pull request avec une description claire des changements.

---
