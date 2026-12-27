import BihLaw.Defeasible

/-!
# BIH-3705, cross-check (MH-2541)

Porodični zakon Brčko distrikta BiH (Službeni glasnik Brčko distrikta BiH 23/07): an interim measure for the
maintenance of an adult child over whom the parents still exercise parental care, but who can work or has means.
Čl. 226 st. 1 allows the court to order it of its own motion, čl. 284 st. 2 only on the creditor's proposal.

Written from the articles alone, before the first module was opened. After the comparison one thing was corrected: 'učini
vjerovatnim' was a plain fact of the case and is now an open term, as in the first module.
-/

namespace BihLaw.Findings.Bih3705CrossCheck

/-- Who proposed the measure, if anyone. -/
inductive Proposer where
  | nobody
  | creditor
  | guardianshipAuthority
  deriving DecidableEq

/-- Whoever claims maintenance, and the case before the court. -/
structure Case where
  /-- The claimant is a child of the person asked to pay. -/
  isChild : Bool
  age : Nat
  /-- The court continued parental care past majority (čl. 140 st. 1: 'djeteta kojem je oduzeta ili ograničena poslovna
  sposobnost'). -/
  careContinued : Bool
  /-- 'zbog bolesti, fizičkih ili psihičkih nedostataka nesposobno za rad' (čl. 195 st. 2). -/
  unableToWork : Bool
  /-- 'nema dovoljno sredstava za život' (čl. 195 st. 2). -/
  lacksMeans : Bool
  /-- 'ili ih ne može ostvariti iz svoje imovine' (čl. 195 st. 2). -/
  noMeansFromProperty : Bool
  /-- 'U postupku za izdržavanje' (čl. 226 st. 1). -/
  maintenanceProceeding : Bool
  proposer : Proposer
  /-- The guardianship authority may propose enforcement in this case (čl. 284 st. 3; čl. 217 st. 2: for a minor). -/
  authorityMayPropose : Bool

/-- What the court does. -/
inductive Conduct where
  | ordersMeasure
  | ordersNone
  deriving DecidableEq

/-- čl. 139 st. 2: majority at 18. -/
def Case.minorChild (s : Case) : Prop := s.isChild = true ∧ s.age < 18

/-- The adult child of čl. 195 st. 2. -/
def Case.child195 (s : Case) : Prop :=
  s.isChild = true ∧ 18 ≤ s.age ∧ s.unableToWork = true ∧
    (s.lacksMeans = true ∨ s.noMeansFromProperty = true)

def src (article : String) : Source where
  jurisdiction := .brcko
  rank := .law
  act := "Porodični zakon Brčko distrikta Bosne i Hercegovine"
  gazette := "Službeni glasnik Brčko distrikta BiH 23/07"
  article := article

/-- 'ako se učini vjerovatnim postojanje činjenica od kojih zavisi pravo na izdržavanje' (čl. 226 st. 3). -/
def plausible : OpenTerm Case where
  term := "ako se učini vjerovatnim postojanje činjenica od kojih zavisi pravo na izdržavanje"
  source := src "čl. 226 st. 3"
  decidedBy := "the court hearing the case"
  why := "Whether the facts were made plausible is a judgment on the evidence of the case."

/-- čl. 226 st. 1: 'U postupku za izdržavanje maloljetnog djeteta ili punoljetnog djeteta nad kojim roditelji ostvaruju
roditeljsko staranje, sud može po službenoj dužnosti odrediti privremenu mjeru radi davanja izdržavanja.' With st. 3
(the right is plausible). 'Po službenoj dužnosti': whoever proposed it, or nobody. -/
def mayExOfficio : Norm Case Conduct where
  source := src "čl. 226 st. 1"
  scope := fun s => s.maintenanceProceeding = true ∧ plausible.Holds s ∧
    (s.minorChild ∨ (s.isChild = true ∧ 18 ≤ s.age ∧ s.careContinued = true))
  deontic := .permission fun _ c => c = .ordersMeasure

/-- čl. 284 st. 2: 'U drugim slučajevima mjere osiguranja radi izdržavanja sud može odrediti samo na prijedlog
povjerioca izdržavanja.' The other cases are those not in st. 1: neither a minor child nor an adult child of čl. 195
st. 2. St. 3 adds the guardianship authority's proposal where it may propose enforcement. -/
def onlyOnProposal : Norm Case Conduct where
  source := src "čl. 284 st. 2"
  scope := fun s => ¬ (s.minorChild ∨ s.child195)
  deontic := .duty fun s c => c = .ordersMeasure →
    s.proposer = .creditor ∨ (s.proposer = .guardianshipAuthority ∧ s.authorityMayPropose = true)

/-- A pupil of 19 in regular schooling (so with a right to maintenance, čl. 195 st. 1), whose legal capacity is limited
and over whom the court continued parental care. The pupil is able to work. In the proceeding for maintenance
nobody proposed an interim measure. -/
def witness : Case where
  isChild := true
  age := 19
  careContinued := true
  unableToWork := false
  lacksMeans := true
  noMeansFromProperty := true
  maintenanceProceeding := true
  proposer := .nobody
  authorityMayPropose := false

/-- A child of ten: under čl. 226 st. 1 only. -/
def minorCase : Case := { witness with age := 10, careContinued := false }

/-- A spouse: under čl. 284 st. 2 only. -/
def spouseCase : Case := { witness with isChild := false, age := 50, careContinued := false }

theorem unsettled (hm : Determined [plausible] minorCase) :
    ¬ Settled mayExOfficio onlyOnProposal ∧ ¬ Settled onlyOnProposal mayExOfficio :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := minorCase)
      ⟨rfl, hm _ (by simp), Or.inl (by simp [minorCase, witness, Case.minorChild])⟩
      (by simp [onlyOnProposal, minorCase, witness, Case.minorChild]))
    (not_moreSpecific_of (t := spouseCase)
      (by simp [onlyOnProposal, spouseCase, witness, Case.minorChild, Case.child195])
      (by simp [mayExOfficio, spouseCase, witness, Case.minorChild]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness is an adult child under continued parental care, so čl. 226 st. 1 allows the measure without a
proposal. Able to work, the witness is not the child of čl. 195 st. 2, so čl. 284 st. 2 forbids it without the
creditor's proposal. Neither article is the special one: čl. 226 st. 1 also covers minors, čl. 284 st. 2 also
spouses, parents and adult children in schooling. The conflict exists if the court finds the right plausible; that it can
be plausible for a minor too (`hm`) only shows that čl. 226 st. 1 is not the narrower norm. -/
theorem conflict (h : Determined [plausible] witness) (hm : Determined [plausible] minorCase) :
    GenuineConflict mayExOfficio onlyOnProposal := by
  refine ⟨witness, ⟨?_, ?_, .ordersMeasure, rfl, ?_⟩, unsettled hm⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨rfl, h _ (by simp), Or.inr (by simp [witness])⟩
  · exact Norm.applies_of_no_exceptions rfl
      (by simp [onlyOnProposal, witness, Case.minorChild, Case.child195])
  · simp [witness]

/-- The same with the other half of the claim: unable to work, but with means of their own. -/
def witnessWithMeans : Case :=
  { witness with unableToWork := true, lacksMeans := false, noMeansFromProperty := false }

theorem collides_with_means (h : Determined [plausible] witnessWithMeans) :
    Collide mayExOfficio onlyOnProposal witnessWithMeans := by
  refine ⟨?_, ?_, .ordersMeasure, rfl, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨rfl, h _ (by simp), Or.inr (by simp [witnessWithMeans, witness])⟩
  · exact Norm.applies_of_no_exceptions rfl
      (by simp [onlyOnProposal, witnessWithMeans, witness, Case.minorChild, Case.child195])
  · simp [witnessWithMeans, witness]

/-- Control: for a child of čl. 195 st. 2 nothing collides, čl. 284 st. 2 does not reach it. -/
theorem no_collision_if_child195 (s : Case) (h : s.child195) :
    ¬ Collide mayExOfficio onlyOnProposal s :=
  fun hc => hc.2.1.1 (Or.inr h)

/-- Control: nothing collides once the creditor proposed the measure. -/
theorem no_collision_with_proposal (s : Case) (h : s.proposer = .creditor) :
    ¬ Collide mayExOfficio onlyOnProposal s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inl h

end BihLaw.Findings.Bih3705CrossCheck
