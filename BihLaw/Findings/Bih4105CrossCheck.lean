import BihLaw.Defeasible

/-!
# BIH-4105, second formalization (MH-3939)

Written from the claim and the articles alone. The law of Kanton Sarajevo on higher education orders an institution with a work
ruling to complete ('okončati') its institutional accreditation within four years of the ruling (čl. 78 st. 1). The
accreditation rulebook lets a new institution file the request for it up to five years after the permit (čl. 10 st. 1).

The rulebook says 'može podnijeti … najkasnije pet godina': a permission to choose any day of the window. Read only as an outer
limit it would be a second, longer time limit, and both could be kept by filing early; that reading is proved as a control.
A second control: čl. 81 st. 2 of the law read as making čl. 78 st. 1 give way.

Times are in months after the day of the work ruling. The norms are of different rank, so `enacted` is left out.
-/

namespace BihLaw.Findings.Bih4105CrossCheck

/-- A higher education institution with its seat in Kanton Sarajevo. -/
structure Situation where
  /-- 'kojoj je izdato rješenje o ispunjavanju uvjeta za rad' (law čl. 78 st. 1). By čl. 14 st. 2 of the founding rulebook
  (46/23) this ruling is the licence that allows the work: the 'dozvola za rad' of the accreditation rulebook. -/
  hasWorkRuling : Bool
  /-- 'novoosnovana visokoškolska ustanova' (rulebook čl. 10 st. 1 and 2). -/
  newlyFounded : Bool
  deriving Repr, DecidableEq

/-- The course of the accreditation: the request and the months until the ruling that ends the procedure. It is opened only by a
request (law čl. 79 st. 2; rulebook čl. 11 and 12), so it never ends before the filing. -/
inductive Conduct where
  | noRequest
  | request (filedAt monthsToRuling : Nat)
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article := article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o akreditaciji visokoškolskih ustanova i studijskih programa"
    gazette := "Službene novine Kantona Sarajevo 48/23", article := article }

/-- Čl. 78 st. 1: "Visokoškolska ustanova kojoj je izdato rješenje o ispunjavanju uvjeta za rad dužna je okončati postupak
institucionalne akreditacije najkasnije četiri godine od dobivanja rješenja." -/
def completeWithinFourYears : Norm Situation Conduct :=
  { source := lawSource "čl. 78 st. 1"
    scope := fun s => s.hasWorkRuling = true
    deontic := .duty fun _ c => ∃ f d, c = .request f d ∧ f + d ≤ 48 }

/-- The days the rulebook admits for the request: from the end of the third to the end of the fifth year. -/
def InWindow (c : Conduct) : Prop := ∃ f d, c = .request f d ∧ 36 ≤ f ∧ f ≤ 60

/-- Rulebook čl. 10 st. 1: "Visokoškolska ustanova kao novoosnovana visokoškolska ustanova zahtjev za akreditaciju može podnijeti
najranije tri godine, a najkasnije pet godina od dana dobijanja dozvole za rad." -/
def mayFileUpToFiveYears : Norm Situation Conduct :=
  { source := rulebookSource "čl. 10 st. 1"
    scope := fun s => s.hasWorkRuling = true ∧ s.newlyFounded = true
    deontic := .permission fun _ c => InWindow c }

/-- Filing in the fifth year is allowed by the rulebook and too late for the law, however quick the procedure. -/
theorem late_filing (s : Situation) (f d : Nat) (h4 : 48 < f) (h5 : f ≤ 60) (hr : s.hasWorkRuling = true)
    (hn : s.newlyFounded = true) : Collide mayFileUpToFiveYears completeWithinFourYears s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hn⟩, Norm.applies_of_no_exceptions rfl hr, .request f d,
    ⟨f, d, rfl, by omega, h5⟩, ?_⟩
  intro ⟨f', d', e, h⟩
  cases e
  omega

/-- A new institution with a work ruling. -/
def witness : Situation := { hasWorkRuling := true, newlyFounded := true }

/-- **BIH-4105.** The institution files its request four and a half years (month 54) after the ruling. The rulebook allows it;
under the law the whole procedure had to be over half a year before. A bylaw against its law: no rule settles it. -/
theorem conflict : GenuineConflict mayFileUpToFiveYears completeWithinFourYears :=
  ⟨witness, late_filing witness 54 6 (by decide) (by decide) rfl rfl,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails completeWithinFourYears mayFileUpToFiveYears witness :=
  have hc := late_filing witness 54 6 (by decide) (by decide) rfl rfl
  (superior_beats_posterior (a := completeWithinFourYears) (b := mayFileUpToFiveYears) rfl (by decide) (fun h => h)
    (fun h => h) hc.2.1 hc.1).2

/-- Control: if čl. 10 st. 1 only set limits and allowed nothing, a request at the end of the third year, decided within twelve
months, would keep both. Not taken: the sentence says what the institution 'može', and čl. 34 attaches the loss of the licence
only to a request not filed in the prescribed time. -/
theorem no_conflict_if_only_limits :
    ¬ GenuineConflict { mayFileUpToFiveYears with deontic := .duty fun _ c => InWindow c } completeWithinFourYears := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h (.request 36 12) ⟨⟨36, 12, rfl, by decide, by decide⟩, ⟨36, 12, rfl, by decide⟩⟩

/-- Control: if čl. 81 st. 2 ('obavezna podnijeti zahtjev … u skladu s rokovima utvrđenim aktima koje donose Agencija i
Ministarstvo') made čl. 78 st. 1 give way to the rulebook, the pair would be settled. Not taken: that paragraph leaves the day
of filing to the acts below the law, not the law's own last day for completing the procedure. -/
theorem settled_if_law_yields :
    Settled mayFileUpToFiveYears { completeWithinFourYears with yields := fun src => src.rank = .bylaw } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by unfold SameRank; decide)
  | posterior => exact absurd hp.2.1 (by unfold SameRank; decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih4105CrossCheck
