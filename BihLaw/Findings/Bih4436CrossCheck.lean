import BihLaw.Defeasible

/-!
# BIH-4436, cross-check (MH-3960)

Second formalization, made from the claim and the acts alone (`docs/method/cross-check.md`).

Decision of Kanton 10, čl. 3 st. 1 a, st. 2: the mother, or the father in her place, must be a citizen of BiH. Federal law, čl. 9
st. 2: the rights belong also to a foreign national with permanent residence in the Federation, under the conditions of the law
and if the same right is regulated by an agreement on social insurance between BiH and the country of origin or residence.

The agreement with the Federal Republic of Yugoslavia (čl. 2 st. 1) covers the rules in BiH on 'novčanoj naknadi u vezi sa
materinstvom i dodatku na djecu'. Whether that is 'isto pravo' as the aid to an unemployed mother, and whether the agreement holds
for the mother's country today, is left to the body that decides (`sameRight`).

The aid of the decision is read as the federal right, not as one the canton added (law čl. 10 st. 3): the name, the share of
55 % of the lowest pay, the 60 days and the 12 months are those of the law (čl. 19, 20; decision čl. 4, 6), the cantons pay
for this right (čl. 29 st. 2) and had to align their rules with the law (čl. 45), and the decision mentions no other aid.
That is an inference; `no_collision_if_extra_right` is the other reading.
-/

namespace BihLaw.Findings.Bih4436CrossCheck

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
  /-- 'kojemu je odobren stalni boravak na teritoriji Federacije'. -/
  motherPermanentStayInFederation : Bool
  /-- She has shown that she receives nothing on the same ground in her country (law čl. 9 st. 3). -/
  noSameBenefitAbroad : Bool
  /-- She has been granted international protection (law čl. 9 st. 4: a rule of its own). -/
  internationalProtection : Bool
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

/-- Law čl. 9 st. 2, the link to an agreement. -/
def sameRight : OpenTerm Request where
  term := "ukoliko je isto pravo regulisano sporazumom o socijalnom osiguranju između Bosne i Hercegovine i zemlje porijekla odnosno mjesta prebivališta stranog državljanina"
  source := familyLaw "čl. 9 st. 2"
  decidedBy := "the centre for social work or municipal service that decides in the first instance (čl. 22 st. 2), the cantonal ministry on appeal"
  why := "the agreements name fields of law ('novčanoj naknadi u vezi sa materinstvom'), not the aid of čl. 17; whether that is the same right, and with which countries an older agreement is in force, is for the body to find"

/-- Decision čl. 3 st. 1: 'a) da ima državljanstvo B i H, b) da ima neprekidno prebivalište na području Hercegbosanske županije
u trajanju od najmanje 3 godine'. -/
def conditionsAB (p : Parent) : Prop :=
  p.citizenOfBiH = true ∧ p.residesInCanton = true ∧ 36 ≤ p.monthsInCanton

/-- Decision čl. 3 st. 1, 2: an unemployed mother with residence in the canton who is no citizen of BiH is refused, unless the
father meets a) and b). -/
def canton : Norm Request Ruling where
  source := decision "čl. 3 st. 1 tač. a, st. 2"
  enacted := 20230802
  scope := fun r => decisionApplied r.requestedOn ∧ r.mother.residesInCanton = true ∧ r.motherEmployed = false ∧
    r.mother.citizenOfBiH = false ∧ ¬ conditionsAB r.father
  deontic := .duty fun _ c => c.cashAid = false

/-- Law čl. 9 st. 2: 'Izuzetno od stava (1) …, stranom državljaninu kojemu je odobren stalni boravak na teritoriji Federacije,
pripadaju prava iz ovog zakona pod uslovima utvrđenim ovim zakonom i ukoliko je isto pravo regulisano sporazumom …', with st. 3
(no benefit on the same ground abroad), st. 4 (persons under international protection follow another rule), and the conditions
of čl. 17 st. 1, 18, 20 and 21. -/
def federation : Norm Request Ruling where
  source := familyLaw "čl. 9 st. 2"
  enacted := 20220709
  scope := fun r => lawApplied r.requestedOn ∧ r.mother.citizenOfBiH = false ∧ r.motherPermanentStayInFederation = true ∧
    sameRight.Holds r ∧ r.noSameBenefitAbroad = true ∧ r.internationalProtection = false ∧
    r.motherEmployed = false ∧ (r.registeredUnemployed = true ∨ r.inRegularSchooling = true) ∧
    r.taxRecordsEmployed = false ∧ r.monthsSinceBirth < 12 ∧ r.noGroundOfEnd = true
  deontic := .duty fun _ c => c.cashAid = true

