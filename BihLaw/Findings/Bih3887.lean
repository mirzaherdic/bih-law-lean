import BihLaw.Defeasible

/-!
# BIH-3887: compensation of a disabled person for bodily impairment: exempt from enforcement (Brčko Zakon o izvršnom postupku čl. 155 tač. 2) vs enforcement up to one half for maintenance and like claims (čl. 157 st. 4)

Formalized in MH-2615. Službeni glasnik Brčko distrikta BiH 29/26 (official consolidated text); the articles read as in the law as adopted (39/13).

* Čl. 155 tač. 2: 'Izuzeti su od izvršenja: … primanja po osnovu nadoknade zbog tjelesnog oštećenja prema propisima o invalidskom osiguranju'. The list writes an exception where it means one (tač. 7: pay of convicts, 'osim, za potraživanja po osnovu zakonskog izdržavanja'); this point has none.
* Čl. 157 st. 4: 'Izvršenje na primanje invalida po osnovu novčane nadoknade za fizičko oštećenje i dodatak za tuđu pomoć i njegu može se sprovesti samo radi naplate potraživanja po osnovu zakonskog izdržavanja, nadoknade štete nastale zbog narušavanja zdravlja ili smanjenja odnosno gubitka radne sposobnosti i naknade štete za izgubljeno izdržavanje zbog smrti davaoca izdržavanja, i to do iznosa od jedne polovine tog primanja.'
* Čl. 157 st. 1 limits enforcement on salaries and pensions only, so it adds nothing here.

**What collides.** For a claim for maintenance, čl. 157 st. 4 lets half of the compensation be taken; by čl. 155 tač. 2 nothing of it can be.

**The words meet.** 'Naknada za tjelesno oštećenje' is the name of a right from pension and disability insurance: FBiH Zakon o zdravstvenom osiguranju čl. 29 st. 1 ('Korisnicima novčane naknade za tjelesno oštećenje prema propisima o penzijskom i invalidskom osiguranju'), FBiH Zakon o
penzijskom i invalidskom osiguranju čl. 133 st. 2. The FBiH law on war veterans calls its own benefit 'lična invalidnina' (čl. 8, 12). So čl. 157 st. 4 cannot easily be meant for other laws alone (`no_collision_if_only_other_laws`). The Brčko law writes 'tjelesno oštećenje' in the list and 'fizičko oštećenje' in čl. 157 st. 4. The two words mean the same, and no text read in `corpus/` gives them different meanings; a reader who sees two different rights here has a further ground for `no_collision_if_only_other_laws`. These are laws of another legal order, used only for how the words are used.

**Readings of the conditions.** No words decide between them; they are the main objection.
1. *Taken:* each rule as written. čl. 155 tač. 2: this compensation under the insurance rules, whatever the claim. čl. 157 st. 4: a compensation for impairment or a supplement for care, under any rules, and one of the three claims. The conditions cross.
2. *Only the shared income compared:* čl. 157 st. 4 needs in addition one of the three claims; it is narrower and prevails (`settled_if_only_shared_income`).
3. *The claims as part of what čl. 157 st. 4 allows, not as a condition:* its income is wider (the supplement for care, other laws), so čl. 155 tač. 2 is narrower and prevails (`settled_if_claim_in_conduct`). čl. 157 st. 4 keeps the supplement for care.
Readings 2 and 3 give opposite results.
-/

namespace BihLaw.Findings.Bih3887

/-- What the disabled person receives. -/
inductive Income where
  /-- compensation for bodily impairment under the rules on disability insurance -/
  | impairmentInsurance
  /-- compensation for bodily impairment under other rules -/
  | impairmentOther
  /-- supplement for another person's help and care -/
  | careSupplement
  deriving Repr, DecidableEq

/-- Enforcement on a monthly income of a disabled person. -/
structure Case where
  income : Income
  /-- the claim is for statutory maintenance, for damage from harm to health or lost ability to work, or for maintenance lost by the provider's death -/
  threeClaims : Bool
  /-- the monthly income, in fening -/
  monthly : Nat
  deriving Repr

