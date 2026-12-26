import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2470: basic salary of a ZDK police officer, 1 January to 31 December 2024: base of 415,00 KM times the coefficient (budget execution law čl. 18 st. 1) vs at most 90 % of the federal salary for the same post (FBiH čl. 33 st. 1; federal base 425,00 KM)

Formalized in MH-1855.

Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za 2024. godinu (Službene novine Zeničko-dobojskog kantona 21/23, 4/24, 12/24):
* čl. 18 st. 1: 'Visina osnovice za obračun plaća policijskih službenika Zeničko-dobojskog kantona, utvrđuje se u skladu sa članom 8. Zakona o plaćama i naknadama policijskih
  službenika … u iznosu od 415,00 KM, u periodu od 01.01. do 31.12.2024. godine.' (the amount by 4/24, in force 24 February 2024; 379,50 KM before).

Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25):
* čl. 6 st. 1: the basic salary is the base times the coefficient of čl. 9, with the increase for service of čl. 7 st. 3 (0,6 % a year, at most 20 %).
* čl. 6 st. 3–4: where the product is below 70 % of the average net salary, that percentage is paid.
* čl. 8: the Government and the union agree the base. Čl. 9: ten ranks, from 6,95 to 2,70 (policajac).

Sporazum o osnovici za obračun plaća policijskih službenika (Službene novine Federacije BiH 8/24), čl. 1, 2: 'Utvrđuje se osnovica u iznosu od 425,00 KM', from 1 January 2024.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 33 st. 1: 'Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća za
  ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom nivou.'
* čl. 6 st. 1, 3, 4: as the cantonal čl. 6. Čl. 7 st. 3: 0,5 % a year, at most 20 %. Čl. 9: the same coefficients for the ten ranks.
* čl. 7 st. 2: the 'plaća' also holds the supplement of čl. 10 (st. 1: 'u iznosu do 30 %') and the pay of čl. 16.

**Two readings of 'plaća' in čl. 33 st. 1** (as in BIH-2454). The sentence sets the canton's 'osnovna plaća' against the federal 'plaća'.
Narrow: basic salary against basic salary (`federalCap`); they collide for every rank (`collide_every_rank`). Wide: the whole federal salary of čl. 7 st. 2
(`federalCapWide`); they collide only while the federal post is paid little on top of the basic salary (`collide_wide_iff`, `collide_wide_every_rank`).
The witness is a post without a supplement, where both readings give one cap.

**Whether the cap reaches the act on the base**: the open term of BIH-2412 and BIH-2454, taken as a hypothesis. There the base stood in an agreement; here it stands in a law of the
canton. That is a 'propis' of the canton, and čl. 31 st. 1 has a 'kantonalni propis' set the 'visina' of the salaries, which speaks for the cap reaching it; but čl. 33 st. 1 names
only the regulation on coefficients. If the cap binds only that one, the canton's čl. 9 collides instead, with the base as a fact (`conflict_regulation`).

Modelling choices, for BIH-2470 to BIH-2474.
* Situation: a full-time police officer of the canton and the federal post of the same rank, in one month. Conduct: the monthly basic salary the canton pays, in whole fening.
* Both sides count the increase for service in the basic salary (čl. 6 st. 1 of each law), so like is set against like; with equal or longer service in the canton the excess stays.
* Rounding goes against the conflict: the cantonal product down, the federal one up.
* Two legal orders; no text says which rule gives way.
* Left out: payment only up to the planned funds (a rule on budget execution that lowers no salary by its own words), and the single payment coefficient of FBiH čl. 3 st. 2
  and SBK čl. 3 st. 2 (a percentage for a fiscal year, if macroeconomic stability asks for it): the federal one could only lower the cap, the SBK one the salary paid.
-/

namespace BihLaw.Findings.Bih2470

open BihLaw BihLaw.Patterns

/-- One month's pay data of a full-time cantonal police officer and the federal post of the same rank (amounts in fening). -/
structure Month where
  year : Nat
  month : Nat
  /-- the coefficient of the rank, in hundredths: the same in the canton's čl. 9 and FBiH čl. 9 -/
  coefficient : Nat
  /-- the federal base (FBiH čl. 8) -/
  fedBase : Nat
  /-- full years of service of the officer in the canton -/
  cantonYears : Nat
  /-- full years of service at the federal post -/
  fedYears : Nat
  /-- what the federal salary holds beyond the basic amount: supplement, overtime, … (FBiH čl. 7 st. 2) -/
  fedExtras : Nat
  /-- the average net salary in the Federation, the latest published figure (čl. 6 st. 3 of the federal and the cantonal laws) -/
  average : Nat
  deriving Repr

