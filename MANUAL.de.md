# ThermalAtlas - Benutzerhandbuch

Version: 1.3.0 (Final)

<p align="center">
  <img src="Resources/IconSource/ThermalAtlas-LiquidGlass.png" width="150" alt="ThermalAtlas App-Icon">
</p>

<p align="center">
  <strong>Schlanke, datenschutzfreundliche Temperaturanzeige für Apple Silicon</strong><br>
  CPU - GPU - interne SSD - externe SSDs
</p>

<p align="center">
  <a href="MANUAL.md">English manual</a> - <a href="README.de.md">Zurück zur deutschen Startseite</a>
</p>

---

## 1. Was ist ThermalAtlas?

ThermalAtlas ist eine kompakte macOS-Menüleisten-App für Apple-Silicon-Macs. Sie zeigt echte Temperaturwerte für CPU, GPU, die interne SSD und jede erkannte physische externe SSD, sofern macOS oder der Laufwerkscontroller sie bereitstellt.

Die App ist bewusst auf die Anzeige konzentriert. Sie verändert **keine Lüftersteuerung, keine Leistungsparameter, keine Energieeinstellungen und keine Systemeinstellungen**. Werte werden nie geschätzt: Ist kein echter Sensor- oder SMART-Wert verfügbar, zeigt ThermalAtlas **Nicht verfügbar**.

### Die wichtigsten Eigenschaften

| Bereich | Verhalten |
| --- | --- |
| CPU | Rein lesende Apple-Silicon-SMC-Sensoren; lesbare Sensoren werden gemittelt |
| GPU | Rein lesende Apple-Silicon-SMC-Sensoren; lesbare Zonen werden gemittelt |
| Lüfter | Tatsächliche RPM für jeden Lüfter, dessen Drehzahl der SMC bereitstellt; keine Lüftersteuerung |
| Interne SSD | SMART-Temperatur, Status und Gesundheit nur bei echten macOS-Daten |
| Externe SSDs | Jede physische externe SSD wird getrennt angezeigt, wenn macOS sie erkennt |
| Temperatur-Aktualisierung | CPU/GPU: alle 1, 2, 3 oder 4 Sekunden; Standard: 2 Sekunden. SSDs: jede Minute |
| Speicherung | Lokale Einstellungen, Warnschwellen und höchstens 24 Stunden minutenweise gemittelter Temperaturverlauf werden lokal gespeichert |
| Netzwerk | Temperaturanzeige bleibt lokal; optionale GitHub-Updateprüfungen |
| Telemetrie | Keine Telemetrie und keine Analyse-Dienste |

---

## 2. Die App-Oberfläche

Die Screenshots verwenden Beispielnamen für Laufwerke, Temperaturen und Gesundheitswerte. Anzahl und Namen externer SSD-Karten hängen von der angeschlossenen Hardware ab.

Adaptiv verwendet ab Beta 1.2.0-beta.6 neutrale macOS-Flächen im Hell- und Dunkelmodus. Die Laufwerksnamen in den Bildern sind anonymisiert.

<p align="center">
  <img src="Resources/ManualScreenshots/full-adaptive-fans.png" width="430" alt="ThermalAtlas Adaptiv mit Temperaturkarten und zwei Lüfterdrehzahlen">
</p>

### Was du im Fenster siehst

**Temperaturkarten**  
CPU- und GPU-Karten zeigen den Mittelwert der lesbaren passenden Sensoren. Jede SSD-Karte zeigt den echten Laufwerks- oder eingebundenen Volume-Namen. Rechts steht die aktuelle Temperatur.

**SSD-Status und Gesundheit**
Wenn macOS die Daten liefert, zeigt eine SSD-Karte `SMART: Verifiziert` und eine eigene Zeile mit der verbleibenden Gesundheit in Prozent. Der Prozentwert wird ausschließlich aus dem NVMe-Feld `PERCENTAGE_USED` abgeleitet. Fehlen SMART-Daten oder dieses Feld, erfindet ThermalAtlas keinen Status und keinen Prozentwert.

**Sensor-Details**
Das Info-Symbol einer Karte öffnet Quelle, letzten gültigen Temperaturwert und Zeitpunkt. Bei CPU und GPU erscheinen zusätzlich Chip, Durchschnitt, **Hotspot** (die höchste lesbare Sensortemperatur) und Anzahl gültiger Sensoren. Bei SSDs stehen dort die lokale Laufwerks-ID und vorhandene Messhinweise. Das Info-Symbol öffnet diese Details; ein Klick auf die Karte öffnet ihren Verlauf.

**Letzter echter GPU-Wert**
Schlägt eine kurze GPU-SMC-Abfrage fehl, kann ThermalAtlas den letzten zuvor verifizierten echten GPU-Wert kurz weiter anzeigen. Eine orange Beschriftung macht das ausdrücklich sichtbar; es ist keine Schätzung und der Wert läuft nach kurzer Zeit aus.

<p align="center">
  <img src="Resources/ManualScreenshots/full-liquid-glass-fans.png" width="430" alt="ThermalAtlas Liquid Glass mit Temperaturkarten und Lüfterdrehzahlen im Systemkontext">
</p>

**Farbliche Statusanzeige**

| Farbe | Temperaturbereich | Bedeutung |
| --- | ---: | --- |
| Grün | unter 55 C | kühler bzw. normaler Bereich |
| Orange | 55 bis unter 75 C | erhöhte Temperatur |
| Rot | ab 75 C | hoher Temperaturbereich |
| Grau | kein Messwert | echter Temperaturwert nicht verfügbar |

