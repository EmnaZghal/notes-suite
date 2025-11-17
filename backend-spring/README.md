# Notes Suite — Backend Spring

Backend Spring Boot pour une application de gestion de notes, avec authentification JWT, documentation Swagger/OpenAPI et persistance dans une base PostgreSQL.

## 1. Présentation

* **Nom de l’application** : `notes-backend`
* **Technos principales** :

  * Spring Boot 3.3.5
  * Java 21
  * PostgreSQL
  * JWT (jjwt)
  * Lombok
  * Springdoc OpenAPI (Swagger UI)
* **Build** : Maven (wrapper inclus)
* **Auth** : JWT (Bearer)

---

## 2. Prérequis

Avant de lancer le backend, assurez-vous d’avoir :

* **Java JDK 21** installé
* **PostgreSQL** accessible :

  * **Mode local (par défaut)**

    * URL : `jdbc:postgresql://localhost:5433/notesdb`
    * Utilisateur : `postgres`
    * Mot de passe : `1234`
* **Maven Wrapper** (utilisation de `mvnw.cmd` sous Windows)
* **Docker** *(optionnel)* si vous souhaitez containeriser l’application

---

## 3. Configuration

La configuration principale se trouve dans :
`src/main/resources/application.yml`

En exécution via Docker, les variables d’environnement suivantes sont utilisées (cf. `Dockerfile`) :

* `SPRING_DATASOURCE_URL=jdbc:postgresql://db:5432/notesdb`
* `SPRING_DATASOURCE_USERNAME=postgres`
* `SPRING_DATASOURCE_PASSWORD=1234`
* `SPRING_JPA_HIBERNATE_DDL_AUTO=update`
* `SPRING_PROFILES_ACTIVE=docker`

---

## 4. Lancer l’application en local

1. Vérifiez que **PostgreSQL** est démarré et que la base `notesdb` existe sur le port **5433** avec les identifiants indiqués.

2. Démarrez l’application en mode développement :

```bash
.\mvnw.cmd spring-boot:run
```

3. Ou construisez le JAR puis lancez-le :

```bash
.\mvnw.cmd clean package
java -jar target\notes-backend-0.0.1-SNAPSHOT.jar
```

L’API sera alors disponible sur :
👉 `http://localhost:8080/`

---

## 5. Lancer les tests

Pour exécuter l’ensemble de la suite de tests :

```bash
.\mvnw.cmd test
```

---

## 6. Documentation API (Swagger)

Une documentation interactive de l’API est disponible :

* **Swagger UI** : `http://localhost:8080/swagger-ui/index.html`
* **OpenAPI JSON** : `http://localhost:8080/v3/api-docs`

La configuration Swagger déclare un schéma de sécurité `bearerAuth` (JWT).
Pour les endpoints protégés, ajoutez l’en-tête HTTP suivant :

```http
Authorization: Bearer <votre_token_jwt>
```

---

## 7. Dépendances principales

* `spring-boot-starter-web` — création d’API REST
* `spring-boot-starter-security` — sécurité & intégration JWT
* `spring-boot-starter-data-jpa` — accès aux données via JPA/Hibernate
* `postgresql` — driver PostgreSQL
* `jjwt` — gestion des JSON Web Tokens
* `springdoc-openapi-starter-webmvc-ui` — génération de la doc OpenAPI + Swagger UI
* `lombok` — réduction du code boilerplate (getters/setters, builders, etc.)

---

## 8. Fonctionnalités

### 8.1 Authentification & sécurité (JWT)

* **Endpoints** :

  * Inscription : `POST /api/v1/auth/register`
  * Connexion : `POST /api/v1/auth/login`
  * Rafraîchissement de token : `POST /api/v1/auth/refresh`
* Sécurité documentée dans Swagger via le schéma `bearerAuth`
* Authentification par **JWT Bearer** (en-tête `Authorization`)

---

### 8.2 Gestion des notes (CRUD)

* Créer, lire, mettre à jour, supprimer une note
* Liste paginée des notes (paramètres `page` et `size`)
* Support du **Markdown** via le champ `contentMd`

---

### 8.3 Tags

* Ajout / mise à jour de tags associés à une note
* Les tags sont renvoyés dans les réponses au niveau du DTO `NoteResponse.tags`

---

### 8.4 Recherche & filtrage

* Recherche textuelle : paramètre `query`
* Filtrage par tag : paramètre `tag`
* Filtrage par visibilité : paramètre `visibility`
* Pagination : `page`, `size`

---

### 8.5 Visibilité des notes

Chaque note possède un niveau de visibilité :

* `PRIVATE`
* `PUBLIC`
* `SHARED`

La visibilité peut évoluer en fonction du partage (voir ci-dessous).

---

### 8.6 Partage entre utilisateurs

* Partage d’une note avec un autre utilisateur par e-mail :
  `POST /api/v1/notes/{id}/share/user`
* Consultation et suppression des partages :

  * `GET /api/v1/notes/{id}/shares`
  * `DELETE /api/v1/shares/{id}`
* Lorsqu’une note est partagée avec un autre utilisateur, sa visibilité passe automatiquement à `SHARED`.

---

### 8.7 Liens publics

* Création / suppression d’un lien public pour une note :

  * `POST /api/v1/notes/{id}/share/public`
  * `DELETE /api/v1/public-links/{id}`
* Accès à une note via un **token public** :

  * `GET /api/v1/p/{token}`
* La visibilité de la note passe en **`PUBLIC`** lorsqu’un lien public existe, et peut revenir à **`PRIVATE`** lorsqu’il est supprimé.

---

### 8.8 Permissions

* Le champ `canManage` dans les réponses indique si l’utilisateur courant **a les droits de gestion** sur la note (édition, suppression, partage, etc.).

---

### 8.9 Validation des données

Certaines contraintes sont appliquées aux entrées :

* `title`

  * Obligatoire
  * Longueur : **3 à 200 caractères**
* `contentMd`

  * Obligatoire
  * Longueur maximale : **50 000 caractères**

---

### 8.10 Observabilité & santé

* Endpoint de santé rapide :

  * `GET /api/v1/ping` → réponse : `pong`
* Documentation interactive via **Swagger UI** et spécification **OpenAPI**

---

### 8.11 Sécurité & CORS

* Sessions **stateless**
* CORS ouvert par défaut (configurable)
* Authentification via en-tête : `Authorization: Bearer <token>`

---

### 8.12 Déploiement & base de données

* Image Docker prévue avec configuration via **variables d’environnement** (PostgreSQL, profil `docker`, etc.)
* Persistance des données dans PostgreSQL, avec `spring.jpa.hibernate.ddl-auto=update` pour gérer automatiquement le schéma (en environnement de dev)
