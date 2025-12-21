#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "monitor.h"

// Lit /proc/stat et remplit la structure
void get_cpu_stats(CpuStats *stats) {
    FILE *fp = fopen("/proc/stat", "r");
    if (fp == NULL) {
        perror("Erreur lecture /proc/stat");
        exit(1);
    }

    char buffer[1024];
    // On lit la première ligne
    if (fgets(buffer, sizeof(buffer), fp) == NULL) {
        perror("Erreur fgets");
        fclose(fp);
        exit(1);
    }
    fclose(fp);

    // On parse les chiffres
    sscanf(buffer, "cpu %llu %llu %llu %llu %llu %llu %llu %llu",
           &stats->user, &stats->nice, &stats->system,
           &stats->idle, &stats->iowait, &stats->irq,
           &stats->softirq, &stats->steal);
}

// Calcule le pourcentage entre deux instants T1 et T2
double calculate_cpu_usage(CpuStats *prev, CpuStats *curr) {
    unsigned long long prev_idle = prev->idle + prev->iowait;
    unsigned long long curr_idle = curr->idle + curr->iowait;

    unsigned long long prev_non_idle = prev->user + prev->nice + prev->system + prev->irq + prev->softirq + prev->steal;
    unsigned long long curr_non_idle = curr->user + curr->nice + curr->system + curr->irq + curr->softirq + curr->steal;

    unsigned long long prev_total = prev_idle + prev_non_idle;
    unsigned long long curr_total = curr_idle + curr_non_idle;

    unsigned long long total_diff = curr_total - prev_total;
    unsigned long long idle_diff = curr_idle - prev_idle;

    if (total_diff == 0) return 0.0;

    return (double)(total_diff - idle_diff) / total_diff * 100.0;
}

double get_ram_usage() {
    FILE *fp = fopen("/proc/meminfo", "r");
    if (fp == NULL) {
        perror("Erreur lecture /proc/meminfo");
        return 0.0;
    }

    char buffer[256];
    unsigned long long total_mem = 0;
    unsigned long long available_mem = 0;

    // On lit le fichier ligne par ligne
    while (fgets(buffer, sizeof(buffer), fp)) {
        if (sscanf(buffer, "MemTotal: %llu kB", &total_mem) == 1) continue;
        if (sscanf(buffer, "MemAvailable: %llu kB", &available_mem) == 1) break; // On a tout ce qu'il faut
    }
    fclose(fp);

    if (total_mem == 0) return 0.0;

    // Calcul du pourcentage utilisé
    // Utilisé = Total - Disponible
    unsigned long long used_mem = total_mem - available_mem;
    return (double)used_mem / total_mem * 100.0;
}