Die Farben dienen nur als schnelle Orientierung. ThermalAtlas verändert aufgrund dieser Anzeige nichts am Mac.

**Zeitpunkt „Aktualisiert“**  
Unten im Fenster steht die Uhrzeit des zuletzt übernommenen Sensor-Snapshots.

**Systemkontext**
Unter den Temperaturkarten zeigt ThermalAtlas CPU- und GPU-Last, CPU-/GPU-/ANE-Leistung in Watt, sofern verfügbar, ANE-Speicheranforderungen, die tatsächliche Drehzahl jedes lesbaren Lüfters in Umdrehungen pro Minute (RPM), den belegten Arbeitsspeicher im Verhältnis zum eingebauten RAM, Stromquelle oder Akku und Energiesparmodus. Die GPU-Last stammt aus der IOAccelerator-Geräteauslastung in Prozent. Dieser vom Treiber gelieferte Wert kann von der Anzeige anderer GPU-Monitorprogramme abweichen. Sind zwei Lüfter lesbar, erscheinen sie getrennt als Lüfter 1 und Lüfter 2. Fehlende Messwerte erscheinen als „Nicht verfügbar“.

Der Systemkontext ist von den Temperatursensoren getrennt. Er aktualisiert sich ungefähr alle 0,5 Sekunden, unabhängig vom wählbaren Temperaturintervall. Die CPU-Last erscheint erst nach zwei aufeinanderfolgenden Abfragen. Lüfter-Minutenmittelwerte werden lokal für höchstens 24 Stunden gespeichert; die übrigen Kontextwerte werden nur angezeigt. ThermalAtlas verändert weder Lüfter- noch Energieeinstellungen.

Die Kontextfelder ordnen sich in Standard- und Kompaktansicht so an, dass alle Werte sichtbar bleiben. Der Info-Button neben **Systemkontext** erklärt CPU-Auslastung, Lüfterdrehzahlen, Arbeitsspeicher und Energiezustand. Das sind Betriebsinformationen; die Temperaturen stehen in den Karten darüber. Zeigt das macOS-Fenster „Einstellungen“ den Hinweis, dass Messwerte und Einstellungen im Hauptfenster liegen, öffne es mit **ThermalAtlas öffnen**.

CPU-, GPU- und ANE-Leistungswerte verwenden unter macOS 27 Zähler von AppleT6050CLPC. Die ANE-Speicheranforderungen stammen aus dem getrennten IOReport-Kanal PMP0 / DCS Floor / ANE-DCS-BW. Beide Werte wurden auf M5 Max geprüft. Sie erfordern weder Administratorrechte noch einen Hilfsprozess. Der ANE-Speicherwert gibt den Anteil des Messintervalls in der Speicheranforderungsstufe F2 an; er misst weder die ANE-Rechenlast noch die RAM-Nutzung. Auf anderen Systemen oder bei ungültigen Messintervallen erscheint „Nicht verfügbar“.

Der RAM-Status richtet sich nach dem belegten Anteil des eingebauten Arbeitsspeichers: **Normal** unter 70 %, **Erhöht** ab 70 % bis unter 85 % und **Hoch** ab 85 %. Er beschreibt die Speicherbelegung und ist keine Anzeige des macOS-Speicherdrucks.

<p align="center">
  <img src="Resources/ManualScreenshots/system-context-fans.png" width="620" alt="ThermalAtlas-Systemkontext mit CPU-Last, zwei Lüfterdrehzahlen in RPM, Arbeitsspeicher, Stromquelle und Energiesparmodus">
</p>

### Systeminformationen

Klicke auf das Thermometer oben rechts im ThermalAtlas-Fenster, um die **Systeminformationen** zu öffnen. Dieses eigene lokale Fenster zeigt Mac-Modell, Apple-Chip, CPU- und GPU-Kerne, eingebauten Arbeitsspeicher, internen Speicher und macOS-Version. In der Kernübersicht steht P für Performance-Kerne und E für Effizienz-Kerne.

<p align="center">
  <img src="Resources/ManualScreenshots/system-information.png" width="620" alt="ThermalAtlas-Systeminformationen mit Mac-Modell, Apple-Chip, CPU- und GPU-Kernen, Arbeitsspeicher, internem Speicher und macOS-Version">
</p>

Die Daten werden nur beim Öffnen dieses Fensters gelesen. ThermalAtlas erfasst oder zeigt keine Seriennummern, UUIDs oder anderen Hardware-Kennungen. Mit **Close** beziehungsweise dem macOS-Schließen-Button wird das Fenster geschlossen.

Die Kachel **Thermischer Zustand** zeigt die Bewertung von macOS: **Normal**, **Erhöht**, **Hoch** oder **Kritisch**. Das ist eine Systembewertung und keine Temperatur in Grad. Öffne die Systeminformationen erneut, um den aktuellen Zustand zu lesen.

### Fenster verschieben und schließen

Ziehe das Hauptfenster an der Titelleiste oder am Fensterhintergrund an die gewünschte Stelle. Die Titelleisten-Buttons schließen oder minimieren es. Beim Schließen laufen App und Temperaturerfassung weiter; ein Klick auf den Menüleisteneintrag zeigt das Fenster wieder. Zum Beenden wählst du **ThermalAtlas beenden**.

---

## 3. Menüleisten-Anzeige

Nach dem Start kann ThermalAtlas in der macOS-Menüleiste kompakte, farblich getrennte Sensorsymbole und alle aktuell verfügbaren Temperaturen der ausgewählten Gruppen zeigen. CPU ist goldgelb, GPU blau, die interne SSD türkis und externe SSDs sind grün; nicht verfügbare Sensoren erhalten keine erfundenen Ersatzwerte.

