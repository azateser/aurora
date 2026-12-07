pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    property string language: "auto"

    readonly property string systemLanguage: {
        const locale = Quickshell.env("LC_ALL")
                    || Quickshell.env("LC_MESSAGES")
                    || Quickshell.env("LANG")
                    || Qt.locale().name
        return locale.split(/[_.-]/)[0].toLowerCase()
    }

    readonly property var supportedLanguages: ["en", "it", "fr", "de", "es", "tr"]

    readonly property string effectiveLanguage: {
        const selected = language === "auto" ? systemLanguage : language
        return supportedLanguages.includes(selected) ? selected : "en"
    }

    readonly property FileView englishFile: FileView {
        path: Qt.resolvedUrl("translations/en.json")
        blockLoading: true
    }

    readonly property FileView languageFile: FileView {
        path: Qt.resolvedUrl("translations/" + root.effectiveLanguage + ".json")
        blockAllReads: true
    }

    readonly property var fallbackDictionary: parseDictionary(englishFile.text())
    readonly property var dictionary: parseDictionary(languageFile.text())

    function parseDictionary(content) {
        try {
            return JSON.parse(content) || {}
        } catch (error) {
            console.warn("I18n: " + error)
            return {}
        }
    }

    function tr(key) {
        const translated = dictionary[key]
        if (typeof translated === "string") return translated
        const fallback = fallbackDictionary[key]
        if (typeof fallback === "string") return fallback
        return key
    }
}
