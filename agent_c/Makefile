# Makefile pour l'agent de monitoring

# Le compilateur
CC = gcc

# Les options (Inclure les fichiers d'en-tête Postgres)
CFLAGS = -Wall -Wextra -std=c99 -I/usr/include/postgresql

# Les librairies (Lier la librairie libpq)
LDFLAGS = -lpq

# Nom de l'exécutable final
TARGET = monitor

# Fichiers sources (Pour l'instant, juste main.c)
SRC = main.c monitor.c

# Règle par défaut
all: $(TARGET)

$(TARGET): $(SRC)
	$(CC) $(CFLAGS) -o $(TARGET) $(SRC) $(LDFLAGS)

# Nettoyage
clean:
	rm -f $(TARGET)