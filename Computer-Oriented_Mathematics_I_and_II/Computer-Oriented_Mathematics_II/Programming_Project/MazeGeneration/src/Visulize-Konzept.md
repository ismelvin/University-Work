# Visulize-Konzept

Ist beim ausführen ein Feld rot so hat es auf jeder Seite eine Wand -> sollte nicht der Fall sein
Jetzt ist ein Error

## Wände - Außen

Es ist vermutlich sinnvoll für alle Wände, also oben unten links rechts, eigene funktionen zu schreiben.
Das ist aber nicht so leicht umzusetzen, daher kann vermutlich einfach mit if-abfragen gelöst werden.

- i = 1 braucht auf jeden Fall einen Rand links
- j = 1 braucht einen rand oben
- i = widths braucht einen Rand rechts
- j = heights braucht einen Rand unten

## Wände - Innen

- oben
- oben rechts
- oben links
- oben unten
- oben rechts links
- oben rechts unten
- oben links unten
- rechts
- rechts links
- rechts unten
- rechts links unten
- links
- links unten
- unten
- keine Wände sehr unwahrscheinlich aber möglich

-> 15 Fälle
Der Fall vier Wände sollte nicht vorkommen, falls doch gibt es bei Leon's Code nen Fehler

## Neue Idee 
wir setzen für alle Fälle flags und haben nur die vierzehn if abfragen anstatt 22
andererseits haben wir schon acht...
