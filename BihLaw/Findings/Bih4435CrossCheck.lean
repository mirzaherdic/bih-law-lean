import BihLaw.Defeasible

/-!
# BIH-4435, cross-check (MH-3960)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

Decision of Kanton 10, čl. 3: the aid needs citizenship and an uninterrupted residence of at least three years in the canton
before the request, met by the mother (st. 1) or by the father (st. 2). Federal law, čl. 9 st. 1, 17 st. 1, 18: a citizen with
residence in the Federation who gave birth and has no employment, under the conditions of that law, which ask for no length of
residence and no residence in one canton (čl. 10 st. 2: 'pod uslovima … utvrđenim ovim zakonom').

The aid of the decision is read as the federal right, not as one the canton added (law čl. 10 st. 3): the name, the share of
55 % of the lowest pay, the 60 days and the 12 months are those of the law (čl. 19, 20; decision čl. 4, 6), the cantons pay
for this right (čl. 29 st. 2) and had to align their rules with the law (čl. 45), and the decision mentions no other aid.
That is an inference; `no_collision_if_extra_right` is the other reading.
-/

namespace BihLaw.Findings.Bih4435CrossCheck

structure Parent where
  citizenOfBiH : Bool
  /-- 'prebivalište na području Hercegbosanske županije' on the day of the request. -/
  residesInCanton : Bool
  /-- Full months of uninterrupted residence in the canton before the request. -/
  monthsInCanton : Nat

/-- A request for the cash aid by the mother of a newborn. -/
structure Request where
  mother : Parent
  father : Parent
  /-- 'ima prebivalište na teritoriji Federacije'. -/
  motherResidesInFederation : Bool
  /-- She is in an employment relationship. -/
  motherEmployed : Bool
  /-- 'prijavljen na evidenciji nadležne službe za zapošljavanje'. -/
  registeredUnemployed : Bool
  /-- 'na redovnom školovanju'. -/
  inRegularSchooling : Bool
  /-- 'na evidenciji Porezne uprave … vodi kao zaposleno lice'. -/
  taxRecordsEmployed : Bool
  /-- The day of the request, `YYYYMMDD`. -/
  requestedOn : Nat
  /-- Full months since the birth (law čl. 20 st. 4: the aid lasts at most 12 months from it). -/
  monthsSinceBirth : Nat
  /-- None of the grounds of čl. 21 tač. b, d, e: the child lives, parental care has not ended, and the child is not
  placed in foster care or an institution at public cost. -/
  noGroundOfEnd : Bool

/-- What the first-instance body (centre for social work or municipal service, decision čl. 6 st. 1, law čl. 22 st. 2)
decides on the request. -/
structure Ruling where
  /-- The cash aid of the federal law čl. 10 st. 1 tač. b is recognised. -/
  cashAid : Bool
  /-- A further right the canton added under čl. 10 st. 3 is recognised. Used only in a control. -/
  cantonalExtra : Bool
  deriving DecidableEq

def decision (article : String) : Source where
  jurisdiction := .canton "10"
  rank := .bylaw
  act := "Odluka o pravu na novčanu pomoć neuposlenoj rodilji"
  gazette := "Narodne novine Hercegbosanske županije 6/23"
  article := article

def familyLaw (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 52/22, 58/24"
  article := article

/-- Both acts are applied to the request: the law from 9. 10. 2022 (published 1. 7. 2022, in force on the eighth day,
applied three months later, čl. 50), the decision from 2. 8. 2023 (published 25. 7. 2023, čl. 12). -/
def lawApplied (d : Nat) : Prop := 20221009 ≤ d
def decisionApplied (d : Nat) : Prop := 20230802 ≤ d

/-- Decision čl. 3 st. 1: 'a) da ima državljanstvo B i H, b) da ima neprekidno prebivalište na području Hercegbosanske županije
u trajanju od najmanje 3 godine prije podnošenja zahtjeva za priznanje prava'. -/
def conditionsAB (p : Parent) : Prop :=
  p.citizenOfBiH = true ∧ p.residesInCanton = true ∧ 36 ≤ p.monthsInCanton

/-- Decision čl. 3 st. 1, 2: the aid is for an unemployed mother with residence in the canton 'ako ispunjava sljedeće uvjete';
if she does not meet a) and b) she 'može ostvariti ako te uvjete ispunjava otac djeteta'. So the request of an unemployed mother
is refused when neither parent meets them. (She is the one who asks; st. 3 and 4 are about the father and the guardian.) -/
def canton : Norm Request Ruling where
  source := decision "čl. 3 st. 1 tač. b, st. 2"
  enacted := 20230802
  scope := fun r => decisionApplied r.requestedOn ∧ r.mother.residesInCanton = true ∧ r.motherEmployed = false ∧
    ¬ conditionsAB r.mother ∧ ¬ conditionsAB r.father
  deontic := .duty fun _ c => c.cashAid = false