/-- The coefficients of the ten ranks (čl. 9 of the ZDK and SBK laws, FBiH čl. 9 grades II to XI), in hundredths. -/
def ranks : List Nat := [695, 590, 490, 430, 400, 360, 330, 310, 290, 270]

/-- The increase for service in hundredths of a percent: `rate` for each full year, at most 20 % (čl. 7 st. 3 of each law). -/
def service (rate years : Nat) : Nat := min (rate * years) 2000

/-- 70 % of the average net salary: the least whole fening not below it. -/
def seventyPercent (m : Month) : Nat := (70 * m.average + 99) / 100

/-- What the canton's rules order: base times coefficient, with the increase for service; rounded down. -/
def cantonBasic (base rate : Nat) (m : Month) : Nat :=
  base * (m.coefficient * (10000 + service rate m.cantonYears)) / 1000000

/-- The federal basic salary: product and increase, rounded up, and at least 70 % of the average (FBiH čl. 6 st. 1, 3, 4; 0,5 % a year). -/
def fedBasic (m : Month) : Nat :=
  max ((m.fedBase * (m.coefficient * (10000 + service 50 m.fedYears)) + 999999) / 1000000) (seventyPercent m)

/-- The cap: the greatest whole fening not above 90 % of `pay`. -/
def ninetyPercent (pay : Nat) : Nat := 90 * pay / 100

def capSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article := "čl. 33 st. 1" }

