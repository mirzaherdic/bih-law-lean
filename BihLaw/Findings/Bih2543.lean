import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2543: pay base of 2026 after a late budget: only from the month after the adoption (decision 48/25 čl. 4 st. 2) vs from 1 January, with the difference paid (pay law čl. 7 st. 5)

Formalized in MH-3884. Text of the law: the Parliamentary Assembly's unofficial consolidation to 30/25 with 41/26 applied in `corpus/`.

Decision of the Council of Ministers on the base for 2026 (48/25), čl. 4:
* st. 1: applied 'od 1.1.2026. godine do 31.12.2026. godine'.
* st. 2: 'Izuzetno od odredbi stava (1) ovog člana, ukoliko budžet za narednu fiskalnu godinu ne bude usvojen do 31. decembra tekuće godine, osnovica za
  obračun plaće utvrđena shodno odredbama člana 7. stav (1) Zakona … primjenjivat će se tek od narednog mjeseca od dana usvajanja budžeta.'

Pay law čl. 7 (41/26, in force 24 June 2026, applied from 1 January 2026):
* st. 5: 'Osnovica za obračun plaće primjenjuje se od 1. januara tekuće godine za tu godinu, te će nadležne institucije osigurati retroaktivnu isplatu
  razlike u plaći, u roku koji ne može biti duži od 30 dana od dana usvajanja budžeta, ako budžet za narednu fiskalnu godinu ne bude usvojen do 31. decembra
  tekuće godine.'
* st. 6: st. 5 does not apply to the listed officials, heads of cabinet and advisers; for them the base applies 'tek od narednog mjeseca od dana usvajanja
  budžeta'. St. 7: staff of the missions abroad have a base of their own.

**'Tek od narednog mjeseca' says for which months the base counts**, not only when it is first paid out: čl. 7 st. 6 of the law uses the same words as the
opposite of st. 5. An inference. Read as a rule on the time of payment alone, the decision lets the difference be paid later and nothing collides
(`no_collision_if_time_of_payment`).

**'Naredna godina' is 2026**: the decision was made in 2025, and čl. 7 st. 1 of the law uses 'do 30. juna tekuće godine za narednu godinu' so.

**The decision's paragraph is in force**: it repeated the law's text of its time, and 41/26 replaced that text in the law only. Read as fallen with it, it
leaves no collision (`no_collision_if_lapsed`).
-/

namespace BihLaw.Findings.Bih2543

open BihLaw

/-- Whose salary it is, as čl. 7 of the law tells the persons apart. -/
inductive Person where
  /-- any other person employed in the institutions -/
  | ordinary
  /-- a post of čl. 7 st. 6 -/
  | listed
  /-- staff of the diplomatic, consular and military missions (čl. 7 st. 7) -/
  | abroad
  deriving Repr, DecidableEq

/-- One monthly salary in an institution of BiH (law čl. 1, 2). Months are written YYYYMM. -/
structure Salary where
  person : Person
  month : Nat
  /-- the month in which the budget of the salary's year was adopted -/
  budgetAdopted : Nat
  deriving Repr

def Salary.year (s : Salary) : Nat := s.month / 100

/-- The budget was not adopted by 31 December of the year before. -/
def Salary.late (s : Salary) : Prop := s.year * 100 < s.budgetAdopted

/-- How the salary is calculated: the year whose base is used when it is first paid, and the year whose base counts for that month in the end, after any
difference has been paid. -/
structure Calculation where
  firstPaid : Nat
  final : Nat
  deriving Repr, DecidableEq

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o visini osnovice za obračun plaće zaposlenim u institucijama Bosne i Hercegovine za 2026. godinu",
    gazette := "Službeni glasnik BiH 48/25", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

/-- Čl. 4 st. 2. Conditions: a salary of 2026 that does not use the base for missions abroad; the budget for 2026 late. Compliant: the base of 2026 counts
for the months after that of the adoption, and for no other. -/
def decision : Norm Salary Calculation :=
  { source := decisionSource "čl. 4 st. 2"
    enacted := 20250724
    scope := fun s => s.year = 2026 ∧ s.person ≠ .abroad ∧ s.late
    deontic := .duty fun s c => c.final = 2026 ↔ s.budgetAdopted < s.month }

