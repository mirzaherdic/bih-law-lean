import BihLaw.Defects

/-!
# BIH-1985 (rejected): the FBiH budget revision, to be proposed 'u roku 15 dana prije isteka' of the suspension of expenditure

Rejected in MH-1429. Zakon o budžetima u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 102/13 … 6/26; the amendments
applied in `corpus/`; čl. 36 and 37 are those of 102/13):
* čl. 36 st. 1: the Government may suspend expenditure 'u trajanju do 45 dana';
* čl. 37 st. 1: 'Ako se za vrijeme provođenja mjera privremene obustave izvršavanja budžeta budžet ne može uravnotežiti, vrše se izmjene i
  dopune budžeta.'
* čl. 37 st. 2: 'Vlada mora u roku 15 dana prije isteka roka za privremeno obustavu izvršavanja budžeta predložiti Parlamentu izmjene i dopune
  budžeta.'
* čl. 37 st. 4: 'U toku postupka izmjena i dopuna budžeta Vlada može na prijedlog ministra finansija produžiti privremenu obustavu izvršavanja
  pojedinih izdataka.'

**The two readings.** The candidate read st. 2 as a last day, 15 days before the end. Then an imbalance that shows later than that leaves
nothing that complies (`impossible_as_last_day`). The words name a term of 15 days ('u roku 15 dana') and place it before the end ('prije
isteka'): the proposal is made within the last 15 days. Then the duty can always be met, since the imbalance shows during the suspension
and the proposal can follow it on the same day (`not_defect`).

**Why the second is taken.**
* St. 2 has no 'najkasnije'. The Zapadnohercegovački kanton's law, otherwise the same text, adds it (čl. 37 st. 1, BIH-1581), and there the
  last-day reading rests on that word.
* St. 1 ties the duty to an imbalance found at any time while the measures run, and st. 4 lets the Government extend the suspension while
  Parliament deals with the revision. A proposal near the end is thus provided for.
* Of two readings the words bear, the one under which the duty can be met is preferred.
Against it: the Banking Agency's decision on consents for the management of banks (Službene novine Federacije BiH 90/17, čl. 7 st. 17, čl. 8
st. 6) uses 'u roku od 45 dana prije isteka mandata', without 'najkasnije', for what looks like a last day. The Zakon o igrama na sreću writes
'najkasnije u roku 30 dana prije isteka' where it means one. The phrase is open in itself; here the points above decide.
-/

namespace BihLaw.Findings.Bih1985

/-- A temporary suspension of expenditure; its first day is day 1, its last day `length`. -/
structure Suspension where
  /-- Čl. 36 st. 1: up to 45 days. -/
  length : Nat
  /-- While the measures run the budget cannot be balanced. -/
  cannotBalance : Bool
  /-- The day of the suspension on which that shows. -/
  shownOn : Nat
  deriving Repr

/-- The day of the suspension on which the Government proposes the revision to Parliament. -/
structure Proposal where
  day : Nat
  deriving Repr

/-- Čl. 37 st. 2 with st. 1 and čl. 36 st. 1 (quoted above), the time limit read as a term: the last 15 days of the suspension. The proposal
answers the imbalance, so it does not come before it. -/
def proposeRevision : Norm Suspension Proposal :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
        article := "čl. 37 st. 2" }
    enacted := 20140102
    scope := fun s => 1 ≤ s.length ∧ s.length ≤ 45 ∧ s.cannotBalance = true ∧ 1 ≤ s.shownOn ∧ s.shownOn ≤ s.length
    deontic := .duty fun s p => s.shownOn ≤ p.day ∧ s.length ≤ p.day + 15 ∧ p.day ≤ s.length }

/-- The rejection: in every situation the duty governs, a proposal on the last day of the suspension complies. -/
theorem not_defect : ¬ ImpossibleDuty proposeRevision :=
  not_impossibleDuty_of_meetable rfl fun s ha =>
    ⟨⟨s.length⟩, ha.1.2.2.2.2, Nat.le_add_right _ _, Nat.le_refl _⟩

/-- The candidate's reading: a last day, 15 days before the end. -/
def proposeByLastDay : Norm Suspension Proposal :=
  { proposeRevision with deontic := .duty fun s p => s.shownOn ≤ p.day ∧ p.day + 15 ≤ s.length }

/-- On that reading a suspension of ten days, the candidate's case, leaves nothing that complies. -/
theorem impossible_as_last_day : ImpossibleDuty proposeByLastDay := by
  refine ⟨{ length := 10, cannotBalance := true, shownOn := 1 },
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, by decide, by decide⟩, fun p hp => ?_⟩
  have h : p.day + 15 ≤ 10 := hp.2
  omega

end BihLaw.Findings.Bih1985
