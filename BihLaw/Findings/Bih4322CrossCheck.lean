import BihLaw.Defeasible

/-!
# BIH-4322, cross-check (MH-3952)

Second formalization, written without reading `BihLaw.Findings.Bih4322` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/canton-posavski/zakon-o-dopunskim-pravima-branitelja-u-zupaniji-posavskoj/` and
`corpus/fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica/`.

* Federation čl. 20a: "Djeca šehida i poginulih branilaca, rođena u braku ili u vanbračnoj zajednici, i nakon prestanka prava na porodičnu
  invalidninu imaju status člana porodice poginulog branioca i ostvaruju sva druga prava propisana zakonima o dopunskim pravima branilaca i
  članova njihovih porodica kantona, propisima općina/gradova ili drugim propisima."
* The family benefit of a child ends at 15, with schooling at 25 at the latest, later only for incapacity for work that began before 35
  (čl. 20 st. 1 tač. 2).
* Canton čl. 5 st. 1: "Da bi osobe iz članka 1. ovog Zakona mogle ostvariti prava iz ovog Zakona, moraju ispunjavati slijedeće opće uvjete: …
  e) Djeca, da nisu starija od 18 godina, odnosno 25 godina, ako se nalaze na redovnom školovanju, ako nije drugačije propisano odredbama ovog
  Zakona". St. 2: children without legal capacity have all rights "kao i djeca do 18 godina života". Both are exceptions here.
* "Sva druga prava" is read as written: the age that ended the benefit does not take the other rights. That čl. 20a takes the cantonal rights
  over with the canton's own age limit is the other reading (`no_collision_if_conditions_kept`); it would leave the words "i nakon prestanka
  prava" nothing to say for anyone over 25. An inference.
* Čl. 36 st. 1 tač. 4 takes the federal rights from the families of deserters and certain convicts: an exception.
* Neither text gives way to the other. Dates and speciality play no part between two legal orders.
* Conduct: whether the child is given a supplementary right that the cantonal law gives the persons of its čl. 1 (say the part payment of
  medical rehabilitation, čl. 9 st. 1) and whose own conditions the child meets.
-/

namespace BihLaw.Findings.Bih4322CrossCheck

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
    gazette := "Narodne novine Županije Posavske 7/09, 8/14, 13/20, 11/22, 14/23", article := "čl. 5 st. 1 tač. e" }

def federalLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica",
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26",
    article := "čl. 20a" }

/-- čl. 5 st. 1 tač. e: over 18, or over 25 in regular schooling, no right of the law. -/
def ageLimit : Norm Child Bool :=
  { source := cantonLaw,
    scope := fun c => 18 < c.age ∧ ¬ (c.age ≤ 25 ∧ c.inSchool = true),
    exceptions := [
      { source := cantonLaw, holds := fun c => c.lawSaysOtherwise = true },
      { source := { cantonLaw with article := "čl. 5 st. 2" }, holds := fun c => c.noLegalCapacity = true }],
    deontic := .duty fun _ given => given = false }

/-- čl. 20a: the children of the killed have all other rights of the cantonal laws, also after the family benefit ends. -/
def allRights : Norm Child Bool :=
  { source := federalLaw,
    scope := fun c => c.parentKilled = true ∧ c.born = true ∧ c.otherConditions = true,
    exceptions := [{ source := { federalLaw with article := "čl. 36 st. 1 tač. 4" }, holds := fun c => c.barred = true }],
    deontic := .permission fun _ given => given = true }

/-- A child of a soldier killed in 1995, now 31, who lived with the parent. -/
def witness : Child :=
  { parentKilled := true, born := true, age := 31, inSchool := false, noLegalCapacity := false, incapableBefore35 := false,
    household := true, otherConditions := true, lawSaysOtherwise := false, barred := false }

theorem benefit_ended : witness.benefitEnded := by simp [Child.benefitEnded, witness]

theorem ageLimit_applies : ageLimit.applies witness := by
  simp [Norm.applies, ageLimit, witness]

theorem allRights_applies : allRights.applies witness := by
  simp [Norm.applies, allRights, witness]

theorem collide : Collide ageLimit allRights witness :=
  ⟨ageLimit_applies, allRights_applies, true, rfl, (by decide : ¬ (true = false))⟩

/-- The child of a killed soldier is 31 and the family benefit has ended. Federal law gives the child all other rights of the cantonal law; the
cantonal law gives none, for the age alone. Neither text gives way: the conflict is genuine. -/
theorem conflict : GenuineConflict ageLimit allRights :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The other reading: čl. 20a takes the cantonal rights over with the canton's age limit. -/
def rightsWithConditions : Norm Child Bool :=
  { allRights with scope := fun c => allRights.scope c ∧ ¬ ageLimit.applies c }

theorem no_collision_if_conditions_kept (c : Child) : ¬ Collide ageLimit rightsWithConditions c :=
  fun hc => hc.2.1.1.2 hc.1

/-- Up to 18 nothing collides. -/
theorem no_collision_to_18 (c : Child) (h : c.age ≤ 18) : ¬ Collide ageLimit allRights c :=
  fun hc => Nat.not_lt.2 h hc.1.1.1

end BihLaw.Findings.Bih4322CrossCheck
