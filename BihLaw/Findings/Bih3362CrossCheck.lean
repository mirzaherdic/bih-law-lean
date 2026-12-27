import BihLaw.Defeasible

/-!
# BIH-3362, cross-check (MH-2486)

A second formalization, written from the articles without the first one. Zakon o obligacionim odnosima
(FBiH), contract for work: the work is done and has an insignificant defect whose removal would cost too
much, and the contractor refuses to remove it. May the customer rescind the contract?

* čl. 618 st. 3: the customer has, "po njegovom izboru, pravo na sniženje naknade ili raskid ugovora".
* čl. 620 st. 4: "Kad se radi o neznatnom nedostatku, naručilac se ne može koristiti pravom na raskid
  ugovora."

Situations are those of finished work under a contract for work (čl. 600) whose defect the contractor still
answers for (čl. 614 to 616: notice in time, the periods not run out).
-/

namespace BihLaw.Findings.Bih3362CrossCheck

/-- A defect of the finished work, as a court would describe it. -/
structure Defect where
  /-- What removing the defect would cost, in fening. -/
  removalCost : Nat
  /-- By how much the defect lowers the value of the work, in fening. -/
  valueLost : Nat
  /-- The agreed remuneration, in fening. -/
  remuneration : Nat

/-- A customer with finished work that has a defect. -/
structure Case where
  defect : Defect
  /-- "uredno obavestio poslenika" (čl. 618 st. 1). -/
  dulyNotified : Bool
  /-- The contractor refused to remove the defect (čl. 618 st. 3). -/
  contractorRefused : Bool
  /-- The defect makes the work unusable (čl. 619). -/
  unusable : Bool
  /-- The work was done contrary to express terms of the contract (čl. 619). -/
  againstExpressTerms : Bool

/-- The article a customer who rescinds relies on. -/
inductive Ground where
  | cl618
  | cl620
  deriving DecidableEq

inductive Conduct where
  | reduceRemuneration
  | rescind (g : Ground)
  deriving DecidableEq

def zoo (article : String) : Source := {
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o obligacionim odnosima"
  gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11"
  article := article }

/-- The law sets no figure for excessive costs. -/
def excessive : OpenTerm Defect where
  term := "preterane troškove"
  source := zoo "čl. 618 st. 3"
  decidedBy := "the court deciding the dispute between the customer and the contractor"
  why := "the law gives no measure of when the costs of removal are excessive"

/-- The law sets no figure for an insignificant defect. -/
def insignificant : OpenTerm Defect where
  term := "neznatnom nedostatku"
  source := zoo "čl. 620 st. 4"
  decidedBy := "the court deciding the dispute between the customer and the contractor"
  why := "the law gives no measure of when a defect is insignificant"

/-- Čl. 618 st. 3: "Ako uklanjanje nedostatka zahteva preterane troškove, poslenik može odbiti da ga izvrši,
ali u tom slučaju naručiocu pripada, po njegovom izboru, pravo na sniženje naknade ili raskid ugovora, kao i
pravo na naknadu štete."

Conditions: due notice of "neki nedostatak" (st. 1: any defect), removal at excessive cost, refusal by the
contractor. St. 3 does not ask how serious the defect is. -/
def choice : Norm Case Conduct where
  source := zoo "čl. 618 st. 3"
  scope := fun s => s.dulyNotified = true ∧ excessive.Holds s.defect ∧ s.contractorRefused = true
  deontic := .permission fun _ c => c = .reduceRemuneration ∨ ∃ g, c = .rescind g

/-- Čl. 620 st. 4: "Kad se radi o neznatnom nedostatku, naručilac se ne može koristiti pravom na raskid
ugovora."

