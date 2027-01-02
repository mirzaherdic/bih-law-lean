import BihLaw.Defeasible

/-!
# BIH-4435: three years of residence for the cash aid to an unemployed mother in Kanton 10

* FF: FBiH Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine (52/22, 58/24).
  Čl. 9 st. 1: 'Prava iz ovog zakona pod uslovima utvrđenim ovim zakonom ostvaruje lice koje je državljanin Bosne i Hercegovine i koje ima
  prebivalište na teritoriji Federacije.' Čl. 17 st. 1: 'ostvaruje porodilja koja nije u radnom odnosu'. Čl. 18: 'ukoliko je prijavljen na
  evidenciji nadležne službe za zapošljavanje ili se nalazi na redovnom školovanju, odnosno ukoliko se na evidenciji Porezne uprave ne vodi kao
  zaposleno lice'. Čl. 20 st. 1: who meets čl. 18, to them 'pravo na novčanu pomoć će se priznati od dana rođenja djeteta'. Čl. 10 st. 2: the two
  rights of st. 1 'ostvaruju se pod uslovima, na način i po postupku utvrđenim ovim zakonom'.
* OD: Kanton 10, Odluka o pravu na novčanu pomoć neuposlenoj rodilji (Assembly, 6/23). Čl. 3 st. 1: 'Pravo na novčanu pomoć i jednokratnu pomoć
  ostvaruje neuposlena rodilja s prebivalištem na području Hercegbosanske županije …, ako ispunjava sljedeće uvjete: a) da ima državljanstvo B i H,
  b) da ima neprekidno prebivalište na području Hercegbosanske županije u trajanju od najmanje 3 godine prije podnošenja zahtjeva za priznanje prava,
  c) da je neuposlena osoba …'. St. 2: a mother who does not meet a and b has the right 'ako te uvjete ispunjava otac djeteta'.

**One right, or two.** The body that decides is the same in both acts (FF čl. 22 st. 2, OD čl. 6 st. 1). FF čl. 10 st. 3 lets a canton lay down 'druga
dodatna prava'. The preamble of OD (Narodne novine HBŽ 6/23, pp. 486, 487) rests it on FF 'članka 10. stavka 3. i članka 45.': additional rights, and the duty
to align cantonal rules with FF. So the text points both ways. The reading adopted is that the monthly aid of OD is the federal right and the one-off aid
of 300 KM for the newborn's equipment (OD čl. 4 st. 3), which FF does not know, is the additional one: OD čl. 1 'bliže uređuje' the right; it has FF's
name, its amount (55 % of the lowest pay: FF čl. 19, OD čl. 4 st. 2), its 12 months, its 60 days to claim with the same result of a late claim (FF čl. 20,
OD čl. 6 st. 5, 6) and its grounds of ending (FF čl. 21, OD čl. 8); the canton pays the federal right (FF čl. 29 st. 2), and OD mentions no second monthly aid.
This is an inference and no clause: `no_collision_if_additional` is the other reading.

**FF čl. 22 st. 2** ('u skladu s ovim zakonom i kantonalnim propisima') speaks of the body that decides; čl. 9, 10 st. 2 and 17 bind the conditions to
'ovim zakonom'. If it let in the canton's conditions, nothing would collide (`no_collision_if_cantonal_conditions`).

**Priority.** Two legal orders, a law and a bylaw, and no clause by which either gives way.
-/

namespace BihLaw.Findings.Bih4435

open BihLaw

/-- An unemployed mother with residence in Kanton 10 who claims the monthly aid for her child in its first year. Shared with BIH-4436. -/
structure Claim where
  /-- The mother is a citizen of BiH. -/
  motherCitizen : Bool
  /-- Her residence ('prebivalište') is in the canton, and so in the Federation. -/
  motherResident : Bool
  /-- Full months of her unbroken residence in the canton before the claim. -/
  motherMonths : Nat
  /-- The father is a citizen of BiH. -/
  fatherCitizen : Bool
  /-- Full months of his unbroken residence in the canton before the claim; 0 if he has none there. -/
  fatherMonths : Nat
  /-- She is in an employment relationship. -/
  employed : Bool
  /-- She is registered with the employment service, or in regular schooling, or not recorded by the tax administration as employed (FF čl. 18). -/
  unemploymentShown : Bool
  /-- One of the grounds that end the right, the same in both acts: employment apart, death of the child, her own request, loss of parental care,
  a placement of the child paid from a budget (FF čl. 21, OD čl. 8). -/
  rightEnded : Bool
  /-- A foreigner granted permanent stay in the Federation (FF čl. 9 st. 2). -/
  permanentStay : Bool
  /-- A foreigner who has rights on the same ground in the country of origin (FF čl. 9 st. 3). -/
  paidInCountryOfOrigin : Bool

