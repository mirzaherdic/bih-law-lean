import BihLaw.Findings.Bih2470

/-!
# BIH-2471: basic salary of a ZDK police officer, 1 January to 31 December 2025: base of 456,50 KM times the coefficient (budget execution law čl. 18 st. 1) vs at most 90 % of the federal salary for the same post (FBiH čl. 33 st. 1; federal base 480,00 KM)

Formalized in MH-1855, with BIH-2470, whose module holds the federal norms, the situation type, the open term, the two readings of the federal plaća and the modelling choices.

Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za 2025. godinu (Službene novine Zeničko-dobojskog kantona 25/24, 6/25, 12/25):
* čl. 18 st. 1: 'Visina osnovice za obračun plaća policijskih službenika Zeničko-dobojskog kantona, utvrđuje se u skladu sa članom 8. … u iznosu od 456,50 KM.' The law names no
  period; it is the law for the fiscal year 2025, in force from 1 January 2025 (čl. 67).

Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25):
* čl. 6 st. 1: the basic salary is the base times the coefficient of čl. 9, with the increase for service of čl. 7 st. 3 (0,6 % a year, at most 20 %).
* čl. 6 st. 3–4: where the product is below 70 % of the average net salary, that percentage is paid.
* čl. 8: the Government and the union agree the base. Čl. 9: ten ranks, from 6,95 to 2,70 (policajac).

Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2025. godinu (Službene novine Federacije BiH 7/25), čl. 18 st. 2: 'Osnovica za obračun plaće u visini od 480 KM … od 1.1.2025. godine.'
The paragraph does not name the police; st. 1 lists their pay law among those it finances.
-/

namespace BihLaw.Findings.Bih2471

open BihLaw BihLaw.Patterns Bih2470

def baseSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za 2025. godinu",
    gazette := "Službene novine Zeničko-dobojskog kantona 25/24, 6/25, 12/25", article := "čl. 18 st. 1" }

def paySource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25", article := article }

/-- čl. 18 st. 1 with čl. 6 and 9 of the police pay law (quoted above): 456,50 KM times the coefficient, for 1 January to 31 December 2025. -/
def salary : Norm Month (Qty .fening) :=
  cantonalSalary baseSource (paySource "čl. 6 st. 4") 20250101 45650 60 2025 1 (fun _ => False)

/-- A policajac (2,70) in October 2025 without service or supplement at either level; average net salary that of August 2025. -/
def witness : Month :=
  { year := 2025, month := 10, coefficient := 270, fedBase := 48000, cantonYears := 0, fedYears := 0, fedExtras := 0, average := 159500 }

theorem witness_amounts :
    cantonBasic 45650 60 witness = 123255 ∧ fedBasic witness = 129600 ∧ ninetyPercent (fedBasic witness) = 116640 := by decide

theorem witness_scope : salary.scope witness :=
  show 270 ∈ ranks ∧ 2025 = 2025 ∧ 1 ≤ 10 ∧ 10 ≤ 12 by decide

/-- The canton owes the policajac 1.232,55 KM; the federal law, **if** its cap reaches pay that follows from the act on the base, forbids more than
1.166,40 KM (90 % of 1.296,00 KM). No amount honours both, and no rule orders the two legal orders' texts. -/
theorem conflict (h : Determined [capReachesBase] witness) : GenuineConflict salary federalCap :=
  ⟨witness, (collide_iff (h _ (List.mem_singleton.2 rfl)) witness_scope (by decide)).2 (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The witness post has no supplement, so the wide reading gives the same cap. -/
theorem conflict_wide (h : Determined [capReachesBase] witness) : GenuineConflict salary federalCapWide :=
  ⟨witness, (collide_wide_iff_lt (h _ (List.mem_singleton.2 rfl)) witness_scope (by decide)).2 (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Narrow reading: every rank in every month of the period, whatever the federal supplement, with equal or longer service in the canton, as long as the average
net salary is at most 1.760,78 KM (above it the floor of čl. 6 st. 4 replaces the product for a policajac). -/
theorem collide_every_rank (m : Month) (ht : capReachesBase.Holds m) (hs : salary.scope m) (hb : m.fedBase = 48000)
    (hu : m.fedYears ≤ m.cantonYears) (ha : m.average ≤ 176078) : Collide salary federalCap m := by
  have hc := ranks_ge hs.1
  refine (collide_iff ht hs (by omega)).2 ?_
  have h₁ : m.coefficient * (10000 + service 50 m.fedYears) ≤ m.coefficient * (10000 + service 60 m.cantonYears) :=
    Nat.mul_le_mul_left _ (Nat.add_le_add_left (service_le (by decide) hu) _)
  have h₂ : 270 * 10000 ≤ m.coefficient * (10000 + service 60 m.cantonYears) := Nat.mul_le_mul hc (by omega)
  unfold ninetyPercent fedBasic cantonBasic seventyPercent
  rw [hb]
  generalize m.coefficient * (10000 + service 50 m.fedYears) = x at *
  generalize m.coefficient * (10000 + service 60 m.cantonYears) = y at *
  omega

/-- Wide reading, a policajac without service on either side: they collide exactly while the federal supplements are at most 73,49 KM a month. -/
theorem collide_wide_iff (m : Month) (ht : capReachesBase.Holds m) (hs : salary.scope m) (hr : m.coefficient = 270) (hb : m.fedBase = 48000)
    (hf : m.fedYears = 0) (hu : m.cantonYears = 0) (ha : m.average ≤ 176078) :
    Collide salary federalCapWide m ↔ m.fedExtras ≤ 7349 := by
  refine (collide_wide_iff_lt ht hs (by omega)).trans ?_
  unfold ninetyPercent fedBasic cantonBasic seventyPercent service
  rw [hb, hf, hu, hr]
  omega

/-- Wide reading, any rank without service on either side: a federal supplement below about 5.67 % of the federal basic salary leaves the collision in place. -/
theorem collide_wide_every_rank (m : Month) (ht : capReachesBase.Holds m) (hs : salary.scope m) (hb : m.fedBase = 48000)
    (hf : m.fedYears = 0) (hu : m.cantonYears = 0) (ha : m.average ≤ 176078) (he : 90 * m.fedExtras + 100 ≤ 2450 * m.coefficient) :
    Collide salary federalCapWide m := by
  have hc := ranks_ge hs.1
  refine (collide_wide_iff_lt ht hs (by omega)).2 ?_
  unfold ninetyPercent fedBasic cantonBasic seventyPercent
  rw [hb, hf, hu]
  simp only [service_zero]
  omega

/-- The other reading of the open term: čl. 33 st. 1 binds the canton's regulation on coefficients. With the base of 456,50 KM the coefficient 2,70 of čl. 9
gives more than the cap. No open term. -/
theorem conflict_regulation : GenuineConflict (coefficientRule (paySource "čl. 9") 20171208 2025 1) (capOnRegulation 45650) :=
  genuine_coefficient (by decide) witness witness_scope (by decide)

/-- Control: with this base a coefficient of 2,55 keeps the cap and 2,56 does not. -/
theorem highest_coefficient :
    45650 * 255 / 100 ≤ ninetyPercent (fedBasic witness) ∧ ¬ 45650 * 256 / 100 ≤ ninetyPercent (fedBasic witness) := by decide

end BihLaw.Findings.Bih2471
