import BihLaw.Defeasible

/-!
# BIH-4475: a year of residence for the support of an unemployed mother in Zapadnohercegovački kanton

* FF: FBiH Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine (52/22, 58/24).
  Čl. 9 st. 1: 'Prava iz ovog zakona pod uslovima utvrđenim ovim zakonom ostvaruje lice koje je državljanin Bosne i Hercegovine i koje ima
  prebivalište na teritoriji Federacije.' Čl. 17 st. 1: 'ostvaruje porodilja koja nije u radnom odnosu'. Čl. 18: 'ukoliko je prijavljen na
  evidenciji nadležne službe za zapošljavanje ili se nalazi na redovnom školovanju, odnosno ukoliko se na evidenciji Porezne uprave ne vodi kao
  zaposleno lice'. Čl. 10 st. 2: 'Prava iz stava (1) ovoga člana ostvaruju se pod uslovima, na način i po postupku utvrđenim ovim zakonom.'
* ZZ: Županija Zapadnohercegovačka, Zakon o zaštiti obitelji s djecom (22/22, 14/23, 2/25). Čl. 30 st. 4: 'Novčanu potporu iz stavka (1) ovoga članka može ostvariti
  žena-majka ako ona i otac djeteta imaju prebivalište u Županiji najmanje godinu dana prije rođenja djeteta.' St. 5: 'za samohrane majke nije potreban dokaz o prebivalištu
  oca djeteta'. St. 6: her residence 'može biti i kraće od godinu dana ukoliko otac djeteta ima prebivalište u Županiji najmanje godinu dana prije rođenja djeteta'.

**What st. 4 to 6 come to.** Unless the mother is a single mother, the father's year decides alone: with it she needs none (st. 6), without it her own does not help (st. 4). So a mother who
has lived in the canton all her life is refused too when the father moved there lately (`conflict_lifelong_resident`).

**One right, not two.** FF čl. 10 st. 3 lets a canton add 'druga dodatna prava'. The cantonal support is read as the federal aid: the same person; the same proof of unemployment
(instruction 24/22 čl. 16 st. 2 d); the same 60 days and the same centre; the same payer, the budget of the canton (FF čl. 29 st. 2, ZZ čl. 45 st. 2); an amount with the floor of FF čl. 19, 55 % of the
lowest pay (ZZ čl. 31 st. 2); the claimant declares that she receives no maternity benefit on another ground (instruction čl. 16 st. 2 e) and ZZ čl. 4 st. 5 refuses a
right used under other rules; FF čl. 45 ordered the canton to align. For the other side: ZZ čl. 10 leaves only the child allowance to the federal law and has this support 'pod uvjetima …
utvrđenim ovim Zakonom', and its amount may be higher. An inference: `no_collision_if_additional` is the other reading.

**FF čl. 22 st. 2** ('u skladu s ovim zakonom i kantonalnim propisima') speaks of the body that decides. If it let in cantonal conditions, nothing would collide
(`no_collision_if_cantonal_conditions`).

**Priority.** Two legal orders. ZZ čl. 1 st. 2 has the federal law applied to questions 'koja nisu uređena ovim Zakonom'; residence is regulated, so it gives way nowhere here.
-/

namespace BihLaw.Findings.Bih4475

open BihLaw

/-- An unemployed mother with residence in the canton who claims the support within 60 days of the birth. -/
structure Claim where
  /-- The mother is a citizen of BiH. -/
  motherCitizen : Bool
  /-- Her residence ('prebivalište') is in the canton, and so in the Federation. -/
  motherResident : Bool
  /-- Full months of her residence in the canton before the birth. -/
  motherMonths : Nat
  /-- Full months of the father's residence in the canton before the birth; 0 if he has none there. -/
  fatherMonths : Nat
  /-- She is a 'samohrana majka' (ZZ čl. 30 st. 5). -/
  singleMother : Bool
  /-- She is in an employment relationship. -/
  employed : Bool
  /-- She is registered with the employment service, or in regular schooling, or not recorded by the tax administration as employed (FF čl. 18). -/
  unemploymentShown : Bool
  /-- A ground that ends the federal right (FF čl. 21): death of the child, her own request, loss of parental care, the child placed at public cost. -/
  rightEnded : Bool
  /-- Her employment for a fixed time ran out during the maternity leave (ZZ čl. 25 st. 3). -/
  fixedTermRanOut : Bool

/-- What is granted to her. -/
structure Grant where
  /-- The federal aid, FF čl. 10 st. 1 item b. -/
  federalAid : Bool
  /-- A further cantonal right beside it, FF čl. 10 st. 3. -/
  additional : Bool

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25", article := article }

