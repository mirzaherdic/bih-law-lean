import BihLaw.Defeasible

/-!
# BIH-3482, blind cross-check (MH-2553)

Independent second formalization, from the claim and the corpus text only. Čl. 225 grades the theft of energy twice: by the offender
(st. 2, the final customer) and by the value (st. 4, over 10.000 KM and over 50.000 KM). Neither paragraph says what holds when both
grounds are met, and for 10.000 to 50.000 KM the value paragraph has the lower floor. Čl. 52 st. 1 binds the court to 'granicama koje su
zakonom propisane za to krivično djelo'. The witness sentence lies below a floor, so mitigation (čl. 53, 54) is written as an exception.
-/

namespace BihLaw.Findings.Bih3482CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- One theft of electricity, heat or natural gas by one offender. -/
structure Situation where
  /-- an act of st. 1: connecting against the rules, using energy without or past the meters, or using it without authorisation in another way -/
  stealsEnergy : Bool
  /-- 'krajnji kupac' (st. 2) -/
  finalCustomer : Bool
  /-- 'vrijednost ukradene električne energije, toplotne energije ili prirodnog gasa', in fening -/
  valueFening : Nat
  /-- 'pravno lice' as offender (st. 6) -/
  legalPerson : Bool
  /-- a ground for a sentence below the range (čl. 53) -/
  mitigated : Bool

/-- A sentence: prison in full months, with or without a fine beside it. -/
structure Penalty where
  months : Nat
  fine : Bool

/-- Čl. 225 st. 2: 'kaznom zatvora od jedne do pet godina i novčanom kaznom'. -/
def CustomerBand (p : Penalty) : Prop := 12 ≤ p.months ∧ p.months ≤ 60 ∧ p.fine = true

/-- Čl. 225 st. 4: over 10.000 KM 'kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom', over 50.000 KM 'kaznom zatvora od
dvije do osam godina i novčanom kaznom'. -/
def ValueBand (valueFening : Nat) (p : Penalty) : Prop :=
  p.fine = true ∧
    if 5000000 < valueFening then 24 ≤ p.months ∧ p.months ≤ 96 else 6 ≤ p.months ∧ p.months ≤ 60

/-- Čl. 53 and 54: with a ground for mitigation the court may go below the range. -/
def mitigation : Exception Situation := { source := kz "čl. 53, čl. 54", holds := fun s => s.mitigated = true }

/-- Čl. 225 st. 2: 'Ako je učinilac djela iz stava 1. ovog člana krajnji kupac'. A legal person has the penalties of st. 6. -/
def customer : Norm Situation Penalty where
  source := kz "čl. 225 st. 2, čl. 52 st. 1"
  scope s := s.stealsEnergy = true ∧ s.finalCustomer = true
  exceptions := [mitigation, { source := kz "čl. 225 st. 6", holds := fun s => s.legalPerson = true }]
  deontic := .duty fun _ p => CustomerBand p

/-- Čl. 225 st. 4: 'Ako vrijednost ukradene … prelazi iznos od 10.000 KM, učinilac će se kazniti'. It names 'učinilac' without
limiting it to an offender who is no final customer. Prison cannot be imposed on a legal person, so the scope asks for a natural one. -/
def value : Norm Situation Penalty where
  source := kz "čl. 225 st. 4, čl. 52 st. 1"
  scope s := s.stealsEnergy = true ∧ 1000000 < s.valueFening ∧ s.legalPerson = false
  exceptions := [mitigation]
  deontic := .permission fun s p => ValueBand s.valueFening p

/-- A household customer takes electricity worth 20.000 KM past the meter. -/
def witness : Situation :=
  { stealsEnergy := true, finalCustomer := true, valueFening := 2000000, legalPerson := false, mitigated := false }

/-- Only st. 4: the same by a person who is no customer. -/
def noCustomer : Situation := { witness with finalCustomer := false }

/-- Only st. 2: the customer takes electricity worth 500 KM. -/
def smallTheft : Situation := { witness with valueFening := 50000 }

/-- The grounds (who steals, how much) cross, in one article with no clause on priority. -/
theorem unsettled : ¬ Settled value customer ∧ ¬ Settled customer value :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noCustomer)
      (by simp [value, noCustomer, witness]) (by simp [customer, noCustomer]))
    (not_moreSpecific_of (t := smallTheft)
      (by simp [customer, smallTheft, witness]) (by simp [value, smallTheft]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A household customer takes electricity worth 20.000 KM past the meter, with no ground for mitigation. As a final customer the
person falls under st. 2, by the value under the first half of st. 4. Eight months of prison with a fine lie in the range of st. 4 and
below the floor of st. 2. -/
theorem conflict : GenuineConflict value customer := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨8, true⟩, ?_, ?_⟩, unsettled⟩
  · simp [value, witness]
  · simp [value, mitigation, witness]
  · simp [customer, witness]
  · simp [customer, mitigation, witness]
  · simp [ValueBand, witness]
  · simp [CustomerBand]

/-- The same customer, over 50.000 KM: seven years lie in the range of st. 4 and above the ceiling of st. 2. -/
theorem conflict_over_50000 : GenuineConflict value customer := by
  refine ⟨{ witness with valueFening := 6000000 }, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨84, true⟩, ?_, ?_⟩, unsettled⟩
  · simp [value, witness]
  · simp [value, mitigation, witness]
  · simp [customer, witness]
  · simp [customer, mitigation, witness]
  · simp [ValueBand]
  · simp [CustomerBand]

/-- St. 4 read as grading only the offence of st. 1, whose floor it repeats, with the customer left to st. 2. -/
def valueWithoutCustomers : Norm Situation Penalty :=
  { value with exceptions := [mitigation, { source := kz "čl. 225 st. 2", holds := fun s => s.finalCustomer = true }] }

/-- Control: on that reading nothing collides. But then a customer who steals over 50.000 KM would face at most five years where
anyone else faces eight, and st. 4 does not name st. 1. -/
theorem not_genuine_if_customers_left_to_st2 : ¬ GenuineConflict valueWithoutCustomers customer := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact ha.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) hb.1.2

/-- Control: every sentence st. 2 allows is allowed by st. 4 too up to 50.000 KM, so a court that keeps to st. 2 breaks neither. The
conflict is that st. 4 allows what st. 2 forbids. -/
theorem customer_band_inside (v : Nat) (hv : v ≤ 5000000) (p : Penalty) (h : CustomerBand p) : ValueBand v p := by
  obtain ⟨h1, h2, h3⟩ := h
  refine ⟨h3, ?_⟩
  rw [if_neg (by omega)]
  omega

end BihLaw.Findings.Bih3482CrossCheck
