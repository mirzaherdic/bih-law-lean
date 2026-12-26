import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2389 (rejected): the documents for the charging period of unauthorised consumption (FBiH Opšti uslovi, Prilog čl. 6 st. 1) and the start when it is unknown (Zakon o električnoj energiji čl. 91 st. 2)

Zakon o električnoj energiji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 60/23, 'E') and Opšti uslovi za isporuku i
snabdijevanje električnom energijom (59/24, 43/25, 'OU'). Decided in MH-1801.

* E čl. 91 st. 1: 'Period neovlaštene potrošnje obuhvata period od dana preduzimanja neovlaštenih radnji do dana otkrivanja neovlaštene potrošnje.'
  St. 2: 'Ukoliko se ne može utvrditi početak neovlaštene potrošnje …, smatra se da je početak neovlaštene potrošnje dan posljednjeg pregleda …'
* OU čl. 64 st. 1, 2: the same words.
* OU Prilog čl. 6 st. 1: 'Obračunski period za utvrđivanje neovlaštene potrošnje električne energije određuje se na osnovu jednog od sljedećih
  dokumenata: a) o posljednjem pregledu dijela priključka ili mjernog mjesta, b) o zamjeni bilo kojeg uređaja …, c) o odjavi ili prijavi obračunskog
  mjernog mjesta, d) o obustavi isporuke električne energije, e) o useljenju ili iseljenju …'

**Tač. b to e prove the actual start.** The Prilog lists documents; it does not say that the operator may pick any of them, nor that the start is
unknown when it uses tač. b to e. Which one counts follows from čl. 64 of the same bylaw, which the methodology carries out (čl. 65 st. 1):
* st. 1, where a document shows when the act was done: a cut-off after which the customer reconnected itself (čl. 62 st. 2 tač. b) dates it by tač. d, a
  device replaced on a certain day by tač. b, a consumer who was not there before by tač. c or e;
* st. 2, where none does: tač. a, the last inspection, the very document of the law.
So every item has its cases, and the law's rule for an unknown start is kept (`compatible`, `documents_prove_start`). If a document only shows that the
occupant changed and not when the act was done, the start stays unknown and tač. a applies.

**The reading not taken**: the operator may choose any of the five also where the start is unknown. Then the Prilog would contradict čl. 64 of its own
act as well as the law, and collide (`collides_if_free_choice`).
-/

namespace BihLaw.Findings.Bih2389

open BihLaw

/-- The documents of the Prilog, čl. 6 st. 1. -/
inductive Document where
  | inspection | deviceReplacement | meteringPointNotice | cutOff | movingInOrOut
  deriving Repr, DecidableEq

/-- Unauthorised consumption found today. -/
structure Case where
  /-- the day each document bears -/
  dated : Document → Nat
  /-- the document that shows when the unauthorised act was done, if one does -/
  shows : Option Document

/-- Conduct: the day from which the operator charges (before the cap of one year, the same in E čl. 91 st. 4 and Prilog čl. 6 st. 2). -/
abbrev Start := Nat

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

def bylawSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Opšti uslovi za isporuku i snabdijevanje električnom energijom",
    gazette := "Službene novine Federacije BiH 59/24, 43/25", article := "Prilog čl. 6 st. 1" }

/-- E čl. 91 st. 2 (quoted above). Condition: the start cannot be established. Compliant: the day of the last inspection. -/
def unknownStart : Norm Case Start :=
  { source := lawSource "čl. 91 st. 2"
    scope := fun s => s.shows = none
    deontic := .duty fun s c => c = s.dated .inspection }

/-- E čl. 91 st. 1 (quoted above), where one of the documents shows the day of the act. -/
def actualStart : Norm Case Start :=
  { source := lawSource "čl. 91 st. 1"
    scope := fun s => s.shows ≠ none
    deontic := .duty fun s c => ∀ d, s.shows = some d → c = s.dated d }

/-- OU Prilog čl. 6 st. 1 (quoted above): the start is taken from one of the five documents. -/
def documents : Norm Case Start :=
  { source := bylawSource
    scope := fun _ => True
    deontic := .duty fun s c => ∃ d, c = s.dated d }

/-- Where the start is unknown, charging from the last inspection keeps both. -/
theorem compatible (s : Case) : ¬ Collide unknownStart documents s := by
  intro ⟨_, _, h⟩
  exact h (s.dated .inspection) ⟨rfl, .inspection, rfl⟩

theorem not_genuine : ¬ GenuineConflict unknownStart documents :=
  fun ⟨s, h⟩ => compatible s h.1

/-- Where a document shows the start, the list agrees with E čl. 91 st. 1 too, whichever document it is. -/
theorem documents_prove_start (s : Case) : ¬ Collide actualStart documents s := by
  intro ⟨⟨hs, _⟩, _, h⟩
  have hs : s.shows ≠ none := hs
  cases hd : s.shows with
  | none => exact hs hd
  | some d =>
    refine h (s.dated d) ⟨?_, d, rfl⟩
    intro d' hd'
    rw [hd] at hd'
    cases hd'
    rfl

/-- The reading not taken: a free choice among the five. -/
def freeChoice : Norm Case Start :=
  { documents with deontic := .permission fun s c => ∃ d, c = s.dated d }

/-- On it: the start is unknown, the last inspection was on day 0, the occupant moved in on day 180. -/
theorem collides_if_free_choice :
    Collide freeChoice unknownStart ⟨fun d => if d = .movingInOrOut then 180 else 0, none⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    ⟨180, ⟨.movingInOrOut, rfl⟩, fun h => absurd h (by decide)⟩⟩

end BihLaw.Findings.Bih2389
