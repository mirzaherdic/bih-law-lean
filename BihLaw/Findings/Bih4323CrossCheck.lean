import BihLaw.Defeasible

/-!
# BIH-4323, cross-check (MH-3952)

Second formalization, written without reading `BihLaw.Findings.Bih4323` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/canton-posavski/zakon-o-dopunskim-pravima-branitelja-u-zupaniji-posavskoj/` and
`corpus/fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica/`.

* Federation čl. 20a: "Djeca šehida i poginulih branilaca, rođena u braku ili u vanbračnoj zajednici, i nakon prestanka prava na porodičnu
  invalidninu imaju status člana porodice poginulog branioca i ostvaruju sva druga prava propisana zakonima o dopunskim pravima branilaca i
  članova njihovih porodica kantona, propisima općina/gradova ili drugim propisima."
* The family benefit of a child ends at 15, with schooling at 25 at the latest, later only for incapacity for work that began before 35
  (čl. 20 st. 1 tač. 2).
* Canton čl. 5 st. 1 tač. f (8/14): "Ako nije drugačije propisano ovim Zakonom, da osobe koje ostvaruju pravo kao članovi obitelji, žive u
  zajedničkom kućanstvu sa osobom iz članka 2. odnosno 3. ovog Zakona." Čl. 1 names the families of the killed among the persons of the law.
* With a killed parent nobody lives in one household now. Read for the time before the death, the item bars a child who never did. Two other
  readings: it reaches only families of living veterans ('žive'), or čl. 4 a), which asks no common household of children while b) and d) to g) ask it
  of others, is such a 'drugačije propisano'. Then nothing collides (`no_collision_if_item_f_not_for_killed`).
* Canton čl. 5 st. 2: children without legal capacity have all rights "kao i djeca do 18 godina života": that lifts the age, not the household.
  The witness is such a child, so that tač. e (BIH-4322) plays no part.
* "Sva druga prava" is read as written. That čl. 20a takes the cantonal rights over with the canton's own conditions is the other reading
  (`no_collision_if_conditions_kept`). For the household it is stronger than for the age: čl. 20a speaks of what the end of the benefit changes.
* Čl. 36 st. 1 tač. 4 takes the federal rights from the families of deserters and certain convicts: an exception.
* Neither text gives way to the other. Dates and speciality play no part between two legal orders.
* Conduct: whether the child is given a supplementary right that the cantonal law gives the persons of its čl. 1 (say the part payment of
  medical rehabilitation, čl. 9 st. 1) and whose own conditions the child meets.
-/

namespace BihLaw.Findings.Bih4323CrossCheck

open BihLaw

/-- A child of a veteran who asks for a supplementary right in the canton. -/
structure Child where
  /-- the parent was killed (a 'šehid' or 'poginuli branilac') -/
  parentKilled : Bool
  /-- born in or out of marriage, so not a stepchild or adopted -/
  born : Bool
  age : Nat
  inSchool : Bool
  /-- without legal capacity, never acquired or taken away (canton čl. 5 st. 2) -/
  noLegalCapacity : Bool
  /-- incapable of work since before the age of 35 (Federation čl. 20 st. 1 tač. 2) -/
  incapableBefore35 : Bool
  /-- shared a household with the parent -/
  household : Bool
  /-- the other conditions: residence in the canton, the right not used before nor had on another ground (canton čl. 5 st. 1 a to d, 28 st. 1),
  and those of the right itself -/
  otherConditions : Bool
  /-- the cantonal law lays down something else for this right ('ako nije drugačije propisano') -/
  lawSaysOtherwise : Bool
  /-- a case of čl. 36 st. 1 tač. 4 of the federal law -/
  barred : Bool

/-- The family benefit has ended (Federation čl. 20 st. 1 tač. 2). -/
def Child.benefitEnded (c : Child) : Prop :=
  ((15 < c.age ∧ c.inSchool = false) ∨ 25 < c.age) ∧ c.incapableBefore35 = false

def cantonLaw : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o dopunskim pravima branitelja u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 7/09, 8/14, 13/20, 11/22, 14/23", article := "čl. 5 st. 1 tač. f" }

def federalLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica",
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26",
    article := "čl. 20a" }

/-- čl. 5 st. 1 tač. f: a family member who did not share the veteran's household has no right of the law. -/
def householdRule : Norm Child Bool :=
  { source := cantonLaw,
    scope := fun c => c.household = false,
    exceptions := [{ source := cantonLaw, holds := fun c => c.lawSaysOtherwise = true }],
    deontic := .duty fun _ given => given = false }

/-- čl. 5 st. 1 tač. e with st. 2, for the witness only. -/
def Child.tooOld (c : Child) : Prop :=
  18 < c.age ∧ ¬ (c.age ≤ 25 ∧ c.inSchool = true) ∧ c.noLegalCapacity = false

/-- čl. 20a: the children of the killed have all other rights of the cantonal laws, also after the family benefit ends. -/
def allRights : Norm Child Bool :=
  { source := federalLaw,
    scope := fun c => c.parentKilled = true ∧ c.born = true ∧ c.otherConditions = true,
    exceptions := [{ source := { federalLaw with article := "čl. 36 st. 1 tač. 4" }, holds := fun c => c.barred = true }],
    deontic := .permission fun _ given => given = true }

/-- Born out of marriage in 1990, never in one household with the parent, who was killed in 1992; lost legal capacity at 36. -/
def witness : Child :=
  { parentKilled := true, born := true, age := 36, inSchool := false, noLegalCapacity := true, incapableBefore35 := false,
    household := false, otherConditions := true, lawSaysOtherwise := false, barred := false }

theorem benefit_ended : witness.benefitEnded := by simp [Child.benefitEnded, witness]

/-- The age limit does not bar this child. -/
theorem not_too_old : ¬ witness.tooOld := by simp [Child.tooOld, witness]

theorem householdRule_applies : householdRule.applies witness := by
  simp [Norm.applies, householdRule, witness]

theorem allRights_applies : allRights.applies witness := by
  simp [Norm.applies, allRights, witness]

theorem collide : Collide householdRule allRights witness :=
  ⟨householdRule_applies, allRights_applies, true, rfl, (by decide : ¬ (true = false))⟩

/-- The child of a killed soldier never lived with the parent. Federal law gives the child all other rights of the cantonal law; the cantonal law
gives none for want of a common household. Neither text gives way: the conflict is genuine, if tač. f reaches the families of the killed. -/
theorem conflict : GenuineConflict householdRule allRights :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- tač. f read for the families of living veterans only. -/
def householdRuleLiving : Norm Child Bool :=
  { householdRule with scope := fun c => householdRule.scope c ∧ c.parentKilled = false }

theorem no_collision_if_item_f_not_for_killed (c : Child) : ¬ Collide householdRuleLiving allRights c :=
  fun hc => Bool.noConfusion (hc.1.1.2.symm.trans hc.2.1.1.1)

/-- čl. 20a read as taking the cantonal rights over with the canton's condition. -/
def rightsWithConditions : Norm Child Bool :=
  { allRights with scope := fun c => allRights.scope c ∧ ¬ householdRule.applies c }

theorem no_collision_if_conditions_kept (c : Child) : ¬ Collide householdRule rightsWithConditions c :=
  fun hc => hc.2.1.1.2 hc.1

end BihLaw.Findings.Bih4323CrossCheck
