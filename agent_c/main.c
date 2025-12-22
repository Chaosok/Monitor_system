#define _DEFAULT_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h> // Pour la fonction sleep()
#include <libpq-fe.h>
#include "monitor.h" // On inclut notre nouveau fichier

void exit_nicely(PGconn *conn) {
    PQfinish(conn);
    exit(1);
}

int main() {
    // 1. Connexion BDD
    const char *conninfo = "dbname=system_monitor_development";
    PGconn *conn = PQconnectdb(conninfo);

    if (PQstatus(conn) != CONNECTION_OK) {
        fprintf(stderr, " Connexion échouée: %s", PQerrorMessage(conn));
        exit_nicely(conn);
    }
    printf(" Connecté à la BDD. Démarrage du monitoring (Ctrl+C pour arrêter)...\n");

    CpuStats prev_stats, curr_stats;
    
    // Première lecture pour avoir un point de départ
    get_cpu_stats(&prev_stats);

    while (1) {
        // A. Attendre 5 secondes
        sleep(5);

        // B. Lire les nouvelles stats
        get_cpu_stats(&curr_stats);

        // C. Calculer la différence (le %)
        double cpu_percent = calculate_cpu_usage(&prev_stats, &curr_stats);

        double ram_percent = get_ram_usage();

        // nom de machine
        char hostname[64];
        gethostname(hostname, sizeof(hostname));

        // D. Envoyer à Postgres
        char query[256];
        sprintf(query, "INSERT INTO metrics (cpu_usage, ram_usage, hostname, created_at, updated_at) VALUES (%.2f, %.2f, '%s', NOW(), NOW())", cpu_percent, ram_percent, hostname);
        PGresult *res = PQexec(conn, query);
        
        if (PQresultStatus(res) != PGRES_COMMAND_OK) {
            fprintf(stderr, " Erreur SQL: %s", PQerrorMessage(conn));
        } else {
            // Affiche le résultat dans le terminal
            printf(" CPU: %.2f%% | RAM: %.2f%% (Envoyé)\n", cpu_percent, ram_percent);
        }
        PQclear(res);

        // E. Mettre à jour pour le prochain tour
        prev_stats = curr_stats;

    }

    PQfinish(conn);
    return 0;
}