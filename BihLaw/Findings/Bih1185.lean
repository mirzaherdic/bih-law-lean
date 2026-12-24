import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1185 (rejected): script of kindergartens in Zapadnohercegovački kanton: educational work is done in the Latin script (Zakon o predškolskom odgoju i naobrazbi čl. 4) vs the language and culture of every constituent people are included in the preschool institution (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 10)

Formalized in MH-943. The two duties can be met together, so there is no conflict.

Zakon o predškolskom odgoju i naobrazbi (Narodne novine Županije Zapadnohercegovačke 7/98), čl. 4: 'U dječjim vrtićima
odgojno-obrazovni rad obavlja se na službenom jeziku i latiničnom pismu.'

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 10: 'Jezik i
kultura svih konstitutivnih naroda i svake nacionalne manjine koja živi u Bosni i Hercegovini poštivat će se i uključivati
u predškolsku ustanovu u skladu sa Ustavom Bosne i Hercegovine, …'.

Modelling choices.
* Čl. 10 names language and culture, not a script, and has them respected and included in the institution; it does not say
  that the work is carried out in each language, still less in each script. It covers every national minority too, so a
  duty to carry out the work in every such language and script cannot be meant.
* A kindergarten working in an official language and in Latin script that gives the songs, stories and customs of every
  people a place in its programme meets both. The cantonal law leaves room for it: programmes of 'kulturnog, vjerskog'
  content and of foreign languages (čl. 14 st. 1), the family's cultural needs (čl. 3 st. 2).
* The reading not taken (`Reading.script`): čl. 10 also asks for work in Cyrillic. On it the texts clash
  (`script_reading_collides`).
* Ustav Federacije BiH čl. I.6 st. 1 ('Službena pisma su latinica i ćirilica.'), which the candidate also cites, is a rule
  on the official scripts. It imposes nothing on a kindergarten, and st. 2, the only paragraph on instruction ('nastave'),
  speaks of languages and not of scripts. Whether the official standing of Cyrillic also allows its use in the work of a
  public kindergarten is not decided here; if it does, čl. 4 collides with that permission (`official_script_collides`).
-/

namespace BihLaw.Findings.Bih1185

/-- The script in which a kindergarten's educational work is done. -/
inductive Script where
  | latin
  | cyrillic
  | both
  deriving Repr, DecidableEq

/-- A kindergarten of Zapadnohercegovački kanton. -/
structure Kindergarten where
  /-- Parents ask that Serbian language and culture have a place in the work. -/
  parentsAskSerbian : Bool
  deriving Repr

/-- How the kindergarten does its educational work. -/
structure Work where
  inOfficialLanguage : Bool
  script : Script
  /-- The language and culture of every constituent people and national minority are respected and have a place in the
  programme (songs, stories, customs). -/
  includesAll : Bool
  deriving Repr

inductive Reading where
  /-- Čl. 10 asks for the language and culture, as it says. -/
  | languageAndCulture
  /-- Čl. 10 also asks for work in Cyrillic. -/
  | script
  deriving Repr, DecidableEq

/-- ZZH čl. 4. Conditions encoded: every kindergarten of the canton. Compliant: the work is done in an official language and
in the Latin script. -/
def cantonScript : Norm Kindergarten Work :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o predškolskom odgoju i naobrazbi",
        gazette := "Narodne novine Županije Zapadnohercegovačke 7/98",
        article := "čl. 4" }
    scope := fun _ => True
    deontic := .duty fun _ w => w.inOfficialLanguage = true ∧ w.script = .latin }

/-- Framework čl. 10. Conditions encoded: every preschool institution. Compliant: every people's language and culture is
included; on the reading `.script` the work is done in Cyrillic too. -/
def frameworkInclusion (r : Reading) : Norm Kindergarten Work :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07",
        article := "čl. 10" }
    scope := fun _ => True
    deontic := .duty fun _ w => w.includesAll = true ∧ (r = .script → w.script ≠ .latin) }

/-- Work in an official language and in Latin script that includes every people's language and culture honours both. -/
theorem no_collision (k : Kindergarten) : ¬ Collide cantonScript (frameworkInclusion .languageAndCulture) k :=
  fun ⟨_, _, h⟩ => h { inOfficialLanguage := true, script := .latin, includesAll := true }
    ⟨⟨rfl, rfl⟩, rfl, fun hr => Reading.noConfusion hr⟩

/-- The candidate's pair is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict cantonScript (frameworkInclusion .languageAndCulture) :=
  fun ⟨k, h⟩ => no_collision k h.1

/-- On the reading not taken, that čl. 10 asks for Cyrillic too, the texts clash. -/
theorem script_reading_collides (k : Kindergarten) : Collide cantonScript (frameworkInclusion .script) k :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => h2.2 rfl h1.2⟩

/-- Ustav Federacije BiH čl. I.6 st. 1 ('Službena pisma su latinica i ćirilica.') read, as the module does not, as allowing a
kindergarten to do its work in either script. -/
def constitutionScripts : Norm Kindergarten Work :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution,
        act := "Ustav Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
        article := "čl. I.6 st. 1" }
    scope := fun _ => True
    deontic := .permission fun _ w => w.inOfficialLanguage = true }

/-- On that reading the Latin-only rule of čl. 4 collides with the permission: work in Cyrillic. -/
theorem official_script_collides (k : Kindergarten) : Collide cantonScript constitutionScripts k :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    { inOfficialLanguage := true, script := .cyrillic, includesAll := true }, rfl, fun h => Script.noConfusion h.2⟩

end BihLaw.Findings.Bih1185
