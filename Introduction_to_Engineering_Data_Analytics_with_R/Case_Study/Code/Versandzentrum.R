# Lädt Packete
library(readxl)
library(tidyverse)

path0 <- file.path(getwd(), "Finaler_Datensatz_Gruppe_14.csv")
path1 <- file.path(getwd(), "Data", "Geodaten", "Geodaten_Gemeinden_v1.2_2017-08-22_TrR.csv")
path2 <- file.path(getwd(), "Additional_Files", "PLZ-Liste.xlsx")
Final_CSV <- read_delim(path0, ";", col_names = TRUE)
Gemeinden <- read_delim(path1, ";", col_names = TRUE)
PLZ_Bundeslaender <- read_excel(path2)

Final_CSV <- Final_CSV %>%
  left_join(Gemeinden, by = c("Zulassung" = "Gemeinde"))
Final_CSV$Zulassung <- NULL
Final_CSV$X <- NULL
Final_CSV$Laengengrad <- NULL
Final_CSV$Breitengrad <- NULL
Final_CSV$...1 <- NULL
Final_CSV <- rename(Final_CSV, PLZ_Zulassung = Postleitzahl)
new_col_names_Excel <- c("PLZ", "Bundesland")
colnames(PLZ_Bundeslaender) <- new_col_names_Excel
PLZ_Bundeslaender$PLZ <- as.double(PLZ_Bundeslaender$PLZ)

Final_CSV <- Final_CSV %>%
  left_join(PLZ_Bundeslaender, by = c("PLZ_Zulassung" = "PLZ"), relationship = "many-to-many")

Bundesland <- c("Baden-Württemberg", "Bayern", "Berlin", "Brandenburg", "Bremen", "Hamburg", "Hessen", "Mecklenburg-Vorpommern", "Niedersachsen", "Nordrhein-Westfalen", "Rheinland-Pfalz", "Saarland", "Sachsen", "Sachsen-Anhalt", "Schleswig-Holstein", "Thüringen")
Landeshauptstaedte <- c("Stuttgart", "München", "Berlin", "Potzdam", "Bremen", "Hamburg", "Wiesbaden", "Schwerin", "Hannover", "Düsseldorf", "Mainz", "Saarbrücken", "Dresden", "Magdeburg", "Kiel", "Erfurt")

Breitengrad_Landeshauptstadt <- c(48.77583158477472, 48.13472206859464, 52.52051947074332, 52.391189865333885, 53.07951432531723, 53.55315611224365, 50.077741516458964, 53.63495268897543, 52.375446085617185, 51.218989629792084, 49.99229307355018, 49.23726567094803, 51.05069746644963, 52.111602352503844, 54.32396850281631, 50.985885061128855)
Laengengrad_Landeshauptstadt <- c(9.182945752807525, 11.575135845604134, 13.402751162366114, 13.064134216492919, 8.807689120008863, 9.999911552513826, 8.236678303273848, 11.394639459167713, 9.717867446131041, 6.789622783129996, 8.251454863053482, 7.000045648752701, 13.745117803668132, 11.605099388980966, 10.124301788351996, 11.02836768603545)
Landeshauptstadt <- data.frame(Bundeslaender, Landeshauptstaedte, Breitengrad_Landeshauptstadt, Laengengrad_Landeshauptstadt)

Final_CSV <- Final_CSV %>%
  left_join(Landeshauptstadt, by = c("Bundesland" = "Bundeslaender"), relationship = "many-to-many")
Final_CSV$PLZ_Zulassung <- NULL
Final_CSV$Bundesland <- NULL

write_delim(Final_CSV, path0, delim = ";")