/-- FF čl. 9 st. 1, 10 st. 2, 17 st. 1 and 18 (quoted above), with no ground of čl. 21. `extra`: conditions a canton could add; none on the reading adopted. -/
def federalRightWith (extra : Claim → Prop) : Norm Claim Grant :=
  { source := federal "čl. 9 st. 1, čl. 10 st. 2, čl. 17 st. 1, čl. 18"
    enacted := 20220709
    scope := fun s => (s.motherCitizen = true ∧ s.motherResident = true ∧ s.employed = false ∧ s.unemploymentShown = true ∧ s.rightEnded = false) ∧ extra s
    deontic := .permission fun _ g => g.federalAid = true }

def federalRight : Norm Claim Grant := federalRightWith fun _ => True

/-- ZZ čl. 30 st. 4, or st. 5, or st. 6 (quoted above). -/
def meetsCantonal (s : Claim) : Prop :=
  (12 ≤ s.motherMonths ∧ 12 ≤ s.fatherMonths) ∨ (s.singleMother = true ∧ 12 ≤ s.motherMonths) ∨ 12 ≤ s.fatherMonths

/-- ZZ čl. 30 st. 4 to 6: an unemployed mother has the support only on these conditions. `barred g`: what the article refuses. Exception: čl. 25 st. 3, a mother whose fixed-term contract ran out
'može ostvariti pravo na potporu … za ostatak trajanja porodiljnog dopusta'. -/
def residenceRuleWith (barred : Grant → Prop) : Norm Claim Grant :=
  { source := cantonal "čl. 30 st. 4, 5, 6"
    enacted := 20220810
    scope := fun s => s.motherResident = true ∧ s.employed = false
    exceptions := [{ source := cantonal "čl. 25 st. 3", holds := fun s => s.fixedTermRanOut = true }]
    deontic := .duty fun s g => barred g → meetsCantonal s }

/-- The reading adopted: the article governs the one aid, which is the federal one. -/
def residenceRule : Norm Claim Grant := residenceRuleWith fun g => g.federalAid = true

theorem cantonal_applies {barred : Grant → Prop} {s : Claim} (hr : s.motherResident = true) (he : s.employed = false)
    (hf : s.fixedTermRanOut = false) : (residenceRuleWith barred).applies s := by
  refine ⟨⟨hr, he⟩, ?_⟩
  intro e h
  rw [List.mem_singleton.1 h]
  exact fun h' => Bool.false_ne_true (hf.symm.trans h')

/-- A citizen registered with the employment service who moved with the child's father from Mostar to Široki Brijeg six months before the birth. -/
def witness : Claim :=
  { motherCitizen := true, motherResident := true, motherMonths := 6, fatherMonths := 6, singleMother := false, employed := false
    unemploymentShown := true, rightEnded := false, fixedTermRanOut := false }

theorem unsettled : ¬ Settled federalRight residenceRule ∧ ¬ Settled residenceRule federalRight :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- She is a citizen with residence in the Federation and is unemployed, so the federal law gives her the aid. Neither she nor the father has lived in the canton for a year, so the cantonal law
refuses it. -/
theorem conflict : GenuineConflict federalRight residenceRule :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, trivial⟩, cantonal_applies rfl rfl rfl,
      { federalAid := true, additional := false }, rfl,
      fun h => by have := h rfl; simp [meetsCantonal, witness] at this⟩,
    unsettled⟩

/-- The same for a mother who has lived in the canton for thirty years and lives there with the father, who came from Mostar six months before the birth. -/
theorem conflict_lifelong_resident : GenuineConflictAt federalRight residenceRule { witness with motherMonths := 360 } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, trivial⟩, cantonal_applies rfl rfl rfl,
      { federalAid := true, additional := false }, rfl,
      fun h => by have := h rfl; simp [meetsCantonal, witness] at this⟩,
    unsettled⟩

/-! ## Other readings and controls -/

/-- If ZZ čl. 30 governed only a further right of the canton (FF čl. 10 st. 3), the federal aid would stay open and nothing would collide. -/
theorem no_collision_if_additional (s : Claim) :
    ¬ Collide { federalRight with deontic := .permission fun _ g => g.federalAid = true ∧ g.additional = false }
      (residenceRuleWith fun g => g.additional = true) s :=
  fun ⟨_, _, _, hg, hn⟩ => hn fun h => absurd (hg.2.symm.trans h) Bool.false_ne_true

/-- If the federal law let in the canton's conditions (FF čl. 22 st. 2 read widely), nothing would collide. -/
theorem no_collision_if_cantonal_conditions (s : Claim) : ¬ Collide (federalRightWith meetsCantonal) residenceRule s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2

/-- Nothing collides once the father has lived in the canton for a year, or a single mother has. -/
theorem no_collision_if_conditions_met (s : Claim) (h : meetsCantonal s) : ¬ Collide federalRight residenceRule s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih4475
