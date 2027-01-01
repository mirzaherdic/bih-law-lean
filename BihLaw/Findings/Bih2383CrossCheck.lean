import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2383, cross-check (MH-3032)

Second formalization, written from the claim and the articles without reading the first module or the
finding's explanation (`docs/method/cross-check.md`).

* Okvirni zakon o visokom obrazovanju u BiH, čl. 32: "Prilikom izbora u isto ili više zvanje uzimaju se u obzir samo
  objavljeni radovi, knjige i rezultati vlastitih istraživanja u primjeni, projekti, te mentorstva, odnosno javno
  predstavljeni oblici umjetničkog stvaralaštva u vremenu od posljednjeg izbora." Čl. 33: a docent and an associate
  professor may be elected again. Čl. 63 st. 1: cantonal laws are brought into line. Čl. 65: not for theological
  faculties.
* Zakon o visokom obrazovanju (Tuzlanski kanton), čl. 74 st. 4: "U postupku reizbora uzimaju se u obzir i ranije
  ispunjeni uslovi za isto naučno-nastavno zvanje." Čl. 77 st. 1: 'reizbor' is an election again into the same title.
* Čl. 80 of the same cantonal law calls the works themselves 'uslovi': st. 2 lists published works, books, projects
  and mentorships, and st. 3 says "Uslovi za izbor … koji su navedeni u stavu (2) … uzimaju se u obzir samo ukoliko su
  nastali u vremenu od posljednjeg izbora u zvanje."

So 'ranije ispunjeni uslovi' takes in works from before the last election, which the state law leaves out. If it
meant only conditions that are no works (the doctorate, the teaching ability), nothing would collide
(`no_clash_if_other_conditions_only`).
-/

namespace BihLaw.Findings.Bih2383CrossCheck

open BihLaw

/-- The title an election is for, compared with the one held. -/
inductive Target where
  | same
  | higher
  | first
  deriving DecidableEq

/-- An election of academic staff at a higher education institution in Tuzlanski kanton. -/
structure Election where
  target : Target
  /-- a scientific-teaching title ('naučno-nastavno zvanje', canton čl. 73 st. 1, 80) -/
  scientificTitle : Bool
  /-- re-election to the title is allowed (canton čl. 74 st. 1, state čl. 33) -/
  reelectionAllowed : Bool
  /-- a theological faculty, school or academy (state čl. 65) -/
  theological : Bool
  /-- the candidate met a condition for the same title by works made before the last election -/
  earlierWorksForTitle : Bool
  /-- the candidate met a condition for the same title that is not a work (e.g. the doctorate) -/
  earlierOtherCondition : Bool

/-- What the body that decides takes into account. -/
structure Assessment where
  worksSinceLastElection : Bool
  worksBeforeLastElection : Bool
  earlierOtherCondition : Bool

def stateSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
  gazette := "Službeni glasnik BiH 59/07, 59/09"
  article := "čl. 32"

def cantonSource : Source where
  jurisdiction := .canton "Tuzlanski"
  rank := .law
  act := "Zakon o visokom obrazovanju"
  gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25"
  article := "čl. 74 st. 4"

/-- Čl. 32: for the same or a higher title only the works made since the last election count. -/
def onlySinceLast : Norm Election Assessment where
  source := stateSource
  scope := fun e => (e.target = .same ∨ e.target = .higher) ∧ e.theological = false
  deontic := .duty fun _ a => a.worksBeforeLastElection = false

/-- Čl. 74 st. 4: on re-election into the same scientific-teaching title the conditions met earlier for that title
count too ("i ranije ispunjeni uslovi"), those met by works (čl. 80 st. 2 and 3) among them. -/
def earlierToo : Norm Election Assessment where
  source := cantonSource
  scope := fun e => e.target = .same ∧ e.scientificTitle = true ∧ e.reelectionAllowed = true
  deontic := .duty fun e a =>
    (e.earlierWorksForTitle = true → a.worksBeforeLastElection = true) ∧
      (e.earlierOtherCondition = true → a.earlierOtherCondition = true)

/-- A docent of the University of Tuzla up for re-election after five years, whose three papers that made them a
docent are from before the last election. -/
def witness : Election where
  target := .same
  scientificTitle := true
  reelectionAllowed := true
  theological := false
  earlierWorksForTitle := true
  earlierOtherCondition := true

theorem collide : Collide onlySinceLast earlierToo witness := by
  refine ⟨⟨⟨Or.inl rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro a ⟨h, g, _⟩
    have h' : a.worksBeforeLastElection = false := h
    have g' := g rfl
    rw [h'] at g'
    cases g'

/-- **The conflict.** In the re-election of the witness the three older papers must be counted by the cantonal law and
must not be by the state law. State against cantonal law, neither giving way: no reconciling rule orders them. -/
theorem conflict : GenuineConflict onlySinceLast earlierToo :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: čl. 74 st. 4 read as reaching only conditions that are not works. -/
def earlierOtherOnly : Norm Election Assessment :=
  { earlierToo with
    deontic := .duty fun e a => e.earlierOtherCondition = true → a.earlierOtherCondition = true }

theorem no_clash_if_other_conditions_only : ¬ GenuineConflict onlySinceLast earlierOtherOnly := by
  intro ⟨_, h, _⟩
  exact h.2.2 ⟨true, false, true⟩ ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih2383CrossCheck
