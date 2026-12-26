import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2454: basic salary of a USK police officer, April to December 2024: base of 385 KM times the coefficient (agreement 15/24, decision 13/24) vs at most 90 % of the federal salary for the same post (FBiH čl. 33 st. 1; federal base 425 KM)

Formalized in MH-1841. The agreement ended on 31 December 2024: the conflict concerns the salaries of nine months of that year.

Sporazum o visini osnovice za obračun plaće policijskih službenika Uprave policije … (Službeni glasnik Unsko-sanskog kantona 15/24; "S24"):
* čl. 1: 'Ovim Sporazumom utvrđuje se visina osnovice za obračun plaće policijskih službenika … u iznosu od 385,00 KM'.
* čl. 2: 'Osnovica iz člana 1. ovog Sporazuma primjenjivat će se … od 1. 4. 2024. godine do 31. 12. 2024. godine.'

Odluka o utvrđivanju platnih razreda i koeficijenata činova … (13/24; "D24"), čl. II: ten ranks, from 6,95 to 2,70 (policajac); applied from 1 April 2024.

Kolektivni ugovor … (13/24; "KU"): čl. 27 st. 1: the basic salary is base times coefficient. St. 2: 'mjesečno za puno radno vrijeme'. St. 4: where the product
is below 70 % of the average net salary, that percentage is paid. Čl. 28 st. 3: the salary rises by 'najmanje 0,5% za svaku punu godinu staža'.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 33 st. 1: 'Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća za
  ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom nivou.'
* čl. 6 st. 1: the basic salary is base times coefficient 'i iznos povećanja ostvaren po osnovu radnog staža'. St. 3–4: the floor of 70 %.
* čl. 7 st. 2: the 'plaća' also holds the supplement of čl. 10 (st. 1: 'u iznosu do 30 %') and the pay of čl. 16. Čl. 9: the coefficients of D24 for the same ranks.

Sporazum o osnovici za obračun plaća policijskih službenika (Službene novine Federacije BiH 8/24), čl. 1, 2: a base of 425,00 KM from 1 January 2024.

**Two readings of 'plaća' in čl. 33 st. 1.** The sentence sets the canton's 'osnovna plaća' against the federal 'plaća'.
* Narrow: basic salary against basic salary (`federalCap`). They collide for every rank (`collide_every_rank`).
* Wide: the whole federal salary of čl. 7 st. 2 (`federalCapWide`). They collide only while what the federal post is paid on top of the basic salary is below
  1/153 of it, about 0,65 % (`collide_wide_iff`): 7,50 KM for a policajac.
The witness is a post without a supplement, where both readings give one cap (`conflict`, `conflict_wide`).

**Whether an agreement falls under čl. 33 st. 1**: the open term of BIH-2412, taken as a hypothesis. If the cap limits only the canton's own regulation on coefficients,
the agreement is not reached (`no_collision_if_not_reached`), but D24 is: with the agreed base its coefficients give more than 90 % (`conflict_regulation`).

Modelling choices.
* Situation: a full-time USK police officer and the federal post of the same rank, in one month.
* Conduct: the monthly basic salary the canton pays, in the sense of FBiH čl. 6 st. 1 (product and increase for service), in whole fening.
* The increases for service are facts of the situation, one for each side. Čl. 33 st. 1 compares posts, so like is set against like: the canton gives at least the federal
  rate for the same service (KU čl. 28 st. 3), and equal service removes nothing (`collide_every_rank`). KU čl. 27 st. 1 leaves the increase out of its own 'osnovna plaća'; were
  only the federal one counted, two years of service would end the collision (`no_collision_if_only_federal_service`).
* Rounding goes against the conflict: the cantonal product down, the federal one up. Without an increase every product is a whole fening.
* Two legal orders; no text says which rule gives way.
* Left out: the single payment coefficient of FBiH čl. 3 st. 2 (a percentage for a fiscal year; it could only lower the federal salary, and with it the cap).
-/

namespace BihLaw.Findings.Bih2454

open BihLaw BihLaw.Patterns

