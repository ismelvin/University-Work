# Case Study

## Instalations und andere nützliche Links
- R: https://cran.r-project.org/
- RStudio: https://posit.co/download/rstudio-desktop/
- Tidy-Verse Styleguide: http://style.tidyverse.org/
- Tidy-verse kann mit folgendem Befehl in der R Konsole insterliert werden: ``install.packages("tidyverse")``
- RStudio Cheat Sheet: https://rstudio.com/resources/cheatsheets/
- RMarkdown Cheat Sheet: https://bookdown.org/yihui/rmarkdown/

## Basic Git-Convention Cheat Sheet

Ich möchte den aktuellen Stand haben:

`git pull`

Ich möchte einen aktuellen Stand über meinen lokalen branch:

`git status`

Ich möchte etwas hochladen:

`git add <file>` oder `git add *`(fügt alles hinzu, mit vorsicht zu genießen)

`git commit -m "Kommentar"`

`git pull`

`git push`

In dieser Reihenfolge, wäre optimal um Probleme zu vermeiden (Ausnahme: ihr könnt auch als erstes pullen). Alternativ könnt ihr auch ein eigenen Branch öffnen und dann im Browser im Gitlab mergen falls ihr euch damit wohler fühlt.

Alle Git-Befehle

`git` in die Konsole eingeben

Lösung andere Probleme findet man hier:

- Documentation: https://git-scm.com/doc

- Lösungsansatz wenn man nichts anderes findet: https://ohshitgit.com/

## Daten - Übersicht
Überprüft vor verwendung ob der Datentyp korrekt ist, falls ein Fehler gemacht wurde.
### Einzelteile
Wir haben 38 Datein, diese sind teilweise CSV teilweise txt also bei der Verfwendung aufpassen.
Darin befinden sich folgende Daten:
- Element/Zeile in der Datei (String einer Zahl)
- X1 (Int)
- ID_T04 (String, z.B: "4-202-2023-18")
- Herstellernummer (String einer Zahl)
- Werksnummer (String einer Zahl)
- Fehlerhaft (Int, 0(False) oder 1(True))
- Fehlerhaft_Datum (Date "YYYY-MM-DD" oder NA)
- Fehlerhaft_Fahrleistung (Int)
- Produktionsdatum_Origin_01011970 (Int)
- origin (Date "DD-MM-YYYY", ist glaube immer "01-01-1970")
In den CSV-Datein werden ";" als Trennzeichen verwendet. In den TxT-Datein werden unterschiedliche Trennzeichen werwendet. Darauf muss bei der Verwendung geachtet werden.
### Fahrzeug
Es sind 10 Datein, davon sind 9 CSV-Datein und eine R History-Quelldatei. Bei den 9 CSV-Datein sind 4 Bestandteile, 4 Fahrzeuge und eine ist die Fehleranalyse von der Datei "Fahrzeuge_OEM1_Typ11".
In den Bestandteildatein sind folgende Daten:
- Element/Zeile in der Datei (String einer Zahl)
- ID_Karosserie (String, z.B.: "K4-112-1121-4")
- ID_Schaltung (String, z.B.: "K3SG1-105-1051-141")
- ID_Sitze (String, z.B.: "K2ST1-109-1092-5")
- ID_Motor (String, z.B.: "K1BE1-101-1011-12")
- ID_Fahrzeug (String z.B.: "11-1-11-1")

In den Fahrzeugdatein sind folgende Daten:
- Element/Zeile in der Datei (String einer Zahl)
- X1 (Int)
- ID_Fahrzeug (String z.B.: "11-1-11-1")
- Produktionsdatum (Date in der Form 2008-11-18)
- Herstellernummer (String einer Zahl)
- Werksnummer (Int)
- Fehlerhaft (Int, 0(False) oder 1(True))
- Fehlerhaft_Datum (Date der Form YYYY-MM-DD oder NA)
- Fehlerhaft_Fahrleistung (Int)

In der Fehleranalyse:
- Element/Zeile in der Datei (String einer Zahl)
- X (Int)
- X1 (Int)
- ID_Fahrzeug (String z.B.: "11-1-11-1")
- Herstellungsnummer (Int)
- Werksnummer (Int)
- Fehlerhaft_Datum (Date der Form YYYY-MM-DD)
- Fehlerhaft_Fahrleistung (float)
- days (float)
- fuel (float)
- engine (String: "small", "medium" und "large")

