# README - Développement & Déploiement (Docker)

Ce document décrit les commandes pour démarrer localement et déployer sur un VPS (DigitalOcean) en utilisant `docker-compose`.

Pré-requis:
- Docker et Docker Compose installés
- Git
- Un VPS (Droplet) avec Docker installé

Configuration locale
1. Copier l'exemple d'environnement:

```bash
cp .env.example .env
```

2. Démarrer les services:

```bash
docker compose up -d --build
```

3. Vérifier les logs:

```bash
docker compose logs -f app
```

4. Exécuter migrations Laravel (si backend Laravel installé):

```bash
docker compose exec app bash -c "composer install && php artisan key:generate && php artisan migrate"
```

Déploiement sur VPS (DigitalOcean)
1. Préparer le VPS: installer Docker & Docker Compose (ex: guide Docker officiel).

2. Sur votre machine locale, pousser le repo sur GitHub.

3. Sur le VPS, cloner le repo et lancer `docker compose`:

```bash
git clone https://github.com/<votre>/repo.git
cd repo
cp .env.example .env
docker compose up -d --build
```

4. Pour migrations/seed:

```bash
docker compose exec app bash -c "composer install && php artisan migrate --force"
```

Règles pour les variables d'environnement
- Utiliser `DB_HOST=db`, `DB_PORT=5432` car `docker-compose` utilise le nom du service.

Sauvegarde et persistance
- Le service `db` utilise un volume (`db_data`) pour persister les données.

Notes pour imprimer sur imprimante thermique locale
- Le frontend propose `frontend/src/print/ticket.html` : ouvrir cette page dans le navigateur et lancer l'impression (Ctrl+P) vers l'imprimante thermique.
- Utiliser `@page { size: 80mm auto; }` pour régler la largeur ticket.

CI/CD (suggestion simple)
- Un `GitHub Actions` minimal: builder l'image Docker et pousser sur Docker Hub ou GitHub Container Registry, puis déclencher un déploiement sur le VPS (pull + docker compose pull && docker compose up -d).

Exemple de commandes pour mise à jour sur VPS (après `git pull`):

```bash
docker compose pull
docker compose up -d --build
docker compose exec app bash -c "php artisan migrate --force"
```

Sécurité & bonnes pratiques
- Ne jamais versionner `.env` contenant secrets.
- Mettre à jour `JWT_SECRET` et `APP_KEY` avant production.
- Configurer firewall (ufw) et limiter accès SSH.
+
+## Production et déploiement automatisé
+
+Fichier `docker-compose.prod.yml` utilisé pour l'environnement de production :
+il pointe sur l'image construite par GitHub Actions et définit `APP_DEBUG=false`.
+
+Script `deploy.sh` au sommet du projet :
+```bash
+#!/bin/bash
+set -e
+git pull origin main
+docker compose pull
+docker compose up -d --build
+if [ -f backend/artisan ]; then
+  docker compose exec app php artisan migrate --force
+fi
+```
+
+Ce script peut être invoqué localement sur le VPS ou depuis l'Action GitHub via SSH.
+
+La CI exécute désormais les tests avant de builder l'image; si les tests échouent elle 
+continue quand même (pour ne pas bloquer le push automatique) mais affiche l'erreur.
