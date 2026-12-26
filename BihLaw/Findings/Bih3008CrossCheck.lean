import BihLaw.Defeasible

/-!
# BIH-3008, second formalization (MH-2380)

Written from the claim and the articles alone. The school law of Kanton Sarajevo, čl. 56 st. 1, has the records of
schools kept in the Latin script; Ustav Kantona Sarajevo čl. 5a st. 1 and Ustav Federacije BiH čl. I.6 st. 1 make
Latin and Cyrillic the official scripts.
-/

namespace BihLaw.Findings.Bih3008CrossCheck

inductive Script where
  | latin
  | cyrillic
  | other
  deriving Repr, DecidableEq

inductive Language where
  | bosnian
  | croatian
  | serbian
  | other
  deriving Repr, DecidableEq

/-- Somebody writes something down in the Federation. -/
structure Situation where
  /-- In Kanton Sarajevo. -/
  inKantonSarajevo : Bool
  /-- The writer is a primary or secondary school (school law čl. 1 st. 1). -/
  school : Bool
  /-- The school is a public institution ("javna ustanova", čl. 1 st. 4 tač. v). -/
  publicBody : Bool
  /-- What is written is a record of čl. 49 (on pupils, their results, staff, …). -/
  isRecord : Bool
  /-- The writing is official use: done in carrying out the body's public tasks. -/
  officialUse : Bool
  deriving Repr, DecidableEq

structure Conduct where
  language : Language
  script : Script
  deriving Repr, DecidableEq

def Conduct.officialLanguage (c : Conduct) : Prop :=
  c.language = .bosnian ∨ c.language = .croatian ∨ c.language = .serbian

def lawSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24", article := "čl. 56 st. 1" }

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17"
    article := "čl. 5a st. 1" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := "čl. I.6 st. 1" }

/-- School law čl. 56 st. 1: "Evidencija se vodi na bosanskom jeziku ili hrvatskom jeziku ili srpskom jeziku,
latiničnim pismom u skladu sa ovim zakonom." The languages are a choice ("ili"), the script is not. It covers every
school, public or private (čl. 1 st. 1, st. 4 tač. v). Čl. 7 st. 2 ("U nastavi se koriste oba zvanična pisma BiH") is
about teaching and makes no exception for records. "U skladu sa ovim zakonom" gives way to no other act. -/
def latinRecords : Norm Situation Conduct :=
  { source := lawSource
    scope := fun s => s.inKantonSarajevo = true ∧ s.school = true ∧ s.isRecord = true
    deontic := .duty fun _ c => c.officialLanguage ∧ c.script = .latin }

/-- Ustav Kantona Sarajevo čl. 5a st. 1: "Službeni jezici u Kantonu su: bosanski jezik, hrvatski jezik i srpski jezik,
a službena pisma su latinica i ćirilica." Read as: in official use a public body of the canton may write in either
script. The sentence names both, sets no order between them and leaves no choice to a law. -/
def eitherScriptKs : Norm Situation Conduct :=
  { source := ksSource
    scope := fun s => s.inKantonSarajevo = true ∧ s.publicBody = true ∧ s.officialUse = true
    deontic := .permission fun _ c => c.officialLanguage ∧ (c.script = .latin ∨ c.script = .cyrillic) }

/-- Ustav Federacije BiH čl. I.6 st. 1: "Službeni jezici Federacije Bosne i Hercegovine su: bosanski jezik, hrvatski
jezik i srpski jezik. Službena pisma su latinica i ćirilica." The same rule for the whole Federation, the canton
included (every situation here is in the Federation). -/
def eitherScriptFbih : Norm Situation Conduct :=
  { source := fbihSource
    scope := fun s => s.publicBody = true ∧ s.officialUse = true
    deontic := .permission fun _ c => c.officialLanguage ∧ (c.script = .latin ∨ c.script = .cyrillic) }

/-- A public primary school in Kanton Sarajevo enters a pupil's data in its records. -/
def witness : Situation :=
  { inKantonSarajevo := true, school := true, publicBody := true, isRecord := true, officialUse := true }

/-- The entry is written in Serbian and in Cyrillic. -/
def cyrillicEntry : Conduct := { language := .serbian, script := .cyrillic }

/-- **BIH-3008.** The witness is a public school of Kanton Sarajevo entering a pupil's data in its records. A school
must keep them (čl. 48, 49) and issues public documents from them (čl. 54 st. 3), so this is official use. The
Constitution lets it write the entry in Cyrillic; čl. 56 st. 1 of the school law allows Latin only. The law is below
the Constitution, which decides what to apply but does not cure the law. -/
theorem conflict : GenuineConflict eitherScriptKs latinRecords := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, cyrillicEntry, ?_, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨Or.inr (Or.inr rfl), Or.inr rfl⟩
  · intro h
    exact absurd h.2 (by decide)

/-- The same against the Constitution of the Federation. -/
theorem conflict_fbih : GenuineConflict eitherScriptFbih latinRecords := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, cyrillicEntry, ?_, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨Or.inr (Or.inr rfl), Or.inr rfl⟩
  · intro h
    exact absurd h.2 (by decide)

/-- The other reading of čl. 5a st. 1: the sentence only gives the two scripts their status, and a law may choose one
of them for a kind of document. Then what is allowed is one of the official scripts that the law has chosen. -/
def statusOnly : Norm Situation Conduct :=
  { eitherScriptKs with deontic := .permission fun _ c => c.officialLanguage ∧ c.script = .latin }

/-- Control: on that reading nothing collides. The finding rests on the reading that both scripts may be used. -/
theorem no_conflict_if_status_only : ¬ GenuineConflict statusOnly latinRecords := by
  intro ⟨_, ⟨_, _, c, hp, hn⟩, _⟩
  exact hn hp

end BihLaw.Findings.Bih3008CrossCheck