### Geodaten
Es sind 4 CSV Datein und eine Excel-Datei. 
In der Geodaten-CSV-Datei (Trennzeichen: ;) befinden sich folgende Daten:
- Element/Zeile in der Datei (Int)
- X (Int)
- Postleitzahl (Int)
- Gemeinde (String, all Caps)
- Längengrad (float)
- Breitengrad (float)

In den restlichen drei CSV-Datein wird ebenfalls das Trennzeichen: ";". Teilweise mit leeren Spalten und Zeilen. Folgende Daten befinden sich nin den Datein:
- PLZ (Int)
- ORT (String, all Caps)
- Werk (Int), in der OEM-Datei (String O und dann ein 2-stelliger Int)
- Breitengrad (float)
- Längengrad (float)

In der Klimazonendatei befinden sich
- Abkürzung
- Klimatyp
- Klimauntertyp

der Klimazonen, sowie eine Erläuterung der Abkürzung.

### Komponente
In dem Ordner befinden sich 32 Datein darunter hauptsächlich CSV-Datei (mit Trennzeichen ";") und wenige txt-Datein. Dabei Teilen sich die Daten in Bestandteile von Komponenten auf und wofür die Komponente verwendet werden.
Die Bestandteildatein beinhalten folgende Daten:
- Element/Zeile in der Datei (String einer Zahl)
- vier Spalten mit Bestandteil ID's (String wie "1-202-2021-339")
- ID der Komponenten Instanz (String wie "K1BE2-101-1011-1")

Die Komponentendatei beinhaltet folgende Daten:
- Element/Zeile in der Datei (String einer Zahl)
- X1 (Int)
- ID_Motor (String wie "K1BE1-101-1011-7")
- Herstellernummer (String einer Zahl)
- Werksnummer (String einer Nummer)
- Fehlerhaft (Int, 0(False) oder 1(True))
- Fehlerhaft_Datum (Date, wie 2010-04-08 oder NA)
- Fehlerhaft_Fahrleistung (Int)
- Produktionsdatum_Origin_01011970 (Int)
- origin (Date, wie "01-01-1970")

oder (die .y Spalten beinahlten viele NA)
- Element/Zeile in der Datei (String einer Zahl)
- X1 (Int)
- ID-Karrosserie.x (String wie "K4-112-1121-3")
- Produktionsdatum.x (Date, YYYY-MM-DD)
- Herstellernummer.x (String einer Zahl)
- Werksnummer.x (Int)
- Fehlerhaft.x (Int, 0(False) oder 1(True))
- Fehlerhaft_Datum.x (Date, YYYY-MM-DD, meist NA)
- Fehlerhaft_Fahrleistung.x (Int)
- ID-Karrosserie.y (String wie "K4-112-1121-3")
- Produktionsdatum.y (Date, YYYY-MM-DD)
- Herstellernummer.y (String einer Zahl)
- Werksnummer.y (Int)
- Fehlerhaft.y (Int, 0(False) oder 1(True))
- Fehlerhaft_Datum.y (Date, YYYY-MM-DD, meist NA)
- Fehlerhaft_Fahrleistung.y (Int)

### Logistikverzug
Es sind zwei CSV-Datein 
- Element/Zeile in der Datei (String einer Zahl)
- IDNummer (String, wie K7-114-1142-1)
- Wareneingang (Date, DD.MM.YYYY)
- Herstellernummer (Int)
- Werksnummer (Int)
- Fehlerhaft (Int, 0(False) oder 1(True))

### Zulassung
Eine Date mit der Zulassung aller Fahrzeuge die uns zu verfügung stehen.
Inhalt:
- Element/"ID" in der Datei (String einer Zahl)
- IDNummer (String der Form "11-1-11-1")
- Gemeinden (String)
- Zulassung (Date, YYYY-MM-DD)


# Automatisch erstellte Template für diejenigen die es Interessiert

## Getting started

To make it easy for you to get started with GitLab, here's a list of recommended next steps.

Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!

## Add your files

