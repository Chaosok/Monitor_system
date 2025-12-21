#ifndef MONITOR_H
#define MONITOR_H

// Structure pour stocker les données brutes lues dans /proc/stat
typedef struct {
    unsigned long long user;
    unsigned long long nice;
    unsigned long long system;
    unsigned long long idle;
    unsigned long long iowait;
    unsigned long long irq;
    unsigned long long softirq;
    unsigned long long steal;
} CpuStats;

// Indique à main.c que ces fonctions existent
void get_cpu_stats(CpuStats *stats);
double calculate_cpu_usage(CpuStats *prev, CpuStats *curr);

double get_ram_usage(); 

#endif