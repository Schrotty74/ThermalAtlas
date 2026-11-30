import Foundation

/// The app language is deliberately independent from the macOS system locale.
/// English is the stable default; users can opt into German in the footer menu.
enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case english
    case german

    static let defaultLanguage: AppLanguage = .english

    var id: String { rawValue }

    var displayName: String {
        return switch self {
        case .english: "English"
        case .german: "Deutsch"
        }
    }

    var locale: Locale {
        Locale(identifier: self == .english ? "en_US" : "de_DE")
    }

    var appSubtitle: String {
        switch self {
        case .english: "Temperatures on this Mac"
        case .german: "Temperaturen dieses Macs"
        }
    }

    var themesMenuTitle: String { self == .english ? "Themes" : "Themes" }
    var refreshMenuTitle: String { "Scan Refresh" }
    var visibleSensorsMenuTitle: String { self == .english ? "Visible Temperatures" : "Sichtbare Temperaturen" }
    var menuBarDisplayMenuTitle: String { self == .english ? "Menu Bar Display" : "Menüleistenanzeige" }
    var temperatureAlertsMenuTitle: String { self == .english ? "Temperature Alerts" : "Temperaturwarnungen" }
    var alertsDisabledTitle: String { self == .english ? "Off" : "Aus" }
    var alertsEnabledTitle: String { self == .english ? "Enabled (after 1 minute)" : "Aktiv (nach 1 Minute)" }
    var alertThresholdTitle: String { self == .english ? "Warning Threshold" : "Warnschwelle" }
    var temperatureHistoryTitle: String { self == .english ? "Temperature History" : "Temperaturverlauf" }
    var systemContextTitle: String { self == .english ? "System Context" : "Systemkontext" }
    var cpuPowerTitle: String { self == .english ? "CPU Power" : "CPU-Leistung" }
    var gpuLoadTitle: String { self == .english ? "GPU Load" : "GPU-Last" }
    var gpuLoadHint: String {
        self == .english
            ? "Device utilization reported by the GPU driver. Readings can differ if another GPU monitor is running."
            : "Vom GPU-Treiber gemeldete Geräteauslastung. Ein weiterer GPU-Monitor kann den Messwert beeinflussen."
    }
    var gpuPowerTitle: String { self == .english ? "GPU Power" : "GPU-Leistung" }
    var neuralEnginePowerTitle: String { self == .english ? "ANE Power" : "ANE-Leistung" }
    var neuralEngineMemoryRequestTitle: String { self == .english ? "ANE Memory" : "ANE-Speicher" }
    var neuralEngineMemoryRequestHint: String {
        self == .english
            ? "Share of the sampling interval spent in ANE memory request state F2."
            : "Anteil des Messintervalls in der ANE-Speicheranforderungsstufe F2."
    }
    var systemContextHint: String { self == .english ? "This section shows CPU and GPU load, CPU, GPU and Neural Engine power, fan speeds, memory usage and power status on your Mac. Temperature readings are in the cards above." : "Dieser Bereich zeigt CPU- und GPU-Auslastung, Leistung von CPU, GPU und Neural Engine, Lüfterdrehzahlen, Speicher und Energiezustand deines Macs. Temperaturwerte stehen in den Karten darüber." }
    var cpuLoadTitle: String { self == .english ? "CPU Load" : "CPU-Last" }
    var fanHistoryTitle: String { self == .english ? "Fan History" : "Lüfterverlauf" }
    var minuteAveragesTitle: String { self == .english ? "Minute averages" : "Minutenmittelwerte" }
    var measurementAgeTitle: String { self == .english ? "Reading age" : "Messwertalter" }
    func measurementAge(since date: Date, now: Date = .now) -> String {
        let seconds = max(0, Int(now.timeIntervalSince(date)))
        let value = seconds < 60 ? "\(seconds) s" : seconds < 3600 ? "\(seconds / 60) min" : "\(seconds / 3600) h"
        return self == .english ? "\(value) old" : "\(value) alt"
    }
    var fanSpeedTitle: String { self == .english ? "Fan" : "Lüfter" }
    var memoryUsageTitle: String { self == .english ? "Memory" : "Arbeitsspeicher" }
    var memoryLoadTitle: String { self == .english ? "Memory status" : "RAM-Status" }
    var powerSourceTitle: String { self == .english ? "Power" : "Stromversorgung" }
    var powerAdapterTitle: String { self == .english ? "Power adapter" : "Netzteil" }
    var batteryTitle: String { self == .english ? "Battery" : "Akku" }
    var lowPowerModeTitle: String { self == .english ? "Low Power Mode" : "Energiesparmodus" }
    var enabledTitle: String { self == .english ? "On" : "Ein" }
    var disabledTitle: String { self == .english ? "Off" : "Aus" }
    var calculatingTitle: String { self == .english ? "Calculating…" : "Wird berechnet …" }
    var sensorDetailsTitle: String { self == .english ? "Sensor Details" : "Sensor-Details" }
    var systemInformationTitle: String { self == .english ? "System Information" : "Systeminformationen" }
    var systemInformationLoadingTitle: String { self == .english ? "Reading this Mac…" : "Dieser Mac wird gelesen …" }
    var macModelTitle: String { "Mac" }
    var cpuCoresTitle: String { self == .english ? "CPU Cores" : "CPU-Kerne" }
    var gpuCoresTitle: String { self == .english ? "GPU Cores" : "GPU-Kerne" }
    var memoryTitle: String { self == .english ? "Memory" : "Arbeitsspeicher" }
    var storageTitle: String { self == .english ? "Internal Storage" : "Interner Speicher" }
    var operatingSystemTitle: String { "macOS" }
    var thermalStateTitle: String { self == .english ? "Thermal State" : "Thermischer Zustand" }
    func thermalStateDescription(_ state: ProcessInfo.ThermalState) -> String {
        switch (state, self) {
        case (.nominal, .english): "Normal"
        case (.nominal, .german): "Normal"
        case (.fair, .english): "Elevated"
        case (.fair, .german): "Erhöht"
        case (.serious, .english): "High"
        case (.serious, .german): "Hoch"
        case (.critical, .english): "Critical"
        case (.critical, .german): "Kritisch"
        @unknown default: notAvailable
        }
    }
    var systemInformationButtonLabel: String { self == .english ? "Show system information" : "Systeminformationen anzeigen" }
    var closeTitle: String { self == .english ? "Close" : "Schließen" }
    var sourceTitle: String { self == .english ? "Source" : "Quelle" }
    var chipTitle: String { "Chip" }
    var lastValidValueTitle: String { self == .english ? "Last valid value" : "Letzter gültiger Wert" }
    var lastValidTimeTitle: String { self == .english ? "Last valid time" : "Zeitpunkt des letzten gültigen Werts" }
    var averageTemperatureTitle: String { self == .english ? "Average" : "Durchschnitt" }
    var hotspotTemperatureTitle: String { "Hotspot" }
    var validSensorCountTitle: String { self == .english ? "Valid sensors" : "Gültige Sensoren" }
    var copiedReadingsTitle: String { self == .english ? "Copy Current Readings" : "Aktuelle Messwerte kopieren" }
    var exportCSVTitle: String { self == .english ? "Export CSV…" : "CSV exportieren…" }
    var copyDiagnosticReportTitle: String { self == .english ? "Copy Diagnostic Report" : "Diagnosebericht kopieren" }
    var exportMenuTitle: String { self == .english ? "Export" : "Export" }
    var csvSaveErrorTitle: String { self == .english ? "CSV could not be saved" : "CSV konnte nicht gespeichert werden" }
    var csvSaveErrorMessage: String { self == .english ? "Check the destination and try saving again." : "Prüfe den Speicherort und versuche es erneut." }
    var retryTitle: String { self == .english ? "Try Again…" : "Erneut versuchen…" }
    var chartTimeTitle: String { self == .english ? "Time" : "Uhrzeit" }
    var chartSegmentTitle: String { self == .english ? "Segment" : "Abschnitt" }
    var chartSelectedTimeTitle: String { self == .english ? "Selected time" : "Gewählte Uhrzeit" }
    var chartPointNavigationHint: String { self == .english ? "Use the left and right arrow keys to select a minute. Escape clears the selection." : "Mit den Pfeiltasten links und rechts eine Minute auswählen. Escape hebt die Auswahl auf." }
    var chartPreviousPointTitle: String { self == .english ? "Previous minute" : "Vorherige Minute" }
    var chartNextPointTitle: String { self == .english ? "Next minute" : "Nächste Minute" }
    var collectingHistoryTitle: String { self == .english ? "Collecting local history…" : "Lokaler Verlauf wird gesammelt …" }
    var historyHint: String { self == .english ? "Tap the card again to close" : "Karte erneut anklicken zum Schließen" }
    var sensorHistoryAccessibilityHint: String {
        self == .english
            ? "Activates or closes the temperature history"
            : "Öffnet oder schließt den Temperaturverlauf"
    }
    var sensorHistoryShownAccessibilityValue: String { self == .english ? "History shown" : "Verlauf angezeigt" }
    var sensorHistoryHiddenAccessibilityValue: String { self == .english ? "History hidden" : "Verlauf ausgeblendet" }
    var windowSizeMenuTitle: String { self == .english ? "Window Size" : "Fenstergröße" }
    var standardWindowSizeTitle: String { self == .english ? "Standard" : "Standard" }
    var compactWindowSizeTitle: String { self == .english ? "Compact (about 40% smaller)" : "Kompakt (ca. 40 % kleiner)" }
    var miniDisplayTitle: String { self == .english ? "Mini Display" : "Mini-Anzeige" }
    var alwaysOnTopTitle: String { self == .english ? "Always on Top" : "Immer im Vordergrund" }
    var languageMenuTitle: String { self == .english ? "Language" : "Sprache" }
    var startAtLoginMenuTitle: String { self == .english ? "Start at Login" : "Bei Anmeldung starten" }
    var startAtLoginEnabledTitle: String { self == .english ? "Enabled" : "Aktiv" }
    var startAtLoginDisabledTitle: String { self == .english ? "Disabled" : "Deaktiviert" }
    var manualsMenuTitle: String { self == .english ? "Manuals" : "Handbücher" }
    var englishManualTitle: String { "English Manual" }
    var germanManualTitle: String { "Deutsches Handbuch" }
    var updatedPrefix: String { self == .english ? "Updated" : "Akt." }
    var activityMonitorTitle: String { self == .english ? "Open Activity Monitor" : "Aktivitätsanzeige öffnen" }
    var quitTitle: String { self == .english ? "Quit ThermalAtlas" : "ThermalAtlas beenden" }
    var footerMenuAccessibilityLabel: String { self == .english ? "ThermalAtlas menu" : "ThermalAtlas-Menü" }
    var footerMenuHelp: String { self == .english ? "Themes, size, Scan Refresh, language and app actions" : "Themes, Größe, Scan Refresh, Sprache und App-Aktionen" }
    var healthPrefix: String { self == .english ? "Health" : "Gesundheit" }
    var lastRealGPUValue: String { self == .english ? "Last real GPU reading" : "Letzter echter GPU-Wert" }
    var averageCPUSensors: String { self == .english ? "Average CPU sensors" : "Mittelwert CPU-Sensoren" }
    var averageGPUSensors: String { self == .english ? "Average GPU sensors" : "Mittelwert GPU-Sensoren" }
    var notAvailable: String { self == .english ? "Not available" : "Nicht verfügbar" }

    func sensorCountDescription(_ count: Int) -> String {
        self == .english ? "\(count) sensors" : "\(count) Sensoren"
    }

    func cpuCoreDescription(total: Int?, performance: Int?, efficiency: Int?) -> String {
        guard let total else { return notAvailable }
        guard let performance, let efficiency else { return self == .english ? "\(total) cores" : "\(total) Kerne" }
        return self == .english ? "\(total) cores (\(performance) performance, \(efficiency) efficiency)" : "\(total) Kerne (\(performance) Performance, \(efficiency) Effizienz)"
    }

    func gpuCoreDescription(_ count: Int?) -> String {
        guard let count else { return notAvailable }
        return self == .english ? "\(count) cores" : "\(count) Kerne"
    }

    func highestTemperatureAccessibilityLabel(_ temperature: Int?) -> String {
        guard let temperature else { return "ThermalAtlas" }
        return switch self {
        case .english: "Highest temperature \(temperature) degrees Celsius"
        case .german: "Höchste Temperatur \(temperature) Grad Celsius"
        }
    }
}