- [ ] [Create](https://docs.gitlab.com/ee/user/project/repository/web_editor.html#create-a-file) or [upload](https://docs.gitlab.com/ee/user/project/repository/web_editor.html#upload-a-file) files
- [ ] [Add files using the command line](https://docs.gitlab.com/ee/gitlab-basics/add-file.html#add-a-file-using-the-command-line) or push an existing Git repository with the following command:

```
cd existing_repo
git remote add origin https://git.tu-berlin.de/wise2024-ida/case-study.git
git branch -M main
git push -uf origin main
```

## Integrate with your tools

- [ ] [Set up project integrations](https://git.tu-berlin.de/wise2024-ida/case-study/-/settings/integrations)

## Collaborate with your team

- [ ] [Invite team members and collaborators](https://docs.gitlab.com/ee/user/project/members/)
- [ ] [Create a new merge request](https://docs.gitlab.com/ee/user/project/merge_requests/creating_merge_requests.html)
- [ ] [Automatically close issues from merge requests](https://docs.gitlab.com/ee/user/project/issues/managing_issues.html#closing-issues-automatically)
- [ ] [Enable merge request approvals](https://docs.gitlab.com/ee/user/project/merge_requests/approvals/)
- [ ] [Set auto-merge](https://docs.gitlab.com/ee/user/project/merge_requests/merge_when_pipeline_succeeds.html)

## Test and Deploy

Use the built-in continuous integration in GitLab.

- [ ] [Get started with GitLab CI/CD](https://docs.gitlab.com/ee/ci/quick_start/index.html)
- [ ] [Analyze your code for known vulnerabilities with Static Application Security Testing (SAST)](https://docs.gitlab.com/ee/user/application_security/sast/)
- [ ] [Deploy to Kubernetes, Amazon EC2, or Amazon ECS using Auto Deploy](https://docs.gitlab.com/ee/topics/autodevops/requirements.html)
- [ ] [Use pull-based deployments for improved Kubernetes management](https://docs.gitlab.com/ee/user/clusters/agent/)
- [ ] [Set up protected environments](https://docs.gitlab.com/ee/ci/environments/protected_environments.html)

***

# Editing this README

When you're ready to make this README your own, just edit this file and use the handy template below (or feel free to structure it however you want - this is just a starting point!). Thanks to [makeareadme.com](https://www.makeareadme.com/) for this template.

## Suggestions for a good README

Every project is different, so consider which of these sections apply to yours. The sections used in the template are suggestions for most open source projects. Also keep in mind that while a README can be too long and detailed, too long is better than too short. If you think your README is too long, consider utilizing another form of documentation rather than cutting out information.

## Name
Choose a self-explaining name for your project.

## Description
Let people know what your project can do specifically. Provide context and add a link to any reference visitors might be unfamiliar with. A list of Features or a Background subsection can also be added here. If there are alternatives to your project, this is a good place to list differentiating factors.

## Badges
On some READMEs, you may see small images that convey metadata, such as whether or not all the tests are passing for the project. You can use Shields to add some to your README. Many services also have instructions for adding a badge.

## Visuals
Depending on what you are making, it can be a good idea to include screenshots or even a video (you'll frequently see GIFs rather than actual videos). Tools like ttygif can help, but check out Asciinema for a more sophisticated method.

## Installation
Within a particular ecosystem, there may be a common way of installing things, such as using Yarn, NuGet, or Homebrew. However, consider the possibility that whoever is reading your README is a novice and would like more guidance. Listing specific steps helps remove ambiguity and gets people to using your project as quickly as possible. If it only runs in a specific context like a particular programming language version or operating system or has dependencies that have to be installed manually, also add a Requirements subsection.

## Usage
Use examples liberally, and show the expected output if you can. It's helpful to have inline the smallest example of usage that you can demonstrate, while providing links to more sophisticated examples if they are too long to reasonably include in the README.

## Support
Tell people where they can go to for help. It can be any combination of an issue tracker, a chat room, an email address, etc.

## Roadmap
If you have ideas for releases in the future, it is a good idea to list them in the README.

## Contributing
State if you are open to contributions and what your requirements are for accepting them.

For people who want to make changes to your project, it's helpful to have some documentation on how to get started. Perhaps there is a script that they should run or some environment variables that they need to set. Make these steps explicit. These instructions could also be useful to your future self.

You can also document commands to lint the code or run tests. These steps help to ensure high code quality and reduce the likelihood that the changes inadvertently break something. Having instructions for running tests is especially helpful if it requires external setup, such as starting a Selenium server for testing in a browser.

## Authors and acknowledgment
Show your appreciation to those who have contributed to the project.

## License
For open source projects, say how it is licensed.

## Project status
If you have run out of energy or time for your project, put a note at the top of the README saying that development has slowed down or stopped completely. Someone may choose to fork your project or volunteer to step in as a maintainer or owner, allowing your project to keep going. You can also make an explicit request for maintainers.