Die angezeigten Gruppen werden im gemeinsamen Menü unter **Sichtbare Temperaturen** gewählt und gelten gleichermaßen für Menüleiste und ThermalAtlas-Fenster. Unter **Menüleistenanzeige** gibt es zwei Modi: **Alle Werte** ist der Standard und zeigt die gewählten Gruppen; **Nur Symbol** blendet Temperaturtexte aus und zeigt nur das ThermalAtlas-Symbol. Ein Klick auf den Menüleisteneintrag öffnet das ThermalAtlas-Fenster.

<p align="center">
  <img src="Resources/ManualScreenshots/menu-bar-temperatures.png" width="430" alt="ThermalAtlas-Menüleiste mit farblich getrennten CPU-, GPU- und SSD-Temperaturen in einer kontrastreichen Statusfläche">
</p>

---

## 4. Bedienelemente und gemeinsames Menü

Der runde **Dreipunkt-Button** im Footer öffnet ein gemeinsames Menü. So bleiben alle sekundären Aktionen zusammengefasst, ohne zusätzliche Buttons in der Temperaturansicht.

<p align="center">
  <img src="Resources/ManualScreenshots/shared-menu.png" width="330" alt="Englisches ThermalAtlas-Hauptmenü mit Themes, Scan Refresh, Window Size, Visible Temperatures, Menu Bar Display, Temperature Alerts, Language, Export, Always on Top, Start at Login, Links, Handbüchern, Aktivitätsanzeige und Beenden">
</p>

### Themes (Themen)

Wähle im gemeinsamen Menü **Themes**, um eine Darstellung zu wählen. Die aktive Auswahl ist mit einem Häkchen markiert.

<p align="center">
  <img src="Resources/ManualScreenshots/themes-menu.png" width="232" alt="ThermalAtlas-Menü Themes mit Adaptiv, Liquid Glass, Aurora und Ember">
</p>

- **Adaptiv** - folgt dem macOS-Hell- oder Dunkelmodus mit einer zurückhaltenden Oberfläche aus Systemmaterial
- **Liquid Glass** - kühl eingefärbte, durchscheinende Glasflächen mit opaker Darstellung bei aktivierter Transparenzreduktion
- **Aurora** - dunkle Blau- und Violett-Töne
- **Ember** - warme Rot- und Orange-Töne

Die Auswahl verändert nur die Darstellung, nicht die Messlogik. Sie wird lokal gespeichert. Alle vier Varianten zeigen dieselben Sensordaten.

Temperaturkarten sind native Buttons. VoiceOver liest Temperatur und Verlaufsstatus vor; die Karte lässt sich mit der üblichen Button-Aktion aktivieren. In der Mini-Anzeige öffnen **Return** und **Leertaste** sowie VoiceOver-Aktivieren die Größensteuerung. ThermalAtlas beachtet **Bewegung reduzieren**, wenn Karten erscheinen, Verläufe geöffnet oder Fenstergrößen angepasst werden. **Transparenz reduzieren** wirkt auf Glasflächen. Im Liquid-Glass-Theme verwendet der Thermometer-Button ab macOS 27 den interaktiven Glasstil des Systems; ältere Versionen zeigen den gewöhnlichen Button.

Adaptiv verwendet ab Beta 1.2.0-beta.6 neutrale macOS-Flächen im Hell- und Dunkelmodus. Die Laufwerksnamen in den Bildern sind anonymisiert.

| Adaptiv – Hellmodus | Adaptiv – Dunkelmodus |
| --- | --- |
| <img src="Resources/ManualScreenshots/full-adaptive-light.png" width="300" alt="ThermalAtlas Adaptiv Hellmodus"> | <img src="Resources/ManualScreenshots/full-adaptive-fans.png" width="300" alt="ThermalAtlas Adaptiv Dunkelmodus"> |

| Liquid Glass | Aurora |
| --- | --- |
| <img src="Resources/ManualScreenshots/full-liquid-glass-fans.png" width="300" alt="ThermalAtlas Theme Liquid Glass mit Lüfterdrehzahlen"> | <img src="Resources/ManualScreenshots/full-aurora-fans.png" width="300" alt="ThermalAtlas Theme Aurora mit Lüfterdrehzahlen"> |
| **Ember** | |
| <img src="Resources/ManualScreenshots/full-ember-fans.png" width="300" alt="ThermalAtlas Theme Ember mit Lüfterdrehzahlen"> | |

### Scan Refresh (Aktualisierungsintervall)

Wähle **Scan Refresh**, um 1, 2, 3 oder 4 Sekunden einzustellen. Der Standard ist 2 Sekunden, die aktive Auswahl trägt ein Häkchen.

Diese Auswahl gilt für CPU- und GPU-Temperaturen. SSD-Temperaturen werden getrennt jede Minute gelesen.

<p align="center">
  <img src="Resources/ManualScreenshots/scan-refresh-menu.png" width="238" alt="ThermalAtlas-Menü Scan Refresh mit Optionen von einer bis vier Sekunden">
</p>

Ein kürzeres Intervall lässt die Temperaturanzeige schneller auf echte Änderungen reagieren, fragt die rein lesenden Temperatursensoren aber häufiger ab. Ein längeres Intervall reduziert diese Abfragen. Lüfterdrehzahlen und der übrige Systemkontext werden getrennt ungefähr alle 0,5 Sekunden aktualisiert. Diese Intervalle verändern weder Kühlung noch Energieeinstellungen oder Hardwareverhalten des Macs.