/-- Law čl. 9 st. 1 ('lice koje je državljanin Bosne i Hercegovine i koje ima prebivalište na teritoriji Federacije'), 17 st. 1
('porodilja koja nije u radnom odnosu'), 18 (registered as unemployed or in regular schooling, 'odnosno ukoliko se na evidenciji
Porezne uprave ne vodi kao zaposleno lice': both are asked here, the stricter reading), 20 st. 1 ('pravo na novčanu pomoć će se
priznati'), st. 4 (twelve months), 21. -/
def federation : Norm Request Ruling where
  source := familyLaw "čl. 9 st. 1; čl. 10 st. 2; čl. 17 st. 1; čl. 18; čl. 20 st. 1"
  enacted := 20220709
  scope := fun r => lawApplied r.requestedOn ∧ r.mother.citizenOfBiH = true ∧ r.motherResidesInFederation = true ∧
    r.motherEmployed = false ∧ (r.registeredUnemployed = true ∨ r.inRegularSchooling = true) ∧
    r.taxRecordsEmployed = false ∧ r.monthsSinceBirth < 12 ∧ r.noGroundOfEnd = true
  deontic := .duty fun _ c => c.cashAid = true

/-- A couple, both citizens of BiH, moved from Mostar to Livno two years before the birth. The mother has no employment and is
registered with the employment service. She asks for the aid on 1. 3. 2025, a month after the birth. -/
def witness : Request where
  mother := ⟨true, true, 24⟩
  father := ⟨true, true, 24⟩
  motherResidesInFederation := true
  motherEmployed := false
  registeredUnemployed := true
  inRegularSchooling := false
  taxRecordsEmployed := false
  requestedOn := 20250301
  monthsSinceBirth := 1
  noGroundOfEnd := true

theorem canton_applies : canton.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [canton, witness, decisionApplied, conditionsAB])

theorem federation_applies : federation.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [federation, witness, lawApplied])

/-- The mother of `witness` is refused under the decision, since neither parent has lived in the canton for three years. Under
the law she meets every condition and the aid is recognised. The two are of different legal orders; the law has no clause that
gives way to a canton's own conditions, and a decision of the canton stands below the law it carries out. -/
theorem conflict : GenuineConflict canton federation := by
  refine ⟨witness, ⟨canton_applies, federation_applies, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.symm.trans h2)

/-- Control: three years of residence of either parent, if a citizen, take the case out of the refusal. -/
theorem no_collision_after_three_years {r : Request} (h : conditionsAB r.mother ∨ conditionsAB r.father) :
    ¬ Collide canton federation r :=
  fun hc => h.elim hc.1.1.2.2.2.1 hc.1.1.2.2.2.2

/-- The reading not taken: the decision gives a further right of the canton (law čl. 10 st. 3) and its conditions are for that
one only. The federal aid is then paid beside it. -/
def cantonExtra : Norm Request Ruling :=
  { canton with deontic := .duty fun _ c => c.cantonalExtra = false }

theorem no_collision_if_extra_right (r : Request) : ¬ Collide cantonExtra federation r :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, rfl⟩

/-- The reading not taken: čl. 22 st. 2 ('odlučuje … u skladu s ovim zakonom i kantonalnim propisima') lets a canton add
conditions. It speaks of who decides, and asks for the law's conditions too ('u skladu s ovim zakonom i'). -/
def federationYielding : Norm Request Ruling :=
  { federation with yields := fun src => src.act = (decision "").act }

theorem not_genuine_if_canton_may_add_conditions : ¬ GenuineConflict canton federationYielding := by
  intro ⟨_, _, h, _⟩
  refine h ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, canton, federationYielding, federation, familyLaw, decision])
  | posterior => exact absurd hp.1 (by simp [SameOrder, canton, federationYielding, federation, familyLaw, decision])
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with hp | hp
    · exact hp
    · exact hp.1

end BihLaw.Findings.Bih4435CrossCheck
