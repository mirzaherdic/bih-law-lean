import BihLaw.Findings.Bih2470

/-!
# BIH-2475: basic salary of an SBK police officer, 1 July to 31 December 2026: base of 500,00 KM times the coefficient (budget execution law čl. 21 st. 2) vs at most 90 % of the federal salary for the same post (FBiH čl. 33 st. 1; federal base 540,00 KM)

Formalized in MH-2288 on the model of BIH-2470 (MH-1855), whose module holds the federal norms, the situation type, the open term, the two readings of the federal plaća and the modelling choices.

Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu (Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26):
* čl. 21 st. 2: 'Za obračunavanje plata budžetskih korisnika kojima se plate uređuju … Zakonom o platama i naknadama policijskih službenika Srednjobosanskog kantona utvrđuje se
  osnovica u iznosu od 500,00 KM i bod za obračun plate u visini 1,0 a primjenjuje se od 1. jula 2026. godine.' (by 9/26, in force 30 July 2026; 480 KM before, under the cap of 486 KM).
* čl. 57: 'Ako drugi zakoni i propisi sadrže odredbe … o pravima i obavezama korisnika budžetskih sredstava koje su u suprotnosti s ovim Zakonom, primjenjuju se odredbe
  ovog Zakona.' Encoded as `overrides`; it works only within the canton's own legal order, so it does not displace the federal law.

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26):
* čl. 6 st. 1: the basic salary is the base and the point (here 1) times the coefficient of čl. 9, with the increase for service of čl. 7 st. 3 (0,5 % a year, at most 20 %).
* čl. 6 st. 3–4: where the product is below 70 % of the average net salary, that percentage is paid.
* čl. 8: the law on the execution of the budget sets the base and the point, after talks with the union. Čl. 9: ten ranks, from 6,95 to 2,70 (policajac).

Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2026. godinu (Službene novine Federacije BiH 6/26), čl. 19 st. 2: 'Osnovica za obračun plaće u visini od 540 KM … od 1. januara 2026. godine.'
The paragraph does not name the police; st. 1 lists their pay law among those it finances.
-/

namespace BihLaw.Findings.Bih2475

open BihLaw BihLaw.Patterns Bih2470

def baseSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu",
    gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26", article := "čl. 21 st. 2" }

def paySource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article := article }

/-- čl. 21 st. 2 with čl. 6 and 9 of the police pay law (quoted above): 500,00 KM times the coefficient, for 1 July to 31 December 2026. -/
def salary : Norm Month (Qty .fening) :=
  cantonalSalary baseSource (paySource "čl. 6 st. 4") 20260106 50000 50 2026 7 (fun src => src.act ≠ baseSource.act)

/-- A policajac (2,70) in October 2026 without service or supplement at either level; average net salary that of August 2026. -/
def witness : Month :=
  { year := 2026, month := 10, coefficient := 270, fedBase := 54000, cantonYears := 0, fedYears := 0, fedExtras := 0, average := 170800 }

theorem witness_amounts :
    cantonBasic 50000 50 witness = 135000 ∧ fedBasic witness = 145800 ∧ ninetyPercent (fedBasic witness) = 131220 := by decide

theorem witness_scope : salary.scope witness :=
  show 270 ∈ ranks ∧ 2026 = 2026 ∧ 7 ≤ 10 ∧ 10 ≤ 12 by decide

