import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1538: language and script of the attorney's offices in Zapadnohercegovački kanton: Croatian and the Latin script (Zakon o pravobraniteljstvu čl. 6) vs Bosnian, Croatian and Serbian, Latin and Cyrillic are official (Ustav Federacije BiH čl. I.6 st. 1)

Formalized in MH-1065.

Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj (Narodne novine ŽZH 13/07, 17/11, 21/17, 20/19):
* čl. 6: 'U pravobraniteljstvu je u uporabi hrvatski jezik i pismo latinica.'
* čl. 8: the offices are 'Županijsko pravobraniteljstvo' and 'Gradsko odnosno općinsko pravobraniteljstvo'.

Ustav Federacije Bosne i Hercegovine, čl. I.6 st. 1: 'Službeni jezici Federacije Bosne i Hercegovine su: bosanski jezik,
hrvatski jezik i srpski jezik. Službena pisma su latinica i ćirilica.'

Modelling choices.
* Situation: an official document an attorney's office of the canton draws up. Conduct: its language and script.
* **Reading of čl. 6.** It names one language and one script as those in use in the office, with no exception, so a document in
  another language or script is outside it. Read as naming only the usual working language it excludes nothing
  (`no_collision_if_not_exclusive`).
* **Reading of čl. I.6 st. 1.** The kind is a permission conflict, as in BIH-1140: the article does not oblige an office to use each
  language, but an official language and script is one in which a public body in the Federation may act. The article speaks of the
  languages 'Federacije Bosne i Hercegovine', not of the federal authorities; a canton acts 'u skladu sa ovim ustavom' (čl. V.1 a).
* St. 2 ('Ostali jezici …') is not used: all the languages here are official.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`). That the Constitution is higher names the norm to
  apply; it does not remove the defect.
-/

namespace BihLaw.Findings.Bih1538

inductive Language where
  | croatian
  | bosnian
  | serbian
  | other
  deriving Repr, DecidableEq

inductive Script where
  | latin
  | cyrillic
  deriving Repr, DecidableEq

/-- The offices of čl. 8. -/
inductive Office where
  | cantonal
  | cityOrMunicipal
  deriving Repr, DecidableEq

/-- An official document drawn up in an attorney's office of the canton. -/
structure Document where
  office : Office
  deriving Repr

/-- The language and script it is written in. -/
structure Form where
  language : Language
  script : Script
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19",
    article := "čl. 6" }

/-- čl. 6: 'U pravobraniteljstvu je u uporabi hrvatski jezik i pismo latinica.' Conditions encoded: every attorney's office of
čl. 8. Compliant: Croatian, in the Latin script. -/
def officeLanguage : Norm Document Form :=
  { source := cantonSource
    enacted := 20071013
    scope := fun _ => True
    deontic := .duty fun _ f => f.language = .croatian ∧ f.script = .latin }

/-- Ustav FBiH čl. I.6 st. 1 (quoted above). Conditions encoded: none beyond the situation type, a public body in the Federation.
Allowed: any of the three official languages, in either official script. -/
def officialLanguages : Norm Document Form :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution,
        act := "Ustav Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
        article := "čl. I.6 st. 1" }
    scope := fun _ => True
    deontic := .permission fun _ f => f.language ≠ .other }

/-- Witness: an opinion the municipal attorney of Široki Brijeg writes for a municipal body. -/
def witness : Document := { office := .cityOrMunicipal }

theorem office_applies (d : Document) : officeLanguage.applies d :=
  Norm.applies_of_no_exceptions rfl trivial

theorem official_applies (d : Document) : officialLanguages.applies d :=
  Norm.applies_of_no_exceptions rfl trivial

theorem unsettled : ¬ Settled officeLanguage officialLanguages ∧ ¬ Settled officialLanguages officeLanguage :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The opinion is written in Serbian and in Cyrillic: an official language and script of the Federation (čl. I.6 st. 1), but not
those in use in the attorney's office (čl. 6). -/
theorem conflict : GenuineConflict officeLanguage officialLanguages :=
  ⟨witness, ⟨office_applies _, official_applies _,
    ⟨{ language := .serbian, script := .cyrillic }, by decide, by decide⟩⟩, unsettled⟩

/-- The language alone: Bosnian in the Latin script, in any of the offices. -/
theorem conflict_language (d : Document) : GenuineConflictAt officeLanguage officialLanguages d :=
  ⟨⟨office_applies _, official_applies _,
    ⟨{ language := .bosnian, script := .latin }, fun h => Language.noConfusion h, fun h => Language.noConfusion h.1⟩⟩, unsettled⟩

/-- The script alone: Croatian in Cyrillic, in any of the offices. -/
theorem conflict_script (d : Document) : GenuineConflictAt officeLanguage officialLanguages d :=
  ⟨⟨office_applies _, official_applies _,
    ⟨{ language := .croatian, script := .cyrillic }, fun h => Language.noConfusion h, fun h => Script.noConfusion h.2⟩⟩, unsettled⟩

/-- Čl. 6 read as naming the usual working language without excluding another official one. -/
def usualLanguage : Norm Document Form :=
  { officeLanguage with deontic := .duty fun _ f => f.language ≠ .other }

/-- Control: on that reading nothing collides. The finding rests on čl. 6 being exclusive. -/
theorem no_collision_if_not_exclusive (d : Document) : ¬ Collide usualLanguage officialLanguages d := by
  intro ⟨_, _, _, hp, hn⟩
  exact hn hp

end BihLaw.Findings.Bih1538
