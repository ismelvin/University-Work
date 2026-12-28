# Lädt Packete
library(readr)
library(tidyverse)

# Relative Pfade
# Hier werden alle Pfade definiert. getwd() holt den Pfad zum Projektordner (wenn es über das Projekt geöffnet wird.)
path0 <- file.path(getwd(), "Erstellte_Daten", "Fahrzeuge", "Fahrzeuge_2015_Bestandteile.csv")
path1 <- file.path(getwd(), "Data", "Komponente", "Bestandteile_Komponente_K1BE1.csv")
path2 <- file.path(getwd(), "Data", "Komponente", "Bestandteile_Komponente_K1BE2.csv")
path3 <- file.path(getwd(), "Data", "Komponente", "Bestandteile_Komponente_K1DI1.csv")
path4 <- file.path(getwd(), "Data", "Komponente", "Bestandteile_Komponente_K1DI2.csv")
path5 <- file.path(getwd(), "Data", "Komponente", "Bestandteile_Komponente_K3AG1.csv")
path6 <- file.path(getwd(), "Data", "Komponente", "Bestandteile_Komponente_K3AG2.csv")
path7 <- file.path(getwd(), "Data", "Komponente", "Bestandteile_Komponente_K3SG1.csv")
path8 <- file.path(getwd(), "Data", "Komponente", "Bestandteile_Komponente_K3SG2.csv")
path9 <- file.path(getwd(), "Erstellte_Daten", "Fahrzeuge", "Fahrzeuge_2015_Whole.csv")

# Lädt die Datei welche die Fahrzeug Info beinhaltet und speichert diese als Dataframe
Fahrzeuge_2015 <- read_delim(path0, ";", col_names = TRUE) 

# Definiert neue Spaltennamen für Dataframe zur spätere verwendung
new_col_names_schaltung <- c("X1", "T1_Schaltung", "T2_Schaltung", "T3_Schaltung", "ID_Schaltung")
new_col_names_motor <- c("X1", "T1_Motor", "T2_Motor", "T3_Motor", "T4_Motor", "ID_Motor")


# Lädt die ganzen Bestandteildatein
Bestandteile_K1BE1 <- read_delim(path1, ";", col_names = TRUE)
Bestandteile_K1BE2 <- read_delim(path2, ";", col_names = TRUE)
Bestandteile_K1DI1 <- read_delim(path3, ";", col_names = TRUE)
Bestandteile_K1DI2 <- read_delim(path4, ";", col_names = TRUE)

Bestandteile_K3AG1 <- read_delim(path5, ";", col_names = TRUE)
Bestandteile_K3AG2 <- read_delim(path6, ";", col_names = TRUE)
Bestandteile_K3SG1 <- read_delim(path7, ";", col_names = TRUE)
Bestandteile_K3SG2 <- read_delim(path8, ";", col_names = TRUE)


# Weißt den Dataframes neue Spaltennamen zu
colnames(Bestandteile_K1BE1) <- new_col_names_motor
colnames(Bestandteile_K1BE2) <- new_col_names_motor
colnames(Bestandteile_K1DI1) <- new_col_names_motor
colnames(Bestandteile_K1DI2) <- new_col_names_motor

colnames(Bestandteile_K3AG1) <- new_col_names_schaltung
colnames(Bestandteile_K3AG2) <- new_col_names_schaltung
colnames(Bestandteile_K3SG1) <- new_col_names_schaltung
colnames(Bestandteile_K3SG2) <- new_col_names_schaltung


# Fügt alle Dataframes zu einem zusammen.
Bestandteile_Motor <- union(Bestandteile_K1BE1, Bestandteile_K1BE2)
Bestandteile_Motor <- union(Bestandteile_Motor, Bestandteile_K1DI1)
Bestandteile_Motor <- union(Bestandteile_Motor, Bestandteile_K1DI2)

Bestandteile_Schaltung <- union(Bestandteile_K3AG1, Bestandteile_K3AG2)
Bestandteile_Schaltung <- union(Bestandteile_Schaltung, Bestandteile_K3SG1)
Bestandteile_Schaltung <- union(Bestandteile_Schaltung, Bestandteile_K3SG2)

# Füge die Bestantteildaten mit den bisher erstelltem Datensatz zusammen
Fahrzeuge_2015 <- Fahrzeuge_2015 %>%
  left_join(Bestandteile_Motor, by = "ID_Motor")
Fahrzeuge_2015 <- Fahrzeuge_2015 %>%
  left_join(Bestandteile_Schaltung, by = "ID_Schaltung")
Fahrzeuge_2015$X1.x <- NULL
Fahrzeuge_2015$X1.y <- NULL
Fahrzeuge_2015$X1 <- NULL
Fahrzeuge_2015$Produktionsdatum <- NULL
Fahrzeuge_2015$Herstellernummer <- NULL
Fahrzeuge_2015$Werksnummer <- NULL

write_delim(Fahrzeuge_2015, path9, delim = ";")