/-- The amount taken each month, in fening. -/
abbrev Taken := Nat

def law (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine", gazette := "Službeni glasnik Brčko distrikta BiH 29/26", article }

/-- Čl. 155 tač. 2 (quoted above): this income, whatever the claim. -/
def exempt : Norm Case Taken :=
  { source := law "čl. 155 tač. 2"
    scope := fun i => i.income = .impairmentInsurance
    deontic := .duty fun _ c => c = 0 }

/-- Čl. 157 st. 4 (quoted above): both kinds of income, under any rules; only the three claims; up to one half. -/
def upToHalf : Norm Case Taken :=
  { source := law "čl. 157 st. 4"
    scope := fun i => (i.income = .impairmentInsurance ∨ i.income = .impairmentOther ∨ i.income = .careSupplement) ∧ i.threeClaims = true
    deontic := .permission fun i c => 2 * c ≤ i.monthly }

/-- 300 KM a month for bodily impairment under the insurance rules; a claim for maintenance. -/
def witness : Case := ⟨.impairmentInsurance, true, 30000⟩

/-- The witness in words: a child enforces a judgment for maintenance on the 300 KM a month its parent receives for a bodily impairment under the rules on disability insurance. čl. 157 st. 4 lets the court take up to 150 KM; by čl. 155 tač. 2 the income is exempt and nothing can be taken. -/
theorem conflict : GenuineConflict upToHalf exempt :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, 15000,
      (by decide : 2 * 15000 ≤ 30000), (by decide : ¬ (15000 : Nat) = 0)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.careSupplement, true, 30000⟩) ⟨Or.inr (Or.inr rfl), rfl⟩ (fun h => Income.noConfusion h))
      (not_moreSpecific_of (t := ⟨.impairmentInsurance, false, 30000⟩) rfl (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- For any other claim nothing collides: both provisions keep the income out of enforcement. -/
theorem no_collision_for_other_claims (i : Case) (h : i.threeClaims = false) : ¬ Collide upToHalf exempt i :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

/-- The supplement for care is not in the list of exempt income. -/
theorem no_collision_on_care_supplement (i : Case) (h : i.income = .careSupplement) : ¬ Collide upToHalf exempt i :=
  fun hc => Income.noConfusion (h.symm.trans hc.2.1.1)

/-- Not taken: čl. 157 st. 4 for impairment under other laws, and the supplement for care, only. -/
def upToHalfOtherLaws : Norm Case Taken :=
  { upToHalf with scope := fun i => (i.income = .impairmentOther ∨ i.income = .careSupplement) ∧ i.threeClaims = true }

theorem no_collision_if_only_other_laws (i : Case) : ¬ Collide upToHalfOtherLaws exempt i :=
  fun hc => hc.1.1.1.elim (fun h => Income.noConfusion (h.symm.trans hc.2.1.1)) (fun h => Income.noConfusion (h.symm.trans hc.2.1.1))

/-- Reading 2: čl. 157 st. 4 compared for the shared income alone. -/
def upToHalfShared : Norm Case Taken :=
  { upToHalf with scope := fun i => i.income = .impairmentInsurance ∧ i.threeClaims = true }

theorem settled_if_only_shared_income : Settled upToHalfShared exempt :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨.impairmentInsurance, false, 0⟩, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading 3: the three claims belong to what čl. 157 st. 4 allows. -/
def upToHalfClaimInConduct : Norm Case Taken :=
  { source := law "čl. 157 st. 4"
    scope := fun i => i.income = .impairmentInsurance ∨ i.income = .impairmentOther ∨ i.income = .careSupplement
    deontic := .permission fun i c => i.threeClaims = true ∧ 2 * c ≤ i.monthly }

theorem settled_if_claim_in_conduct : Settled exempt upToHalfClaimInConduct :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h, ⟨.careSupplement, true, 0⟩, Or.inr (Or.inr rfl), fun h => Income.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3887
