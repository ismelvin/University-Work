module visulize
    # include("structures.jl")
    # using .structures
    include("short_solve.jl")
    using .solving
    using Gtk, Graphics

   
    mutable struct neigbors_flags                                                                                                                   # Definiert eine Variable welche mehrere Bool speicher
        north::Bool
        east::Bool
        south::Bool
        west::Bool

       
        function neigbors_flags()                                                                                                                   # simpler innerer Konstruktor der zu beginn alle Werte auf false setzt
            return new(false, false, false, false)
        end
    end

    function neighborhood_flag(node::solving.structures.Node)::neigbors_flags
        #= Bekommt eine Node übergeben und gibt eine Sammlung an Bool zurück,
         welche den Wandposition entspricht =#
        output::neigbors_flags = neigbors_flags()                                                                                                   # Erstellt ein Objekt vom Type neigbors_flags
            if (isnothing(node.north)) output.north = true end                                                                                      # Test für die Übergebene Node wo Wände sind
            if (isnothing(node.south)) output.south = true end 
            if (isnothing(node.west)) output.west = true end 
            if (isnothing(node.east)) output.east = true end 
        return output                                                                                                                               # Es sollten nie alle wahr werden weil dann kommt man nicht auf das Feld, außer es ist ein 1x1 Grid
    end

    function visual_IR(maze::solving.structures.Maze)                                                                                               # Die folgende Funktion ist nur für das Maze
        #= Diese Funktion bekommt ein Objekt vom Type Maze übergeben und stellt dieses dar
        Die Außenwand dicke beträgt 10% der Feldfläche und Außenwände haben ein Wanddicke von 20% 
        der Grid-Feldfläche. Es werden keine Objekte übereinander gemalt. =#
        widths = size(maze.nodes, 2)                                                                                                                # Bestimmt die Anzahl der Zeilen und Spalten
        heights = size(maze.nodes, 1)
        viz = maze.visual                                                                                                                           # Holt sich das MazeViz Objekt des dargestellten Maze für die Farbeinstellungen
        c = @GtkCanvas()                                                                                                                            # Definiert die Leinwand und das Fenster
        win = GtkWindow(c, "Maze")
        if heights == 1 && widths == 1                                                                                                              # Der Fall eines Mazes mit nur einem Feld wird extra behandelt
            @guarded draw(c) do widget                                                                                                              #@guarded dient dazu auch bei Fehlern/Error eine rückmeldung zu bekommen
                #= In diesem Fall werden alle vier Wände gezeichnet und das innere Feld
                Allgemein müssen die Felder von Links oben nach rechts unten definiert werden,
                wenn sie gleichzeitig erstellt werden da es sonst zur Fehlerhaften farb zuweisung kommt =#
                ctx = getgc(c)                                                                                                                      # Grafikkontext erhalten                                                                                                      
                h = height(c)                                                                                                                       # Bestimmt die Fenster Werte
                w = width(c)
                # oberer Rand
                rectangle(ctx, (w)*(0), (h)*(0), (w)*(1), (h)*(0)+(h)*(0.1))                                                                        #Definiert die Maße/Position des Rechtecks wobei der Startpunkt links oben vom Fenster ist
                set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)                                                                                      #Definiert die Farbe vom Rechteck nach rgb wobei die einzelnen Werte auf einer Skala von 0 bis 1 sind
                fill(ctx)                                                                                                                           #Füllt das Rechteck mit der definierten Farbe
                ## !!! DIESE RECHTECK ERSTELLUNG UND REIHENFOLGE WIRD FÜR ALLE GRAFISCHEN DARSTELLUNGEN VERWENDET !!! ##
                # linker Rand
                rectangle(ctx, (w)*(0), (h)*(0)+(h)*(0.1), (w)*(0)+(w)*(0.1), (h)*(1)-(h)*(0.1))
                set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                fill(ctx)
                # Feldfläche
                rectangle(ctx, (w)*(0)+(w)*(0.1), (h)*(0)+(h)*(0.1), (w)*(1)-(w)*(0.1), (h)*(1)-(h)*(0.1))
                set_source_rgb(ctx, viz.f_r, viz.f_g, viz.f_b)
                fill(ctx)
                # rechter Rand
                rectangle(ctx, (w)*(1)-(w)*(0.1), (h)*(0)+(h)*(0.1), (w)*(1), (h)*(1)-(h)*(0.1))
                set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                fill(ctx)
                # unterer Rand
                rectangle(ctx, (w)*(0), (h)*(1)-(h)*(0.1), (w)*(1), (h)*(1))
                set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                fill(ctx)
            end
            show(c)
            Gtk.showall(win)                                                                                                                        # Das Maze wird in einem Fenster inklusive aller Rechtecke angezeigt
        else                                                                                                                                        # Für alle Grid n x m (außer 1x1)
            @guarded draw(c) do widget
                ctx = getgc(c)                                                                                                                      # Bestimmt die Fenster Werte
                h = height(c)
                w = width(c)
                for j in 1:heights                                                                                                                  # Iteriert Zeilen und innerhalb der Zeilen spaltenweise
                    for i in 1:widths
                        if maze.nodes[j, i] == maze.startpoint                                                                                      # Falls es der Startpunkt ist, werden die passenden Farbwerte gesetzt
                            f_r = viz.s_r                                                                                                           # Bestimmt die Feldfarbe
                            f_g = viz.s_g
                            f_b = viz.s_b
                        elseif maze.nodes[j, i] == maze.endpoint                                                                                    # Falls es der Endpunkt ist, werden die passenden Farbwerte gesetzt
                            f_r = viz.e_r                                                                                                           # Bestimmt die Feldfarbe
                            f_g = viz.e_g
                            f_b = viz.e_b
                        else                                                                                                                        # Falls es ein normales Feld ist, werden die passenden Farbwerte gesetzt
                            f_r = viz.f_r                                                                                                           # Bestimmt die Feldfarbe
                            f_g = viz.f_g
                            f_b = viz.f_b
                        end
                        flags = neighborhood_flag(maze.nodes[j, i])                                                                                 # Betrachtet welche Richtungen Wände sind und welche nicht
                                                                                                                                                    # Je nachdem welche Wände vorhanden sind wird einer von 16 Fällen ausgewählt und ausgeführt
                        if (flags.north == true && flags.east == false && flags.south == false && flags.west == true)                               # Fall 1 wände oben und links   
                            # wand oben
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j-1)+(h/heights)*(0.1))                # Die Art der Grafikgeneration funktioniert wie oben beschrieben
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # linker Rand
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == true && flags.south == false && flags.west == false)                           # Fall 2 wände oben und rechts
                            # oberer Rand
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # rechter Rand
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == false && flags.south == true && flags.west == true)                           # Fall 3 Wände unten und links
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand unten
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == true && flags.south == true && flags.west == false)                           # Fall 4 Wände unten und rechts
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Wand unten
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == false && flags.south == false && flags.west == false)                          # Fall 5 Wand oben
                            # Wand oben
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == false && flags.south == false && flags.west == true)                          # Fall 6 Wand links
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == true && flags.south == false && flags.west == false)                          # Fall 7 Wand rechts
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == false && flags.south == true && flags.west == false)                          # Fall 8 Wand unten
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand unten
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == false && flags.south == true && flags.west == false)                           # Fall 9 Wand oben und unten
                            # oberer Rand
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand unten
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == true && flags.south == false && flags.west == true)                           # Fall 10 Wand links und rechts 
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == true && flags.south == false && flags.west == true)                            # Fall 11 Wand oben links und rechts
                            # Wand oben
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == true && flags.south == true && flags.west == false)                            # Fall 12 Wand oben rechts und unten
                            # Wand oben
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            #Wand unten
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == false && flags.south == true && flags.west == true)                            # Fall 13 Wand oben links und unten
                            # Wand oben
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            #Wand unten
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == true && flags.south == true && flags.west == true)                            # Fall 14 Wand rechts links und unten
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            #Wand unten
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == true && flags.south == true && flags.west == true)                             # Fall 15 error
                            error("Es gibt auf jeder Seite eine Wand -> ein Fehler in der Maze MazeGeneration")
                            # Feldfläche
                            # rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            # set_source_rgb(ctx,1, 0, 0)
                            # fill(ctx)
                        else                                                                                                                        # Fall 16
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                        end
                    end
                end
            end
            show(c)
            Gtk.showall(win)                                                                                                                        # Das Maze wird in einem Fenster inklusive aller Rechtecke angezeigt
        end
    end



    function visual_withPath(maze::solving.structures.Maze)                                                                                         #= Die folgende Funktion ist für das Maze und den Pfad=#
        #= Diese Funktion bekommt ein Objekt vom Type Maze übergeben und stellt dieses dar
        Die Außenwand dicke beträgt 10% der Feldfläche und Außenwände haben ein Wanddicke von 20% 
        der Grid-Feldfläche. Zudem wird auch der Pfad dargestellt. Es werden keine Objekte übereinander gemalt. =#
        if length(maze.path) == 0 error("No path exists") end                                                                                       # Falls diese Funktion aufgerufen wird, wird ein error geworfen
        widths = size(maze.nodes, 2)                                                                                                                # Bestimmt die Anzahl der Zeilen und Spalten
        heights = size(maze.nodes, 1)
        viz = maze.visual
        c = @GtkCanvas()
        win = GtkWindow(c, "Maze")
        if heights == 1 && widths == 1                                                                                                              # Der Fall eines Mazes mit nur einem Feld wird extra behandelt
            @guarded draw(c) do widget                                                                                                              #@guarded dient dazu auch bei Fehlern/Error eine rückmeldung zu bekommen
                ctx = getgc(c)                                                                                                                      # Bestimmt die Fenster Werte
                h = height(c)
                w = width(c)
                # oberer Rand
                rectangle(ctx, (w)*(0), (h)*(0), (w)*(1), (h)*(0)+(h)*(0.1))                                                                        #Definiert die Maße/Position des Rechtecks wobei der Startpunkt links oben vom Fenster ist
                set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)                                                                                      #Definiert die Farbe vom Rechteck nach rgb wobei die einzelnen Werte auf einer Skala von 0 bis 1 sind
                fill(ctx)                                                                                                                           #Füllt das Rechteck mit der definierten Farbe
                # linker Rand
                rectangle(ctx, (w)*(0), (h)*(0)+(h)*(0.1), (w)*(0)+(w)*(0.1), (h)*(1)-(h)*(0.1))
                set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                fill(ctx)
                # Feldfläche
                rectangle(ctx, (w)*(0)+(w)*(0.1), (h)*(0)+(h)*(0.1), (w)*(1)-(w)*(0.1), (h)*(1)-(h)*(0.1))
                set_source_rgb(ctx, viz.f_r, viz.f_g, viz.f_b)
                fill(ctx)
                # rechter Rand
                rectangle(ctx, (w)*(1)-(w)*(0.1), (h)*(0)+(h)*(0.1), (w)*(1), (h)*(1)-(h)*(0.1))
                set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                fill(ctx)
                # unterer Rand
                rectangle(ctx, (w)*(0), (h)*(1)-(h)*(0.1), (w)*(1), (h)*(1))
                set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                fill(ctx)
            end
            Gtk.showall(win)                                                                                                                        # Das Maze wird in einem Fenster inklusive aller Rechtecke angezeigt
        else                                                                                                                                        # Für alle Grid n x m (außer 1x1)
            @guarded draw(c) do widget
                ctx = getgc(c)                                                                                                                      # Grafikkontext erhalten
                h = height(c)                                                                                                                       # Bestimmt die Fenster Werte
                w = width(c)
                for j in 1:heights                                                                                                                  # Iteriert Zeilen und innerhalb der Zeilen spaltenweise
                    for i in 1:widths
                        if maze.nodes[j, i] == maze.startpoint                                                                                      # Falls es der Startpunkt ist, werden die passenden Farbwerte gesetzt
                            f_r = viz.s_r                                                                                                           # Bestimmt die Feldfarbe
                            f_g = viz.s_g
                            f_b = viz.s_b
                        elseif maze.nodes[j, i] == maze.endpoint                                                                                    # Falls es der Endpunkt ist, werden die passenden Farbwerte gesetzt
                            f_r = viz.e_r                                                                                                           # Bestimmt die Feldfarbe
                            f_g = viz.e_g
                            f_b = viz.e_b
                        elseif in(maze.nodes[j,i], maze.path)                                                                                       # Falls es ein Pfad Feld ist, werden die passenden Farbwerte gesetzt
                            f_r = viz.p_r                                                                                                           # Bestimmt die Feldfarbe
                            f_g = viz.p_g
                            f_b = viz.p_b
                        else                                                                                                                        # Falls es ein normales Feld ist, werden die passenden Farbwerte gesetzt
                            f_r = viz.f_r                                                                                                           # Bestimmt die Feldfarbe
                            f_g = viz.f_g
                            f_b = viz.f_b
                        end
                        flags = neighborhood_flag(maze.nodes[j, i])                                                                                 # Betrachtet welche Richtungen Wände sind und welche nicht
                                                                                                                                                    # Je nachdem welche Wände vorhanden sind wird einer von 16 Fällen ausgewählt und ausgeführt
                        if (flags.north == true && flags.east == false && flags.south == false && flags.west == true)                               # Fall 1 wände oben und links 
                            # oberer Rand
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j-1)+(h/heights)*(0.1))                # Die Art der Grafikgeneration funktioniert wie oben beschrieben
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # linker Rand
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == true && flags.south == false && flags.west == false)                           # Fall 2 wände oben und rechts
                            # oberer Rand
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # rechter Rand
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == false && flags.south == true && flags.west == true)                           # Fall 3 Wände unten und links
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand unten
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == true && flags.south == true && flags.west == false)                           # Fall 4 Wände unten und rechts
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Wand unten
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == false && flags.south == false && flags.west == false)                          # Fall 5 Wand oben
                            # Wand oben
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == false && flags.south == false && flags.west == true)                          # Fall 6 Wand links
                            # linker Rand und Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == true && flags.south == false && flags.west == false)                          # Fall 7 Wand rechts
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == false && flags.south == true && flags.west == false)                          # Fall 8 Wand unten
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand unten
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == false && flags.south == true && flags.west == false)                           # Fall 9 Wand oben und unten
                            # oberer Rand
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand unten
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == true && flags.south == false && flags.west == true)                           # Fall 10 Wand links und rechts
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == true && flags.south == false && flags.west == true)                            # Fall 11 Wand oben links und rechts
                            # Wand oben
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == true && flags.south == true && flags.west == false)                            # Fall 12 Wand oben rechts und unten
                            # Wand oben
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            #Wand unten
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == false && flags.south == true && flags.west == true)                            # Fall 13 Wand oben links und unten
                            # Wand oben
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j-1)+(h/heights)*(0.1))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1)+(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            #Wand unten
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == false && flags.east == true && flags.south == true && flags.west == true)                            # Fall 14 Wand rechts links und unten
                            # Wand links
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            # Feldfläche
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                            # Wand rechts
                            rectangle(ctx, (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                            #Wand unten
                            rectangle(ctx, (w/widths)*(i-1)+(w/widths)*(0.1), (h/heights)*(j)-(h/heights)*(0.1), (w/widths)*(i)-(w/widths)*(0.1), (h/heights)*(j))
                            set_source_rgb(ctx, viz.w_r, viz.w_g, viz.w_b)
                            fill(ctx)
                        elseif (flags.north == true && flags.east == true && flags.south == true && flags.west == true)                             # Fall 15 error
                            error("Es gibt auf jeder Seite eine Wand -> ein Fehler in der Maze MazeGeneration")
                            # Feldfläche
                            # rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            # set_source_rgb(ctx,1, 0, 0)
                            # fill(ctx)
                        else                                                                                                                        # Fall 16
                            rectangle(ctx, (w/widths)*(i-1), (h/heights)*(j-1), (w/widths)*(i), (h/heights)*(j))
                            set_source_rgb(ctx, f_r, f_g, f_b)
                            fill(ctx)
                        end
                    end
                end
            end
            show(c)
            Gtk.showall(win)                                                                                                                        # Das Maze wird in einem Fenster inklusive aller Rechtecke angezeigt
        end
    end
end