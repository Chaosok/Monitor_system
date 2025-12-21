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