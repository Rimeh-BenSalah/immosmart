
# ImmoSmart — Chaîne DevOps

Plateforme web de gestion et de consultation d'annonces immobilières, développée avec Angular et Spring Boot. Le projet est conteneurisé avec Docker, assemblé avec Docker Compose, testé et livré automatiquement avec GitHub Actions. Les images Docker sont publiées sur GitHub Container Registry (GHCR).

## 1. Démarrer le projet en une commande

### Prérequis

- Git
- Docker Desktop ou Docker Engine
- Docker Compose v2

### Configuration

Depuis la racine du projet, définir les variables d'environnement nécessaires :

```bash
export MYSQL_ROOT_PASSWORD="votre_mot_de_passe_root"
export MYSQL_APP_PASSWORD="votre_mot_de_passe_application"
export APP_SECRET="votre_secret_application"
```

### Construire et démarrer l'application

```bash
./scripts/start.sh
```

Le script construit les images Backend et Frontend, puis démarre les services avec Docker Compose.

### Accès à l'application

- Frontend : http://localhost:4200
- Backend : http://localhost:8081
- Santé du Backend : http://localhost:8081/health

Pour arrêter les services sans supprimer les données :

```bash
docker compose stop
```

## 2. Architecture du projet

ImmoSmart repose sur trois composants principaux :

| Composant | Technologie | Port |
|---|---|---|
| Frontend | Angular | 4200 |
| Backend | Spring Boot 3.5, Java 17 | 8081 |
| Base de données | MySQL 8.0 | 3306 (interne Docker) |

### Architecture générale

```text
              Navigateur
                  |
                  v
          Frontend Angular
           localhost:4200
                  |
                  v
         Backend Spring Boot
           localhost:8081
                  |
                  v
              MySQL 8.0
           Réseau Docker
           Volume persistant
```

La communication entre le Backend et la base de données utilise le nom du service Docker `db`.

Le port MySQL n'est pas publié sur la machine hôte. Les données sont conservées dans un volume Docker persistant.

### Structure du dépôt

```text
immosmart/
├── backend/
│   ├── Dockerfile
│   └── src/
├── frontend/
│   ├── Dockerfile
│   ├── .dockerignore
│   └── src/
├── db/
│   └── init.sql
├── scripts/
│   ├── check-project.sh
│   └── start.sh
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── release.yml
├── docker-compose.yml
├── docker-compose.release.yml
└── README.md
```

## 3. Conteneurisation et Docker Compose

Les images Docker utilisent :

- Une construction multi-stage.
- Des utilisateurs non privilégiés.
- Des contrôles de santé `HEALTHCHECK`.
- Des tags explicites.

Les services sont démarrés dans le bon ordre grâce à `depends_on` et `condition: service_healthy`.

Le projet utilise :

- Un service MySQL 8.0.
- Un Backend Spring Boot.
- Un Frontend Angular servi par Nginx.
- Un volume persistant pour les données MySQL.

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
./scripts/check-project.sh
```

Résultats :

- Code de sortie `0` : vérifications réussies.
- Code différent de `0` : une ou plusieurs erreurs détectées.

## 5. Intégration continue (CI)

Le workflow `.github/workflows/ci.yml` est déclenché lors de l'ouverture ou de la mise à jour d'une Pull Request vers `main`.

Il réalise les opérations suivantes :

1. Récupération du code source.
2. Tests Backend avec Java 17 et Java 21.
3. Tests Frontend avec Node.js 22.
4. Publication des rapports de tests comme artefacts.
5. Construction des images Docker uniquement après la réussite des tests.

La construction des images dépend des jobs de tests grâce à `needs`.

### Pipeline réussi

https://github.com/Rimeh-BenSalah/immosmart/actions/runs/46147667641

### Pipeline échoué

https://github.com/Rimeh-BenSalah/immosmart/actions/runs/46078441728

## 6. Publication des versions Docker

Le workflow `.github/workflows/release.yml` est déclenché lorsqu'un tag commençant par `v` est envoyé sur GitHub.

Exemple :

```bash
git tag -a v1.0.3 -m "Release ImmoSmart v1.0.3"
git push origin v1.0.3
```

Les images sont publiées sur GitHub Container Registry :

- `ghcr.io/rimeh-bensalah/immosmart-backend`
- `ghcr.io/rimeh-bensalah/immosmart-frontend`

Les images publiées sont réutilisées pour le déploiement, sans reconstruction.

## 7. Déploiement dans l'environnement de test

Le déploiement est automatisé après la publication d'un tag.

Le workflow réalise les opérations suivantes :

1. Publication des images Backend et Frontend.
2. Récupération des images sur le serveur de test.
3. Démarrage ou mise à jour des conteneurs avec Docker Compose.
4. Vérification de l'état de santé du Backend.

### Version actuellement déployée

**v1.0.3**

Vérification :

```bash
curl -i http://localhost:8081/health
```

Réponse attendue :

```json
{
  "version": "v1.0.3",
  "database": "UP",
  "status": "UP"
}
```

### Exécution du déploiement

https://github.com/Rimeh-BenSalah/immosmart/actions/runs/46146969539

## 8. Retour arrière (Rollback)

Le rollback permet de revenir à une version précédente sans reconstruire les images Docker et sans supprimer les données de la base de données.

Exemple : revenir de `v1.0.3` à `v1.0.1`.

### 1. Configurer la version précédente

```bash
export APP_VERSION=v1.0.1
```

### 2. Récupérer les images

```bash
docker compose -f docker-compose.release.yml pull
```

### 3. Redémarrer les services

```bash
docker compose -f docker-compose.release.yml up -d
```

### 4. Vérifier les conteneurs

```bash
docker compose -f docker-compose.release.yml ps
```

### 5. Vérifier la santé du Backend

```bash
curl -i http://localhost:8081/health
```

**Attention :** ne jamais utiliser `docker compose down -v` pour effectuer un rollback, car cette commande peut supprimer les volumes persistants.

## 9. Sécurité et bonnes pratiques

- Aucun mot de passe ou secret n'est versionné dans Git.
- Les informations sensibles sont injectées par variables d'environnement et secrets GitHub Actions.
- Les conteneurs utilisent des utilisateurs non privilégiés lorsque cela est applicable.
- Des contrôles de santé sont configurés.
- MySQL n'expose pas son port sur l'hôte.
- Les données sont conservées dans un volume Docker persistant.
- Le travail est organisé avec Git, des branches et des Pull Requests.
- La branche `main` est protégée contre la fusion de Pull Requests dont les contrôles obligatoires échouent.

## 10. Versions publiées

| Version | Description |
|---|---|
| v1.0.1 | Première version publiée sur GHCR |
| v1.0.2 | Endpoint de santé détaillé |
| v1.0.3 | Déploiement automatisé avec contrôle de santé |

## 11. Correspondance avec la grille d'évaluation

| Exigence | Réalisation |
|---|---|
| Git propre et sécurisé | `.gitignore`, branches, Pull Requests |
| Script Bash | `scripts/check-project.sh` |
| Conteneurisation | Dockerfiles, `.dockerignore`, utilisateurs non privilégiés, HEALTHCHECK |
| Docker Compose | Backend, Frontend, MySQL, volume persistant |
| CI | Tests, matrice Java 17/21, artefacts, construction Docker |
| Livraison | Tags versionnés, publication GHCR et déploiement |
| Rollback | Réutilisation d'une image d'une version précédente |
| Bonus | Protection de `main`, déploiement automatique, matrice Java |

## Auteur et contexte

Projet ImmoSmart — Projet de fin de module DevOps, ISET.

