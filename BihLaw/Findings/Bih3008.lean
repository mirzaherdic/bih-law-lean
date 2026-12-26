import BihLaw.Defeasible

/-!
# BIH-3008: records of primary and secondary schools in Kanton Sarajevo in the Latin script (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 56 st. 1) vs Latin and Cyrillic are the official scripts (Ustav Kantona Sarajevo čl. 5a st. 1; Ustav Federacije BiH čl. I.6 st. 1)

Formalized in MH-2088, on the pattern of BIH-1863.

Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (27/24):
* čl. 56 st. 1: 'Evidencija se vodi na bosanskom jeziku ili hrvatskom jeziku ili srpskom jeziku, latiničnim pismom u skladu sa ovim zakonom.'
* čl. 49 st. 1: the school keeps records on pupils, their results, the educational work, staff, inventory, premises 'i drugo'. St. 2: they are kept 'u
  elektronskom i/ili materijalnom obliku'. Čl. 50 st. 1: 'dio evidencije vodi se kroz sistem' EMIS.
* čl. 7 st. 2: 'U nastavi se koriste oba zvanična pisma BiH (latinica i ćirilica), a po potrebi i Brajevo pismo.' It speaks of teaching, not of records,
  so it is no exception of čl. 56.

Modelling choices.
* Situation: a school of the canton keeps one of its records. Conduct: the language and script of the record, taken as one record in one script.
* **Reading of čl. 5a st. 1 and čl. I.6 st. 1**, as in BIH-1140, BIH-1538, BIH-1863 and BIH-1870: an official script is one in which a public body may carry out its
  public work. So both are read as permissions, limited to schools that are public institutions. They do not say that every record must be kept
  in both scripts. If they give a school no such choice, nothing collides (`no_collision_if_no_permission`).
* All three official languages are free under both sides; only the script collides (`conflict_every_language`).
* **EMIS.** One script in a common database may be a technical rule. The collision does not need it: the witness is a paper record outside
  EMIS, which čl. 49 st. 2 and čl. 50 st. 1 leave possible and čl. 56 st. 1 covers all the same.
* 'U skladu sa ovim zakonom' refers to the law's own rules on records (čl. 48 to 58); none of them names another script.
* **Priority.** Against the canton's Constitution: one legal order, different ranks. Against the federal one: two legal orders. Neither text yields.
-/

namespace BihLaw.Findings.Bih3008

open BihLaw

inductive Language where
  | bosnian
  | croatian
  | serbian
  | other
  deriving Repr, DecidableEq

inductive Script where
  | latin
  | cyrillic
  | other
  deriving Repr, DecidableEq

/-- A record a school of the canton keeps (čl. 49 st. 1). -/
structure SchoolRecord where
  /-- The school is a 'javna ustanova' (čl. 1 st. 4 v). -/
  publicSchool : Bool
  /-- The record is in the part kept through EMIS (čl. 50 st. 1). -/
  throughEmis : Bool
  deriving Repr, DecidableEq

/-- The language and script the record is kept in. -/
structure Use where
  language : Language
  script : Script
  deriving Repr, DecidableEq

/-- čl. 56 st. 1 (quoted above). Conditions encoded: none beyond the situation type; every record, on paper or in EMIS, of every school. -/
def lawScript : Norm SchoolRecord Use :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law,
                act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 27/24", article := "čl. 56 st. 1" }
    scope := fun _ => True
    deontic := .duty fun _ u => u.language ≠ .other ∧ u.script = .latin }

/-- Ustav KS čl. 5a st. 1: "Službeni jezici u Kantonu su: bosanski jezik, hrvatski jezik i srpski jezik, a službena pisma su latinica i ćirilica."
Condition encoded: the school is public. Allowed: an official language in either official script. -/
def cantonScripts : Norm SchoolRecord Use :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
                article := "čl. 5a st. 1" }
    scope := fun r => r.publicSchool = true
    deontic := .permission fun _ u => u.language ≠ .other ∧ u.script ≠ .other }

/-- Ustav FBiH čl. I.6 st. 1: "Službeni jezici Federacije Bosne i Hercegovine su: bosanski jezik, hrvatski jezik i srpski jezik. Službena pisma su latinica i
ćirilica." The same condition and permission. -/
def federalScripts : Norm SchoolRecord Use :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. I.6 st. 1" }
    scope := fun r => r.publicSchool = true
    deontic := .permission fun _ u => u.language ≠ .other ∧ u.script ≠ .other }

/-- A public school's register on paper, outside EMIS. -/
def witness : SchoolRecord := { publicSchool := true, throughEmis := false }

/-- Every record of a public school is a collision, in each official language: Cyrillic is allowed by the Constitution and excluded by the law. -/
theorem collide {r : SchoolRecord} (hp : r.publicSchool = true) : Collide lawScript cantonScripts r :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl hp,
    ⟨{ language := .serbian, script := .cyrillic }, ⟨fun h => Language.noConfusion h, fun h => Script.noConfusion h⟩,
      fun h => Script.noConfusion h.2⟩⟩

/-- The witness in words: a public primary school keeps its paper register in Serbian, in Cyrillic. That is an official language and an official script of the
canton (čl. 5a st. 1); čl. 56 st. 1 admits the language and not the script. -/
theorem conflict : GenuineConflict lawScript cantonScripts :=
  ⟨witness, collide rfl, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same against the federal Constitution. -/
theorem conflict_federal : GenuineConflict lawScript federalScripts :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    ⟨{ language := .serbian, script := .cyrillic }, by decide, by decide⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The script alone collides: in any official language, Cyrillic is allowed by the Constitution and not by the law. -/
theorem conflict_every_language (l : Language) (_hl : l ≠ .other) :
    GenuineConflict lawScript
      { cantonScripts with deontic := .permission fun _ u => u.language = l ∧ u.script ≠ .other } :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    ⟨{ language := l, script := .cyrillic }, ⟨rfl, fun h => Script.noConfusion h⟩, fun h => Script.noConfusion h.2⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The canton's Constitution is the norm to apply, although the law is later. -/
theorem constitution_prevails : Prevails cantonScripts lawScript witness :=
  (superior_beats_posterior (a := cantonScripts) (b := lawScript) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl rfl) (Norm.applies_of_no_exceptions rfl trivial)).2

/-- The reading not taken: čl. 5a st. 1 names the official scripts and gives a school no choice between them. -/
def noChoice : Norm SchoolRecord Use :=
  { cantonScripts with deontic := .permission fun _ _ => False }

theorem no_collision_if_no_permission (r : SchoolRecord) : ¬ Collide lawScript noChoice r :=
  fun hc => hc.2.2.elim fun _ h => h.1

end BihLaw.Findings.Bih3008