/-- FBiH čl. 33 st. 1. Held to be met when the cap also binds a basic salary that follows from the act by which the canton sets the base. -/
def capReachesBase : OpenTerm Month :=
  { term := "Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća"
    source := capSource
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether the cap limits every basic salary in the canton or only the canton's regulation on coefficients, and the base stands \
in another act, the canton's yearly law on the execution of the budget" }

/-- The canton's basic salary: base times coefficient, for the months the budget law names.

Conditions: a police officer of the canton, full time (the situation type); a rank of čl. 9; a month in the period of the base.
Exception: čl. 6 st. 4 of the canton's police pay law, where the product is below 70 % of the average, that percentage is paid instead.
`over`: what the act says it goes before (SBK čl. 57; nothing in the ZDK laws). -/
def cantonalSalary (src floor : Source) (enacted base rate year first : Nat) (over : Source → Prop) : Norm Month (Qty .fening) :=
  { source := src
    enacted := enacted
    overrides := over
    scope := fun m => m.coefficient ∈ ranks ∧ m.year = year ∧ first ≤ m.month ∧ m.month ≤ 12
    exceptions := [{ source := floor, holds := fun m => base * m.coefficient < 70 * m.average }]
    deontic := exactly fun m => ⟨cantonBasic base rate m⟩ }

/-- FBiH čl. 33 st. 1 (quoted above), 'plaća' read as the federal basic salary.

Conditions: the same or a similar post in the canton (the situation type); the cap reaches pay that follows from the act on the base (open term). -/
def federalCap : Norm Month (Qty .fening) :=
  { source := capSource
    enacted := 20100730
    scope := fun m => capReachesBase.Holds m
    deontic := atMost fun m => ⟨ninetyPercent (fedBasic m)⟩ }

/-- The same cap with 'plaća' read as the whole federal salary (FBiH čl. 7 st. 2). -/
def federalCapWide : Norm Month (Qty .fening) :=
  { federalCap with deontic := atMost fun m => ⟨ninetyPercent (fedBasic m + m.fedExtras)⟩ }

/-- The coefficients the canton prescribes (čl. 9 of its police pay law), applied to pay in the same months. -/
def coefficientRule (src : Source) (enacted year first : Nat) : Norm Month Nat :=
  { source := src
    enacted := enacted
    scope := fun m => m.coefficient ∈ ranks ∧ m.year = year ∧ first ≤ m.month ∧ m.month ≤ 12
    deontic := .duty fun m c => c = m.coefficient }

/-- FBiH čl. 33 st. 1 as a limit on the prescribed coefficient: with the canton's base it gives at most 90 % of the federal basic salary.
No open term: čl. 9 is the canton's own regulation on coefficients. -/
def capOnRegulation (base : Nat) : Norm Month Nat :=
  { source := capSource
    enacted := 20100730
    scope := fun _ => True
    deontic := .duty fun m c => base * c / 100 ≤ ninetyPercent (fedBasic m) }

section General

variable {src floor : Source} {enacted base rate year first : Nat} {over : Source → Prop} {m : Month}

theorem clash_iff {v hi : Month → Qty .fening} : Deontic.Clash (exactly v) (atMost hi) m ↔ hi m < v m := by
  constructor
  · intro h
    exact Nat.lt_of_not_le fun hle => h (v m) ⟨rfl, hle⟩
  · intro h c ⟨h₁, h₂⟩
    have a : c = v m := h₁
    subst a
    exact absurd h₂ (Nat.not_le.2 h)

theorem salary_applies (hs : (cantonalSalary src floor enacted base rate year first over).scope m) (ha : 70 * m.average ≤ base * m.coefficient) :
    (cantonalSalary src floor enacted base rate year first over).applies m := by
  refine ⟨hs, ?_⟩
  intro e he
  have h : e = { source := floor, holds := fun m => base * m.coefficient < 70 * m.average } := List.mem_singleton.1 he
  subst h
  exact Nat.not_lt.2 ha

theorem collide_iff (ht : capReachesBase.Holds m) (hs : (cantonalSalary src floor enacted base rate year first over).scope m)
    (ha : 70 * m.average ≤ base * m.coefficient) :
    Collide (cantonalSalary src floor enacted base rate year first over) federalCap m ↔ ninetyPercent (fedBasic m) < cantonBasic base rate m :=
  ⟨fun h => clash_iff.1 h.2.2, fun h => ⟨salary_applies hs ha, Norm.applies_of_no_exceptions rfl ht, clash_iff.2 h⟩⟩

theorem collide_wide_iff_lt (ht : capReachesBase.Holds m) (hs : (cantonalSalary src floor enacted base rate year first over).scope m)
    (ha : 70 * m.average ≤ base * m.coefficient) :
    Collide (cantonalSalary src floor enacted base rate year first over) federalCapWide m ↔
      ninetyPercent (fedBasic m + m.fedExtras) < cantonBasic base rate m :=
  ⟨fun h => clash_iff.1 h.2.2, fun h => ⟨salary_applies hs ha, Norm.applies_of_no_exceptions rfl ht, clash_iff.2 h⟩⟩

/-- The other side of the open term: if the cap binds only the canton's regulation on coefficients, the act on the base is in no conflict with it. -/
theorem no_collision_if_not_reached (h : ¬ capReachesBase.Holds m) :
    ¬ Collide (cantonalSalary src floor enacted base rate year first over) federalCap m :=
  fun hc => h hc.2.1.1

theorem genuine_coefficient {src : Source} {enacted base year first : Nat} (hj : src.jurisdiction ≠ .fbih) (m : Month)
    (hs : (coefficientRule src enacted year first).scope m) (h : ninetyPercent (fedBasic m) < base * m.coefficient / 100) :
    GenuineConflict (coefficientRule src enacted year first) (capOnRegulation base) := by
  refine ⟨m, ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne hj (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have a : c = m.coefficient := h₁
  subst a
  exact absurd h₂ (Nat.not_le.2 h)

theorem ranks_ge {c : Nat} (h : c ∈ ranks) : 270 ≤ c := by
  simp only [ranks, List.mem_cons, List.not_mem_nil, or_false] at h
  omega

theorem service_zero (rate : Nat) : service rate 0 = 0 := by simp [service]

/-- Equal or longer service in the canton gives at least the federal increase, at any yearly rate of 0,5 % or more. -/
theorem service_le {rate a b : Nat} (hr : 50 ≤ rate) (h : a ≤ b) : service 50 a ≤ service rate b := by
  have := Nat.mul_le_mul hr h
  unfold service
  omega

end General

end BihLaw.Findings.Bih2470

namespace BihLaw.Findings.Bih2470

open BihLaw BihLaw.Patterns

def baseSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za 2024. godinu",
    gazette := "Službene novine Zeničko-dobojskog kantona 21/23, 4/24, 12/24", article := "čl. 18 st. 1" }

def paySource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25", article := article }

/-- čl. 18 st. 1 with čl. 6 and 9 of the police pay law (quoted above): 415,00 KM times the coefficient, for 1 January to 31 December 2024. -/
def salary : Norm Month (Qty .fening) :=
  cantonalSalary baseSource (paySource "čl. 6 st. 4") 20231230 41500 60 2024 1 (fun _ => False)

/-- A policajac (2,70) in September 2024 without service or supplement at either level; average net salary that of July 2024. -/
def witness : Month :=
  { year := 2024, month := 9, coefficient := 270, fedBase := 42500, cantonYears := 0, fedYears := 0, fedExtras := 0, average := 138700 }

theorem witness_amounts :
    cantonBasic 41500 60 witness = 112050 ∧ fedBasic witness = 114750 ∧ ninetyPercent (fedBasic witness) = 103275 := by decide

theorem witness_scope : salary.scope witness :=
  show 270 ∈ ranks ∧ 2024 = 2024 ∧ 1 ≤ 9 ∧ 9 ≤ 12 by decide

/-- The canton owes the policajac 1.120,50 KM; the federal law, **if** its cap reaches pay that follows from the act on the base, forbids more than
1.032,75 KM (90 % of 1.147,50 KM). No amount honours both, and no rule orders the two legal orders' texts. -/
theorem conflict (h : Determined [capReachesBase] witness) : GenuineConflict salary federalCap :=
  ⟨witness, (collide_iff (h _ (List.mem_singleton.2 rfl)) witness_scope (by decide)).2 (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The witness post has no supplement, so the wide reading gives the same cap. -/
theorem conflict_wide (h : Determined [capReachesBase] witness) : GenuineConflict salary federalCapWide :=
  ⟨witness, (collide_wide_iff_lt (h _ (List.mem_singleton.2 rfl)) witness_scope (by decide)).2 (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Narrow reading: every rank in every month of the period, whatever the federal supplement, with equal or longer service in the canton, as long as the average
net salary is at most 1.600,71 KM (above it the floor of čl. 6 st. 4 replaces the product for a policajac). -/
theorem collide_every_rank (m : Month) (ht : capReachesBase.Holds m) (hs : salary.scope m) (hb : m.fedBase = 42500)
    (hu : m.fedYears ≤ m.cantonYears) (ha : m.average ≤ 160071) : Collide salary federalCap m := by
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

/-- Wide reading, a policajac without service on either side: they collide exactly while the federal supplements are at most 97,49 KM a month. -/
theorem collide_wide_iff (m : Month) (ht : capReachesBase.Holds m) (hs : salary.scope m) (hr : m.coefficient = 270) (hb : m.fedBase = 42500)
    (hf : m.fedYears = 0) (hu : m.cantonYears = 0) (ha : m.average ≤ 160071) :
    Collide salary federalCapWide m ↔ m.fedExtras ≤ 9749 := by
  refine (collide_wide_iff_lt ht hs (by omega)).trans ?_
  unfold ninetyPercent fedBasic cantonBasic seventyPercent service
  rw [hb, hf, hu, hr]
  omega

/-- Wide reading, any rank without service on either side: a federal supplement below about 8.50 % of the federal basic salary leaves the collision in place. -/
theorem collide_wide_every_rank (m : Month) (ht : capReachesBase.Holds m) (hs : salary.scope m) (hb : m.fedBase = 42500)
    (hf : m.fedYears = 0) (hu : m.cantonYears = 0) (ha : m.average ≤ 160071) (he : 90 * m.fedExtras + 100 ≤ 3250 * m.coefficient) :
    Collide salary federalCapWide m := by
  have hc := ranks_ge hs.1
  refine (collide_wide_iff_lt ht hs (by omega)).2 ?_
  unfold ninetyPercent fedBasic cantonBasic seventyPercent
  rw [hb, hf, hu]
  simp only [service_zero]
  omega

/-- The other reading of the open term: čl. 33 st. 1 binds the canton's regulation on coefficients. With the base of 415,00 KM the coefficient 2,70 of čl. 9
gives more than the cap. No open term. -/
theorem conflict_regulation : GenuineConflict (coefficientRule (paySource "čl. 9") 20171208 2024 1) (capOnRegulation 41500) :=
  genuine_coefficient (by decide) witness witness_scope (by decide)

/-- Control: with this base a coefficient of 2,48 keeps the cap and 2,49 does not. -/
theorem highest_coefficient :
    41500 * 248 / 100 ≤ ninetyPercent (fedBasic witness) ∧ ¬ 41500 * 249 / 100 ≤ ninetyPercent (fedBasic witness) := by decide

end BihLaw.Findings.Bih2470
