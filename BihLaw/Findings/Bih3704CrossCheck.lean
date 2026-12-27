import BihLaw.Defeasible

/-!
# BIH-3704, cross-check (MH-2541)

Porodični zakon Brčko distrikta BiH (Službeni glasnik Brčko distrikta BiH 23/07): an interim measure for the
maintenance of an adult child unable to work, over whom no parental care was continued. Čl. 226 st. 2 lets the court
order it only on the claimant's proposal, čl. 284 st. 1 has the court order it of its own motion.

Written from the articles alone, before the first module was opened. After the comparison one thing was corrected: 'učini
vjerovatnim' was a plain fact of the case and is now an open term, as in the first module.
-/

namespace BihLaw.Findings.Bih3704CrossCheck

/-- Whoever claims maintenance, and the case before the court. -/
structure Case where
  /-- The claimant is a child of the person asked to pay (otherwise e.g. a spouse or a parent). -/
  isChild : Bool
  age : Nat
  /-- The court continued parental care past majority (čl. 140 st. 1: only for a child whose legal capacity was
  taken away or limited). -/
  careContinued : Bool
  /-- 'zbog bolesti, fizičkih ili psihičkih nedostataka nesposobno za rad' (čl. 195 st. 2). -/
  unableToWork : Bool
  /-- 'nema dovoljno sredstava za život' (čl. 195 st. 2). -/
  lacksMeans : Bool
  /-- 'ili ih ne može ostvariti iz svoje imovine' (čl. 195 st. 2). -/
  noMeansFromProperty : Bool
  /-- A lawsuit for maintenance is running ('parnicama za izdržavanje', čl. 226 st. 2). -/
  maintenanceSuit : Bool
  /-- The claimant proposed an interim measure. -/
  proposal : Bool

/-- What an interim measure orders (čl. 285 st. 1): payment of maintenance, or 'svaka druga mjera'. -/
inductive Measure where
  | payment
  | other
  deriving DecidableEq

/-- What the court does: orders a measure, or none. Ordering one without a proposal is ordering it ex officio. -/
abbrev Conduct := Option Measure

/-- čl. 139 st. 2: 'Punoljetnom postaje osoba koja navrši 18 godina života.' -/
def Case.minorChild (s : Case) : Prop := s.isChild = true ∧ s.age < 18

/-- čl. 195 st. 2: 'Ako je punoljetno dijete zbog bolesti, fizičkih ili psihičkih nedostataka nesposobno za rad, a
nema dovoljno sredstava za život ili ih ne može ostvariti iz svoje imovine …' -/
def Case.child195 (s : Case) : Prop :=
  s.isChild = true ∧ 18 ≤ s.age ∧ s.unableToWork = true ∧
    (s.lacksMeans = true ∨ s.noMeansFromProperty = true)

/-- čl. 226 st. 1: 'maloljetnog djeteta ili punoljetnog djeteta nad kojim roditelji ostvaruju roditeljsko staranje'. -/
def Case.group226 (s : Case) : Prop :=
  s.minorChild ∨ (s.isChild = true ∧ 18 ≤ s.age ∧ s.careContinued = true)

def src (article : String) : Source where
  jurisdiction := .brcko
  rank := .law
  act := "Porodični zakon Brčko distrikta Bosne i Hercegovine"
  gazette := "Službeni glasnik Brčko distrikta BiH 23/07"
  article := article

/-- 'ako za to postoji potreba' (čl. 284 st. 1). -/
def need : OpenTerm Case where
  term := "ako za to postoji potreba"
  source := src "čl. 284 st. 1"
  decidedBy := "the court hearing the case"
  why := "The law gives no test for the need. Čl. 283 st. 3 only presumes that the interests of such a child are in danger."

/-- 'ako se učini vjerovatnim postojanje činjenica od kojih zavisi pravo na izdržavanje' (čl. 226 st. 3); čl. 283 st. 1 sets
the same test. -/
def plausible : OpenTerm Case where
  term := "ako se učini vjerovatnim postojanje činjenica od kojih zavisi pravo na izdržavanje"
  source := src "čl. 226 st. 3"
  decidedBy := "the court hearing the case"
  why := "Whether the facts were made plausible is a judgment on the evidence of the case."

/-- čl. 226 st. 2: 'U ostalim parnicama za izdržavanje sud će odrediti privremenu mjeru radi davanja izdržavanja samo
na prijedlog osobe koja traži izdržavanje.' The other lawsuits are those not named in st. 1. The ban does not depend
on st. 3: without a proposal no measure is ordered, plausible or not. -/
def onlyOnProposal : Norm Case Conduct where
  source := src "čl. 226 st. 2"
  scope := fun s => s.maintenanceSuit = true ∧ ¬ s.group226
  deontic := .duty fun s c => c ≠ none → s.proposal = true

