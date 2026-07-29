---
name: konzeptentwicklung
description: >
  Entwickelt Konzepte, Angebote und Pitches weiter, indem der Entwurf gegen
  recherchierte Quellen geprüft und danach entlang der Lücken ausgearbeitet
  wird. Zwei Modi: Prüfen deckt Widersprüche, unbelegte Behauptungen und
  ungenutztes Material auf. Ausarbeiten formuliert erst nach Freigabe aus und
  reichert mit belegtem Material an. Nutze diesen Skill immer, wenn ein
  Konzept, Angebot, Pitch, Briefing oder eine Strategie erstellt, geprüft oder
  verfeinert wird, wenn jemand "arbeite das Konzept aus", "was fehlt noch",
  "prüf das gegen die Webseite", "stimmt das so", "Grobkonzept" oder
  "Lücken" sagt, und auch dann, wenn nur eine URL zusammen mit
  stichpunktartigen Ideen geschickt wird. Greift ebenfalls, wenn noch keine
  Quellen vorliegen. In diesem Fall zuerst den Skill site2vault verwenden und
  danach hier weitermachen.
compatibility: >
  Erwartet einen Quellenordner nach site2vault-Struktur. Der Konzeptentwurf
  kann in beliebiger Form vorliegen.
---

# Konzeptentwicklung

Aus einem Entwurf plus recherchierten Quellen ein belastbares Konzept machen, ohne Behauptungen zu erfinden.

## Sprache

Deliverables auf Deutsch, es sei denn der User schreibt in einer anderen Sprache oder verlangt ausdrücklich etwas anderes. Feldnamen im Frontmatter und Dateinamen bleiben unverändert.

## Grundregeln

1. **Erst prüfen, dann schreiben.** Vor jeder Ausformulierung steht der Abgleich. Ohne Freigabe wird nicht ausgearbeitet.
2. **Quellenpflicht.** Jede Aussage über das Unternehmen, den Markt oder das Angebot verweist auf `pages/<datei>.md`. Was dort nicht steht, wird als Annahme gekennzeichnet.
3. **Angaben des Users schlagen den Quellentext.** Was der User im Entwurf, in einer Notiz oder im Chat sagt, wiegt mehr als jeder Absatz aus den Quellen. Widersprüche werden gemeldet, nicht stillschweigend zugunsten der Quelle entschieden.
4. **Tonalität aus dem Entwurf, nicht aus den Quellen.** Formulierungen der Quellen werden paraphrasiert, nicht übernommen.

## Eingaben

### Konzeptentwurf: freie Form

Der Entwurf kann alles sein: eine Markdown-Datei, ein Chatabsatz, eine Stichpunktliste, eine weitergeleitete Mail, ein halbfertiges Angebot. Keine Formatvorgabe, keine Pflichtdatei. Fehlt der Entwurf ganz, danach fragen statt selbst einen zu erfinden.

### Quellen: feste Struktur

```
projekt-xy/
  01_quellen.md       Seitenindex, optional mit Spalte Einordnung
  pages/*.md          Seiten mit Frontmatter (url, title, nav_path, crawled, relevanz, notiz)
```

Fehlt `pages/`, zuerst den Skill **site2vault** verwenden und danach hierher zurückkehren. Ist `crawled` älter als vier Wochen, fragen, ob aktualisiert werden soll. Eine Briefingdatei ist willkommen, aber nicht Voraussetzung.

## Modus wählen

Aus der Anfrage ableiten und im ersten Satz benennen, in welchem Modus gearbeitet wird:

| Signal | Modus |
| --- | --- |
| "prüf das", "stimmt das", "was fehlt", "Lücken", frischer Entwurf | Prüfen |
| "arbeite aus", "formuliere", "mach einen Text draus", Abgleich liegt vor | Ausarbeiten |
| unklar | Prüfen. Ausarbeiten am Ende anbieten |

Wer direkt Ausarbeiten verlangt, bekommt es, aber mit einem kurzen Abgleich vorab und markierten offenen Punkten im Text.

## Modus 1: Prüfen und validieren

Das ist der eigentliche Wert dieses Skills.

### Schritt 1.1: Entwurf in Behauptungen zerlegen

Den freien Entwurf in eine numerierte Liste prüfbarer Aussagen übersetzen. Nur Aussagen aufnehmen, die belegbar oder widerlegbar sind. Zielsetzungen und Geschmacksfragen ausdrücklich als nicht prüfbar aussortieren.

```markdown
B1  Positionierung im Premiumsegment
B2  Zielgruppe: Handwerksbetriebe mit 10 bis 50 Mitarbeitern
B3  Alleinstellung: Reaktionszeit unter 24 Stunden
```

Bei umfangreichen Entwürfen diese Liste kurz zeigen, bevor geprüft wird. So lässt sich früh korrigieren, was falsch gelesen wurde.

### Schritt 1.2: Sparsam lesen

`01_quellen.md` vollständig lesen. Danach nur die Seiten öffnen, die laut Einordnung oder `relevanz` zählen. Für Querschnittsfragen suchen statt lesen:

```powershell
Select-String -Path .\projekt-xy\pages\*.md -Pattern "Zielgruppe|Positionierung|Referenzen"
```

### Schritt 1.3: Abgleich liefern

Vier Kategorien, jede Zeile mit Behauptungsnummer und Dateiverweis:

- **Belegt**: Die Quellen stützen die Behauptung
- **Widerspruch**: Entwurf sagt X, Quelle sagt Y. Immer beide Fassungen zitieren
- **Nicht belegbar**: Die Quellen schweigen dazu, plus eine konkrete Rückfrage an den User
- **Ungenutzt**: starkes Material in den Quellen, das im Entwurf fehlt

Diesen Abgleich zeigen und Rückmeldung abwarten. Nicht vorauseilend ausformulieren.

## Modus 2: Ausarbeiten und anreichern

Erst nach Freigabe.

### Schritt 2.1: Struktur übernehmen

Reihenfolge und Gliederung des Entwurfs übernehmen, nicht neu erfinden. Liegen nur lose Stichpunkte vor, einmal nach dem Zielformat fragen: Angebot, Pitchdeck, internes Konzeptpapier, Mail. Danach ohne weitere Rückfragen durchschreiben.

### Schritt 2.2: Anreichern

Material aus der Kategorie Ungenutzt an der passenden Stelle einbauen, mit Quellenverweis. Nichts hinzufügen, was in keiner Quelle und in keiner Angabe des Users steht.

### Schritt 2.3: Offene Punkte sichtbar lassen

Nicht Belegtes wird markiert, nicht glattgeschrieben:

```markdown
> **Offen:** Zielgruppe Handwerk taucht in den Quellen nicht auf. Bestätigung nötig, sonst streichen.
```

### Schritt 2.4: Gegenlesen

Vor Übergabe jede Sachaussage im Entwurf gegen die Quellen prüfen. Alles, was nicht belegt und nicht als Annahme markiert ist, wird entfernt oder markiert.

## Typische Fehler

- ein flüssiges Konzept liefern, das an drei Stellen erfindet, was das Unternehmen angeblich tut
- die Tonalität der Quellen imitieren, obwohl der Kunde genau davon weg will
- alle 40 Seiten lesen statt der 8 relevanten
- den Abgleich überspringen, weil das Material vollständig wirkt
- dem freien Entwurf eine eigene Gliederung überbügeln