/-- One month's pay data of a full-time USK police officer and the federal post of the same rank (amounts in fening). -/
structure Month where
  year : Nat
  month : Nat
  /-- the coefficient of the rank, in hundredths: the same in D24 čl. II and FBiH čl. 9 -/
  coefficient : Nat
  /-- the federal base (FBiH čl. 8) -/
  fedBase : Nat
  /-- the increase for years of service at the federal level, in hundredths of a percent (FBiH čl. 7 st. 3: 50 a year) -/
  fedService : Nat
  /-- what the federal salary holds beyond the basic amount: supplement, overtime, … (FBiH čl. 7 st. 2) -/
  fedExtras : Nat
  /-- the increase for years of service in the canton, in hundredths of a percent (KU čl. 28 st. 3: at least 50 a year) -/
  uskService : Nat
  /-- the average net salary in the Federation, the latest published figure (FBiH čl. 6 st. 3, KU čl. 27 st. 3) -/
  average : Nat
  deriving Repr

/-- D24 čl. II: the coefficients of the ten ranks, in hundredths. -/
def ranks : List Nat := [695, 590, 490, 430, 400, 360, 330, 310, 290, 270]

/-- S24 čl. 1: 385,00 KM. -/
def uskBase : Nat := 38500

/-- 70 % of the average net salary: the least whole fening not below it. -/
def seventyPercent (m : Month) : Nat := (70 * m.average + 99) / 100

/-- What the canton's rules order: 385 KM times the coefficient, with the increase for service; rounded down. -/
def uskBasic (m : Month) : Nat := uskBase * (m.coefficient * (10000 + m.uskService)) / 1000000

/-- The federal basic salary: product and increase, rounded up, and at least 70 % of the average (FBiH čl. 6 st. 1, 3, 4). -/
def fedBasic (m : Month) : Nat :=
  max ((m.fedBase * (m.coefficient * (10000 + m.fedService)) + 999999) / 1000000) (seventyPercent m)

/-- The cap: the greatest whole fening not above 90 % of `pay`. -/
def ninetyPercent (pay : Nat) : Nat := 90 * pay / 100

def agreementSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Sporazum o visini osnovice za obračun plaće policijskih službenika Uprave policije Ministarstva unutrašnjih poslova",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/24", article := "čl. 1" }

def decisionSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Odluka o utvrđivanju platnih razreda i koeficijenata činova za policijske službenike u Upravi policije Ministarstva unutrašnjih poslova",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24", article := "čl. II" }

def kuSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24", article := "čl. 27 st. 4" }

def capSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article := "čl. 33 st. 1" }