### Window Size (Fenstergröße)

Unter **Window Size** stehen **Standard**, **Compact (about 40% smaller)** und **Mini Display** zur Wahl. Standard zeigt die vollständige Kartenansicht. Kompakt reduziert die Fensterbreite um rund 40 % und verwendet dichtere Karten, kleinere Abstände und kleinere Schrift. Mini Display ersetzt das Fenster durch eine schmale, verschiebbare Leiste mit den ausgewählten Temperaturwerten. Diese Auswahl wird lokal gespeichert.

<p align="center">
  <img src="Resources/ManualScreenshots/compact-view.png" width="300" alt="Kompaktansicht von ThermalAtlas mit Temperaturkarten und Systemkontext">
</p>

Auch in der kompakten Ansicht bleibt der Temperaturverlauf verfügbar, wenn du eine Karte auswählst.

<p align="center">
  <img src="Resources/ManualScreenshots/window-size-menu.png" width="360" alt="ThermalAtlas-Untermenü Window Size mit Standard, Compact und Mini Display; Standard und Mini Display sind angehakt">
</p>

Im selben Menü steht auch **Mini Display**. Es ersetzt das große Fenster durch eine schmale schwebende Leiste. Darin stehen die ausgewählten lesbaren Sensorwerte in derselben Reihenfolge und mit denselben Farben wie in der Menüleiste. Ziehe die Leiste an die gewünschte Stelle. Ein Rechtsklick blendet **Window Size** ein. Dort kannst du **Standard** oder **Compact** wählen, ohne das Hauptfenster wieder zu öffnen. Die Auswahl für Mini Display wird lokal gespeichert.

<p align="center">
  <img src="Resources/ManualScreenshots/mini-display.png" width="500" alt="ThermalAtlas Mini Display mit fiktiven Beispieltemperaturen">
</p>

<p align="center">
  <img src="Resources/ManualScreenshots/mini-display-controls.png" width="430" alt="ThermalAtlas Mini Display mit aufgeklappter Auswahl Window Size und fiktiven Beispieltemperaturen">
</p>

### Visible Temperatures (Sichtbare Temperaturen)

Unter **Visible Temperatures** lassen sich CPU, GPU, interne SSD und alle externen SSDs ein- oder ausblenden. Die Auswahl wirkt sofort sowohl in der Menüleiste als auch im Fenster mit den Temperaturkarten. Externe SSDs werden gemeinsam geschaltet; bei sichtbarer Gruppe behält jedes erkannte Laufwerk seine eigene Karte. Mindestens eine Gruppe bleibt ausgewählt, damit ThermalAtlas immer eine sichtbare Temperaturanzeige besitzt.

<p align="center">
  <img src="Resources/ManualScreenshots/visible-temperatures-menu.png" width="230" alt="ThermalAtlas-Untermenü Visible Temperatures mit ausgewählten Gruppen CPU, GPU, Internal SSD und External SSD">
</p>

### Menu Bar Display (Menüleistenanzeige)

Unter **Menu Bar Display** legst du fest, wie viel Platz ThermalAtlas in der macOS-Menüleiste verwendet. **All Values** zeigt die Temperaturen der unter **Visible Temperatures** gewählten Gruppen. **Symbol Only** lässt nur das ThermalAtlas-Thermometer stehen; die gewählten Gruppen bleiben unverändert und sind weiterhin im App-Fenster sichtbar. Die Auswahl wird lokal gespeichert.

<p align="center">
  <img src="Resources/ManualScreenshots/menu-bar-display-menu.png" width="260" alt="ThermalAtlas-Untermenü Menu Bar Display mit ausgewähltem All Values und verfügbarem Symbol Only">
</p>

### Temperature History (Temperaturverlauf)

Klicke eine Temperaturkarte an, um ihren lokalen **Temperaturverlauf** zu öffnen. Wähle **1 h**, **3 h**, **6 h**, **12 h** oder **24 h**; die orange gestrichelte Linie markiert die für diese Sensorgruppe gewählte Warnschwelle. ThermalAtlas speichert nur Minutenmittelwerte echter, lesbarer Werte und bewahrt höchstens 24 Stunden auf. Direkt nach dem Start braucht das Diagramm zwei unterschiedliche Minuten, bevor es eine Linie zeichnen kann. Ein nur kurz überbrückter GPU-Wert ist klar markiert und wird nicht als neue Messung aufgezeichnet.

Klicke oder ziehe im Graphen, um den nächstliegenden gespeicherten Messpunkt auszuwählen. Eine Markierung zeigt seine Position; darunter erscheinen Uhrzeit und Minutenmittelwert. Mit den Pfeiltasten links und rechts oder den Buttons **Vorherige Minute** und **Nächste Minute** wechselst du zwischen Punkten. **Escape** hebt die Auswahl auf. Die Zeitlabels richten sich nach der gewählten App-Sprache. Ein einzelner Messpunkt bleibt sichtbar, auch ein echter Wert von 0 RPM im Lüfterverlauf. Ein Wechsel des Zeitbereichs löscht die Auswahl. Ein Klick außerhalb des Graphen auf die Karte schließt den Verlauf. Verlauf und CSV verwenden den Durchschnitt; die CPU- und GPU-Warnschwellen verwenden den Hotspot, falls vorhanden. Deshalb kann eine Warnung auftreten, obwohl der gezeichnete Durchschnitt unter der Schwellenlinie liegt.

