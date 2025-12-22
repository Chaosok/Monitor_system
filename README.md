# SysMonitor : Solution de Monitoring Hybride (C / Ruby on Rails)

**SysMonitor** est une application de surveillance de serveur en temps réel. Elle démontre une intégration technique avancée entre la programmation système bas niveau (C) et le développement web moderne (Ruby on Rails).

Le projet est conçu pour collecter des métriques critiques (CPU, RAM) directement depuis le noyau Linux et les restituer via un tableau de bord web interactif.

---

## Architecture Technique

Le projet repose sur une architecture **Producteur / Consommateur** découplée par une base de données PostgreSQL.

```mermaid
classDiagram
    %% --- ZONE 1 : AGENT SYSTÈME C (Producteur) ---
    namespace C_System_Agent {
        class MonitorAgent {
            -PGconn* db_connection
            -int is_running
            +main() int
            +connect_db() void
            +collect_and_save() void
        }
        class SysStats {
            <<struct>>
            +double cpu_percent
            +double ram_percent
            +read_proc_stat()
            +read_mem_info()
        }
    }

    %% --- ZONE 2 : BASE DE DONNEES (Pivot) ---
    namespace Database {
        class PostgreSQL_Metrics_Table {
            <<Table SQL>>
            +BIGINT id
            +FLOAT cpu_usage
            +FLOAT ram_usage
            +TIMESTAMP created_at
        }
    }

    %% --- ZONE 3 : WEB APP (Consommateur) ---
    namespace Web_Application {
        class MetricModel {
            <<ActiveRecord>>
            +self.recent(limit)
        }
        class DashboardController {
            +index()
        }
        class View_ChartJS {
            <<Frontend>>
            +render_graph()
        }
    }

    MonitorAgent *-- SysStats : Instancie
    MonitorAgent ..> PostgreSQL_Metrics_Table : INSERT (LibPQ)
    PostgreSQL_Metrics_Table <.. MetricModel : ORM Mapping
    DashboardController --> MetricModel : SELECT
    DashboardController --> View_ChartJS : Affiche
```

---

## Flux de données

1. **L'Agent C** lit <mark>/proc/stat</mark> et <mark>/proc/meminfo</mark> toutes les 5 secondes (appels systèmes).
2. Il traite les données brutes et calcule les pourcentages d'utilisation.
3. Il insère les résultats dans **PostgreSQL** via la librairie <mark>libpq</mark>.
4. L'application **Rails** interroge la base de données et affiche l'historique via **Chart.js**.

## Stack Technologique
### Backend Système (L'Agent)

- **Langage** : C (Standard C99).
- **Librairies** : <mark>libpq</mark> (Interface C native pour PostgreSQL).
- **Système** : Appels systèmes Linux (Lecture fichiers <mark>/proc</mark>).
- **Performance** : Allocation mémoire optimisée, démon léger.

### Frontend & Web (Le Dashboard)

- **Framework** : Ruby on Rails 7 (Architecture MVC).
- **Base de données** : PostgreSQL.
- **Frontend** : HTML5, CSS3, JavaScript (Chart.js).

## Structure du Projet
    system_monitor/
    ├── agent_c/            # Code source du programme C
    │   ├── main.c          # Point d'entrée et gestion DB
    │   ├── monitor.c       # Logique de parsing système
    │   └── Makefile        # Script de compilation automatisé
    ├── app/                # Cœur de l'application Rails
    │   ├── models/         # Modèle 'Metric'
    │   ├── controllers/    # Contrôleur Dashboard
    │   └── views/          # Vues HTML/ERB
    ├── db/                 # Migrations SQL
    └── config/             # Configuration (routes, database.yml)

## Installation et Démarrage
### Prérequis

- Linux (Ubuntu/Debian) ou WSL2.
- GCC & Make (<mark>sudo apt install build-essential</mark>).
- PostgreSQL & LibPQ (<mark>sudo apt install postgresql libpq-dev</mark>).
- Ruby 3.2+ & Rails 7.

### 1. Configuration de la Base de Données
Initialisez l'application Web et la structure SQL.

    # Installer les dépendances Ruby
    bundle install

    # Créer la base et la table 'metrics'
    rails db:create
    rails db:migrate

### 2. Compilation de l'Agent C

Compilez le programme de surveillance.
    cd agent_c
    make
    # Cela génère un exécutable nommé 'monitor'

## Utilisation

Pour voir le projet fonctionner, vous devez lancer deux terminaux simultanés.

### Terminal 1 : Le Serveur Web

    # À la racine du projet
    rails server
    # Le site sera accessible sur http://localhost:3000

---

### Terminal 2 : La Sonde Système (Agent C)

    # Dans le dossier agent_c
    ./monitor
    # Le programme commencera à envoyer des données à la BDD.
    # Appuyez sur Ctrl+C pour arrêter.

---

