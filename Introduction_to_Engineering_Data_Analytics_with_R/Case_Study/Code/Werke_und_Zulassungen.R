# Lädt Packete
library(readr)
library(tidyverse)

# Deklariere Pfade
path0 <- file.path(getwd(), "Erstellte_Daten", "Fahrzeuge", "Fahrzeuge_2015_Whole.csv")
path1 <- file.path(getwd(), "Data", "Zulassungen", "Zulassungen_alle_Fahrzeuge.csv")
path2 <- file.path(getwd(), "Data", "Geodaten", "Geodaten_Gemeinden_v1.2_2017-08-22_TrR.csv")
path3 <- file.path(getwd(), "Data", "Geodaten", "OEM_Werke_2017-07-04_TrR.csv")
path4 <- file.path(getwd(), "Data", "Geodaten", "Tier1_Werke_2017-07-11_v1.2_TrR.csv")
path5 <- file.path(getwd(), "Data", "Geodaten", "Tier2_Werke_2017-07-11_v1.2_TrR.csv")
path6 <- file.path(getwd(), "Erstellte_Daten", "Fahrzeuge", "Fahrzeuge_2015_Werke.csv")

# Lade Datensätze
Fahrzeuge <- read_delim(path0, ";", col_names = TRUE)
Zulassungen <- read_delim(path1, ";", col_names = TRUE)
Gemeinden <- read_delim(path2, ";", col_names = TRUE)
OEM_Werke <- read_delim(path3, ";", col_names = TRUE,locale = locale(encoding = "ISO-8859-1"))
Tier1_Werke <- read_delim(path4, ";", col_names = TRUE, locale = locale(encoding = "ISO-8859-1"))
Tier2_Werke <- read_delim(path5, ";", col_names = TRUE, locale = locale(encoding = "ISO-8859-1"))

# Tidy Datensätze
Tier1_Werke[45, "Werk"] <- NA
Tier1_Werke <- Tier1_Werke %>%
  filter(!if_all(everything(), is.na))
Tier2_Werke <- Tier2_Werke %>%
  select(where(~ !all(is.na(.))))
colnames(Tier1_Werke) <- gsub(" ", "", colnames(Tier1_Werke))
colnames(Tier2_Werke) <- gsub(" ", "", colnames(Tier2_Werke))
colnames(OEM_Werke) <- gsub(" ", "", colnames(OEM_Werke))
OEM_Werke$Werk <- gsub("O", "", OEM_Werke$Werk)
colnames(Tier1_Werke)[5] <- "Laengengrad"
colnames(Tier2_Werke)[5] <- "Laengengrad"
colnames(OEM_Werke)[5] <- "Laengengrad"

# Zulassungsorte hinzufügen
Fahrzeuge <- Fahrzeuge %>%
  left_join(Zulassungen, by = c("ID_Fahrzeug" = "IDNummer"))
Fahrzeuge$...1 <- NULL
Fahrzeuge$Zulassung <- NULL
Fahrzeuge <- rename(Fahrzeuge, Zulassung = Gemeinden)

# Deklariere Funktion

get_Werk <- function(x, y, z) {
  # Erstelle die neuen Spaltennamen
  spalten <- c("Bauteil", "Hersteller", "Werk", "Serie")
  neue_spalten <- paste0(y, "_", spalten)
  
  # Wende separate an
  New_x <- x %>%
    separate({{ y }}, sep = "-", into = neue_spalten, remove = z) %>%
    select(-all_of(neue_spalten[c(1, 2, 4)]))  # Entferne Bauteil, Hersteller & Serie
  New_x
}

Fahrzeuge <- get_Werk(Fahrzeuge, "ID_Schaltung", TRUE)
Fahrzeuge <- get_Werk(Fahrzeuge, "ID_Motor", TRUE)
Fahrzeuge <- get_Werk(Fahrzeuge, "T1_Motor", TRUE)
Fahrzeuge <- get_Werk(Fahrzeuge, "T2_Motor", TRUE)
Fahrzeuge <- get_Werk(Fahrzeuge, "T3_Motor", TRUE)
Fahrzeuge <- get_Werk(Fahrzeuge, "T4_Motor", TRUE)
Fahrzeuge <- get_Werk(Fahrzeuge, "T1_Schaltung", TRUE)
Fahrzeuge <- get_Werk(Fahrzeuge, "T2_Schaltung", TRUE)
Fahrzeuge <- get_Werk(Fahrzeuge, "T3_Schaltung", TRUE)
Fahrzeuge <- get_Werk(Fahrzeuge, "ID_Fahrzeug", FALSE)


Werke <- union(Tier1_Werke, Tier2_Werke)
Werke$Werk <- as.character(Werke$Werk)
OEM_Werke$PLZ <- as.character(OEM_Werke$PLZ) 
Werke <- union(Werke, OEM_Werke)

Werke$ORT <- toupper(Werke$ORT)

get_coords <- function(x, y, z){
  # Spaltennamen erstellen
  neue_spalten <- c("PLZ", paste0(z, "_ORT"), z , paste0(z, "_Breitengrad"), paste0(z, "_Laengengrad"))
  colnames(y) <- neue_spalten
  
  New_x <- x %>%
    left_join(y, by = z)
  New_x$PLZ <- NULL
  New_x
}

Fahrzeuge <- get_coords(Fahrzeuge, Werke, "ID_Fahrzeug_Werk")
Fahrzeuge <- get_coords(Fahrzeuge, Werke, "ID_Schaltung_Werk")
Fahrzeuge <- get_coords(Fahrzeuge, Werke, "ID_Motor_Werk")
Fahrzeuge <- get_coords(Fahrzeuge, Werke, "T1_Motor_Werk")
Fahrzeuge <- get_coords(Fahrzeuge, Werke, "T2_Motor_Werk")
Fahrzeuge <- get_coords(Fahrzeuge, Werke, "T3_Motor_Werk")
Fahrzeuge <- get_coords(Fahrzeuge, Werke, "T4_Motor_Werk")
Fahrzeuge <- get_coords(Fahrzeuge, Werke, "T1_Schaltung_Werk")
Fahrzeuge <- get_coords(Fahrzeuge, Werke, "T2_Schaltung_Werk")
Fahrzeuge <- get_coords(Fahrzeuge, Werke, "T3_Schaltung_Werk")

Fahrzeuge$ID_Fahrzeug_Werk <- NULL
Fahrzeuge$ID_Schaltung_Werk <- NULL
Fahrzeuge$ID_Motor_Werk <- NULL
Fahrzeuge$T1_Motor_Werk <- NULL
Fahrzeuge$T2_Motor_Werk <- NULL
Fahrzeuge$T3_Motor_Werk <- NULL
Fahrzeuge$T4_Motor_Werk <- NULL
Fahrzeuge$T1_Schaltung_Werk <- NULL
Fahrzeuge$T2_Schaltung_Werk <- NULL
Fahrzeuge$T3_Schaltung_Werk <- NULL

# Erstellt eine eigene Spalte für den Typ des Fahrzeuges
neue_spalten <- c("Typ", "Hersteller", "Werk_", "Serie")
Fahrzeuge <- Fahrzeuge %>%
  separate("ID_Fahrzeug", sep = "-", into = neue_spalten, remove = FALSE) %>%
  select(-all_of(neue_spalten[c(2, 3, 4)]))
  

write_delim(Fahrzeuge, path6, delim = ";")
