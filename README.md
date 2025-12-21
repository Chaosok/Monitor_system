# SysMonitor: Hybrid System Monitoring Solution

**SysMonitor** is a real-time server monitoring solution that bridges the gap between **System Programming (C)** and **Modern Web Development (Ruby on Rails)**.

It consists of a lightweight C agent that interacts directly with the Linux Kernel to harvest metrics (CPU, RAM) and a Rails dashboard to visualize this data historically.

---

## Architecture

The project follows a Producer/Consumer architecture decoupled by a PostgreSQL database.

```mermaid
classDiagram
    %% --- ZONE 1 : C SYSTEM AGENT (Producer) ---
    namespace C_System_Agent {
        class MonitorAgent {
            -PGconn* db_connection
            -int is_running
            +main() int
            +setup_signals() void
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

    %% --- ZONE 2 : DATABASE (Pivot) ---
    namespace Database {
        class PostgreSQL_Metrics_Table {
            <<Table SQL>>
            +BIGINT id
            +FLOAT cpu_usage
            +FLOAT ram_usage
            +TIMESTAMP created_at
        }
    }

    %% --- ZONE 3 : WEB APP (Consumer) ---
    namespace Web_Application {
        class MetricModel {
            <<ActiveRecord>>
            +self.recent(limit)
        }
        class DashboardController {
            +index()
        }
        class BrowserView {
            <<HTML/JS>>
            +Chart.js Canvas
        }
    }

    MonitorAgent *-- SysStats : Instantiates
    MonitorAgent ..> PostgreSQL_Metrics_Table : INSERT (LibPQ)
    PostgreSQL_Metrics_Table <.. MetricModel : ORM Mapping
    DashboardController --> MetricModel : SELECT
    DashboardController --> BrowserView : Renders

#Tech Stack
System Agent (The Probe)

    Language: C (C99 Standard)

    Libraries: libpq (PostgreSQL C Interface)

    System Calls: Direct reading of /proc/stat and /proc/meminfo

    Features: Low memory footprint, Daemon mode ready.

Web Dashboard (The View)

    Framework: Ruby on Rails 7

    Database: PostgreSQL

    Frontend: HTML5, CSS3, JavaScript (Chart.js for data visualization)