Conditions: an insignificant defect, of the kind the article is about: "Kad izvršeni posao ima nedostatak
zbog koga delo nije neupotrebljivo, odnosno kad posao nije izvršen u suprotnosti sa izričitim uslovima
ugovora" (st. 1; heading: "drugih nedostataka"). It forbids "pravo na raskid ugovora" without naming a
ground, and has no exception for a refusal under čl. 618. -/
def ban : Norm Case Conduct where
  source := zoo "čl. 620 st. 4"
  scope := fun s => insignificant.Holds s.defect ∧ s.unusable = false ∧ s.againstExpressTerms = false
  deontic := .duty fun _ c => ∀ g, c ≠ .rescind g

/-- A small flaw in the finish: 50 KM of value, 2.000 KM to put right, on work paid 3.000 KM. -/
def flaw : Defect := { removalCost := 200000, valueLost := 5000, remuneration := 300000 }

def witness : Case :=
  { defect := flaw, dulyNotified := true, contractorRefused := true, unusable := false,
    againstExpressTerms := false }

/-- The customer duly reported a small flaw in usable work that breaks no express term; removing it would
cost forty times what it takes from the value, and the contractor refused. If the court finds the costs
excessive and the defect insignificant, čl. 618 st. 3 lets the customer choose rescission and čl. 620 st. 4
forbids it. The conditions cross: čl. 618 also covers work against express terms, čl. 620 also a
contractor who does not refuse. -/
theorem conflict (he : excessive.Holds flaw) (hi : insignificant.Holds flaw) :
    GenuineConflict choice ban := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, he, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨hi, rfl, rfl⟩
  · exact ⟨.rescind .cl618, Or.inr ⟨_, rfl⟩, fun h => h _ rfl⟩
  · exact not_moreSpecific_of (t := { witness with againstExpressTerms := true })
      ⟨rfl, he, rfl⟩ (fun h => by cases h.2.2)
  · exact not_moreSpecific_of (t := { witness with contractorRefused := false })
      ⟨hi, rfl, rfl⟩ (fun h => by cases h.2.2)

/-- Control: a customer who takes the reduction honours both. -/
theorem reduction_honours_both :
    (Conduct.reduceRemuneration = .reduceRemuneration ∨ ∃ g, Conduct.reduceRemuneration = .rescind g) ∧
      ∀ g, Conduct.reduceRemuneration ≠ .rescind g :=
  ⟨Or.inl rfl, fun _ h => by cases h⟩

/-- Čl. 620 st. 4 read as a limit on the right to rescind of the paragraph before it only (st. 3). -/
def banOnOwnRight : Norm Case Conduct :=
  { ban with deontic := .duty fun _ c => c ≠ .rescind .cl620 }

/-- Čl. 618 st. 3 as the right to rescind on its own ground. -/
def choiceOnOwnGround : Norm Case Conduct :=
  { choice with deontic := .permission fun _ c => c = .reduceRemuneration ∨ c = .rescind .cl618 }

/-- Control, reading not taken: if st. 4 limits only the right of čl. 620 st. 3, nothing collides. -/
theorem no_collision_if_own_right (s : Case) : ¬ Collide choiceOnOwnGround banOnOwnRight s := by
  intro ⟨_, _, c, hp, hn⟩
  apply hn
  intro h
  rcases hp with hp | hp <;> rw [hp] at h <;> cases h

/-- Čl. 618 st. 3 with čl. 620 st. 4 read as an exception to it. -/
def limitedChoice : Norm Case Conduct :=
  { choice with exceptions := [{ source := ban.source, holds := ban.scope }] }

/-- Control, reading not taken: if st. 4 limits every right to rescind for a defect, čl. 618 st. 3 included,
as čl. 131 ("Ugovor se ne može raskinuti zbog neispunjenja neznatnog dela obaveze") might suggest,
nothing collides. No words of čl. 618 or 620 say so. -/
theorem no_collision_if_limit (s : Case) : ¬ Collide limitedChoice ban s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.mem_singleton.2 rfl) hb.1

end BihLaw.Findings.Bih3362CrossCheck
