# ThermalAtlas-Lasttests

Diese optionalen Skripte erzeugen kurze, kontrollierte Last auf CPU, GPU oder Neural Engine. So kannst du die Werte im Systemkontext und das Abkühlverhalten beobachten. Die Skripte ändern keine Lüfter-, Energie- oder sonstigen Systemeinstellungen. ThermalAtlas benötigt für diese Messwerte weder Administratorrechte noch einen Hilfsprozess.

## Skripte herunterladen

Lade das [Quellcode-ZIP für ThermalAtlas 1.3.0](https://github.com/Schrotty74/ThermalAtlas/archive/refs/tags/v1.3.0.zip) herunter und entpacke es. Lass den Ordner `LoadTests` samt versteckten Hilfsdateien zusammen und starte das gewünschte Skript aus diesem Ordner.

## Voraussetzungen

- Apple-Silicon-Mac mit laufendem ThermalAtlas
- Passende macOS- und Xcode-Command-Line-Tools für den jeweiligen Test
- Internetzugang beim ANE-Test: Er lädt Apples Core-ML-Modell MobileNetV2 herunter
- Neuere Xcode Command Line Tools für **Rechenlast**

## Test starten

Öffne die gewünschte `.command`-Datei im Finder und folge der Eingabeaufforderung im Terminal. Du kannst das Skript auch mit optionaler Dauer im Terminal starten:

```zsh
./CPU-Lasttest.command 60
./GPU-Lasttest.command 90s
./ANE-Lasttest.command 2m
./Kombilast-Test.command 120
./Rechenlast-Test.command 60
```

Die Dauer kann in Sekunden oder Minuten angegeben werden und liegt zwischen 1 und 600 Sekunden. Standard sind 60 Sekunden. Beim Kombitest werden zunächst alle drei Lastarten vorbereitet und danach gleichzeitig gestartet. Der Rechenlast-Test verwendet Matrix- und Tensorberechnungen für zusätzliche CPU-/GPU-Auslastung.

Der ANE-Test lädt Apples öffentliches MobileNetV2-Modell in einen temporären Ordner, kompiliert es mit `coremlcompiler`, führt Vorhersagen mit den Recheneinheiten CPU und Neural Engine aus und entfernt anschließend seine temporären Dateien. Der Download und die Kompilierung können etwas dauern. Beim Beenden oder Abbrechen stoppt das Skript seine Prozesse und entfernt temporäre Dateien.

## Messwerte verstehen

Die GPU-Last ist der von IOAccelerator gemeldete Wert „Device Utilization“ in Prozent. Ein anderes GPU-Monitorprogramm kann einen abweichenden Wert anzeigen. CPU-, GPU- und ANE-Leistung in Watt verwenden AppleT6050CLPC-Zähler; ANE-Speicheranforderungen stammen aus dem getrennten IOReport-Kanal PMP0 / DCS Floor / ANE-DCS-BW. Beide Werte sind unter macOS 27 verfügbar und wurden auf M5 Max geprüft. Nicht unterstützte Zähler, fehlende Werte und ungültige Messintervalle erscheinen als nicht verfügbar.

Der ANE-Speicherwert gibt den prozentualen Anteil des Messintervalls in Speicheranforderungsstufe F2 an. Er zeigt weder die ANE-Rechenlast noch die RAM-Belegung. Die Leistungswerte gelten für CPU-, GPU- und ANE-Bereiche; sie sind keine Messung des Gesamtverbrauchs des Macs.

Die Skripte erzeugen absichtlich Systemlast. Speichere deine Arbeit vorher und brich einen Test bei Bedarf mit Control-C ab.