/-- FBiH čl. 33 st. 1. Held to be met when the cap also binds a basic salary that follows from an agreement of the canton's Government on the base. -/
def capReachesAgreement : OpenTerm Month :=
  { term := "Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća"
    source := capSource
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether the cap limits every basic salary in the canton or only the canton's own regulation, nor whether an agreement on \
the base that the cantonal Government concludes with the unions is such a regulation" }

/-- S24 čl. 1 and 2 with D24 čl. II (quoted above): the basic salary is 385 KM times the coefficient.

Conditions: a police officer of the canton, full time (the situation type); a rank of D24; pay for April to December 2024 (S24 čl. 2).
Exception: KU čl. 27 st. 4, where the product is below 70 % of the average, that percentage is paid instead. -/
def agreedSalary : Norm Month (Qty .fening) :=
  { source := agreementSource
    enacted := 20240402
    scope := fun m => m.coefficient ∈ ranks ∧ m.year = 2024 ∧ 4 ≤ m.month ∧ m.month ≤ 12
    exceptions := [{ source := kuSource, holds := fun m => uskBase * m.coefficient < 70 * m.average }]
    deontic := exactly fun m => ⟨uskBasic m⟩ }

/-- FBiH čl. 33 st. 1 (quoted above), 'plaća' read as the federal basic salary.

Conditions: the same or a similar post in the canton (the situation type); the cap reaches pay set by an agreement (open term). -/
def federalCap : Norm Month (Qty .fening) :=
  { source := capSource
    enacted := 20100730
    scope := fun m => capReachesAgreement.Holds m
    deontic := atMost fun m => ⟨ninetyPercent (fedBasic m)⟩ }

/-- The same cap with 'plaća' read as the whole federal salary (FBiH čl. 7 st. 2). -/
def federalCapWide : Norm Month (Qty .fening) :=
  { federalCap with deontic := atMost fun m => ⟨ninetyPercent (fedBasic m + m.fedExtras)⟩ }

/-- A policajac (2,70) in May 2024 without service or supplement at either level; federal base 425 KM; average net salary 1.335 KM (that of March 2024). -/
def witness : Month :=
  { year := 2024, month := 5, coefficient := 270, fedBase := 42500, fedService := 0, fedExtras := 0, uskService := 0, average := 133500 }

theorem witness_amounts :
    uskBasic witness = 103950 ∧ fedBasic witness = 114750 ∧ ninetyPercent (fedBasic witness) = 103275 := by decide

theorem agreed_applies {m : Month} (hs : agreedSalary.scope m) (ha : 70 * m.average ≤ uskBase * m.coefficient) :
    agreedSalary.applies m := by
  refine ⟨hs, ?_⟩
  intro e he
  have h : e = { source := kuSource, holds := fun m => uskBase * m.coefficient < 70 * m.average } := List.mem_singleton.1 he
  subst h
  exact Nat.not_lt.2 ha

theorem clash_of_lt {v hi : Month → Qty .fening} {m : Month} (h : hi m < v m) : Deontic.Clash (exactly v) (atMost hi) m := by
  intro c ⟨h₁, h₂⟩
  have a : c = v m := h₁
  subst a
  exact absurd h₂ (Nat.not_le.2 h)

/-- In May 2024 the canton owes a policajac 385 × 2,70 = 1.039,50 KM; the federal law, **if** its cap reaches pay set by an agreement, forbids more than
1.032,75 KM (90 % of 425 × 2,70 = 1.147,50 KM). No amount honours both, and no rule orders the two legal orders' texts. -/
theorem conflict (h : Determined [capReachesAgreement] witness) : GenuineConflict agreedSalary federalCap :=
  ⟨witness, ⟨agreed_applies (show 270 ∈ ranks ∧ 2024 = 2024 ∧ 4 ≤ 5 ∧ 5 ≤ 12 by decide) (by decide),
    Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), clash_of_lt (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The witness post has no supplement, so the wide reading gives the same cap. -/
theorem conflict_wide (h : Determined [capReachesAgreement] witness) : GenuineConflict agreedSalary federalCapWide :=
  ⟨witness, ⟨agreed_applies (show 270 ∈ ranks ∧ 2024 = 2024 ∧ 4 ≤ 5 ∧ 5 ≤ 12 by decide) (by decide),
    Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), clash_of_lt (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

theorem ranks_ge {c : Nat} (h : c ∈ ranks) : 270 ≤ c := by
  simp only [ranks, List.mem_cons, List.not_mem_nil, or_false] at h
  omega

/-- Narrow reading: every rank in every month from April to December 2024, whatever the federal supplement and with any length of service for which the canton gives at least the
federal increase, as long as the average net salary is at most 1.485 KM (above it the floor of KU čl. 27 st. 4 begins to replace the product for a policajac). -/
theorem collide_every_rank (m : Month) (ht : capReachesAgreement.Holds m) (hs : agreedSalary.scope m) (hb : m.fedBase = 42500)
    (hu : m.fedService ≤ m.uskService) (ha : m.average ≤ 148500) : Collide agreedSalary federalCap m := by
  have hc := ranks_ge hs.1
  refine ⟨agreed_applies hs (by unfold uskBase; omega), Norm.applies_of_no_exceptions rfl ht, clash_of_lt ?_⟩
  show ninetyPercent (fedBasic m) < uskBasic m
  have h₁ : m.coefficient * (10000 + m.fedService) ≤ m.coefficient * (10000 + m.uskService) := Nat.mul_le_mul_left _ (by omega)
  have h₂ : 270 * 10000 ≤ m.coefficient * (10000 + m.uskService) := Nat.mul_le_mul hc (by omega)
  unfold ninetyPercent fedBasic uskBasic seventyPercent uskBase
  rw [hb]
  generalize m.coefficient * (10000 + m.fedService) = x at *
  generalize m.coefficient * (10000 + m.uskService) = y at *
  omega

/-- Wide reading, no service on either side: they collide exactly while the federal supplements stay below 1/153 (about 0,65 %) of the federal basic salary, which is 4,25 KM for
each hundredth of the coefficient. For a policajac that is 7,50 KM a month. -/
theorem collide_wide_iff (m : Month) (ht : capReachesAgreement.Holds m) (hs : agreedSalary.scope m) (hb : m.fedBase = 42500)
    (hf : m.fedService = 0) (hu : m.uskService = 0) (ha : m.average ≤ 148500) :
    Collide agreedSalary federalCapWide m ↔ 153 * m.fedExtras < 425 * m.coefficient := by
  have hc := ranks_ge hs.1
  have key : ninetyPercent (fedBasic m + m.fedExtras) < uskBasic m ↔ 153 * m.fedExtras < 425 * m.coefficient := by
    unfold ninetyPercent fedBasic uskBasic seventyPercent uskBase
    rw [hb, hf, hu]
    omega
  rw [← key]
  constructor
  · intro ⟨_, _, h⟩
    exact Nat.lt_of_not_le fun hle => h ⟨uskBasic m⟩ ⟨rfl, hle⟩
  · intro h
    exact ⟨agreed_applies hs (by unfold uskBase; omega), Norm.applies_of_no_exceptions rfl ht, clash_of_lt h⟩

/-- Control, wide reading: a federal supplement of 7,50 KM ends the collision in the witness month. -/
theorem no_collision_supplement : ¬ Collide agreedSalary federalCapWide { witness with fedExtras := 750 } :=
  fun ⟨_, _, h⟩ => h ⟨103950⟩ ⟨by decide, by show 103950 ≤ _; decide⟩

/-- Control: if only the federal increase for service were counted (FBiH čl. 6 st. 1 against KU čl. 27 st. 1), two years of service (1 %) would lift the cap above the cantonal product. -/
theorem no_collision_if_only_federal_service : ¬ Collide agreedSalary federalCap { witness with fedService := 100 } :=
  fun ⟨_, _, h⟩ => h ⟨103950⟩ ⟨by decide, by show 103950 ≤ _; decide⟩

/-- The other side of the open term: if the cap binds only the canton's regulation on coefficients, the agreement is in no conflict with it. -/
theorem no_collision_if_not_reached (m : Month) (h : ¬ capReachesAgreement.Holds m) : ¬ Collide agreedSalary federalCap m :=
  fun hc => h hc.2.1.1

/-- The agreement has ended: it orders nothing for a month after December 2024. -/
theorem no_collision_after_2024 (m : Month) (h : 2024 < m.year) : ¬ Collide agreedSalary federalCap m :=
  fun hc => absurd hc.1.1.2.1 (Nat.ne_of_gt h)

/-! ## The cap as a limit on the canton's regulation only

On the reading that leaves the agreement out, čl. 33 st. 1 tells the canton to prescribe coefficients under which the basic salary keeps the cap. D24 is that regulation.
The conduct is then the coefficient (in hundredths) the canton prescribes for the rank and applies to the month's pay, with the base of 385 KM as a fact. -/

/-- D24 čl. II. Conditions: a rank of the table; pay from April 2024 (čl. IV). Kept to 2024, while the base of S24 applies. -/
def decisionCoefficient : Norm Month Nat :=
  { source := decisionSource
    enacted := 20240322
    scope := fun m => m.coefficient ∈ ranks ∧ m.year = 2024 ∧ 4 ≤ m.month ∧ m.month ≤ 12
    deontic := .duty fun m c => c = m.coefficient }

/-- FBiH čl. 33 st. 1 as a limit on the prescribed coefficient: 385 KM times it is at most 90 % of the federal basic salary. No open term: it is the canton's own regulation. -/
def capOnRegulation : Norm Month Nat :=
  { source := capSource
    enacted := 20100730
    scope := fun _ => True
    deontic := .duty fun m c => uskBase * c / 100 ≤ ninetyPercent (fedBasic m) }

/-- With the base of 385 KM the decision's 2,70 gives 1.039,50 KM; the cap of 1.032,75 KM allows a coefficient of 2,68 at most. The clash does not vanish on the other side of the
open term, it moves to the decision (measured by the base agreed eleven days after the decision was adopted). -/
theorem conflict_regulation : GenuineConflict decisionCoefficient capOnRegulation := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show 270 ∈ ranks ∧ 2024 = 2024 ∧ 4 ≤ 5 ∧ 5 ≤ 12 by decide),
    Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have a : c = 270 := h₁
  subst a
  exact absurd h₂ (by decide)

/-- Control: 2,68 keeps the cap and 2,69 does not. -/
theorem highest_coefficient :
    uskBase * 268 / 100 ≤ ninetyPercent (fedBasic witness) ∧ ¬ uskBase * 269 / 100 ≤ ninetyPercent (fedBasic witness) := by decide

end BihLaw.Findings.Bih2454
