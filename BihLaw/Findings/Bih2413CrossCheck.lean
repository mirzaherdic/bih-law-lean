import BihLaw.Defeasible

/-!
# BIH-2413, cross-check (MH-2267)

Second formalization, written without reading `BihLaw.Findings.Bih2413` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2267 and the texts in `corpus/`.

**The texts.**
* USK police agreement 13/24 čl. 28 st. 3: the salary "se uvećava za najmanje 0,5% za svaku punu godinu staža osiguranja (minuli rad),
  s tim da ukupno povećanje ne može biti veće od 20%". Čl. 9 tač. n: "staž osiguranja obuhvata staž u efektivnom trajanju i staž
  osiguranja sa uvećanim trajanjem (beneficirani staž)". Čl. 12 st. 3: "svakih efektivno provedenih 12 mjeseci na poslovima i
  zadacima računa [se] kao 16 mjeseci staža osiguranja".
* FBiH law 45/10 čl. 7 st. 3: the salary "se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može
  biti veće od 20 %". Čl. 31 st. 1: the cantonal rule on pay must "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona".

**Readings.** 'Usklađen' is read as the same increase; 'radni staž' as the time worked, without the increase in duration. The federal law
does not define 'radni staž' (its čl. 18 speaks of 'penzijski staž').

**Open.** Both readings are needed. If 'radni staž' takes in the increased duration, or if 'usklađen' asks only that the canton give no
less, one increase honours both (`compatible_if_service_is_insurance`, `compatible_if_minimum`). No clause decides either.
-/

namespace BihLaw.Findings.Bih2413CrossCheck

open BihLaw

/-- An officer whose seniority increase is determined. -/
structure Situation where
  /-- a police officer of the Uprava policije of Unsko-sanski kanton -/
  officer : Bool
  /-- the agreement is applied: from 2. 4. 2024 for three years (čl. 73), at most three months longer (čl. 70) -/
  agreementApplied : Bool
  /-- months effectively spent on police work (agreement čl. 12 st. 3, 4) -/
  policeMonths : Nat
  /-- months worked elsewhere, insured in simple duration -/
  otherMonths : Nat
  deriving DecidableEq, Repr

/-- Full years of 'radni staž', time worked. -/
def serviceYears (s : Situation) : Nat := (s.policeMonths + s.otherMonths) / 12

/-- Full years of 'staž osiguranja': 12 months of police work count as 16. -/
def insuranceYears (s : Situation) : Nat := (s.policeMonths * 16 / 12 + s.otherMonths) / 12

/-- 0,5% a year, at most 20%, in tenths of one percent. -/
def increase (years : Nat) : Nat := min (5 * years) 200

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw
    act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24"
    article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10"
    article := article }

/-- Agreement čl. 28 st. 3 with čl. 9 tač. n and 12 st. 3: 'najmanje' 0,5% a year, in all at most 20%. -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 28 st. 3, 9 tač. n, 12 st. 3"
  scope s := s.officer = true ∧ s.agreementApplied = true
  deontic := .duty fun s c => increase (insuranceYears s) ≤ c ∧ c ≤ 200

/-- 45/10 čl. 7 st. 3, binding the canton's rule through čl. 31 st. 1. -/
def federal : Norm Situation Nat where
  source := fbihSource "čl. 31 st. 1, 7 st. 3"
  scope s := s.officer = true
  deontic := .duty fun s c => c = increase (serviceYears s)

theorem conflict_at (s : Situation) (ho : s.officer = true) (ha : s.agreementApplied = true)
    (hlt : increase (serviceYears s) < increase (insuranceYears s)) : GenuineConflictAt agreement federal s := by
  refine ⟨⟨⟨⟨ho, ha⟩, ?_⟩, ⟨ho, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro c h
    have h₁ : increase (insuranceYears s) ≤ c := h.1.1
    have h₂ : c = increase (serviceYears s) := h.2
    omega

/-- Three years of police work, nothing before: four years of insurance. At least 2% under the agreement, 1,5% under the federal law. -/
def witness : Situation := ⟨true, true, 36, 0⟩

theorem conflict : GenuineConflict agreement federal :=
  ⟨witness, conflict_at witness rfl rfl (by decide)⟩

/-- Control: at the ceiling (40 years of police work) both give 20%. -/
theorem compatible_at_ceiling : increase (serviceYears ⟨true, true, 480, 0⟩) = increase (insuranceYears ⟨true, true, 480, 0⟩) := by decide

/-- Control: if 'radni staž' is the same time as 'staž osiguranja', 0,5% a year honours both. -/
theorem compatible_if_service_is_insurance (s : Situation) :
    ∃ c, (increase (insuranceYears s) ≤ c ∧ c ≤ 200) ∧ c = increase (insuranceYears s) :=
  ⟨_, ⟨Nat.le_refl _, Nat.min_le_right _ _⟩, rfl⟩

/-- Control: if the federal figure is the least the canton must give, the full 20% honours both. -/
theorem compatible_if_minimum (s : Situation) :
    ∃ c, (increase (insuranceYears s) ≤ c ∧ c ≤ 200) ∧ increase (serviceYears s) ≤ c ∧ c ≤ 200 :=
  ⟨200, ⟨Nat.min_le_right _ _, Nat.le_refl _⟩, Nat.min_le_right _ _, Nat.le_refl _⟩

end BihLaw.Findings.Bih2413CrossCheck
