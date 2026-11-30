# ThermalAtlas – Datenschutzfreundliche macOS-Menüleisten-Temperaturanzeige für Apple Silicon

[![Swift 6](https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&logoColor=white)](Package.swift)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](#voraussetzungen)
[![Lizenz GPL-3.0](https://img.shields.io/badge/Lizenz-GPL--3.0-3DA639?logo=gnu&logoColor=white)](LICENSE)
[![Release](https://img.shields.io/github/v/release/Schrotty74/ThermalAtlas?display_name=tag&include_prereleases&sort=semver&label=release)](https://github.com/Schrotty74/ThermalAtlas/releases)
[![Downloads](https://img.shields.io/github/downloads/Schrotty74/ThermalAtlas/total?label=downloads)](https://github.com/Schrotty74/ThermalAtlas/releases)
[![Datenschutz: lokale Sensordaten](https://img.shields.io/badge/Datenschutz-Lokale%20Sensoren-2EA043?logo=shield&logoColor=white)](PRIVACY.de.md)

<p align="center"><img src="Resources/IconSource/ThermalAtlas-LiquidGlass.png" width="180" alt="ThermalAtlas Liquid-Glass-Thermometer-Icon für die macOS-Menüleisten-App"></p>

[English](README.md) · **Deutsch**

📘 **[Benutzerhandbuch (PDF)](Documentation/ThermalAtlas-Handbuch-DE.pdf)** – Oberfläche, Buttons, Sensoren, Themes, Installation und Datenschutz ausführlich erklärt.

> [!IMPORTANT]
> **ThermalAtlas v1.3.0 ist die aktuelle stabile Veröffentlichung.** Der Branch `main` enthält den finalen Quellstand. Beta 1.2.0-beta.7 bleibt die neueste Beta im [`beta`-Branch](https://github.com/Schrotty74/ThermalAtlas/tree/beta).

## Überblick

ThermalAtlas ist eine schlanke, datenschutzfreundliche und lokale macOS-Menüleisten-App für Apple Silicon. Sie zeigt echte Sensorwerte für CPU, GPU, interne SSD und jede erkannte physische externe SSD, sobald macOS sie bereitstellt – ohne Telemetrie, Konten oder Hardwaresteuerung. Die Oberfläche startet auf Englisch und bietet Deutsch als optional wählbare Anzeigesprache.

Die App richtet sich an Menschen, die die thermische Auslastung ihres Macs ohne Hardwaresteuerung prüfen möchten: Sie aktualisiert sich standardmäßig alle zwei Sekunden, zeigt nicht verfügbare Messwerte klar statt sie zu schätzen und verändert niemals Lüfter, Energieoptionen oder Systemeinstellungen. Die Temperaturanzeige funktioniert offline und enthält keine Konten oder Telemetrie. Optionale Updateprüfungen kontaktieren GitHub.

Weder Administrator- noch Root-Rechte sind nötig. ThermalAtlas verfolgt einen rein lesenden Ansatz und liest ausschließlich von macOS bereitgestellte Sensordaten.

## Funktionen

- Zeigt verfügbare Temperaturen von CPU, GPU, interner SSD und physischen externen SSDs; fehlende Messwerte sind klar gekennzeichnet.
- Zeigt SMART-Status und verbleibende SSD-Gesundheit, wenn macOS diese Werte bereitstellt.
- Zeigt CPU-/GPU-Last, CPU-/GPU-/Neural-Engine-Leistung, ANE-Speicheranforderungen, Lüfterdrehzahlen, RAM-Nutzung, Stromquelle/Akku und Energiesparmodus im separaten Systemkontext. Die GPU-Last stammt aus der IOAccelerator-Geräteauslastung. Leistungs- und ANE-Speicheranforderungswerte sind auf macOS 27 mit getesteter M5-Max-Hardware verfügbar; andernfalls erscheinen sie als nicht verfügbar.
- Bietet lokale Temperatur- und Lüfterverläufe für 1, 3, 6, 12 oder 24 Stunden mit Min/Max/Ø und Punktwahl.
- Bietet optionale Temperaturwarnungen mit getrennten Schwellen für CPU, GPU, interne SSD und externe SSDs.
- Bietet Standard, Kompakt und eine verschiebbare Mini-Anzeige sowie wählbare Sensorgruppen und Menüleistenmodi.
- Öffnet lokale Systeminformationen mit Mac-Modell, Chip, Kernzahlen, RAM, Speicher, macOS-Version und thermischem Zustand.
- Prüft GitHub manuell oder täglich, wöchentlich oder monatlich auf neuere Final- und Beta-Versionen. Automatische Prüfungen sind zunächst aus.
- Enthält die Themes Adaptiv, Liquid Glass, Aurora und Ember sowie eine englische oder deutsche Oberfläche.
- Kopiert auf Wunsch aktuelle Messwerte oder einen Diagnosebericht und exportiert Temperaturverlauf plus aktuellen Snapshot als CSV.

Die vollständige [Funktionsübersicht](FEATURES.de.md) erklärt Sensor-Details, Tastatur- und VoiceOver-Bedienung, Fensteroptionen, Datenschutz und alle weiteren Funktionen.

Optionale Skripte für kontrollierte CPU-, GPU-, ANE- und kombinierte Last liegen in [LoadTests](LoadTests/README.de.md). Dort gibt es auch einen rechenintensiven Kombitest.

## Screenshots und Themes

Adaptiv verwendet ab Beta 1.2.0-beta.6 neutrale macOS-Flächen im Hell- und Dunkelmodus. Die Laufwerksnamen in den Bildern sind anonymisiert.

| Adaptiv – Hellmodus | Adaptiv – Dunkelmodus |
| --- | --- |
| <img src="Resources/Screenshots/classic-light.png?v=20261005-adaptive" width="330" alt="ThermalAtlas Adaptiv Hellmodus"> | <img src="Resources/Screenshots/classic.png?v=20261005-adaptive" width="330" alt="ThermalAtlas Adaptiv Dunkelmodus"> |

| Liquid Glass | Aurora |
| --- | --- |
| <img src="Resources/Screenshots/liquid-glass.png?v=20260823-monitoring" width="330" alt="ThermalAtlas-Liquid-Glass-macOS-Theme mit Temperaturkarten und separatem Systemkontext"> | <img src="Resources/Screenshots/aurora.png?v=20260823-monitoring" width="330" alt="ThermalAtlas-Aurora-macOS-Theme mit Temperaturkarten und separatem Systemkontext"> |
| Ember | Kompaktansicht |
| <img src="Resources/Screenshots/ember.png?v=20260823-monitoring" width="330" alt="ThermalAtlas-Ember-macOS-Theme mit Temperaturkarten und separatem Systemkontext"> | <img src="Resources/Screenshots/compact.png" width="260" alt="ThermalAtlas-Kompaktansicht mit Temperaturkarten und separatem Systemkontext"> |

## Voraussetzungen

- macOS 14 oder neuer
- Apple-Silicon-Mac

### Selbst aus dem Quellcode bauen

- Xcode Command Line Tools mit Swift und `actool`

## Download, Installation und Nutzung

Lade das stabile macOS-Paket über die [GitHub Releases](https://github.com/Schrotty74/ThermalAtlas/releases) herunter. Öffne das DMG und ziehe ThermalAtlas zur Installation auf den `Applications`-Alias.

Nach dem Öffnen der App zeigt das Thermometer in der macOS-Menüleiste die aktuellen Temperaturen an. Das Thermometer im App-Kopf öffnet lokale Systeminformationen: Mac-Modell, Chip, thermischer macOS-Zustand, CPU-/GPU-Kerne, Arbeitsspeicher, interner Speicher sowie macOS-Version und Buildnummer. Die App liest diese Werte gezielt lokal ab; Seriennummern und UUIDs werden nicht abgefragt. Über den Dreipunkt-Button im Footer stehen Themes, Scan Refresh, Anzeigeoptionen, Warnungen, Export, Immer im Vordergrund, Bei Anmeldung starten, App-Updates, die optionale deutsche Oberfläche, Handbücher, Links, Aktivitätsanzeige und Beenden bereit. Ein Klick auf eine Karte öffnet ihren lokalen Temperaturverlauf; das Info-Symbol zeigt die Sensor-Details mit CPU-/GPU-Hotspot und Anzahl gültiger Sensoren. Wenn ein Sensor, eine SSD oder ein externes Gehäuse keinen echten Temperaturwert bereitstellt, zeigt die App `Nicht verfügbar`.

### Gatekeeper-Bestätigung

Öffentliche Builds sind ad-hoc signiert und nicht mit einer Apple-Developer-Program-Signatur notarisiert. macOS Gatekeeper kann deshalb den ersten Start blockieren. Bestätige die App nur, wenn du sie aus dem offiziellen [ThermalAtlas-GitHub-Release](https://github.com/Schrotty74/ThermalAtlas/releases) geladen hast.

Wenn Gatekeeper ThermalAtlas auf einer aktuellen macOS-Version blockiert:

1. `ThermalAtlas.app` einmal normal zu öffnen versuchen, damit macOS den blockierten Start registriert.
2. **Systemeinstellungen → Datenschutz & Sicherheit** öffnen und zum Bereich **Sicherheit** scrollen.
3. Bei ThermalAtlas auf **Dennoch öffnen** klicken.
4. Die Warnung mit **Öffnen** bestätigen und bei Bedarf authentifizieren.

Die Option **Dennoch öffnen** wird nach einem blockierten Startversuch nur für begrenzte Zeit angezeigt. Dadurch wird nur für diese konkrete App eine Ausnahme angelegt; Gatekeeper wird nicht systemweit deaktiviert.

## Veröffentlichte Build-Kanäle

Jeder veröffentlichte Kanal hat eine eigene Bundle-Kennung, eigene `UserDefaults`, ein eigenes App-Bundle und einen eigenen Swift-Build-Cache.

| Kanal | Build-Befehl | Bundle-Kennung | Ausgabe |
| --- | --- | --- | --- |
| Beta | `./build_beta_app.sh` | `io.github.schrotty74.thermalatlas.beta` | `Build/Beta/ThermalAtlas Beta.app` |
| Final | `./build_final_app.sh` | `io.github.schrotty74.thermalatlas` | `Build/Final/ThermalAtlas.app` |

Veröffentlichte Builds werden lokal ad-hoc signiert. Ein Build veröffentlicht nichts.

## Datenschutz, Datenverarbeitung und Sicherheit

ThermalAtlas liest lokale Apple-Silicon-SMC-Temperaturen, lokale Laufwerksmetadaten, SMART-Temperaturen, CPU-/GPU-Last, CPU-/GPU-/ANE-Leistung, ANE-Speicheranforderungen, Lüfterdrehzahlen, belegten Arbeitsspeicher, Stromquelle/Akku und Energiesparmodus, sofern macOS die Werte bereitstellt. Die Systeminformationen lesen die angezeigten Werte und den thermischen Zustand gezielt lokal ab; Seriennummern und UUIDs werden nicht abgefragt. Lokal gespeichert werden Anzeigeneinstellungen einschließlich Mini-Anzeige und „Immer im Vordergrund“, Warnschwellen und lokale Temperatur-Minutenmittelwerte für höchstens 24 Stunden in `UserDefaults`; CPU-/GPU-Last, Leistung, ANE-Speicheranforderungen, RAM, Energiezustand und Systeminformationen werden nur angezeigt. Lüfter-Minutenmittelwerte werden ebenfalls lokal für höchstens 24 Stunden gespeichert. Die App enthält keine Telemetrie, Analyse-Dienste, Konten, Cloud-Synchronisation, Werbe-SDKs oder Drittanbieter-Abhängigkeiten.

Die optionale Funktion App-Updates prüft GitHub auf neuere Final- und Beta-Versionen. Jetzt prüfen startet sofort; automatische Prüfungen sind zunächst aus und können täglich, wöchentlich oder monatlich erfolgen. Dabei werden keine Sensor-, Laufwerks-, Geräte- oder installierten Versionsdaten gesendet. GitHub erhält die IP-Adresse der Verbindung. Gespeicherte Cookies oder Zugangsdaten werden nicht verwendet; Updates werden nicht automatisch heruntergeladen oder installiert. Updateintervalle, Prüfzeitpunkte und bereits gemeldete Release-Tags werden lokal gespeichert.

Ein Diagnosebericht oder CSV-Export entsteht nur nach einer ausdrücklichen Auswahl. Die optionalen Menüeinträge GitHub, Homepage und Handbücher öffnen die gewählte öffentliche Seite nur nach einem Klick im Standardbrowser.

Siehe [Datenschutzbericht](PRIVACY.de.md), [Privacy report](PRIVACY.md) und die [Sicherheitsprüfung](SECURITY.md).

## Hardware-Kompatibilität

Die CPU- und GPU-Erkennung ist auf M4 Max, M5 und M5 Pro auf echter Hardware bestätigt. Die weiteren M1- bis M5-Varianten und ihre Rohsensoren sind defensiv implementiert, müssen aber noch auf echter Hardware geprüft werden. Wenn macOS oder ein Gerät keinen verwendbaren Sensorwert bereitstellt, zeigt ThermalAtlas `Nicht verfügbar`, statt einen Wert zu schätzen.

## Projektstatus

ThermalAtlas v1.3.0 ist die aktuelle stabile Veröffentlichung. Künftige stabile Versionen und Vorabversionen werden über die [GitHub Releases](https://github.com/Schrotty74/ThermalAtlas/releases) veröffentlicht.

## Community

Fragen, Feedback und Diskussionen sind auf [Discord](https://discord.gg/Zy93AaYFaj) willkommen.

## Lizenz

ThermalAtlas steht unter der [GNU General Public License v3.0](LICENSE).

## Links

- [Benutzerhandbuch (PDF)](Documentation/ThermalAtlas-Handbuch-DE.pdf)
- [Funktionsübersicht](FEATURES.de.md)
- [Lasttest-Skripte](LoadTests/README.de.md)
- [Releases und Downloads](https://github.com/Schrotty74/ThermalAtlas/releases)
- [Changelog (English)](CHANGELOG.md)
- [Datenschutzbericht](PRIVACY.de.md)
- [Sicherheitsprüfung](SECURITY.md)
- [Quellcode](https://github.com/Schrotty74/ThermalAtlas)

## Entwicklung

```zsh
swift test -c debug
```

`Build/` und `.build/` werden absichtlich ignoriert.