Beim Öffnen und Schließen eines Temperaturverlaufs passt das Hauptfenster seine Höhe an die Karten an. **Bewegung reduzieren** schaltet die Animation dieser Größenänderung aus.

<p align="center">
  <img src="Resources/ManualScreenshots/temperature-history-card.png" width="430" alt="ThermalAtlas-SSD-Karte mit lokalem Einstunden-Temperaturverlauf und Warnschwellenlinie">
</p>

### Fan History (Lüfterverlauf)

Der Lüfterverlauf ist ab Beta 1.2.0-beta.6 verfügbar. Klicke im **Systemkontext** auf einen lesbaren Lüfterwert in RPM, um dessen lokalen **Lüfterverlauf** zu öffnen. Das Diagramm erscheint separat und vergrößert das Hauptfenster nicht.

So öffnest du die Anzeige:

1. Klicke auf das ThermalAtlas-Symbol beziehungsweise die Temperaturanzeige in der macOS-Menüleiste, um das Hauptfenster zu öffnen. Falls die Mini-Anzeige aktiv ist, wechsle zunächst per Rechtsklick zu Standard oder Kompakt.
2. Suche unter den Temperaturkarten den Bereich **System Context** beziehungsweise **Systemkontext**.
3. Klicke dort auf **Fan / Lüfter** oder **Fan 1/2 / Lüfter 1/2** mit dem zugehörigen **RPM-Wert**. Jeder angezeigte Lüfter öffnet seinen eigenen Verlauf.
4. Wähle oben **1 h**, **3 h**, **6 h**, **12 h** oder **24 h**. Ein Klick außerhalb schließt die Anzeige.

Zu Beginn steht „Lokaler Verlauf wird gesammelt …“, bis zwei Minutenpunkte vorhanden sind. Ein einzelner vorhandener Punkt reicht bereits für Min/Max/Ø und wird einzeln eingezeichnet. Ein echter Wert von 0 RPM bleibt ein gültiger Punkt. Ist keine Drehzahl lesbar, erscheint „Nicht verfügbar“ und es gibt keinen anklickbaren Lüfterwert.

<p align="center">
  <img src="Resources/ManualScreenshots/fan-history.png" width="600" alt="ThermalAtlas-Lüfterverlauf für Fan 1 mit fünf Zeiträumen und Min, Max und Durchschnitt von jeweils 1.000 RPM">
</p>

Die Aufnahme zeigt **Fan 1**, also Lüfter 1, mit ausgewähltem Zeitraum **1 h**. Die weiteren Schaltflächen wählen **3 h**, **6 h**, **12 h** oder **24 h**; dieselben fünf Zeiträume stehen auch im Temperaturverlauf zur Verfügung. Die waagrechte Achse zeigt die Uhrzeit, die senkrechte die Umdrehungen pro Minute (**RPM**). Die Kurve verwendet einen Mittelwert je aufgezeichneter Minute. Der gewählte Zeitraum begrenzt den Rückblick; er bedeutet nicht, dass bereits eine volle Stunde aufgezeichnet wurde.

**Min**, **Max** und **Ø** fassen die vorhandenen Minutenmittelwerte im gewählten Zeitraum zusammen: den niedrigsten Minutenmittelwert, den höchsten Minutenmittelwert und deren arithmetischen Durchschnitt. Jede aufgezeichnete Minute zählt dabei gleich. Kurzzeitige RPM-Spitzen werden damit nicht ausgewiesen. In der Aufnahme sind alle drei Angaben auf **1.000 RPM** gerundet; die Kurve ist bei dieser Auflösung waagrecht. Beide sichtbaren Zeitmarken lauten **07:29**, weil der kurze aufgezeichnete Ausschnitt ohne Sekunden beschriftet wird.

Klicke oder ziehe im Graphen, um einen aufgezeichneten Punkt auszuwählen und dessen Uhrzeit und Minutenmittelwert in RPM zu sehen. Mit den Pfeiltasten links und rechts oder den Buttons **Vorherige Minute** und **Nächste Minute** wechselst du zwischen Punkten. **Escape** hebt die Auswahl auf. Die Zeitlabels richten sich nach der gewählten App-Sprache. Ein Bereichswechsel löscht die Auswahl. Ein Klick außerhalb schließt das Zusatzfenster. Der Verlauf bleibt lokal und umfasst höchstens 24 Stunden. Fehlende Lüfterwerte werden nicht als Null aufgezeichnet; Lücken unterbrechen die Kurve. Tatsächlich gemeldete **0 RPM** sind dagegen ein gültiger Wert für einen stehenden Lüfter. ThermalAtlas liest die Drehzahlen und steuert die Lüfter nicht.

Auch der Temperaturverlauf zeigt Min, Max und Ø seiner Minutenmittelwerte. Die Sensor-Details nennen das Alter des letzten gültigen Messwerts; kurz überbrückte GPU-Werte zeigen es direkt auf der Karte. Nach der bisherigen Überbrückungsgrenze von 15 Sekunden wird die Temperatur nicht verfügbar. Der Zeitpunkt des letzten gültigen GPU-Werts bleibt in den Details sichtbar.

### Temperature Alerts (Temperaturwarnungen)