/-- The canton owes the policajac 1.350,00 KM; the federal law, **if** its cap reaches pay that follows from the act on the base, forbids more than
1.312,20 KM (90 % of 1.458,00 KM). No amount honours both, and no rule orders the two legal orders' texts. -/
theorem conflict (h : Determined [capReachesBase] witness) : GenuineConflict salary federalCap :=
  ⟨witness, (collide_iff (h _ (List.mem_singleton.2 rfl)) witness_scope (by decide)).2 (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The witness post has no supplement, so the wide reading gives the same cap. -/
theorem conflict_wide (h : Determined [capReachesBase] witness) : GenuineConflict salary federalCapWide :=
  ⟨witness, (collide_wide_iff_lt (h _ (List.mem_singleton.2 rfl)) witness_scope (by decide)).2 (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Narrow reading: every rank in every month of the period, whatever the federal supplement, with equal or longer service in the canton, as long as the average
net salary is at most 1.928,57 KM (above it the floor of čl. 6 st. 4 replaces the product for a policajac). -/
theorem collide_every_rank (m : Month) (ht : capReachesBase.Holds m) (hs : salary.scope m) (hb : m.fedBase = 54000)
    (hu : m.fedYears ≤ m.cantonYears) (ha : m.average ≤ 192857) : Collide salary federalCap m := by
  have hc := ranks_ge hs.1
  refine (collide_iff ht hs (by omega)).2 ?_
  have h₁ : m.coefficient * (10000 + service 50 m.fedYears) ≤ m.coefficient * (10000 + service 50 m.cantonYears) :=
    Nat.mul_le_mul_left _ (Nat.add_le_add_left (service_le (by decide) hu) _)
  have h₂ : 270 * 10000 ≤ m.coefficient * (10000 + service 50 m.cantonYears) := Nat.mul_le_mul hc (by omega)
  unfold ninetyPercent fedBasic cantonBasic seventyPercent
  rw [hb]
  generalize m.coefficient * (10000 + service 50 m.fedYears) = x at *
  generalize m.coefficient * (10000 + service 50 m.cantonYears) = y at *
  omega

/-- Wide reading, a policajac without service on either side: they collide exactly while the federal supplements are at most 41,99 KM a month. -/
theorem collide_wide_iff (m : Month) (ht : capReachesBase.Holds m) (hs : salary.scope m) (hr : m.coefficient = 270) (hb : m.fedBase = 54000)
    (hf : m.fedYears = 0) (hu : m.cantonYears = 0) (ha : m.average ≤ 192857) :
    Collide salary federalCapWide m ↔ m.fedExtras ≤ 4199 := by
  refine (collide_wide_iff_lt ht hs (by omega)).trans ?_
  unfold ninetyPercent fedBasic cantonBasic seventyPercent service
  rw [hb, hf, hu, hr]
  omega

/-- Wide reading, any rank without service on either side: a federal supplement below about 2.88 % of the federal basic salary leaves the collision in place. -/
theorem collide_wide_every_rank (m : Month) (ht : capReachesBase.Holds m) (hs : salary.scope m) (hb : m.fedBase = 54000)
    (hf : m.fedYears = 0) (hu : m.cantonYears = 0) (ha : m.average ≤ 192857) (he : 90 * m.fedExtras + 100 ≤ 1400 * m.coefficient) :
    Collide salary federalCapWide m := by
  have hc := ranks_ge hs.1
  refine (collide_wide_iff_lt ht hs (by omega)).2 ?_
  unfold ninetyPercent fedBasic cantonBasic seventyPercent
  rw [hb, hf, hu]
  simp only [service_zero]
  omega

/-- The other reading of the open term: čl. 33 st. 1 binds the canton's regulation on coefficients. With the base of 500,00 KM the coefficient 2,70 of čl. 9
gives more than the cap. No open term. -/
theorem conflict_regulation : GenuineConflict (coefficientRule (paySource "čl. 9") 20111025 2026 7) (capOnRegulation 50000) :=
  genuine_coefficient (by decide) witness witness_scope (by decide)

/-- Control: with this base a coefficient of 2,62 keeps the cap and 2,63 does not. -/
theorem highest_coefficient :
    50000 * 262 / 100 ≤ ninetyPercent (fedBasic witness) ∧ ¬ 50000 * 263 / 100 ≤ ninetyPercent (fedBasic witness) := by decide

end BihLaw.Findings.Bih2475