/-- What the centre for social work or the municipal service grants. -/
structure Ruling where
  /-- The federal aid, FF čl. 10 st. 1 item b. -/
  federalAid : Bool
  /-- A further monthly right of the canton beside it, FF čl. 10 st. 3. -/
  additional : Bool

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw, act := "Odluka o pravu na novčanu pomoć neuposlenoj rodilji"
    gazette := "Narodne novine Hercegbosanske županije 6/23", article := article }

/-- The conditions of FF čl. 17 st. 1 and 18, with no ground of čl. 21. -/
def unemployedMother (s : Claim) : Prop :=
  s.employed = false ∧ s.unemploymentShown = true ∧ s.rightEnded = false

/-- FF čl. 9 st. 1, 10 st. 2, 17 st. 1, 18 and 20 st. 1 (quoted above): the body recognises the aid. `extra`: conditions a canton could add; none on
the reading adopted. -/
def federalRightWith (extra : Claim → Prop) : Norm Claim Ruling :=
  { source := federal "čl. 9 st. 1, čl. 10 st. 2, čl. 17 st. 1, čl. 18, čl. 20 st. 1"
    enacted := 20220709
    scope := fun s => (s.motherCitizen = true ∧ s.motherResident = true ∧ unemployedMother s) ∧ extra s
    deontic := .duty fun _ r => r.federalAid = true }

def federalRight : Norm Claim Ruling := federalRightWith fun _ => True

/-- OD čl. 3 st. 1 a and b, met by the mother or (st. 2) by the father. -/
def meetsCantonal (s : Claim) : Prop :=
  (s.motherCitizen = true ∧ 36 ≤ s.motherMonths) ∨ (s.fatherCitizen = true ∧ 36 ≤ s.fatherMonths)

/-- OD čl. 3 st. 1 and 2 (quoted above): an unemployed mother has the aid only if she or the father meets both conditions. `governed r`: the grant
the article speaks of. -/
def cantonalConditionsWith (governed : Ruling → Prop) : Norm Claim Ruling :=
  { source := cantonal "čl. 3 st. 1, 2"
    enacted := 20230802
    scope := fun s => s.motherResident = true ∧ s.employed = false
    deontic := .duty fun s r => governed r → meetsCantonal s }

/-- The reading adopted: the article governs the one monthly aid, which is the federal one. -/
def cantonalConditions : Norm Claim Ruling := cantonalConditionsWith fun r => r.federalAid = true

/-- A citizen registered with the employment service who moved with the child's father, also a citizen, from Mostar to Livno a year before the claim. -/
def witness : Claim :=
  { motherCitizen := true, motherResident := true, motherMonths := 12, fatherCitizen := true, fatherMonths := 12, employed := false
    unemploymentShown := true, rightEnded := false, permanentStay := false, paidInCountryOfOrigin := false }

/-- She is a citizen with residence in the Federation and is unemployed, so the federal law has the aid recognised. Neither she nor the father has lived
in the canton for three years, so the decision has it refused. -/
theorem conflict : GenuineConflict federalRight cantonalConditions :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, trivial⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => by have := h2 h1; simp [meetsCantonal, witness] at this⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- If OD čl. 3 governed only a further right of the canton (FF čl. 10 st. 3), the body could grant the federal aid and refuse the other. -/
theorem no_collision_if_additional (s : Claim) :
    ¬ Collide federalRight (cantonalConditionsWith fun r => r.additional = true) s :=
  fun ⟨_, _, h⟩ => h { federalAid := true, additional := false } ⟨rfl, fun h => absurd h Bool.false_ne_true⟩

/-- If the federal law let in the canton's conditions (FF čl. 22 st. 2 read widely), nothing would collide. -/
theorem no_collision_if_cantonal_conditions (s : Claim) : ¬ Collide (federalRightWith meetsCantonal) cantonalConditions s :=
  fun ⟨ha, _, h⟩ => h { federalAid := true, additional := false } ⟨rfl, fun _ => ha.1.2⟩

/-- Nothing collides once one of the parents, a citizen, has lived in the canton for three years. -/
theorem no_collision_after_three_years (s : Claim) (hm : meetsCantonal s) : ¬ Collide federalRight cantonalConditions s :=
  fun ⟨_, _, h⟩ => h { federalAid := true, additional := false } ⟨rfl, fun _ => hm⟩

end BihLaw.Findings.Bih4435
