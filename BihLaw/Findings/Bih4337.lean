import BihLaw.Findings.Bih4335

/-!
# BIH-4337: an adult in a social care institution whose household income is not above the minimum pension pays half of their income (Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti čl. 50 st. 3) vs pays with all of it (čl. 52 st. 2)

Formalized in MH-3748. Two articles of one act (4/25, official consolidated text).

* čl. 50 st. 1: 'Troškove smještaja u Ustanovu plaća lice koje se smješta, roditelj, usvojitelj ili srodnik koji je dužan da izdržava to lice …, ili drugo pravno ili fizičko lice koje je preuzelo obavezu plaćanja troškova smještaja.'
* st. 2: they pay 'ukoliko im mjesečni prihodi po članu domaćinstva prelaze 15% od prosječne plaće Kantona'.
* st. 3: 'Lice iz stava (1) ovog člana plaća troškove smještaja u visini od 100% pripadajućeg dijela prihoda lica koje se smješta u Ustanovu, a lice čiji ukupan prihod domaćinstva ne prelazi iznos minimalne penzije u Federaciji BiH plaća troškove
  smještaja u visini 50% pripadajućeg dijela prihoda lica koje se smješta u Ustanovu.' St. 4: the Canton bears the rest.
* čl. 52 st. 2: 'Odraslo lice smješteno u Ustanovu, dužno je plaćati cijenu smještaja svim svojim prihodima i novčanim sredstvima.' St. 3: the Canton bears the rest.
* čl. 52 st. 4: the income is reduced 'za obavezu korisnika za izdržavanje nekog od članova porodice i za iznos namijenjen ličnim potrebama korisnika smještaja'. Čl. 55 st. 2: for a pensioner '20% iznosa od penzije'.

**Who pays under čl. 50.** 'Lice koje se smješta' stands first in st. 1, so 'lice iz stava (1)' takes in the resident. If st. 3 meant only the relatives and others, nothing would collide (`no_collision_if_others_only`).

**'Pripadajući dio prihoda'.** Not defined. Read as the resident's whole income (a person alone); if it is what is left after the deductions of čl. 52 st. 4, half of that still is not all of it (`conflict_if_share_after_deductions`).

**Which is the special rule? The words do not say**, and the result turns on it.
* Taken as in the theorem, the conditions cross: the half-rate rule of st. 3 is for everyone in st. 1 with a small household income, a child with a family pension among them; čl. 52 st. 2 is for adults of any income.
* If only the adult residents are taken out of st. 3, it is the narrower rule and the half is due (`settled_if_adults_compared`).
* If čl. 50 is taken whole, as the rule on every placement and every income, čl. 52 st. 2 on adults is the narrower one and all is due (`settled_if_whole_article_compared`).
The kinds of payers in st. 1 are different persons and may be compared one by one; the division of one kind by age is not in čl. 50. That speaks for the first comparison. It is an inference.

Čl. 52 st. 1 (use of property) and čl. 50 st. 2 as an exemption below 15 % are not part of the claim.
-/

namespace BihLaw.Findings.Bih4337

open BihLaw

/-- Who pays under čl. 50 st. 1. -/
inductive Payer where
  | resident
  /-- parent, adopter, relative bound to maintain, or a person who took the duty over -/
  | other
  deriving Repr, DecidableEq

/-- A month of a placement; amounts in whole KM. -/
structure Placement where
  /-- the resident is an adult ('odraslo lice'), otherwise a child (čl. 49 st. 1) -/
  adult : Bool
  /-- the person of čl. 50 st. 1 from whom payment is asked -/
  payer : Payer
  /-- 'ukupan prihod domaćinstva' of the payer -/
  householdIncome : Nat
  minimumPension : Nat
  /-- the payer's income per household member is above 15 % of the average pay (čl. 50 st. 2) -/
  aboveThreshold : Bool
  /-- the resident's monthly income -/
  income : Nat
  /-- maintenance owed and the sum for personal needs (čl. 52 st. 4, čl. 55 st. 2) -/
  deductions : Nat
  price : Nat
  deriving Repr

/-- What is paid in the month. -/
structure Payment where
  byResident : Nat
  byOther : Nat
  deriving Repr

/-- What the payer of čl. 50 pays. -/
def Payment.of (c : Payment) : Payer → Nat
  | .resident => c.byResident
  | .other => c.byOther

def smallHousehold (s : Placement) : Prop := s.householdIncome ≤ s.minimumPension

/-- Čl. 50 st. 3, second half, with `share` for the 'pripadajući dio prihoda'. Conditions: a payer of st. 1 (every `Payer`), above the threshold of st. 2, household income not above the minimum pension. Compliant: half the share is paid, or the whole price
where that is less. -/
def halfOf (share : Placement → Nat) : Norm Placement Payment :=
  { source := Bih4335.cantonalSource "čl. 50 st. 3"
    scope := fun s => s.aboveThreshold = true ∧ smallHousehold s
    deontic := .duty fun s c => c.of s.payer = min s.price (share s / 2) }

/-- The reading taken: the share is the resident's income. -/
def half : Norm Placement Payment := halfOf (·.income)

/-- Čl. 52 st. 2 with st. 4. Condition: an adult placed in an institution. Compliant: the resident pays all income but the deductions, or the whole price where that is less. -/
def allIncome : Norm Placement Payment :=
  { source := Bih4335.cantonalSource "čl. 52 st. 2 i 4"
    scope := fun s => s.adult = true
    deontic := .duty fun s c => c.byResident = min s.price (s.income - s.deductions) }

