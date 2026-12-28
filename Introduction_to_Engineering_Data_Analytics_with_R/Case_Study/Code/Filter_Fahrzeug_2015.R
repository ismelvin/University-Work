# Lädt Packete
library(readr)
library(tidyverse)

# Funktion welche das Produktionsdatum aus origin und Produktionsdatum_Origin_01011970 berechnet
# und anschließend nach Fahrzeugen aus 2015 filtert und unnötige Spalten entfernt
createDate <- function(x){
  New_x <- mutate(x, Produktionsdatum = dmy(x$origin) + days(x$Produktionsdatum_Origin_01011970)) %>%
    filter(year(Produktionsdatum) == 2015) %>%
      relocate(Produktionsdatum, .before = Herstellernummer)
  New_x$Produktionsdatum_Origin_01011970 <- NULL
  New_x$origin <- NULL
  New_x
}

# Entfernt duplikate Zeilen und unnötige Spalten
removeDuplicates <- function(x){
  x$Fehlerhaft <- NULL
  x$Fehlerhaft_Datum <- NULL
  x$Fehlerhaft_Fahrleistung <- NULL
  distinct(x)
}

# Relative Pfade
# Hier werden alle Pfade definiert. getwd() holt den Pfad zum Projektordner (wenn es über das Projekt geöffnet wird.)
path1 <- file.path(getwd(), "Data", "Fahrzeug", "Fahrzeuge_OEM1_Typ11.csv")
path2 <- file.path(getwd(), "Data", "Fahrzeug", "Fahrzeuge_OEM1_Typ12.csv")
path3 <- file.path(getwd(), "Data", "Fahrzeug", "Fahrzeuge_OEM2_Typ21.csv")
path4 <- file.path(getwd(), "Data", "Fahrzeug", "Fahrzeuge_OEM2_Typ22.csv")
path5 <- file.path(getwd(), "Erstellte_Daten", "Fahrzeuge", "Fahrzeuge_OEM1_Typ11_2015.csv")
path6 <- file.path(getwd(), "Erstellte_Daten", "Fahrzeuge", "Fahrzeuge_OEM1_Typ12_2015.csv")
path7 <- file.path(getwd(), "Erstellte_Daten", "Fahrzeuge", "Fahrzeuge_OEM2_Typ21_2015.csv")
path8 <- file.path(getwd(), "Erstellte_Daten", "Fahrzeuge", "Fahrzeuge_OEM2_Typ22_2015.csv")
path9 <- file.path(getwd(), "Erstellte_Daten", "Fahrzeuge", "Fahrzeuge_2015.csv")

# Lädt die Datein als Dataframes
Fahrzeuge_Typ11 <- read_delim(path1, ",", col_names = TRUE)
Fahrzeuge_Typ12 <- read_delim(path2, ";", col_names = TRUE)
Fahrzeuge_Typ21 <- read_delim(path3, ",", col_names = TRUE)
Fahrzeuge_Typ22 <- read_delim(path4, ";", col_names = TRUE)

# Filter diese Dataframes nach Fahrzeugen aus 2015
Fahrzeuge_Typ11_2015 <- Fahrzeuge_Typ11 %>%
                          filter(year(Produktionsdatum) == 2015)
Fahrzeuge_Typ12_2015 <- Fahrzeuge_Typ12 %>%
  filter(year(Produktionsdatum) == 2015)
Fahrzeuge_Typ21_2015 <- createDate(Fahrzeuge_Typ21)
Fahrzeuge_Typ22_2015 <- createDate(Fahrzeuge_Typ22)

# Clean Dataframes
Fahrzeuge_Typ11_2015 <- removeDuplicates(Fahrzeuge_Typ11_2015)
Fahrzeuge_Typ12_2015 <- removeDuplicates(Fahrzeuge_Typ12_2015)
Fahrzeuge_Typ21_2015 <- removeDuplicates(Fahrzeuge_Typ21_2015)
Fahrzeuge_Typ22_2015 <- removeDuplicates(Fahrzeuge_Typ22_2015)


# Just in Case, speichere die Teildataframes
write_delim(Fahrzeuge_Typ11_2015, path5, delim = ";")
write_delim(Fahrzeuge_Typ12_2015, path6, delim = ";")
write_delim(Fahrzeuge_Typ21_2015, path7, delim = ";")
write_delim(Fahrzeuge_Typ22_2015, path8, delim = ";")

# Füge alle zu einem Dataframe zusammen und speichere diese in Pfad 9
Fahrzeuge_2015 <- union(Fahrzeuge_Typ11_2015, Fahrzeuge_Typ12_2015) 
Fahrzeuge_2015 <- union(Fahrzeuge_2015, Fahrzeuge_Typ21_2015)
Fahrzeuge_2015 <- union(Fahrzeuge_2015, Fahrzeuge_Typ22_2015)
Fahrzeuge_2015 <- removeDuplicates(Fahrzeuge_2015)
Fahrzeuge_2015 <- arrange(Fahrzeuge_2015, X1)
write_delim(Fahrzeuge_2015, path9, delim = ";")




