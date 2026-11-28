# ImmoSmart — Chaîne DevOps

ImmoSmart est une plateforme web de gestion et de consultation d'annonces immobilières, réalisée dans le cadre du projet de fin de module DevOps à l'ISET.

Technologies utilisées : Angular, Spring Boot 3.5, Java 17, MySQL 8.0, Docker, Docker Compose et GitHub Actions.

## 1. Présentation du projet

ImmoSmart repose sur trois composants principaux :

- **Frontend :** Angular pour l'interface utilisateur.
- **Backend :** Spring Boot pour l'API REST et la logique métier.
- **Base de données :** MySQL pour le stockage des données.

La chaîne DevOps automatise les tests, la construction des images Docker, leur publication sur GHCR et le déploiement.

## 2. Démarrage en une commande

**Prérequis :**
- Git
- Docker Desktop ou Docker Engine
- Docker Compose v2

### Cloner le projet

```bash
git clone https://github.com/Rimeh-BenSalah/immosmart.git
cd immosmart
```

### Configurer les variables d'environnement

Créer un fichier `.env` à la racine du projet :

```env
MYSQL_ROOT_PASSWORD=votre_mot_de_passe_root
MYSQL_APP_PASSWORD=votre_mot_de_passe_application
APP_SECRET=votre_secret_application
```

Remplacer les valeurs d'exemple par des valeurs personnelles. Ne jamais publier le fichier `.env` sur GitHub.

### Démarrer l'application

```bash
./scripts/start.sh
```

### Accès à l'application

- Frontend : http://localhost:4200
- Backend : http://localhost:8081
- Santé du Backend : http://localhost:8081/health

Vérifier les conteneurs :

```bash
docker compose ps
```

## 3. Architecture du projet

### Schéma de l'architecture

```text
             UTILISATEUR
                  |
                  v
           FRONTEND ANGULAR
              Port 4200
                  |
                  v
          BACKEND SPRING BOOT
              Port 8081
                  |
                  v
              MYSQL 8.0
          Port 3306 interne
                  |
             Volume Docker
```

### Rôle des composants

| Composant | Technologie | Rôle | Port |
|---|---|---|---|
| Frontend | Angular | Interface utilisateur | 4200 |
| Backend | Spring Boot 3.5 / Java 17 | API REST et logique métier | 8081 |
| Base de données | MySQL 8.0 | Stockage des données | 3306 (interne Docker) |

Docker Compose orchestre les services. Le Backend attend que MySQL soit opérationnel. Un volume Docker assure la persistance des données.

## 4. Tests et vérification

### Tests Backend

```bash
cd backend
mvn -B test
```

### Tests Frontend

```bash
cd frontend
npm ci
npm test -- --watch=false --browsers=ChromeHeadless
```

### Script de vérification

Depuis la racine du projet :

```bash
bash scripts/check-project.sh
```

- Code `0` : vérifications réussies.
- Code différent de `0` : erreur détectée.

## 5. Intégration continue (CI)

Le workflow `ci.yml` est déclenché lors de l'ouverture ou de la mise à jour d'une Pull Request vers `main`.

Étapes du pipeline :

1. Récupération du code source.
2. Configuration des environnements de test.
3. Exécution des tests Backend et Frontend.
4. Publication des rapports de tests comme artefacts.
5. Construction des images Docker après la réussite des tests grâce à `needs`.

### Exécutions des pipelines

**Pipeline réussi :**

https://github.com/Rimeh-BenSalah/immosmart/actions/runs/46147667641

**Pipeline échoué :**

https://github.com/Rimeh-BenSalah/immosmart/actions/runs/46078441728

## 6. Publication et déploiement (CD)

Le workflow `release.yml` est déclenché lors de l'envoi d'un tag commençant par `v`.

### Création d'une version

```bash
git tag -a v1.0.3 -m "Release ImmoSmart v1.0.3"
git push origin v1.0.3
```

### Publication sur GHCR

Les images Docker sont publiées sur GitHub Container Registry :

```text
ghcr.io/rimeh-bensalah/immosmart-backend
ghcr.io/rimeh-bensalah/immosmart-frontend
```

Les images publiées sont réutilisées pour le déploiement sans reconstruction.

### Déploiement

Version mise en service : **v1.0.3**

Configurer les variables nécessaires dans `.env`, notamment :

```env
APP_VERSION=v1.0.3
```

Récupérer les images et démarrer les services :

```bash
docker compose -f docker-compose.release.yml pull
docker compose -f docker-compose.release.yml up -d
```

Vérifier le déploiement :

```bash
docker compose -f docker-compose.release.yml ps
curl -i http://localhost:8081/health
```

Le Backend doit retourner HTTP 200 avec un statut `UP` et une base de données `UP`.

**Pipeline de publication et de déploiement :**

https://github.com/Rimeh-BenSalah/immosmart/actions/runs/46146969539

## 7. Rollback

Le rollback permet de revenir à une version précédente en cas de problème après un déploiement.

Exemple : revenir de `v1.0.3` à `v1.0.1`.

### Étape 1 : sélectionner l'ancienne version

```bash
export APP_VERSION=v1.0.1
```

### Étape 2 : récupérer les images précédentes

```bash
docker compose -f docker-compose.release.yml pull
```

### Étape 3 : redémarrer les services

```bash
docker compose -f docker-compose.release.yml up -d
```

### Étape 4 : vérifier le résultat

```bash
docker compose -f docker-compose.release.yml ps
curl -i http://localhost:8081/health
```

Le rollback réutilise les images déjà publiées sur GHCR et conserve les données de MySQL grâce au volume Docker persistant.

**Attention :** ne pas utiliser `docker compose down -v`, car cette commande peut supprimer les volumes persistants.

## 8. Correspondance avec la grille d'évaluation

| Exigence | Mise en œuvre dans ImmoSmart |
|---|---|
| Git et Pull Requests | Dépôt GitHub, branches, Pull Requests et protection de `main` |
| Script Bash | `scripts/check-project.sh` avec code de sortie 0 ou non nul |
| Docker | Dockerfiles, `.dockerignore`, tags explicites, utilisateurs non privilégiés et HEALTHCHECK |
| Docker Compose | Services Backend, Frontend et MySQL, dépendance avec `service_healthy` et volume persistant |
| CI | Tests automatisés, rapports comme artefacts et construction conditionnée par `needs` |
| CD | Tags `vX.Y.Z`, publication des images sur GHCR et déploiement |
| Rollback | Retour à une version précédente avec les images déjà publiées |
| Sécurité | Secrets dans `.env`, fichier exclu de Git et port MySQL non publié |

---

**Projet ImmoSmart — Projet de fin de module DevOps**