/-- Čl. 7 st. 5. Conditions: a salary from January 2026 on; not a post of st. 6, not the base for missions abroad. Compliant: in the end the base of the
salary's own year counts for it, whether the budget was in time or late. The 30 days are left to the doc comment: they say when the difference is due. -/
def law : Norm Salary Calculation :=
  { source := lawSource "čl. 7 st. 5"
    enacted := 20260624
    scope := fun s => 202601 ≤ s.month ∧ s.person = .ordinary
    deontic := .duty fun s c => c.final = s.year }

/-- They collide for every salary of an ordinary employee for a month of 2026 up to the month of the adoption of the late budget. -/
theorem collide_of_month_before (s : Salary) (hy : s.year = 2026) (hp : s.person = .ordinary) (hl : s.late) (hj : 202601 ≤ s.month)
    (hm : s.month ≤ s.budgetAdopted) :
    Collide decision law s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hy, by rw [hp]; decide, hl⟩, Norm.applies_of_no_exceptions rfl ⟨hj, hp⟩, ?_⟩
  · intro c ⟨h1, h2⟩
    have h2' : c.final = s.year := h2
    exact absurd (h1.1 (h2'.trans hy)) (Nat.not_lt.2 hm)

/-- A civil servant's salary for March 2026; the budget law of 2026 was published on 28 July 2026 (53/26). -/
def witness : Salary := { person := .ordinary, month := 202603, budgetAdopted := 202607 }

theorem collide_witness : Collide decision law witness :=
  collide_of_month_before witness rfl rfl (by unfold Salary.late; decide) (by decide) (by decide)

/-- By the decision the base of 2026 does not count for March, a month before the adoption; by the law it does, and the difference is to be paid. The
salary is of 2026, its budget is late, and the civil servant holds no post of st. 6. A bylaw and its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_witness, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness :=
  (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) collide_witness.2.1 collide_witness.1).2

/-- Control: for the posts of čl. 7 st. 6 the law's st. 5 does not govern, and nothing collides. -/
theorem no_collision_for_listed (s : Salary) (h : s.person = .listed) : ¬ Collide decision law s :=
  fun hc => absurd (h.symm.trans hc.2.1.1.2) (by decide)

/-- Control: for the months after the adoption both rules give the base of 2026. -/
theorem no_collision_after_adoption (s : Salary) (h : s.budgetAdopted < s.month) : ¬ Collide decision law s := by
  intro hc
  have hy : s.year = 2026 := hc.1.1.1
  exact hc.2.2 ⟨2026, 2026⟩ ⟨⟨fun _ => h, fun _ => rfl⟩, hy.symm⟩

/-! ## Controls: the readings not taken -/

/-- The decision read as saying only from when the base is paid out. -/
def decisionTime : Norm Salary Calculation :=
  { decision with deontic := .duty fun s c => c.firstPaid = 2026 ↔ s.budgetAdopted < s.month }

theorem no_collision_if_time_of_payment (s : Salary) : ¬ Collide decisionTime law s := by
  intro hc
  by_cases h : s.budgetAdopted < s.month
  · exact hc.2.2 ⟨2026, s.year⟩ ⟨⟨fun _ => h, fun _ => rfl⟩, rfl⟩
  · exact hc.2.2 ⟨2025, s.year⟩ ⟨⟨fun e => absurd (show (2025 : Nat) = 2026 from e) (by decide), fun e => absurd e h⟩, rfl⟩

/-- The decision's paragraph read as fallen with the law's old text. -/
def decisionLapsed : Norm Salary Calculation :=
  { decision with exceptions := [{ source := lawSource "čl. 7 st. 5 (41/26), read as ending the decision's paragraph", holds := law.scope }] }

theorem no_collision_if_lapsed (s : Salary) : ¬ Collide decisionLapsed law s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

end BihLaw.Findings.Bih2543