/-- A couple from Belgrade, both citizens of Serbia only, have lived in Livno for six years with permanent stay. The mother has no
employment, is registered with the employment service and receives nothing for the birth in Serbia. She asks for the aid on
1. 3. 2025, a month after the birth. Six years: the three years of item b) play no part. -/
def witness : Request where
  mother := ⟨false, true, 72⟩
  father := ⟨false, true, 72⟩
  motherPermanentStayInFederation := true
  noSameBenefitAbroad := true
  internationalProtection := false
  motherEmployed := false
  registeredUnemployed := true
  inRegularSchooling := false
  taxRecordsEmployed := false
  requestedOn := 20250301
  monthsSinceBirth := 1
  noGroundOfEnd := true

/-- If the same right is regulated by an agreement with her country, the mother of `witness` has the aid under the law. The
decision refuses it, since neither she nor the father is a citizen of BiH. -/
theorem conflict (h : Determined [sameRight] witness) : GenuineConflict canton federation := by
  have h' : sameRight.Holds witness := h _ (by simp)
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  · simp [canton, witness, decisionApplied, conditionsAB]
  · exact ⟨by show 20221009 ≤ 20250301; decide, rfl, rfl, h', rfl, rfl, rfl, Or.inl rfl, rfl, by decide, rfl⟩
  · intro c ⟨h1, h2⟩
    exact Bool.noConfusion (h1.symm.trans h2)

/-- Control: without such an agreement the law gives her nothing, and nothing collides. -/
theorem no_collision_without_agreement {r : Request} (h : ¬ sameRight.Holds r) : ¬ Collide canton federation r :=
  fun hc => h hc.2.1.1.2.2.2.1

/-- Control: a father who is a citizen and has lived in the canton for three years opens the right under the decision. -/
theorem no_collision_if_father_qualifies {r : Request} (h : conditionsAB r.father) : ¬ Collide canton federation r :=
  fun hc => hc.1.1.2.2.2.2 h

/-- The reading not taken: a further right of the canton (law čl. 10 st. 3), paid beside the federal aid. -/
def cantonExtra : Norm Request Ruling :=
  { canton with deontic := .duty fun _ c => c.cantonalExtra = false }

theorem no_collision_if_extra_right (r : Request) : ¬ Collide cantonExtra federation r :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, rfl⟩

/-- The other reading, which no words exclude: the agreement's equal treatment (čl. 4 st. 1: 'Prilikom primjene pravnih propisa jedne
države ugovornice, državljani druge države ugovornice su izjednačeni sa njenim državljanima'; 'pravni propisi' are also 'podzakonski i
drugi opšti akti' in the fields it covers, čl. 1 st. 1 item 2) is read into item a), so that she counts as a citizen if the same
right is regulated by the agreement. Item b) then still asks for three years. (Narrowed after the comparison with the first module:
the exception first left out item b).) -/
def cantonEqualTreatment : Norm Request Ruling :=
  { canton with exceptions := [{
      source := { jurisdiction := .state, rank := .law,
                  act := "Sporazum između Bosne i Hercegovine i Savezne Republike Jugoslavije o socijalnom osiguranju",
                  gazette := "Službeni glasnik BiH – Međunarodni ugovori 16/03", article := "čl. 4 st. 1" }
      holds := fun r => sameRight.Holds r ∧ 36 ≤ r.mother.monthsInCanton }] }

/-- On that reading the hypothesis of `conflict` is what removes it: no mother with three years in the canton is refused. -/
theorem no_collision_if_equal_treatment_read_in {r : Request} (h : 36 ≤ r.mother.monthsInCanton) :
    ¬ Collide cantonEqualTreatment federation r :=
  fun hc => hc.1.2 _ (List.Mem.head _) ⟨hc.2.1.1.2.2.2.1, h⟩

end BihLaw.Findings.Bih4436CrossCheck
