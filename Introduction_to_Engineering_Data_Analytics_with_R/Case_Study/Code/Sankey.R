# Liste der benötigten Pakete
required_packages <- c("shiny", "leaflet", "readr","shinythemes","geosphere","dplyr", "tidyr", "ggplot2", "plotly")

# Überprüfen und installieren (falls notwendig)
for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg)
  }
  library(pkg, character.only = TRUE)
}

path <- file.path(getwd(), "Finaler_datensatz_Gruppe_14.csv")
Fahrzeug_Daten <- read_delim(path, ";", col_names = TRUE)

Werke_Output <- list(
  Fahrzeug_Daten$T3_Schaltung_Werk_ORT, Fahrzeug_Daten$T2_Schaltung_Werk_ORT, Fahrzeug_Daten$T1_Schaltung_Werk_ORT,
  Fahrzeug_Daten$T4_Motor_Werk_ORT, Fahrzeug_Daten$T3_Motor_Werk_ORT, Fahrzeug_Daten$T2_Motor_Werk_ORT, Fahrzeug_Daten$T1_Motor_Werk_ORT,
  Fahrzeug_Daten$ID_Schaltung_Werk_ORT, Fahrzeug_Daten$ID_Motor_Werk_ORT
)

Werke_Input <- list(
  Fahrzeug_Daten$ID_Schaltung_Werk_ORT, Fahrzeug_Daten$ID_Schaltung_Werk_ORT, Fahrzeug_Daten$ID_Schaltung_Werk_ORT,
  Fahrzeug_Daten$ID_Motor_Werk_ORT, Fahrzeug_Daten$ID_Motor_Werk_ORT, Fahrzeug_Daten$ID_Motor_Werk_ORT, Fahrzeug_Daten$ID_Motor_Werk_ORT,
  Fahrzeug_Daten$ID_Fahrzeug_Werk_ORT, Fahrzeug_Daten$ID_Fahrzeug_Werk_ORT
)

value_nodes <- rep(3, length(Werke_Output))

unique_output <- unique(unlist(Werke_Output))
unique_input <-unique(unlist(Werke_Input))

unique_vals <- unique(c(unlist(Werke_Output), unlist(Werke_Input)))

assign_numbers <- function(lst) {
  return(lapply(lst, function(x) match(x, unique_vals) -1))
}

unique_color <- vector()
for (e in unique_vals) {
  if ((e %in% unique_input) & (e %in% unique_output)){
    unique_color <- append(unique_color, "blue")
  } else if (e %in% unique_input) {
    unique_color <- append(unique_color, "darkblue")
  } else {
    unique_color <- append(unique_color, "lightblue")
  }
}

print(unique_vals)
#print(Werke_Input)
#print(Werke_Output)
#print(unique(unlist(Werke_Input)))
#print(unique(unlist(Werke_Output)))

Werke_Input <- unlist(assign_numbers(Werke_Input))
Werke_Output <- unlist(assign_numbers(Werke_Output))

#print(unique(unlist(Werke_Input)))
#print(unique(unlist(Werke_Output)))

df <- data.frame(Werke_Output, Werke_Input) %>% count(Werke_Output, Werke_Input)


Werke_Input <- df$Werke_Input
Werke_Output <- df$Werke_Output
Werke_count <- df$n

x_pos = c(0, 0, 0, 0, 0.3, 0.3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.3, 0.3, 1, 1, 1, 1)
y_pos = c(0.95, 1, 0.9, 0.875, 0.8, 0.73, 0.85, 0.2, 0.075, 0.05, 0, 0.175, 0.5, 0.3, 0.35, 0.25, 0.5, 0.475, 0.1, 0.2, 0.25, 0.3, 0.35, 0.4, 1, 0.9, 0.7, 0.6, 0.5, 0.4)

print(length(unique_vals))
print(length(x_pos))
print(length(y_pos))

fig <- plot_ly(
  type = "sankey",
  orientation = "h",
  
  node = list(
    label = as.vector(unique_vals),
    color = unique_color,
    x = x_pos,
    y = y_pos,
    #pad = 12,
    thickness = 5,
    line = list(
      color = "black",
      width = 1
    )
  ),
  
  link = list(
    source = Werke_Output,
    target = Werke_Input,
    value = Werke_count,
    color = rep("rgba(150, 150, 150, 0.25)", length(Werke_Output))
  )
)


fig <- fig %>% layout(
  title = "Materialfluss von Bauteihersteller zu OEM-Werk",
  font = list(size = 10)
  #plot_bgcolor = "lightblue"
)

fig