enum SensorAvailabilityReason: Sendable {
    case checking
    case cpuSensorUnavailable
    case gpuSensorUnavailable
    case noMatchingDrive
    case smartTemperatureUnavailable

    func localized(for language: AppLanguage) -> String {
        switch (self, language) {
        case (.checking, .english): "Checking"
        case (.checking, .german): "Wird geprüft"
        case (.cpuSensorUnavailable, .english): "No readable CPU temperature sensor"
        case (.cpuSensorUnavailable, .german): "Kein lesbarer CPU-Temperatursensor"
        case (.gpuSensorUnavailable, .english): "No readable GPU temperature sensor"
        case (.gpuSensorUnavailable, .german): "Kein lesbarer GPU-Temperatursensor"
        case (.noMatchingDrive, .english): "No matching drive detected"
        case (.noMatchingDrive, .german): "Kein passendes Laufwerk erkannt"
        case (.smartTemperatureUnavailable, .english): "SMART temperature is not available"
        case (.smartTemperatureUnavailable, .german): "SMART-Temperatur wird nicht bereitgestellt"
        }
    }
}

enum SMARTStatus: Sendable, Equatable {
    case verified
    case failing
    case unsupported
    case unavailable
    case reported(String)

    func localized(for language: AppLanguage) -> String {
        switch (self, language) {
        case (.verified, .english): "SMART: Verified"
        case (.verified, .german): "SMART: Verifiziert"
        case (.failing, .english): "SMART: Failing"
        case (.failing, .german): "SMART: Fehler"
        case (.unsupported, .english): "SMART: Not supported"
        case (.unsupported, .german): "SMART: Nicht unterstützt"
        case (.unavailable, .english): "SMART: Not available"
        case (.unavailable, .german): "SMART: Nicht verfügbar"
        case let (.reported(value), _): "SMART: \(value)"
        }
    }
}
