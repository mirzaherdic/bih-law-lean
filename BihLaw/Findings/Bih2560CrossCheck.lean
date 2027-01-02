import BihLaw.Defects

/-!
# BIH-2560, cross-check (MH-3086)

Second formalization, written from the claim and the articles in `corpus/` without the first module.

FBiH: the application for entry of a person in voluntary pension insurance, due within seven days of the day the
decision sets, with the decision enclosed.

**The texts.**
* Rulebook čl. 6 st. 2: 'Obveznik uplate doprinosa iz čl. 10., … ovog Pravilnika, podnosi prijavu za upis u Jedinstveni
  sistem u nadležnoj ispostavi Porezne uprave u roku od sedam dana od dana koji je određen rješenjem o utvrđivanju
  prava na osiguranje.'
* Rulebook čl. 10 st. 2: 'Dobrovoljni obveznik uplate doprinosa … podnosi … 1) prijavu za osiguranje (JS3110) i
  2) rješenje Federalnog zavoda za penzijsko i invalidsko osiguranje … kojim se dozvoljava osiguranje na dobrovoljnoj
  osnovi'.
* Pension insurance law čl. 21 st. 1: 'Dobrovoljno osiguranje se obezbjeđuje počev od dana podnošenja zahtjeva za
  utvrđivanje statusa osiguranika u dobrovoljnom osiguranju'; st. 4: the status 'utvrđuje nosilac osiguranja
  rješenjem'. So the day the decision sets is the day of the request.
* Administrative procedure law čl. 98 st. 2: the day of the event is not counted; čl. 216 st. 2: a decision on request
  is due within 60 days at the latest.
* Supplementing an application: rulebook čl. 8 and law on the unified system čl. 17 st. 4, 15 days from receipt of the
  notice; st. 3: the check is made 'prilikom podnošenja prijave'; administrative procedure law čl. 67 st. 2: a
  submission put right in the time set 'bio od početka uredan'.

Days are whole numbers: day 1 is 1 June.
-/

namespace BihLaw.Findings.Bih2560CrossCheck

structure Case where
  /-- the pension institute has allowed voluntary insurance ('dobrovoljni obveznik uplate doprinosa') -/
  granted : Bool
  /-- day of the request to the institute -/
  requestDay : Nat
  /-- day on which the decision is issued -/
  decisionDay : Nat

structure Conduct where
  /-- day on which the application JS3110 is filed -/
  filedDay : Nat
  /-- day on which the decision is handed in, with the application or after it -/
  decisionHandedIn : Nat

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa"
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26"
    article }

/-- The day the decision sets: pension insurance law čl. 21 st. 1. -/
def setDay (s : Case) : Nat := s.requestDay

/-- Filed within seven days of `start`, the decision handed in no later than `grace` days after filing, and not
before it exists. -/
def CompliantFrom (start : Case → Nat) (grace : Nat) (s : Case) (c : Conduct) : Prop :=
  c.filedDay ≤ start s + 7 ∧ c.decisionHandedIn ≤ c.filedDay + grace ∧ s.decisionDay ≤ c.decisionHandedIn

/-- The duty of čl. 6 st. 2 with čl. 10 st. 2. The addressee is who has been allowed voluntary insurance; that no
decision is issued before the request is part of the case. -/
def fileWith (start : Case → Nat) (grace : Nat) : Norm Case Conduct :=
  { source := rulebook "čl. 6 st. 2, čl. 10 st. 2"
    scope := fun s => s.granted = true ∧ s.requestDay ≤ s.decisionDay
    deontic := .duty (CompliantFrom start grace) }

/-- As written: the decision is filed with the application. -/
def fileApplication : Norm Case Conduct := fileWith setDay 0

/-- Every decision issued later than the time limit, and any time for supplementing, is a case. -/
theorem impossibleAt_of_late (g : Nat) (s : Case) (hg : s.granted = true)
    (h : s.requestDay + 7 + g < s.decisionDay) : ImpossibleDutyAt (fileWith setDay g) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hg, by omega⟩, ?_⟩
  intro c ⟨h1, h2, h3⟩
  simp only [setDay] at h1
  omega

/-- Request on 1 June, decision on 25 June. -/
def witness : Case := ⟨true, 1, 25⟩

/-- **The defect.** The insurance is asked for on 1 June and granted on 25 June with effect from 1 June. The seven days
end on 8 June, and the decision that has to be filed with the application does not exist until 25 June. -/
theorem defect : ImpossibleDuty fileApplication :=
  ⟨witness, impossibleAt_of_late 0 witness rfl (by decide)⟩

/-- The days allowed for supplementing an application: 15 from receipt of the notice, with the notice received three days after the
filing (čl. 6 st. 4 gives the Tax Administration three days to enter the application). -/
def supplement : Nat := 3 + 15

/-- The defect stays if the application may be filed without the decision and supplemented: a decision issued on the
60th day, the last the administrative procedure law allows, still comes too late. -/
theorem defect_with_supplement : ImpossibleDuty (fileWith setDay supplement) :=
  ⟨⟨true, 1, 61⟩, impossibleAt_of_late supplement _ rfl (by decide)⟩

/-! ## Controls: the other readings -/

/-- With supplementing allowed, the case of 25 June itself can be met: filed on 8 June, supplemented by 26 June. -/
theorem witness_met_by_supplement : ¬ ImpossibleDutyAt (fileWith setDay supplement) witness := by
  intro ⟨_, h⟩
  exact h ⟨8, 25⟩ ⟨by decide, by decide, by decide⟩

/-- Counted from the issue of the decision the duty can always be met. The words are 'od dana koji je određen
rješenjem'; where the rulebook means the decision's own day it says so ('od dana otpreme rješenja', čl. 11 st. 2; 'od
dana pravosnažnosti rješenja', čl. 12 st. 2; 'od dana donošenja rješenja', čl. 24). -/
theorem not_impossible_from_issue : ¬ ImpossibleDuty (fileWith Case.decisionDay 0) :=
  not_impossibleDuty_of_meetable (compliant := CompliantFrom Case.decisionDay 0) rfl
    fun s _ => ⟨⟨s.decisionDay, s.decisionDay⟩, Nat.le_add_right _ _, Nat.le_refl _, Nat.le_refl _⟩

/-- A decision issued within seven days of the request leaves time: the duty is not impossible in every case. -/
theorem met_by_quick_decision : ¬ ImpossibleDutyAt fileApplication ⟨true, 1, 8⟩ := by
  intro ⟨_, h⟩
  exact h ⟨8, 8⟩ ⟨by decide, by decide, by decide⟩

end BihLaw.Findings.Bih2560CrossCheck