/-- čl. 284 st. 1: 'Privremene mjere osiguranja radi izdržavanja maloljetnog djeteta ili punoljetnog djeteta iz stava 2
člana 195 ovog zakona sud će, ako za to postoji potreba, odrediti i sprovesti po službenoj dužnosti.' With čl. 283
st. 1 (the obligation is plausible). No lawsuit for maintenance is needed (čl. 282 st. 2 and 4), so none is asked. -/
def exOfficio : Norm Case Conduct where
  source := src "čl. 284 st. 1"
  scope := fun s => (s.minorChild ∨ s.child195) ∧ plausible.Holds s ∧ need.Holds s
  deontic := .duty fun _ c => c ≠ none

/-- A daughter of 22, ill and unable to work, without means, with full legal capacity (so no continued parental care),
sues her father for maintenance. She proposes no interim measure. -/
def witness : Case where
  isChild := true
  age := 22
  careContinued := false
  unableToWork := true
  lacksMeans := true
  noMeansFromProperty := true
  maintenanceSuit := true
  proposal := false

/-- A child of ten in the same position: under čl. 284 st. 1, not under čl. 226 st. 2. -/
def minorCase : Case := { witness with age := 10, unableToWork := false }

/-- A spouse: under čl. 226 st. 2, not under čl. 284 st. 1. -/
def spouseCase : Case := { witness with isChild := false, age := 50 }

theorem unsettled (hm : Determined [need, plausible] minorCase) :
    ¬ Settled onlyOnProposal exOfficio ∧ ¬ Settled exOfficio onlyOnProposal :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := spouseCase)
      (by simp [onlyOnProposal, spouseCase, witness, Case.group226, Case.minorChild])
      (by simp [exOfficio, spouseCase, witness, Case.minorChild, Case.child195]))
    (not_moreSpecific_of (t := minorCase)
      ⟨by simp [minorCase, witness, Case.minorChild], hm _ (by simp), hm _ (by simp)⟩
      (by simp [onlyOnProposal, minorCase, witness, Case.group226, Case.minorChild]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness is an adult child of čl. 195 st. 2, so čl. 284 st. 1 has the court order the measure without waiting
for a proposal. Her case is a lawsuit for maintenance, and she is neither a minor nor under continued parental care, so
it is one of the 'ostale parnice' of čl. 226 st. 2, where without her proposal no measure may be ordered.
Neither article is the special one: čl. 226 st. 2 also covers spouses and parents, čl. 284 st. 1 also minors. The
conflict exists if the court finds a need and a plausible right in her case; that both can exist for a minor too is the second hypothesis
(used only to show that čl. 284 st. 1 is not the narrower norm). -/
theorem conflict (h : Determined [need, plausible] witness) (hm : Determined [need, plausible] minorCase) :
    GenuineConflict onlyOnProposal exOfficio := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled hm⟩
  · exact Norm.applies_of_no_exceptions rfl
      (by simp [onlyOnProposal, witness, Case.group226, Case.minorChild])
  · exact Norm.applies_of_no_exceptions rfl
      ⟨by simp [witness, Case.child195], h _ (by simp), h _ (by simp)⟩
  · intro c ⟨h1, h2⟩
    exact absurd (h1 h2) (by simp [witness])

/-- Control: with the claimant's proposal both articles are met by ordering the measure. -/
theorem no_collision_with_proposal (s : Case) (hp : s.proposal = true) :
    ¬ Collide onlyOnProposal exOfficio s :=
  fun h => h.2.2 (some .payment) ⟨fun _ => hp, by simp⟩

/-- Čl. 226 st. 2 on the narrow reading that 'privremena mjera radi davanja izdržavanja' is only an order to pay, not
the other measures of čl. 285 st. 1. -/
def onlyOnProposalPayment : Norm Case Conduct :=
  { onlyOnProposal with deontic := .duty fun s c => c = some .payment → s.proposal = true }

/-- Control: on that reading the court could meet both articles with another measure ordered ex officio. The reading is
not taken: čl. 226 speaks of a measure 'radi davanja izdržavanja', for that purpose, as čl. 282 to 284 do. -/
theorem no_collision_if_only_payment (s : Case) :
    ¬ Collide onlyOnProposalPayment exOfficio s :=
  fun h => h.2.2 (some .other) ⟨by simp, by simp⟩

end BihLaw.Findings.Bih3704CrossCheck