Unter **Temperature Alerts** lassen sich lokale macOS-Mitteilungen ein- oder ausschalten. CPU, GPU, interne SSD und externe SSDs besitzen jeweils ein eigenes Schwellen-Untermenü. Für CPU und GPU stehen 85, 90, 95 oder 100 °C zur Wahl, für SSDs 60, 65, 70 oder 75 °C. Eine Mitteilung erscheint erst, wenn ein echter Wert mindestens eine Minute lang an oder über der Schwelle liegt. Dieselbe Temperaturphase meldet sich erst wieder, nachdem der Sensor unter die Schwelle abgekühlt ist. Beim ersten Aktivieren kann macOS die Benachrichtigungsberechtigung abfragen.

CPU- und GPU-Warnungen verwenden den Hotspot, falls vorhanden, sonst den Durchschnitt. SSD-Warnungen verwenden die gemeldete SSD-Temperatur. Die Standardschwellen sind 95 °C für CPU/GPU und 70 °C für SSDs. Der Menüleistenrahmen ist unter dem Warnbereich grün, innerhalb der zehn Grad unter einer gewählten Schwelle gelb und ab der Schwelle rot. Er verwendet dieselbe Temperaturbasis wie die Warnungen und aktualisiert sich auch bei ausgeschalteten Mitteilungen.

Die 60-Sekunden-Frist beginnt erneut, wenn ein Sensor verschwindet und wieder erscheint oder du seine Schwelle änderst. Dadurch wird eine neue oder geänderte Warnphase nicht mit der vorherigen verrechnet.

<p align="center">
  <img src="Resources/ManualScreenshots/temperature-alerts-menu.png" width="230" alt="ThermalAtlas-Menü Temperature Alerts mit getrennten CPU-, GPU- und SSD-Schwellen-Untermenüs">
  <img src="Resources/ManualScreenshots/temperature-alert-thresholds.png" width="130" alt="ThermalAtlas-Untermenü der CPU-Warnschwelle mit ausgewählten 95 Grad Celsius">
</p>

### Export

Unter **Export** bereitest du bei Bedarf lokale Diagnosedaten vor. **Copy Current Readings** kopiert den aktuellen Snapshot als Text in die Zwischenablage. **Copy Diagnostic Report** kopiert Mac-Modell, macOS-Version, Chipbezeichnung und den aktuellen lesbaren beziehungsweise nicht verfügbaren Sensorstatus. **Export CSV** öffnet den normalen macOS-Speicherdialog und schreibt eine CSV mit den verfügbaren Minutenmittelwerten des lokalen Verlaufs sowie dem aktuellen Snapshot. Ohne deine Auswahl eines Speicherorts entsteht keine Exportdatei. Schlägt das Speichern fehl, zeigt ein Dialog die macOS-Fehlerbeschreibung und bietet **Erneut versuchen…** oder **Schließen** an. Bei erneutem Versuch öffnet sich der Speicherdialog wieder, damit du einen Speicherort auswählen kannst.

<p align="center">
  <img src="Resources/ManualScreenshots/export-menu.png" width="394" alt="ThermalAtlas-Untermenü Export">
</p>

### Always on Top (Immer im Vordergrund)

Wähle unter **Export** **Always on Top**, damit das ThermalAtlas-Fenster über anderen Apps und beim Verwenden der macOS-Menüleiste sichtbar bleibt. Eine erneute Auswahl stellt die normale Fensterreihenfolge wieder her. Diese lokale Einstellung betrifft nur die Fensterreihenfolge.

Bei **Mini Display** erlaubt diese Option zusätzlich die Anzeige der Leiste in den Vollbildbereichen anderer Apps. Das Verhalten über einem bestimmten Vollbildspiel muss noch in diesem Spiel geprüft werden. Beim Ausschalten kehrt die Mini-Leiste zu ihrem gewöhnlichen Verhalten als schwebendes Fenster zurück.

### Start at Login (Bei Anmeldung starten)

Mit **Start at Login** unter **Always on Top** registrierst du ThermalAtlas bei macOS für den automatischen Start nach der Anmeldung. Die erneute Auswahl deaktiviert diese Registrierung wieder. Es ändert nur den Login-Start der App, niemals Energie-, Leistungs- oder Sensoreinstellungen.

### App Updates (App-Updates)

Wähle **App Updates** unter **Start at Login**, um die offiziellen ThermalAtlas-Releases auf GitHub auf eine neuere Final- oder Beta-Version zu prüfen. Die Option ist in Beta 1.2.0-beta.5 enthalten.

<p align="center">
  <img src="Resources/ManualScreenshots/app-updates-menu.png" width="760" alt="ThermalAtlas-Menü App Updates mit Check Now, Automatic Checks, installierter Version, letzter erfolgreicher Prüfung und Beta-Release; Intervalle Off, Daily, Weekly und Monthly">
</p>

**Check Now…** prüft GitHub sofort, auch wenn automatische Prüfungen ausgeschaltet sind. Das Ergebnisfenster zeigt neuere Versionen oder meldet, dass keine verfügbar sind. Ist GitHub nicht erreichbar oder schlägt die Anfrage fehl, meldet die App eine fehlgeschlagene Prüfung. Das bedeutet nicht, dass deine Version aktuell ist.

Unter **Automatic Checks** wählst du, wie oft die laufende App prüfen soll:

| Option | Verhalten |
| --- | --- |
| Off (Aus) | Standard. Keine automatischen Prüfungen; Check Now bleibt verfügbar |
| Daily (Täglich) | Prüfung nach einem Kalendertag |
| Weekly (Wöchentlich) | Prüfung nach sieben Kalendertagen |
| Monthly (Monatlich) | Prüfung nach einem Kalendermonat |

