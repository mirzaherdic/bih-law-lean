import BihLaw.Defeasible

/-!
# BIH-4313: two years of residence for the maternity benefit of an unemployed mother in Posavina Canton

* FF: FBiH Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine (52/22, 58/24).
  Čl. 9 st. 1: 'Prava iz ovog zakona pod uslovima utvrđenim ovim zakonom ostvaruje lice koje je državljanin Bosne i Hercegovine i koje ima
  prebivalište na teritoriji Federacije.' Čl. 17 st. 1: 'ostvaruje porodilja koja nije u radnom odnosu'. Čl. 18: 'ukoliko je prijavljen na
  evidenciji nadležne službe za zapošljavanje ili se nalazi na redovnom školovanju, odnosno ukoliko se na evidenciji Porezne uprave ne vodi kao
  zaposleno lice'. Čl. 10 st. 2: 'Prava iz stava (1) ovoga člana ostvaruju se pod uslovima, na način i po postupku utvrđenim ovim zakonom.'
* KP: Županija Posavska, Zakon o zaštiti obitelji s djecom (9/26). Čl. 32 st. 1: 'Pravo na porodiljnu naknadu ostvaruje nezaposlena majka s
  prebivalištem na području Županije, ako ispunjava sljedeće uvjete: a) da ima državljanstvo Bosne i Hercegovine, b) da ima neprekidno prebivalište
  na području Županije najmanje dvije godine prije podnošenja zahtjeva za priznavanje prava.' St. 2: a mother who does not meet them 'pravo …
  može ostvariti ukoliko uvjete iz stavka (1) ispunjava otac djeteta'.

**One right, not two.** FF čl. 10 st. 3 lets a canton add 'druga dodatna prava od onih utvrđenih ovim zakonom'. The cantonal benefit is read as the
federal one, for these reasons: the same person, the same conditions of unemployment (KP čl. 33, FF čl. 18, almost word for word), the same amount
(55 % of the lowest pay: KP čl. 34, FF čl. 19), the same time limit to claim (60 days) and the same centre; FF čl. 29 st. 2 has the cantonal budget pay the
federal right, and FF čl. 45 ordered the canton to align its law; KP (čl. 9, 32 to 37) and its rulebook 12/26 (čl. 3) know one benefit for unemployed mothers
and nowhere mention another that the same centre would pay. 'Druga' rights are others than those of st. 1. This is an inference from the texts, not a
clause: `no_collision_if_additional` is the other reading.

**FF čl. 22 st. 2** ('u skladu s ovim zakonom i kantonalnim propisima') speaks of the body that decides; čl. 9, 10 st. 2 and 17 each bind the conditions to
'ovim zakonom'. If it let in cantonal conditions, nothing would collide (`no_collision_if_cantonal_conditions`).

**Priority.** Two legal orders and no clause by which either gives way.
-/

namespace BihLaw.Findings.Bih4313

open BihLaw

/-- An unemployed mother with residence in Posavina Canton who claims the benefit for a child in its first year. Shared with BIH-4314. -/
structure Claim where
  /-- The mother is a citizen of BiH. -/
  motherCitizen : Bool
  /-- Her residence ('prebivalište', for a foreigner permanent stay) is in the canton, and so in the Federation. -/
  motherResident : Bool
  /-- Full months of her unbroken residence in the canton before the claim. -/
  motherMonths : Nat
  /-- The father is a citizen of BiH. -/
  fatherCitizen : Bool
  /-- Full months of his unbroken residence in the canton before the claim; 0 if he has none there. -/
  fatherMonths : Nat
  /-- She is in an employment relationship. -/
  employed : Bool
  /-- She is registered with the employment service, or in regular schooling, or not recorded by the tax administration as employed
  (FF čl. 18, KP čl. 33: joined by 'ili' and 'odnosno'). -/
  unemploymentShown : Bool
  /-- A ground that ends the right in both laws: death of the child, loss of parental care, her own request (FF čl. 21, KP čl. 36). -/
  rightEnded : Bool
  /-- The child is in a foster family or a home (KP čl. 36 e; FF čl. 21 e only if a budget bears the cost). -/
  childPlaced : Bool
  /-- A foreigner granted permanent stay in the Federation (FF čl. 9 st. 2). -/
  permanentStay : Bool
  /-- Her employment for a fixed time ran out during the maternity leave (KP čl. 25). -/
  fixedTermRanOut : Bool
  /-- She already had the right by a decision under the rules before KP (KP čl. 48). -/
  earlierDecision : Bool

/-- What is granted to her. -/
structure Grant where
  /-- The federal benefit, FF čl. 10 st. 1 item b. -/
  federalBenefit : Bool
  /-- A further cantonal right beside it, FF čl. 10 st. 3. -/
  additional : Bool

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Posavske 9/26", article := article }

