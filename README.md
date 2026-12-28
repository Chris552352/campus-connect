# Campus Connect (CWMN)

Application sociale mobile pour un réseau local de campus, sans dépendance à Internet.
Projet Kelden, année 2026-2027, équipe de 5 personnes.

## Versions communes (les mêmes pour tout le monde)

| Outil | Version |
|---|---|
| Node.js | 24 LTS |
| Flutter | 3.22.0 (à confirmer par l'équipe) |
| Git | 2.5x ou plus récent |
| Docker | Docker Desktop (Windows) ou Docker Engine (Linux) |
| Android Studio | Rabbit 2, avec SDK Android et Command-line Tools |
| PostgreSQL | 16 (dans Docker, rien à installer) |
| Prometheus, Grafana | dans Docker, rien à installer |

## Structure du dépôt

- `server/` : serveur Node.js (API et temps réel)
- `mobile/` : application Flutter
- `docker-compose.yml` : PostgreSQL, Prometheus, Grafana
- `README.md` : ce fichier

## Démarrer

```
git clone https://github.com/Chris552352/campus-connect.git
cd campus-connect
docker compose up -d
docker compose ps
```

Trois services doivent apparaître en `running`.

| Service | Adresse | Identifiants de développement |
|---|---|---|
| Grafana | http://localhost:3000 | admin / admin |
| Prometheus | http://localhost:9090 | aucun |
| PostgreSQL | localhost:5432 | base `campus_connect`, utilisateur `campus`, mot de passe `campus_dev` |

Le port 3000 est pris par Grafana : le serveur Node.js utilisera le port **4000**.

## Commandes communes

### Docker
```
docker compose up -d        # démarrer les services
docker compose ps           # voir leur état
docker compose logs -f db   # suivre les journaux de PostgreSQL
docker compose down         # arrêter (les données sont gardées)
docker compose down -v      # arrêter ET supprimer les données
```

### Git (une branche par fonctionnalité)
```
git pull                                  # récupérer le travail des autres
git switch -c feature/nom-de-la-tache     # créer sa branche
git add .
git commit -m "Message clair"
git push -u origin feature/nom-de-la-tache
```
Ensuite, sur GitHub : **Pull request**, relue par un autre membre avant la fusion dans `main`.

### Serveur Node.js (messagerie)
PostgreSQL doit déjà tourner (`docker compose up -d`).

```
cd server
npm install
npm run dev
```

L'API écoute sur le port **4000**, sur toutes les interfaces, pour le réseau local du campus.
Santé : http://localhost:4000/health

Comptes de démonstration (créés au premier démarrage si la table est vide) :

| Matricule | Mot de passe |
|---|---|
| A001 | campus123 |
| L002 | campus123 |

Sur un téléphone, remplace `localhost` dans `mobile/lib/config.dart` par l'adresse IP du PC.

### Application Flutter (à venir)
```
cd mobile
flutter pub get
flutter run
flutter doctor        # vérifier l'installation
```

## Règles du groupe

- Noms de fichiers en **minuscules** (`login_screen.dart`) : Linux fait la différence entre majuscules et minuscules.
- Pas de `C:\...` ni de `\` dans le code : utiliser `path.join(...)` en Node.js.
- Ne jamais envoyer de mots de passe ni de fichier `.env` sur GitHub.
- Les commandes du projet passent par `npm run ...` ou ce README, pour que PowerShell et bash donnent le même résultat.
- Même version de Node.js et de Flutter pour tout le monde.

## Équipe

À compléter : nom, rôle, pseudo GitHub de chaque membre.