Das Intervall beginnt mit der letzten erfolgreichen Prüfung, auch einer manuellen. ThermalAtlas prüft, solange die App läuft, auch bei geschlossenem Hauptfenster oder aktiver Mini-Anzeige. Eine überfällige Prüfung folgt nach dem nächsten App-Start oder Timerlauf. Nach einer fehlgeschlagenen Anfrage wartet ein automatischer Wiederholungsversuch mindestens eine Stunde. Die Intervallwahl wird lokal gespeichert.

**Installed version** ist die Version der laufenden App. **Last successful check** zeigt den Zeitpunkt der letzten erfolgreichen GitHub-Prüfung. Version, Zeitpunkt und Beta-Tag im Bild stammen aus dieser Aufnahme und sind keine Aussage über die jeweils neueste Veröffentlichung.

Ein Eintrag **Final** oder **Beta** öffnet die zugehörige GitHub-Release-Seite. ThermalAtlas vergleicht Release-Versionen mit der installierten Version und zeigt pro Kanal die höchste neuere Version. Eine Final ist neuer als eine Beta mit derselben Versionsnummer; ältere oder identische Versionen werden nicht als Update angeboten. Neue Funde erscheinen außerdem in einem eigenen Hinweisfenster. Jede Veröffentlichung wird automatisch nur einmal gemeldet; Check Now kann sie erneut anzeigen. Download und Installation wählst du selbst auf der Release-Seite.

Updateprüfungen kontaktieren GitHub über HTTPS. Sie übertragen keine Sensor-, Laufwerks- oder Gerätedaten und keine installierte Versionsnummer. GitHub erhält die üblichen Verbindungsinformationen einschließlich deiner IP-Adresse. Die App verwendet keine gespeicherten Cookies oder Zugangsdaten. Prüfzeitpunkte und bereits gemeldete Release-Tags werden lokal gespeichert.

### Language (Sprache)

ThermalAtlas startet standardmäßig auf **Englisch**. Wähle im gemeinsamen Menü **Language** (Sprache) und danach **English** oder **Deutsch**. Die Auswahl ändert die sichtbaren App-Texte und wird lokal gespeichert; Laufwerksnamen und Sensordaten bleiben unverändert.

<p align="center">
  <img src="Resources/ManualScreenshots/language-menu.png" width="198" alt="Englisches ThermalAtlas-Untermenü Language mit ausgewähltem English und verfügbarem Deutsch">
</p>

Die Begriffe des englischen Standardmenüs entsprechen in der deutschen Oberfläche diesen Bezeichnungen:

| English | Deutsch |
| --- | --- |
| Themes | Themes |
| Scan Refresh | Scan Refresh |
| Window Size | Fenstergröße |
| Mini Display | Mini-Anzeige |
| Visible Temperatures | Sichtbare Temperaturen |
| Menu Bar Display | Menüleistenanzeige |
| Temperature Alerts | Temperaturwarnungen |
| Always on Top | Immer im Vordergrund |
| Start at Login | Bei Anmeldung starten |
| App Updates | App-Updates |
| Check Now… | Jetzt prüfen … |
| Automatic Checks | Automatisch prüfen |
| Off / Daily / Weekly / Monthly | Aus / Täglich / Wöchentlich / Monatlich |
| Export | Export |
| Language | Sprache |
| Manuals | Handbücher |
| Open Activity Monitor | Aktivitätsanzeige öffnen |
| Quit ThermalAtlas | ThermalAtlas beenden |

### Links, Manuals (Handbücher), Aktivitätsanzeige und Beenden

Dasselbe Menü bietet direkte Links zum öffentlichen **GitHub-Repository**, zur **ThermalAtlas-Homepage** und zu beiden Handbüchern. **Aktivitätsanzeige öffnen** startet die gleichnamige macOS-App. **ThermalAtlas beenden** beendet die App und die regelmäßige Sensorabfrage.

<p align="center">
  <img src="Resources/ManualScreenshots/manuals-menu.png" width="324" alt="Englisches ThermalAtlas-Untermenü Manuals mit English Manual und Deutsches Handbuch">
</p>

Das Öffnen eines öffentlichen Links geschieht nur nach deiner Auswahl und übergibt dessen öffentliche URL an deinen Standardbrowser. Die Temperaturanzeige bleibt lokal. Die getrennte Option App-Updates kontaktiert GitHub wie oben beschrieben.

---

## 5. CPU- und GPU-Temperaturen

ThermalAtlas verwendet für CPU und GPU einen rein lesenden Apple-Silicon-SMC-Zugriff über IOKit.

### CPU

Für die CPU wird aus den lesbaren CPU-Sensoren ein arithmetischer Mittelwert gebildet. Die App zeigt damit einen kompakten Durchschnittswert statt einer langen Liste einzelner Kerne.

### GPU

Auch für die GPU wird aus den verfügbaren GPU-Zonen ein Mittelwert gebildet. Sind alle passenden GPU-Zonen vorübergehend nicht verfügbar, folgt die App dem oben beschriebenen klar markierten letzten echten Wert und zeigt danach korrekt wieder **Nicht verfügbar**, sobald dieser abläuft.

---

## 6. SSD-Temperaturen, SMART und „Nicht verfügbar“

ThermalAtlas verwendet für Laufwerksinformationen die von macOS bereitgestellten `diskutil`-Daten. Die App zeigt den echten Namen des internen Laufwerks und jede erkannte physische externe SSD mit eingebundenem Volume- oder Laufwerksnamen als eigene Karte. Virtuelle Disk-Images werden ignoriert.

