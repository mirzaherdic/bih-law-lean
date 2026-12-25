import BihLaw.Defeasible

/-!
# BIH-1538, second formalization (cross-check, MH-1421)

The conduct is the language and script in which an attorney's office writes an official act.

* Canton, čl. 6: "U pravobraniteljstvu je u uporabi hrvatski jezik i pismo latinica." Read as fixing what is in use, so
  as closed: a list of one language and one script with nothing beside it says nothing if others may be used too. It
  covers the cantonal, city and municipal offices alike (čl. 8), and no article of the law makes an exception.
* Constitution of the Federation, čl. I.6 st. 1: "Službeni jezici Federacije Bosne i Hercegovine su: bosanski jezik,
  hrvatski jezik i srpski jezik. Službena pisma su latinica i ćirilica." An official language and script may be used in
  official acts of the authorities in the Federation, those of the cantons and municipalities included: the
  Constitutional Court of the Federation measured the official languages of this canton by it (U-48/17, in the
  `meta.json` of the canton's constitution). It is encoded as a permission, not as a duty to use all of them in one act.

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation.
-/

namespace BihLaw.Findings.Bih1538CrossCheck

open BihLaw

inductive Language where
  | bosanski | hrvatski | srpski
  /-- not official; čl. I.6 st. 2 speaks of these, and nothing here rests on it -/
  | drugi
  deriving DecidableEq, Repr

inductive Script where
  | latinica | cirilica | drugo
  deriving DecidableEq, Repr

/-- The body that writes the act. -/
inductive Body where
  /-- an attorney's office of the canton, a city or a municipality in the canton (čl. 8) -/
  | cantonalOffice | cityOffice | municipalOffice
  /-- another authority in the Federation -/
  | otherAuthority
  /-- anybody else -/
  | noAuthority
  deriving DecidableEq, Repr

structure Situation where
  body : Body
  /-- the text is written in the work of the body, not privately -/
  officialAct : Bool
  deriving DecidableEq, Repr

structure Conduct where
  language : Language
  script : Script
  deriving DecidableEq, Repr

def Body.isAttorneysOffice : Body → Bool
  | .cantonalOffice | .cityOffice | .municipalOffice => true
  | _ => false

def Body.isAuthority : Body → Bool
  | .noAuthority => false
  | _ => true

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19", article }

def ustav (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

/-- Čl. 6. Condition: the work of an attorney's office ('u pravobraniteljstvu'). Duty: Croatian, in the Latin script. -/
def officeLanguage : Norm Situation Conduct where
  source := zzh "čl. 6"
  enacted := 20071013
  scope s := s.body.isAttorneysOffice = true ∧ s.officialAct = true
  deontic := .duty fun _ c => c.language = .hrvatski ∧ c.script = .latinica

/-- Čl. I.6 st. 1. Condition: an official act of an authority in the Federation. Permission: any official language, in
either official script. -/
def officialLanguages : Norm Situation Conduct where
  source := ustav "čl. I.6 st. 1"
  scope s := s.body.isAuthority = true ∧ s.officialAct = true
  deontic := .permission fun _ c =>
    (c.language = .bosanski ∨ c.language = .hrvatski ∨ c.language = .srpski) ∧ (c.script = .latinica ∨ c.script = .cirilica)

/-- Two legal orders, and neither text gives way to the other. -/
theorem unsettled : ¬ Settled officialLanguages officeLanguage ∧ ¬ Settled officeLanguage officialLanguages :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- In every official act of every attorney's office of the canton, any official language and script other than Croatian
in the Latin script makes the two collide. -/
theorem conflict_at {s : Situation} (hb : s.body.isAttorneysOffice = true) (ho : s.officialAct = true) (c : Conduct)
    (ha : (c.language = .bosanski ∨ c.language = .hrvatski ∨ c.language = .srpski) ∧
      (c.script = .latinica ∨ c.script = .cirilica))
    (hn : ¬ (c.language = .hrvatski ∧ c.script = .latinica)) :
    GenuineConflictAt officialLanguages officeLanguage s := by
  have hauth : s.body.isAuthority = true := by
    cases h : s.body <;> simp_all [Body.isAttorneysOffice, Body.isAuthority]
  exact ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hauth, ho⟩, Norm.applies_of_no_exceptions rfl ⟨hb, ho⟩, c, ha, hn⟩, unsettled⟩

/-- Witness: the municipal attorney's office writes an opinion for a municipal body in Serbian, in Cyrillic. Both are
official under čl. I.6 st. 1; čl. 6 has only Croatian and the Latin script in use in the office. -/
theorem conflict : GenuineConflict officialLanguages officeLanguage :=
  ⟨⟨.municipalOffice, true⟩, conflict_at rfl rfl ⟨.srpski, .cirilica⟩ (by decide) (by decide)⟩

/-- The language alone is enough: Bosnian in the Latin script. -/
theorem conflict_language : GenuineConflict officialLanguages officeLanguage :=
  ⟨⟨.cantonalOffice, true⟩, conflict_at rfl rfl ⟨.bosanski, .latinica⟩ (by decide) (by decide)⟩

/-- The script alone is enough: Croatian in Cyrillic. -/
theorem conflict_script : GenuineConflict officialLanguages officeLanguage :=
  ⟨⟨.cantonalOffice, true⟩, conflict_at rfl rfl ⟨.hrvatski, .cirilica⟩ (by decide) (by decide)⟩

end BihLaw.Findings.Bih1538CrossCheck
