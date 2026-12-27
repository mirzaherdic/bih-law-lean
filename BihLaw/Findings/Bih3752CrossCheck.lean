import BihLaw.Defeasible

/-!
# BIH-3752, second formalization (cross-check, MH-2558)

The conduct is the monthly pay of one member of the Parliament of the Federation for January 2026.

* Constitution of the Federation, čl. IV.A.14: "Članovi oba doma bit će plaćeni kako je utvrđeno zakonom. Plaća se neće povećavati ili
  smanjivati tokom izbornog mandata, osim za prilagođavanje troškovima života."
* Law on pay, čl. 5 st. 1: "Osnovica za obračun plaća utvrđuje se zakonom … o izvršavanju budžeta za svaku budžetsku godinu … i primjenjuje
  se od 01.01. za svaku narednu godinu." Čl. 6 st. 1: basic pay is the base times the point times the coefficient of the pay grade, plus
  0,5 % for each started year of pension service, 20 % at most; st. 2 and 3: at least 70 % of the average net pay. Čl. 2 tač. 1 names the members of both
  Houses, čl. 7 st. 1 and 3 give pay to those who hold the office professionally, čl. 9 has their coefficients (7,80 for a member without another post).
* Budget execution laws: base 480 KM and point 1,0 from 1. 1. 2025 (2025, čl. 18 st. 2); 540 KM and 1,0 from 1 January 2026 (2026,
  čl. 19 st. 2).

The two months compared are December 2025 and January 2026, with the same post and the same started year of service, so only the base
changes: a rise of 12,5 %. The rise of the cost of living is a figure outside the law, so it is part of the situation (`costRise`), and
the theorems say for which values the norms collide. The adjustment is read in favour of the laws: any raise up to the rise of the cost of
living is an adjustment.

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation.
-/

namespace BihLaw.Findings.Bih3752CrossCheck

open BihLaw

/-- A member of the Parliament of the Federation at the turn of 2025 to 2026. -/
structure Situation where
  /-- member of one of the two Houses -/
  member : Bool
  /-- December 2025 and January 2026 are in one term of office -/
  sameTerm : Bool
  /-- holds the office professionally and asked for pay (čl. 7 st. 1, 3) -/
  professional : Bool
  /-- coefficient of the pay grade (čl. 9), in hundredths -/
  coefficient : Nat
  /-- started years of pension service, the same in both months -/
  years : Nat
  /-- 70 % of the average net pay (čl. 6 st. 2), in hundred-thousandths of a KM -/
  floor : Nat
  /-- rise of the cost of living, in thousandths, since the pay in force in December 2025 was set -/
  costRise : Nat
  deriving DecidableEq, Repr

/-- Čl. 6 st. 1 to 3 with the point 1,0: monthly pay in hundred-thousandths of a KM, the unit in which st. 1 gives whole numbers. -/
def basicPay (base : Nat) (s : Situation) : Nat :=
  max (base * s.coefficient * (1000 + min (5 * s.years) 200)) s.floor

/-- Coefficient and years together: what the base is multiplied by. -/
def factor (s : Situation) : Nat := s.coefficient * (1000 + min (5 * s.years) 200)

theorem basicPay_eq (base : Nat) (s : Situation) : basicPay base s = max (base * factor s) s.floor := by
  unfold basicPay factor
  rw [Nat.mul_assoc]

def base2025 : Nat := 480
def base2026 : Nat := 540

def ustavFbih : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := "čl. IV.A.14" }

def zakoni : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2026. godinu"
    gazette := "Službene novine Federacije BiH 6/26"
    article := "čl. 19 st. 2, with Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine čl. 5 st. 1 (45/10, 111/12, 20/17)" }

/-- Čl. IV.A.14. Conditions: a member of either House who is paid, within one term. Duty: not less than before, and not more than before
except by as much as the cost of living rose. The pay before is the one of the 2025 law. -/
def unchanged : Norm Situation Nat where
  source := ustavFbih
  scope s := s.member = true ∧ s.professional = true ∧ s.sameTerm = true
  deontic := .duty fun s c =>
    basicPay base2025 s ≤ c ∧ 1000 * c ≤ basicPay base2025 s * (1000 + s.costRise)