Eine SSD-Temperatur wird nur angezeigt, wenn ein echter SMART-Wert vorhanden ist. Besonders bei externen SSDs hängt das davon ab, ob das Laufwerk, der USB-/Thunderbolt-Controller und das Gehäuse die Temperaturinformation bis macOS weiterreichen.

### Wenn „Nicht verfügbar“ erscheint

Das bedeutet nicht automatisch, dass mit dem Laufwerk etwas nicht stimmt. Mögliche Gründe sind:

- macOS stellt für dieses Gerät keinen Temperaturwert bereit.
- Das externe Gehäuse reicht SMART-Daten nicht weiter.
- Ein Sensor ist auf diesem Mac-Modell nicht über den verwendeten rein lesenden Zugriff verfügbar.
- Es wurde kein passendes externes Solid-State-Laufwerk erkannt.

ThermalAtlas zeigt in diesen Fällen bewusst **keinen erfundenen oder geschätzten Wert**.

---

## 7. Installation

### Download

Lade ein verfügbares macOS-Paket ausschließlich über die offiziellen [ThermalAtlas Releases](https://github.com/Schrotty74/ThermalAtlas/releases) herunter.

1. DMG öffnen.
2. `ThermalAtlas.app` in den Programme-Ordner ziehen.
3. ThermalAtlas starten.

### Gatekeeper beim ersten Start

Öffentliche Builds sind derzeit ad-hoc signiert und nicht mit einer Apple-Developer-Program-Identität notarisiert. Deshalb kann macOS den ersten Start blockieren.

1. `ThermalAtlas.app` einmal normal öffnen. macOS blockiert den Start.
2. **Systemeinstellungen → Datenschutz & Sicherheit** öffnen.
3. Zum Bereich **Sicherheit** scrollen und bei ThermalAtlas **Dennoch öffnen** wählen.
4. Die Warnung mit **Öffnen** bestätigen und bei Bedarf authentifizieren.

**Dennoch öffnen** erscheint nur für begrenzte Zeit nach dem blockierten Startversuch. Dadurch wird nur für ThermalAtlas eine Ausnahme angelegt; Gatekeeper wird nicht systemweit deaktiviert. Verwende die Freigabe nur für eine App aus dem offiziellen ThermalAtlas-GitHub-Release.

---

## 8. Datenschutz

ThermalAtlas ist datenschutzfreundlich und lokal ausgerichtet:

- keine Benutzerkonten
- keine Telemetrie
- keine Analyse-Dienste
- keine Cloud-Synchronisation
- keine Werbe-SDKs
- keine Speicherung von Temperaturwerten über den unten beschriebenen begrenzten lokalen Verlauf hinaus
- keine Netzwerkfunktion für die Temperaturanzeige
- keine Drittanbieter-Abhängigkeiten

Lokal gespeichert werden das gewählte Theme, das Scan-Refresh-Intervall, die sichtbaren Temperaturgruppen, der Menüleistenmodus, die Fenstergröße, die Auswahl für Mini Display, die Auswahl für „Immer im Vordergrund“, die Sprachwahl und die Warnschwellen. Updateintervalle, Prüfzeitpunkte und bereits gemeldete Release-Tags werden ebenfalls lokal gespeichert. Optionale Updateprüfungen kontaktieren GitHub ohne Sensor- oder Gerätedaten; GitHub erhält die üblichen Verbindungsinformationen einschließlich deiner IP-Adresse. Zusätzlich bewahrt ThermalAtlas höchstens 24 Stunden lokale, minutenweise gemittelte Temperaturverläufe auf. Lüfter-Minutenmittelwerte werden getrennt vom Temperaturverlauf lokal für höchstens 24 Stunden gespeichert. CPU-/GPU-Last, CPU-/GPU-/ANE-Leistung, ANE-Speicheranforderungen, RAM-Belegung, Stromquelle oder Akku und Energiesparmodus werden nur angezeigt und nicht gespeichert. Es gibt keine Konten, Telemetrie, Analyse-Dienste oder Cloud-Synchronisierung. Weitere Details stehen im [Datenschutzbericht](PRIVACY.de.md) und in der [Sicherheitsprüfung](SECURITY.md).

---

## 9. Ressourcenverbrauch

ThermalAtlas ist architektonisch kompakt aufgebaut: eine Menüleisten-App, ein Sensor-Snapshot im gewählten Intervall und rein lesende Sensorzugriffe. Eine öffentliche Aussage wie **„extrem niedrige CPU-/GPU-Nutzung“** wird in diesem Handbuch bewusst nicht behauptet, solange dafür kein reproduzierbarer Laufzeittest mit gemessenen Werten vorliegt.

---

## 10. Voraussetzungen und Projektstatus

- macOS 14 oder neuer
- Apple Silicon
- Für eigene Builds: Xcode Command Line Tools mit Swift und `actool`

ThermalAtlas v1.3.0 ist die aktuelle stabile Veröffentlichung. Künftige stabile Versionen und Vorabversionen werden über [GitHub Releases](https://github.com/Schrotty74/ThermalAtlas/releases) veröffentlicht.

---

## 11. Weitere Informationen

- [ThermalAtlas Startseite](README.de.md)
- [Releases und Downloads](https://github.com/Schrotty74/ThermalAtlas/releases)
- [Lasttest-Skripte (v1.3.0)](https://github.com/Schrotty74/ThermalAtlas/tree/v1.3.0/LoadTests)
- [Datenschutzbericht](PRIVACY.de.md)
- [Sicherheitsprüfung](SECURITY.md)
- [Quellcode](https://github.com/Schrotty74/ThermalAtlas)
- [English User Manual](MANUAL.md)
