import BihLaw.Defeasible

/-!
# BIH-4437, cross-check (MH-3960)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

Decision of Kanton 10, čl. 3 st. 3: the father may have the aid 'samo u slijedećim slučajevima: a) smrti majke djeteta, ili b) ako
majka napusti dijete'. Federal law, čl. 17 st. 2: also where the mother 'je spriječena neposredno brinuti o djetetu'.

The decision's own list of papers, čl. 6 st. 4 f, speaks of a father's proof that the mother left the child 'ili se iz opravdanih
razloga ne može brinuti o djetetu'. That is the law's third case. The main reading keeps to čl. 3, the article on who has the
right, which closes its list with 'samo'; `no_collision_if_list_widens` is the other.

The aid of the decision is read as the federal right, not as one the canton added (law čl. 10 st. 3): the name, the share of
55 % of the lowest pay, the 60 days and the 12 months are those of the law (čl. 19, 20; decision čl. 4, 6), the cantons pay
for this right (čl. 29 st. 2) and had to align their rules with the law (čl. 45), and the decision mentions no other aid.
That is an inference; `no_collision_if_extra_right` is the other reading.
-/

namespace BihLaw.Findings.Bih4437CrossCheck

inductive Mother where
  | caring
  /-- 'nije živa'. -/
  | dead
  /-- 'napustila dijete'. -/
  | leftChild
  /-- 'spriječena neposredno brinuti o djetetu': she lives and did not leave the child, but cannot care for it. -/
  | prevented
  deriving DecidableEq

/-- A request for the cash aid by the father of a newborn. -/
structure Request where
  mother : Mother
  /-- The mother has no employment, so that the right is there to pass to him. -/
  motherEmployed : Bool
  fatherCitizenOfBiH : Bool
  /-- 'ima prebivalište na teritoriji Federacije'. -/
  fatherResidesInFederation : Bool
  fatherResidesInCanton : Bool
  /-- Full months of his uninterrupted residence in the canton before the request. -/
  fatherMonthsInCanton : Nat
  /-- Law čl. 18 for him, 'Korisnik prava … iz člana 17.'. -/
  fatherRegisteredUnemployed : Bool
  fatherInRegularSchooling : Bool
  fatherTaxRecordsEmployed : Bool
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

/-- Decision čl. 3 st. 3: the father has the right, if he meets st. 1 a) and b), 'samo' if the mother died or left the child. In
every other case his request is refused. -/
def canton : Norm Request Ruling where
  source := decision "čl. 3 st. 3"
  enacted := 20230802
  scope := fun r => decisionApplied r.requestedOn ∧ r.fatherResidesInCanton = true ∧ r.mother ≠ .dead ∧ r.mother ≠ .leftChild
  deontic := .duty fun _ c => c.cashAid = false

/-- Law čl. 17 st. 2: 'u slučaju da majka nije živa ili da je spriječena neposredno brinuti o djetetu ili da je napustila dijete,
ovo pravo može ostvariti i otac djeteta pod uslovima propisanim ovim zakonom': čl. 9 st. 1 (citizen, residence in the Federation),
18 (both limbs, the stricter reading), 20, 21. That the mother had no employment is asked too, since it is 'ovo pravo' of st. 1. -/
def federation : Norm Request Ruling where
  source := familyLaw "čl. 17 st. 2"
  enacted := 20220709
  scope := fun r => lawApplied r.requestedOn ∧ r.mother ≠ .caring ∧ r.motherEmployed = false ∧
    r.fatherCitizenOfBiH = true ∧ r.fatherResidesInFederation = true ∧
    (r.fatherRegisteredUnemployed = true ∨ r.fatherInRegularSchooling = true) ∧ r.fatherTaxRecordsEmployed = false ∧
    r.monthsSinceBirth < 12 ∧ r.noGroundOfEnd = true
  deontic := .duty fun _ c => c.cashAid = true

/-- After the birth the mother, who had no employment, lies in a coma in hospital. The father, a citizen of BiH who has lived in
Livno for ten years and is registered as unemployed, cares for the child. He asks for the aid on 1. 3. 2025, a month after the
birth. He meets items a) and b) of the decision, so only the ground of st. 3 is missing. -/
def witness : Request where
  mother := .prevented
  motherEmployed := false
  fatherCitizenOfBiH := true
  fatherResidesInFederation := true
  fatherResidesInCanton := true
  fatherMonthsInCanton := 120
  fatherRegisteredUnemployed := true
  fatherInRegularSchooling := false
  fatherTaxRecordsEmployed := false
  requestedOn := 20250301
  monthsSinceBirth := 1
  noGroundOfEnd := true

/-- The mother of `witness` lives and did not leave the child, so čl. 3 st. 3 refuses the father. She is prevented from caring for
the child, so čl. 17 st. 2 of the law gives him the aid. -/
theorem conflict : GenuineConflict canton federation := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  · simp [canton, witness, decisionApplied]
  · simp [federation, witness, lawApplied]
  · intro c ⟨h1, h2⟩
    exact Bool.noConfusion (h1.symm.trans h2)

/-- Control: in the two cases the acts share nothing collides. -/
theorem no_collision_in_shared_cases {r : Request} (h : r.mother = .dead ∨ r.mother = .leftChild) :
    ¬ Collide canton federation r :=
  fun hc => h.elim hc.1.1.2.2.1 hc.1.1.2.2.2

/-- The other reading: čl. 6 st. 4 f ('ili se iz opravdanih razloga ne može brinuti o djetetu, (odgovarajuća odluka suda, odnosno
tijela skrbništva)') shows that the decision lets the father claim in the third case too. -/
def cantonWithList : Norm Request Ruling :=
  { canton with exceptions := [{ source := decision "čl. 6 st. 4 tač. f", holds := fun r => r.mother = .prevented }] }

theorem no_collision_if_list_widens (r : Request) : ¬ Collide cantonWithList federation r := by
  intro ⟨h1, h2, _⟩
  have hp : r.mother ≠ .prevented := h1.2 _ (List.Mem.head _)
  have hd : r.mother ≠ .dead := h1.1.2.2.1
  have hl : r.mother ≠ .leftChild := h1.1.2.2.2
  have hc : r.mother ≠ .caring := h2.1.2.1
  cases hm : r.mother <;> contradiction

/-- The reading not taken: a further right of the canton (law čl. 10 st. 3), paid beside the federal aid. -/
def cantonExtra : Norm Request Ruling :=
  { canton with deontic := .duty fun _ c => c.cantonalExtra = false }

theorem no_collision_if_extra_right (r : Request) : ¬ Collide cantonExtra federation r :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4437CrossCheck
