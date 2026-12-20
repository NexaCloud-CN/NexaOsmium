# NexaOsmium for HarmonyOS NEXT

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Français](README.fr.md) | **Deutsch** | [Español](README.es.md) | [Русский](README.ru.md) | [Português](README.pt.md)

**NexaOsmium** ist ein Community-Projekt von Drittanbietern für Osmium und zielt darauf ab, der beste Osmium-Client für HarmonyOS NEXT zu sein. Entwickelt mit **ArkTS** und **ArkUI**, verbindet es sich mit offiziellen Osmium-Konten und Signaling-Diensten. Die Anwendung selbst wird von **NexaCloud** betrieben und gepflegt, der Kernel wird von **Osmium Team** gepflegt, und das Projekt nimmt an der **SinoFlare NorthStar Initiative** teil.

- App-Name: **NexaOsmium**
- Client-Version: **1.1.0**
- Kernel-Version: **1.3.1.0**
- Protokollversion: **1.3.1.0**
- Offizielles GitHub: [github.com/NexaCloud-CN/NexaOsmium](https://github.com/NexaCloud-CN/NexaOsmium)
- Offizielle Website: keine
- Betrieb und Wartung: **NexaCloud** (Anwendung) · **Osmium Team** (Kernel)
- Feedback und Hilfe: **support@nexacloud.cn** oder [GitHub Issues](https://github.com/NexaCloud-CN/NexaOsmium/issues)
- Lizenz: **NexaOsmium Noncommercial License 1.0** (siehe [LICENSE](LICENSE))
- Projekt teilnehmend an der **SinoFlare NorthStar Initiative**

## Funktionen

- **Ersteinrichtung**: Sprachauswahl (kreisförmige Radio-Buttons im HarmonyOS-Stil mit Suche, 10 Sprachen) → Geräteformwahl (Smartphone, Tri-Fold, PC, faltbarer PC, Tablet). Die Auswahl wird gespeichert und kann in den Einstellungen geändert werden; beim Start werden weder Splash-Animation noch Willkommensseite angezeigt.
- **Anpassung an die Geräteform**: PC und faltbarer PC verwenden ein Windows-artiges Layout (Seitenleiste + Titelleiste); Tri-Fold, Tablet und Smartphone ordnen sich je nach Fensterbreite und Faltzustand adaptiv neu an.
- **Visuelles Design**: monochromer redaktioneller Ink-&-Paper-Stil — doppelte Themes in warmem Anthrazit `#111110` / warmem Papier `#F1EFE9`; keine hochgesättigten Akzentfarben; primäre Aktionen sind flache Ink-Inversions-Buttons (Elfenbein-Fläche mit dunkler Schrift im dunklen Theme, nahezu schwarze Fläche mit Papier-Schrift im hellen Theme), mit Hairline-Rahmen und engeren Radien (Buttons 10, Chips 6, Karten 12); nur gedämpfte semantische Farben für Statuspunkte und Fehlerhinweise; geometrisches „N“-Logo und vollständiges App-Icon-Set; alle Icons nutzen `SymbolGlyph` (`sys.symbol.*`, gemappt in `Icons.ets`).
- **Echte Kontoabläufe**: Anmeldung, Registrierung, E-Mail-Bestätigungscodes, Passwortzurücksetzung, Zwei-Faktor-Authentifizierung (2FA), Passkey-Anmeldung, Passkey-Verwaltung und CAPTCHA-Herausforderungen, alle über offizielle Osmium-APIs.
- **Drittanbieter-Verknüpfung und -Anmeldung**: Anmeldung mit Google / QQ / WeChat sowie Verknüpfen und Trennen von Drittanbieterkonten unter „Ich“; die Autorisierung erfolgt im Systembrowser und die App fragt das Ergebnis automatisch per Polling ab. Bindungsstatus und verfügbare Anbieter liefert der Server live.
- **Echtes Streaming**: WSS-Signaling, UDP-Transport, AES-256-GCM-verschlüsselte Medien und native Videodekodierung; Geräteerkennung, Kopplung, Verbindungsverlauf und Schnellstart nutzen echte offizielle Daten. Die Sitzung bietet ein Kontrollzentrum (Qualitätsprofile, Audio-Weiterleitung, Trennen) und eine untere Symbolleiste (Touch-Steuerung, Tastatur, Keyframe-Aktualisierung anfordern, Steuerung, Trennen).
- **App-Sperre**: standardmäßig aus, in den Einstellungen aktivierbar. Die 4-stellige PIN wird nur auf dem Gerät gespeichert und nie hochgeladen. Schlüssel werden mit PBKDF2-SHA256 (100.000 Iterationen) und zufälligem Salt abgeleitet, inklusive Fehlversuchslimit, Abkling-Sperre und automatischer Aktualisierung alter Hashes.
- **Stift-Druckerkennung**: „Einstellungen → Steuerung & Eingabe → Stiftdruck“ bietet eine Testfläche auf Basis nativer HarmonyOS-Touch-Events. Sie zeigt Eingabequelle (Stift / Finger / Maus / sonstiges), normalisierten Druck und Spitzenwert, Rohdruck, Neigung und Koordinaten in Echtzeit an; die Strichstärke passt sich dem Druck an. Der tatsächliche Druck hängt vom Gerät und einem kompatiblen Stift ab; das Osmium-Streaming-Protokoll definiert noch kein Druckfeld.
- **QR-Scan**: Kamera-Vorschau und Galerie-Erkennung mit HarmonyOS Scan Kit sowie manuelle Eingabe des Gerätecodes.
- **Mehrsprachig**: 简体中文, 繁體中文, English, 日本語, 한국어, Français, Deutsch, Español, Русский, Português — die Umschaltung wirkt sofort.

## Versionsinformationen

| Komponente | Version |
| --- | --- |
| NexaOsmium | 1.1.0 |
| Osmium-Kernel | 1.3.1.0 |
| Protokollversion | 1.3.1.0 |
| Lizenz | NexaOsmium Noncommercial License 1.0 |

## Änderungsprotokoll

### 1.1.0

1. Umbenennung in NexaOsmium mit neuem Logo, App-Namen, Splash und Anmeldeseite.
2. Neuaufbau der UI aller Seiten und Vereinheitlichung der hellen / dunklen Designsprache.
3. Ersteinrichtung hinzugefügt: globale Sprachauswahl → Geräteformwahl.
4. Layouts an die Geräteform angepasst; PC-Form nutzt Windows-artige Seitenleiste und Titelleiste.
5. App-Sperre überarbeitet und Sicherheit erhöht (PBKDF2-SHA256, Fehlversuchslimit und Abkling-Sperre).
6. Registrierung, Passwortzurücksetzung, 2FA und Passkey-Abläufe aus der GitHub-Android-Version portiert (echte APIs).
7. Verknüpfung von Drittanbieterkonten und Drittanbieter-Anmeldung hinzugefügt (Google / QQ / WeChat, echte OAuth-Abläufe).
8. Komponenten im HarmonyOS-Design-Stil: Systemsteuerelemente, Hairline-Trenner, flache vollbreite untere Tab-Leiste, vereinheitlichte helle / dunkle Themes und Unterseiten.
9. Projektinformationen und mehrsprachige Texte aktualisiert.
10. Überlappung der unteren Navigation behoben: sichere Höhe für den System-Gestenbereich und unterer Abstand für alle vier Tabs; die Navigationsleiste bleibt stets sichtbar und verdeckt keine Inhalte.
11. Reines Schwarz / reines Weiß als monochrome Optik: dunkle `#000000`- und helle `#FFFFFF`-Fläche, neutrale graue Karten und Hairline-Trenner, ein einziger Kobalt-Akzent nur für Buttons, Schalter und Links; alle dekorativen Verläufe, Glows, Unschärfe-Blobs und farbigen Schatten entfernt; untere Navigation als flache vollbreite Tab-Leiste.
12. Die Registrierungsseite zeigt bei serverseitig geschlossener Registrierung einen klaren Hinweis und bietet die Google-Anmeldung an (der Server aktiviert derzeit nur Google OAuth; die E-Mail-Registrierungs-API meldet geschlossen).
13. Tabs lassen sich per horizontalem Wischen wechseln; die untere Navigation bleibt fix und synchronisiert den aktiven Zustand in Echtzeit; Inhalte weichen dem System-Gestenbereich automatisch aus.
14. Seite „Stiftdruck“ hinzugefügt (Einstellungen → Steuerung & Eingabe): erkennt die Stifteingabequelle über ArkUI-Touch-Events, zeigt Druckprozent, Spitzendruck, Rohdruck (0–65535), Neigung X/Y und Koordinaten in Echtzeit und passt die Strichstärke an den Druck an; Fingereingabe zeichnet normal und meldet, dass kein Stift erkannt wurde. Da das Osmium-Streaming-Protokoll kein Druckfeld enthält, wird der Druck derzeit nur lokal erfasst und angezeigt.
15. Visuelle und interaktive Neugestaltung: Splash-Animation und Willkommensseite entfernt; neues Designsystem in warmem Anthrazit / warmem Papier mit Glutorange, neues geometrisches „N“-Logo und neues Icon-Set; Geräteaktionsblatt („Mit Gerät verbinden“ als Hauptaktion + gruppierte Nebenaktionen), Seitenleiste und obere Leiste neu aufgebaut; Sitzungs-HUD, Kontrollzentrum, untere Symbolleiste, Tastatureingabeleiste sowie Verbindungs- / Fehler- / Trennbildschirme neu gestaltet; nicht implementierten Eintrag „Screenshot“ durch funktionierendes „Aktualisieren“ (erneute Keyframe-Anforderung an den Host) ersetzt; Platzhalter-Schalter für Mikrofon / Zwischenablage ohne Protokollimplementierung entfernt; Schalterakzente in den Einstellungen auf Glutorange vereinheitlicht; verbliebene hart codierte kühle Blautöne entfernt.
16. Dritte visuelle Neugestaltung „Ink & Paper“: Glutorange und andere hochgesättigte Akzente sowie Verläufe vollständig entfernt; Oberfläche als monochromes redaktionelles Layout; primäre Aktionen einheitlich als flache Ink-Inversions-Buttons (linksbündiger Text + Pfeil am Ende; Elfenbein im dunklen Theme, nahezu Schwarz im hellen Theme); Karten und Sheets auf Radien von 10–12 mit Hairline-Rahmen gestrafft; Schalter, Slider, Segmentsteuerungen, Radio-Buttons, Schrittindikatoren und aktive Navigationszustände auf neutrales Ink umgestellt; Fehler- / Erfolgshinweise als neutrale Rahmenleisten mit gedämpften semantischen Icons; Einstellungen, Ich, Über, Anmeldung, Registrierung, Passwort vergessen, 2FA, Passkeys, App-Sperre, QR-Scan, Host, Stiftdruck und Nachrichtenzentrale monochrom umgestellt; GitHub-Links in „Über“ und im Hilfe-Eintrag auf `github.com/NexaCloud-CN/NexaOsmium` aktualisiert.
17. Lizenz- und Dokumentationsupdate: Wechsel von MIT zur **NexaOsmium Noncommercial License 1.0** (nichtkommerzielle Nutzung, Änderung und Weitergabe bei Erhalt der Hinweise erlaubt; Veröffentlichung oder Verbreitung über App-Stores, Marktplätze, Paketmanager, Software-Sharing-Websites oder ähnliche Kanäle ohne gesonderte schriftliche Genehmigung von NexaCloud verboten; bei Konflikten zwischen der Additional Restriction und anderen Bestimmungen geht die Additional Restriction vor). Mehrsprachiges README mit Englisch als Standard und 10 Sprachen hinzugefügt sowie Über-Seite und mehrsprachige Lizenztexte in der App aktualisiert.
18. Projektinformationen aktualisiert: offizielles Repository jetzt github.com/NexaCloud-CN/NexaOsmium; klargestellt, dass NexaOsmium ein Community-Projekt von Drittanbietern für Osmium mit dem Ziel ist, der beste Osmium-Client für HarmonyOS NEXT zu sein, dass die Anwendung von NexaCloud betrieben und gepflegt wird, der Kernel von Osmium Team gepflegt wird und das Projekt an der SinoFlare NorthStar Initiative teilnimmt; Eintrag zur offiziellen Website entfernt und einen Dialog „Hilfe & Feedback“ (E-Mail an support@nexacloud.cn oder GitHub Issues) hinzugefügt; Afdian-Unterstützungslink nur im README ergänzt (nicht in der App sichtbar); die Additional Restriction der Lizenz auf APK, HAP, IPA, APPX/MSIX und jedes andere Installationspaket sowie Software-Sharing-Websites ausgeweitet und klargestellt, dass eine Listung in App-Stores ohne Genehmigung von NexaCloud untersagt ist.

## Build-Umgebung

- HarmonyOS NEXT SDK 6.0.2 (API 22) oder neuer
- HarmonyOS-Kommandozeilen-Buildtools (hvigor)
- Node.js 18+

## Build

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

Das unsignierte Paket wird ausgegeben nach:

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

Signieren Sie das Paket vor der Installation auf einem Gerät mit Ihrem eigenen HarmonyOS-Signaturzertifikat und Profil.

## Projektstruktur

```text
AppScope/                     App-weite Konfiguration und Icon-Ressourcen
entry/src/main/ets/
  common/                     Theme, Icon-Mapping, i18n, responsives Layout
  components/                 Gemeinsame UI-Komponenten und Ersteinrichtung
  models/                     Datenmodelle für Konto, Gerät, Sitzung und API
  pages/                      Seiten (Start, Sitzung, Einstellungen, Über, Sprache, App-Sperre, ...)
  services/                   Osmium-API, Geräteidentität, Sitzungssteuerung und Host-Dienste
  services/proto/             Protokollimplementierung (Wire, Crypto, UDP, Signaling)
  views/                      Ansichten der Haupt-Tabs
entry/src/main/resources/     Icons und statische Ressourcen
docs/                         Protokoll- und Host-Dokumentation
```

## Sicherheit und Datenschutz

- Das Repository enthält keine Kontoanmeldedaten, Zugriffstoken, Geräteschlüssel, Hostnamen oder Gerätecodes.
- Anmeldezustand und Kopplungsschlüssel werden zur Laufzeit erzeugt und nur in der App-Sandbox (HarmonyOS Preferences) gespeichert.
- Die App-Sperr-PIN wird nur als gesalzener abgeleiteter Hash auf dem Gerät gespeichert und nie hochgeladen.
- Der Client verbindet sich ausschließlich mit offiziellen Osmium-Endpunkten und enthält keine Telemetrie oder Drittanbieter-Analyse.

## Entwicklung & Betrieb

- **NexaCloud** — Betrieb und Wartung der Anwendung — [github.com/NexaCloud-CN/NexaOsmium](https://github.com/NexaCloud-CN/NexaOsmium)
- **Osmium Team** — Kernel-Wartung
- Projekt teilnehmend an der **SinoFlare NorthStar Initiative**

## Hilfe & Feedback

- E-Mail: [support@nexacloud.cn](mailto:support@nexacloud.cn)
- GitHub Issues: [github.com/NexaCloud-CN/NexaOsmium/issues](https://github.com/NexaCloud-CN/NexaOsmium/issues)
- Projekt unterstützen: [Afdian — ifdian.net/a/singapore](https://ifdian.net/a/singapore) (nur im README, nicht in der App sichtbar)

## Lizenz

Lizenziert unter der **NexaOsmium Noncommercial License 1.0**. Der vollständige englische Lizenztext befindet sich in [LICENSE](LICENSE).

- Nichtkommerzielle Nutzung, Änderung und Weitergabe sind erlaubt, sofern Urheberrechts- und Lizenzhinweise erhalten bleiben.
- **Zusätzliche Beschränkung — Vertrieb über App-Stores, Marktplätze, Paketmanager und Software-Sharing-Websites**: Ungeachtet anderer Bestimmungen dieser Lizenz dürfen Sie die Software oder davon abgeleitete Werke in keiner Form — einschließlich, aber nicht beschränkt auf APK, HAP, IPA, APPX/MSIX oder jedes andere Installationspaket — über App-Stores, App-Marktplätze, Paketmanager, Software-Sharing-Websites, Download-Portale, Repositories oder ähnliche Vertriebskanäle veröffentlichen, verbreiten oder verfügbar machen. Diese Beschränkung umfasst unter anderem:
  - Huawei AppGallery
  - Google Play Store
  - Apple App Store
  - F-Droid
  - Amazon Appstore
  - Alle Drittanbieter-Hosting-Seiten für APK, HAP, IPA oder andere Pakete, Software-Sharing-Websites, Download-Portale, Repositories oder Marktplätze (einschließlich kostenloser und kostenpflichtiger Software-Sharing-Websites)
- Diese Beschränkung gilt unabhängig davon, ob die Verbreitung kostenlos oder kommerziell erfolgt. Jede Verbreitung über solche Kanäle bedarf einer gesonderten schriftlichen Genehmigung von NexaCloud (dem Rechteinhaber). Für diese zusätzliche Beschränkung ist NexaCloud der Rechteinhaber. Ohne Genehmigung von NexaCloud ist die Listung dieses Projekts in App-Stores untersagt.
- Vorrang: Bei Konflikten zwischen dieser zusätzlichen Beschränkung und anderen Bestimmungen dieser Lizenz geht diese zusätzliche Beschränkung vor.

## Haftungsausschluss

NexaOsmium ist ein Community-Client für das Osmium-Ökosystem. Verwenden Sie ihn nur für Geräte und Konten, die Sie besitzen oder für die Sie ausdrücklich autorisiert sind.