/-- A person of 70, alone, with a pension of 600 KM, taken as the minimum pension; a fifth stays for personal needs; the place costs 1.200 KM. -/
def witness : Placement :=
  { adult := true, payer := .resident, householdIncome := 600, minimumPension := 600, aboveThreshold := true, income := 600, deductions := 120, price := 1200 }

/-- A child with a family pension, in a household with a small income: čl. 50 st. 3 and not čl. 52. -/
def child : Placement := { witness with adult := false }

/-- An adult with an income above the minimum pension: čl. 52 and not the half rate. -/
def betterOff : Placement := { witness with householdIncome := 900, income := 900, deductions := 180 }

theorem crossing (share : Placement → Nat) : ¬ MoreSpecific (halfOf share) allIncome ∧ ¬ MoreSpecific allIncome (halfOf share) :=
  ⟨not_moreSpecific_of (t := child) ⟨rfl, by show (600 : Nat) ≤ 600; decide⟩ (fun h => Bool.noConfusion h),
    not_moreSpecific_of (t := betterOff) rfl (fun h => by have : (900 : Nat) ≤ 600 := h.2; omega)⟩

theorem unsettled (share : Placement → Nat) : ¬ Settled (halfOf share) allIncome ∧ ¬ Settled allIncome (halfOf share) :=
  unsettled_within_act_of_incomparable rfl (crossing share).1 (crossing share).2 (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)

/-- The collision for every adult resident with a small household income whose income does not cover the price and whose deductions are less than half of it. -/
theorem collide (s : Placement) (hp : s.payer = .resident) (ha : s.adult = true) (ht : s.aboveThreshold = true) (hh : smallHousehold s)
    (hprice : s.income ≤ s.price) (hd : 2 * s.deductions + 1 < s.income) : Collide half allIncome s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨ht, hh⟩, Norm.applies_of_no_exceptions rfl ha, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.of s.payer = min s.price (s.income / 2) := h1
  have h2' : c.byResident = min s.price (s.income - s.deductions) := h2
  rw [hp] at h1'
  have h1'' : c.byResident = min s.price (s.income / 2) := h1'
  omega

/-- The witness in words: a person of 70, alone, lives in a home that costs 1.200 KM a month; the only income is a pension of 600 KM, no more than the minimum pension. Čl. 50 st. 3 has them pay half, 300 KM. Čl. 52 st. 2 has them pay with the whole pension
but the fifth for personal needs, 480 KM. Each article leaves the rest to the Canton. -/
theorem conflict : GenuineConflict half allIncome :=
  ⟨witness, collide witness rfl rfl rfl (by show (600 : Nat) ≤ 600; decide) (by decide) (by decide), unsettled _⟩

/-! ## Other readings and controls -/

/-- If the 'pripadajući dio' is what the deductions leave, half of it (240 KM) still is not all of it. -/
theorem conflict_if_share_after_deductions : GenuineConflict (halfOf fun s => s.income - s.deductions) allIncome := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by show (600 : Nat) ≤ 600; decide⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled _⟩
  intro c ⟨h1, h2⟩
  have h1' : c.byResident = 240 := h1
  have h2' : c.byResident = 480 := h2
  omega

/-- If čl. 50 st. 3 speaks only to the relatives and others who pay, both can be honoured. -/
theorem no_collision_if_others_only (s : Placement) (h : s.payer = .other) : ¬ Collide half allIncome s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨min s.price (s.income - s.deductions), min s.price (s.income / 2)⟩ ⟨?_, rfl⟩
  show Payment.of _ s.payer = _
  rw [h]
  rfl

/-- If half of the income were left for personal needs and maintenance, the sums would be the same. Čl. 55 st. 2 leaves a pensioner a fifth. -/
theorem no_collision_if_half_deducted (s : Placement) (h : s.income - s.deductions = s.income / 2) : ¬ Collide half allIncome s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨min s.price (s.income / 2), min s.price (s.income / 2)⟩ ⟨?_, ?_⟩
  · show Payment.of _ s.payer = _
    cases s.payer <;> rfl
  · show min s.price (s.income / 2) = min s.price (s.income - s.deductions)
    rw [h]

/-- The half rate taken for adult residents alone. -/
def halfForAdults : Norm Placement Payment :=
  { half with scope := fun s => half.scope s ∧ s.adult = true ∧ s.payer = .resident }

/-- Compared so, the half rate is the special rule and prevails. -/
theorem settled_if_adults_compared : Settled halfForAdults allIncome :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2.1, betterOff, rfl, fun h => by have : (900 : Nat) ≤ 600 := h.1.2; omega⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

/-- Čl. 50 taken whole, as the rule on the costs of every placement. -/
def wholeArticle : Norm Placement Payment :=
  { half with
    scope := fun _ => True
    deontic := .duty fun s c =>
      (s.aboveThreshold = false → c.of s.payer = 0) ∧
      (s.aboveThreshold = true → smallHousehold s → c.of s.payer = min s.price (s.income / 2)) ∧
      (s.aboveThreshold = true → ¬ smallHousehold s → c.of s.payer = min s.price s.income) }

/-- Compared so, čl. 52 st. 2 on adults is the special rule and prevails. -/
theorem settled_if_whole_article_compared : Settled allIncome wholeArticle :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, child, trivial, fun h => Bool.noConfusion h⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

end BihLaw.Findings.Bih4337
