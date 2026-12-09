<p align="center">
  <img src="../.github/assets/icon.png" width="128" height="128" alt="KeyBrush">
</p>

<h1 align="center">KeyBrush</h1>

<p align="center">Sperre Tastatur, Maus und Trackpad deines Mac, während du sie reinigst.</p>

<p align="center"><a href="../README.md">English</a> · <a href="README.tr.md">Türkçe</a> · <b>Deutsch</b> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.pt-BR.md">Português (Brasil)</a></p>

<p align="center"><img src="../.github/assets/demo.gif" width="720" alt="KeyBrush-Sperrbildschirm auf einem MacBook"></p>

## Was es macht

- Sperrt die Tastatur (inklusive Kurzbefehle, Medien- und F-Tasten), Maus und Trackpad sowie die Touch Bar auf Macs, die eine haben.
- Zeigt einen Sperrbildschirm: durchscheinendes Blau oder ganz schwarz, damit Staub gut sichtbar ist.
- Entsperrt sich nach 15 Sekunden bis 5 Minuten von selbst. Eine Sperre endet immer von allein.
- Früher entsperren: Maustaste oder linke ⌘ + rechte ⌘ 3 Sekunden halten. Touch ID ist optional.
- Läuft in der Menüleiste und in einem kleinen Fenster. Kann bei der Anmeldung öffnen und sofort eine Reinigung starten.
- Verfügbar auf Englisch, Türkisch, Deutsch, Spanisch, Französisch und Portugiesisch (Brasilien).

## Voraussetzungen

- macOS 15.6 oder neuer, Mac mit Apple Silicon.
- Eine Berechtigung: **Bedienungshilfen** (macOS 15.6–26) oder **Gerätesteuerung und Datenzugriff** (macOS 27). Der erste Start führt dich durch.

## Installation

Lade die neueste Version von **[oemurlu.dev/keybrush](https://oemurlu.dev/keybrush/)** herunter, öffne das DMG und ziehe KeyBrush in den Ordner „Programme“. Die App ist von Apple signiert und notarisiert. Neue Versionen kommen direkt über die App.

Zum Selbstbauen öffne `KeyBrush.xcodeproj` in Xcode und starte das Schema **KeyBrush**.

## Datenschutz

KeyBrush nutzt seine Berechtigung nur, um während der Reinigung Tasten und Klicks zu stoppen. Es liest nicht, was du tippst, und sammelt keine Daten. Die einzige Netzwerkanfrage ist eine Update-Prüfung, einmal am Tag. Sie läuft nie während einer Sperre, sendet keine Informationen über deinen Mac und lässt sich in den Einstellungen ausschalten.

## Lizenz

MIT – siehe [LICENSE](../LICENSE). Erstellt von [@oemurlu](https://github.com/oemurlu).
