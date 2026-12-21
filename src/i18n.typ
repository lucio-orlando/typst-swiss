// Strings and date formatting for the supported languages.

#let strings = (
  de: (
    profile: "Profil",
    contents: "Inhalt",
    figures: "Abbildungen",
    tables: "Tabellen",
    appendix: "Anhang",
    bibliography: "Literatur",
    authors: "Autor:innen",
    institution: "Institution",
    date: "Datum",
    subject: "Betreff",
    page: "Seite",
    enclosures: "Beilagen",
    abstract: "Zusammenfassung",
    months: ("Januar", "Februar", "März", "April", "Mai", "Juni", "Juli",
      "August", "September", "Oktober", "November", "Dezember"),
  ),
  en: (
    profile: "Profile",
    contents: "Contents",
    figures: "Figures",
    tables: "Tables",
    appendix: "Appendix",
    bibliography: "References",
    authors: "Authors",
    institution: "Institution",
    date: "Date",
    subject: "Subject",
    page: "Page",
    enclosures: "Enclosures",
    abstract: "Abstract",
    months: ("January", "February", "March", "April", "May", "June", "July",
      "August", "September", "October", "November", "December"),
  ),
  fr: (
    profile: "Profil",
    contents: "Table des matières",
    figures: "Figures",
    tables: "Tableaux",
    appendix: "Annexe",
    bibliography: "Bibliographie",
    authors: "Auteur·e·s",
    institution: "Institution",
    date: "Date",
    subject: "Objet",
    page: "Page",
    enclosures: "Annexes",
    abstract: "Résumé",
    months: ("janvier", "février", "mars", "avril", "mai", "juin", "juillet",
      "août", "septembre", "octobre", "novembre", "décembre"),
  ),
)

/// Localised string for the document language (falls back to English).
#let str-for(t, key) = strings.at(t.lang, default: strings.en).at(key)

/// Format a date: datetime -> "21. Dezember 2026"; strings/content pass
/// through unchanged; auto -> today; none -> none.
#let format-date(t, d) = {
  if d == none { return none }
  if d == auto { d = datetime.today() }
  if type(d) != datetime { return d }
  let m = str-for(t, "months").at(d.month() - 1)
  if t.lang == "en" {
    [#d.day() #m #d.year()]
  } else if t.lang == "fr" {
    [#d.day() #m #d.year()]
  } else {
    [#d.day(). #m #d.year()]
  }
}