/-- Čl. 5 st. 1 and 6 of the law on pay with čl. 19 st. 2 of the 2026 law. Conditions: an elected official with a right to pay, in
January 2026. Duty: pay on the base of 540 KM. Neither law looks at the term or limits the base to the cost of living; čl. 5 st. 4 only has
the consumer price index 'uzet … u obzir', beside the budget and the domestic product. -/
def newBase : Norm Situation Nat where
  source := zakoni
  enacted := 20260125
  scope s := s.member = true ∧ s.professional = true
  deontic := .duty fun s c => c = basicPay base2026 s

/-- Laws against the Constitution of the same legal order. -/
theorem unsettled : ¬ Settled unchanged newBase ∧ ¬ Settled newBase unchanged :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Witness: a member without another post (7,80), ten started years of service, paid for the first time in this term in January 2025, while the cost of
living rose by 4 % and 70 % of the average net pay is 1.100 KM. Pay in December 2025: 3.931,20 KM; at most 4.088,45 KM after the
adjustment; the 2026 law gives 4.422,60 KM. As the pay of this term began in 2025, it makes no difference whether the cost of
living is counted from the last raise or from the first pay of the term. The 4 % is the average inflation of 2025 in BiH (Agencija za
statistiku BiH, bulletin 'Indeks potrošačkih cijena u Bosni i Hercegovini' for 2025, bhas.gov.ba, read 2026-12-27; not in `corpus/`, and no
figure for the Federation alone was read). The other figures of the witness are assumed. -/
def witness : Situation := ⟨true, true, true, 780, 10, 110000000, 40⟩

theorem conflict : GenuineConflict unchanged newBase := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, unsettled⟩
  intro c ⟨⟨_, h⟩, hc⟩
  have hc' : c = basicPay base2026 witness := hc
  subst hc'
  exact absurd h (by decide)

/-- They collide whenever the cost of living rose by less than 12,5 % and the pay is above the floor of čl. 6 st. 2. -/
theorem conflict_below (s : Situation) (hm : s.member = true) (hp : s.professional = true) (ht : s.sameTerm = true)
    (hk : 0 < factor s) (hf : s.floor ≤ base2025 * factor s) (hr : s.costRise < 125) :
    GenuineConflictAt unchanged newBase s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hm, hp, ht⟩, Norm.applies_of_no_exceptions rfl ⟨hm, hp⟩, ?_⟩, unsettled⟩
  intro c ⟨⟨_, h⟩, hc⟩
  have hc' : c = basicPay base2026 s := hc
  subst hc'
  have h : 1000 * basicPay base2026 s ≤ basicPay base2025 s * (1000 + s.costRise) := h
  rw [basicPay_eq, basicPay_eq, Nat.max_eq_left hf] at h
  simp only [base2025, base2026] at h
  generalize factor s = x at h hk
  have h₂ : 480 * x * (1000 + s.costRise) ≤ 480 * x * 1124 := Nat.mul_le_mul_left _ (by omega)
  have h₃ : 540 * x ≤ max (540 * x) s.floor := Nat.le_max_left _ _
  omega

/-- Control: where the cost of living rose by 12,5 % or more, the new base is an adjustment to it and nothing collides. -/
theorem no_conflict_from (s : Situation) (hr : 125 ≤ s.costRise) : ¬ GenuineConflictAt unchanged newBase s := by
  intro hc
  refine hc.1.2.2 (basicPay base2026 s) ⟨?_, rfl⟩
  show basicPay base2025 s ≤ basicPay base2026 s ∧
    1000 * basicPay base2026 s ≤ basicPay base2025 s * (1000 + s.costRise)
  rw [basicPay_eq, basicPay_eq]
  simp only [base2025, base2026]
  generalize factor s = x
  have h₂ : max (480 * x) s.floor * 1125 ≤ max (480 * x) s.floor * (1000 + s.costRise) :=
    Nat.mul_le_mul_left _ (by omega)
  constructor <;> omega

/-- Control: for the first month of a new term the Constitution compares with nothing. -/
theorem no_conflict_new_term (s : Situation) (h : s.sameTerm = false) : ¬ GenuineConflictAt unchanged newBase s :=
  fun hc => absurd (h.symm.trans hc.1.1.1.2.2) (by decide)

end BihLaw.Findings.Bih3752CrossCheck
