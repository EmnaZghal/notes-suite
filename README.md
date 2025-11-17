# Notes Suite — Monorepo

Suite applicative de gestion de notes organisée en **monorepo**, comprenant :

* un **backend Spring Boot** (API REST + PostgreSQL + JWT),
* un **frontend Angular** servi par **Nginx**,
* une **application mobile Flutter**.

L’ensemble **backend + frontend + base de données** peut être démarré via une **seule commande** grâce à `docker-compose`.

---

## Prérequis

Obligatoires :

* **Docker Desktop** (avec Docker Compose v2 intégré)
* Accès aux ports locaux : `5433`, `8080`, `4200`
* **Git** pour cloner et mettre à jour le dépôt

Optionnels (pour un développement séparé par projet) :

* **Java JDK 21** + Maven Wrapper (`mvnw.cmd`) pour `backend-spring`
* **Node.js LTS** + `npm` pour `web-frontend`
* **Flutter 3.x** + Android Studio/SDK pour `mobile-app-v`

---

## Architecture du monorepo

Arborescence principale :

* `backend-spring/`
  → API REST **Spring Boot 3** (Java 21) avec PostgreSQL, JWT et Swagger.

* `web-frontend/`
  → Application **Angular**, buildée pour la production et servie par **Nginx**.

* `mobile-app-v/`
  → Application **Flutter** (non gérée par `docker-compose`, démarrage manuel, voir script ci-dessous).

* `docker/docker-compose.yml`
  → Fichier d’orchestration Docker pour la stack **DB + API + Web**.

---

## Services Docker (docker-compose)

### 1. Base de données — `db`

* Image : `postgres:17.5-alpine3.21`
* Port local : `5433` → port conteneur `5432`
* Volume persistant : `postgres_data`
* Base par défaut :

  * Nom : `notesdb`
  * Utilisateur : `postgres`
  * Mot de passe : `1234`

### 2. API — `api`

* Build : `backend-spring/Dockerfile`
* Port local : `8080` → port conteneur `8080`
* Variables d’environnement principales :

  * `SPRING_PROFILES_ACTIVE=docker`
  * `SPRING_DATASOURCE_URL`
  * `SPRING_DATASOURCE_USERNAME`
  * `SPRING_DATASOURCE_PASSWORD`

### 3. Frontend web — `web`

* Build : `web-frontend/Dockerfile`
* Serveur : **Nginx**
* Port local : `4200` → port conteneur `80`

### Réseau & stockage

* Réseau Docker : `notes-network`
* Volume : `postgres_data` pour la persistance PostgreSQL

---

## Points d’accès (après démarrage)

* **Frontend** : `http://localhost:4200/`
* **API (Swagger UI)** : `http://localhost:8080/swagger-ui/index.html`
* **PostgreSQL** : `localhost:5433` (`notesdb` / `postgres` / `1234`)

---

## Commande unique “up”

Depuis la **racine** du projet, démarrer toute la stack (DB + API + Web) :

```bash
docker compose -f docker\docker-compose.yml up -d --build
```

Une fois les conteneurs démarrés :

* le **frontend** est accessible sur `http://localhost:4200/`
* l’**API** est accessible sur `http://localhost:8080/`
* la **base PostgreSQL** est accessible sur `localhost:5433`

---

## Application mobile (Flutter)

L’application mobile **n’est pas conteneurisée** : elle se lance directement sur un device ou un émulateur.

Un script est fourni pour lancer l’app sur un device (ou émulateur) sous Windows :

* Emplacement du script :
  `mobile-app-v\scripts\run_device.bat`

Exécution :

```bat
cd mobile-app-v
scripts\run_device.bat