### Détails de l'utilisation 
**Veuillez_consulter le dossier utilisation_detaillee.txt(.pdf)**

## Roadmap & Fonctionnalités

- [x] **Phase 1 : Infrastructure** (Rails + Postgres + LibPQ configurés)
- [x] **Phase 2 : Base de Données** (Modèle Metric créé et migré)
- [x] **Phase 3 : Agent C**

    - [x] Connexion PostgreSQL via C
    - [x] Algorithme de lecture CPU (/proc/stat)
    - [x] Algorithme de lecture RAM (/proc/meminfo)

- [x] **Phase 4 : Interface Web**

    - [x] Contrôleur et API JSON
    - [x] Intégration Graphique (Chart.js)

- [x] **Phase 5 : Dashboard Dynamique (Live)**
    - [x] Mise à jour en temps réel via l'API Fetch (AJAX)
    - [x] Système d'alertes visuelles (Changement de couleur dynamique)
    - [x] Widgets de résumé (Cartes CPU/RAM)

- [x] **Phase 6 : Évolutions Futures**
    - [x] Notifications par email/Discord en cas de surcharge + technique watchdog et trigger sur la base de données.
    - [x] Support multi-serveurs (Agents distants).
    - [x] Export des données au format CSV/PDF.

## Qualités:
### 1. **Test & analyse sur mémoire:**
```bash
valgrind --leak-check=full ./monitor
```

### 2. **Test de validation:**
Pour garantir la fiabilité de la solution, plusieurs types de tests ont été mis en place.

#### Test de Stress CPU (Validation de l'Agent C)
Pour valider la réactivité de l'algorithme de calcul et l'affichage des alertes rouges, un stress-test est réalisé :
```bash
# Dans un terminal séparé, génère une charge de calcul
cat /dev/urandom > /dev/null
```
### 3. **Test unitaire:**
Validation de l'intégrité des données dans la base PostgreSQL :
```bash
rails test
```

## Performance & Optimisation:

### Optimisations Techniques

* **Faible Empreinte :** L'agent C consomme moins de 0.1% de CPU et seulement 4Mo de RAM, ce qui le rend invisible pour le système surveillé.
* **Architecture Découplée :** Si le serveur Web Rails tombe, l'agent C continue de collecter les données. Si l'agent s'arrête, le serveur Web affiche les données historiques.
* **Requêtes SQL Optimisées :** Utilisation d'index sur le champ `created_at` pour garantir des graphiques rapides même après des millions de lignes insérées.

### Qualité & Tests

Le projet inclut des tests automatisés pour garantir la fiabilité des données :

1. **Tests d'Intégration :** Vérification de la disponibilité du Dashboard (`rails test:controllers`).
2. **Validations de Modèle :** Protection contre les données erronées (ex: CPU > 100%).
3. **Tests de Stress :** Script de charge processeur pour valider les alertes visuelles.

## Fonctionnalités Avancées (Phase 6)

Le système a été étendu pour répondre à des besoins de production :

* **Multi-Serveur :** L'agent C identifie automatiquement la machine via l'appel système `gethostname()`. Les métriques sont ainsi taguées par serveur dans la base de données.
* **Export de données :** Un moteur d'exportation CSV est intégré pour permettre l'audit des performances sur Excel ou d'autres outils d'analyse.
* **Architecture Temps Réel :** Utilisation de l'API Fetch pour une mise à jour asynchrone du DOM, évitant le rechargement complet de la page.
* **Alertes de seuil :** Système de détection de surcharge avec feedback visuel immédiat (changement de couleur dynamique des composants).

## Stratégies de Traitement Asynchrone

Comme l'Agent C insère des données via SQL brut (`libpq`), les callbacks Rails (`after_create`) ne se déclenchent pas automatiquement. Deux solutions ont été implémentées pour pallier cela :

### 1. Approche Polling (Watchdog)
Un script surveille la base de données toutes les X secondes pour détecter les nouvelles lignes.
* **Avantage :** Simple, robuste, traite les données en masse.
* **Commande :** `bin/rails monitor:watchdog`

**Le passage de watchdog à trigger SQL car trigger permet de declencher à chaque insertion de données(ligne) et puis signaler au moteur de rails pour lui dire il y a la nouvelle donnée arrivée. Ensuite, listen.rake va analyser cette telle donnée pour décider à envoyer la notification ou pas au Webhook sur serveur Discord en considérant le seuil(90%)**

### 2. Approche Event-Driven (Trigger + LISTEN/NOTIFY) (mieux)
Utilisation des primitives natives de PostgreSQL. La base de données envoie un signal instantané à Rails lors de chaque insertion.
* **Avantage :** Latence quasi-nulle (temps réel), consommation CPU de 0% au repos.
* **Commande :** `bin/rails monitor:listen`

## Auteur
Projet développé par **KONG Chaosok** dans le cadre d'un portfolio Full Stack (Programmation Système + Web).