/-- The conditions of FF čl. 17 st. 1 and 18, with no ground of čl. 21. A placed child is left out altogether: whether it ends the federal right is
the subject of BIH-4318. -/
def unemployedMother (s : Claim) : Prop :=
  s.employed = false ∧ s.unemploymentShown = true ∧ s.rightEnded = false ∧ s.childPlaced = false

/-- FF čl. 9 st. 1, 10 st. 2, 17 st. 1 and 18 (quoted above). `extra`: conditions a canton could add; none on the reading adopted. -/
def federalRightWith (extra : Claim → Prop) : Norm Claim Grant :=
  { source := federal "čl. 9 st. 1, čl. 10 st. 2, čl. 17 st. 1, čl. 18"
    enacted := 20220709
    scope := fun s => (s.motherCitizen = true ∧ s.motherResident = true ∧ unemployedMother s) ∧ extra s
    deontic := .permission fun _ g => g.federalBenefit = true }

def federalRight : Norm Claim Grant := federalRightWith fun _ => True

/-- KP čl. 32 st. 1 a and b, met by the mother or (st. 2) by the father. -/
def meetsCantonal (s : Claim) : Prop :=
  (s.motherCitizen = true ∧ 24 ≤ s.motherMonths) ∨ (s.fatherCitizen = true ∧ 24 ≤ s.fatherMonths)

/-- KP čl. 32 st. 1 and 2 (quoted above): an unemployed mother has the benefit only if she or the father meets both conditions. `barred g`: what the
article refuses. Exceptions: KP čl. 25 st. 1 (a fixed-term contract that ran out: the benefit 'kao neuposlena majka' for the rest of the leave) and
čl. 48 (rights under earlier decisions go on). -/
def cantonalConditionsWith (barred : Grant → Prop) : Norm Claim Grant :=
  { source := cantonal "čl. 32 st. 1, 2"
    enacted := 20260723
    scope := fun s => s.motherResident = true ∧ s.employed = false
    exceptions :=
      [ { source := cantonal "čl. 25 st. 1", holds := fun s => s.fixedTermRanOut = true },
        { source := cantonal "čl. 48", holds := fun s => s.earlierDecision = true } ]
    deontic := .duty fun s g => barred g → meetsCantonal s }

/-- The reading adopted: the article governs the one benefit, which is the federal one. -/
def cantonalConditions : Norm Claim Grant := cantonalConditionsWith fun g => g.federalBenefit = true

theorem cantonal_applies {barred : Grant → Prop} {s : Claim} (hr : s.motherResident = true) (he : s.employed = false)
    (hf : s.fixedTermRanOut = false) (hd : s.earlierDecision = false) : (cantonalConditionsWith barred).applies s := by
  refine ⟨⟨hr, he⟩, ?_⟩
  intro e h
  simp only [cantonalConditionsWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h <;> subst h <;> simp_all

/-- A citizen registered with the employment service who moved with the child's father from Tuzla to Orašje a year before the claim. -/
def witness : Claim :=
  { motherCitizen := true, motherResident := true, motherMonths := 12, fatherCitizen := true, fatherMonths := 12, employed := false
    unemploymentShown := true, rightEnded := false, childPlaced := false, permanentStay := false, fixedTermRanOut := false
    earlierDecision := false }

/-- She is a citizen with residence in the Federation and is unemployed, so the federal law gives her the benefit. Neither she nor the father has lived
in the canton for two years, so the cantonal law refuses it. -/
theorem conflict : GenuineConflict federalRight cantonalConditions :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, trivial⟩, cantonal_applies rfl rfl rfl rfl,
      { federalBenefit := true, additional := false }, rfl,
      fun h => by have := h rfl; simp [meetsCantonal, witness] at this⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- If KP čl. 32 governed only a further right of the canton (FF čl. 10 st. 3), the federal benefit would stay open and nothing would collide. -/
theorem no_collision_if_additional (s : Claim) :
    ¬ GenuineConflictAt { federalRight with deontic := .permission fun _ g => g.federalBenefit = true ∧ g.additional = false }
      (cantonalConditionsWith fun g => g.additional = true) s := by
  intro ⟨⟨_, _, g, hg, hn⟩, _⟩
  exact hn fun h => absurd (hg.2.symm.trans h) Bool.false_ne_true

/-- If the federal law let in the canton's conditions (FF čl. 22 st. 2 read widely), nothing would collide. -/
theorem no_collision_if_cantonal_conditions (s : Claim) : ¬ Collide (federalRightWith meetsCantonal) cantonalConditions s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2

/-- Nothing collides once one of the parents, a citizen, has lived in the canton for two years. -/
theorem no_collision_after_two_years (s : Claim) (h : meetsCantonal s) : ¬ Collide federalRight cantonalConditions s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih4313
