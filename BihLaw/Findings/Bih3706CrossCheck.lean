import BihLaw.Defeasible

/-!
# BIH-3706, cross-check (MH-2541)

Porodični zakon Brčko distrikta BiH (Službeni glasnik Brčko distrikta BiH 23/07): a minor of 14 or more, able to
understand, who wants to sue to have maternity or paternity established. Čl. 248 st. 1 allows such a child to take
procedural acts alone as a party; čl. 60 st. 2 and 3 leave that lawsuit to the parent or guardian unless the minor
acquired legal capacity before majority.

Written from the articles alone, before the first module was opened. After the comparison one thing was corrected: the
court's finding that the person is able to understand was a plain fact and is now an open term, as in the first module.
-/

namespace BihLaw.Findings.Bih3706CrossCheck

/-- The proceeding under the family law (čl. 245 st. 1). -/
inductive Matter where
  /-- 'Tužba radi utvrđivanja majčinstva i očinstva' (čl. 60 st. 1). -/
  | establishParentage
  | other
  deriving DecidableEq

structure Case where
  /-- The person is the child whose parentage or rights are at stake. -/
  isChild : Bool
  age : Nat
  /-- Legal capacity acquired before majority: by marriage (čl. 139 st. 1), or by a court decision for a parent over 16
  (čl. 139 st. 3 and 4). -/
  earlyCapacity : Bool
  /-- 'osoba kojoj je ograničena poslovna sposobnost' (čl. 248 st. 1). -/
  capacityLimited : Bool
  /-- An adult whose legal capacity was taken away ('poslovno nesposobno', čl. 60 st. 2). -/
  capacityTaken : Bool
  matter : Matter

/-- Who takes which step. -/
inductive Conduct where
  /-- The person files the lawsuit alone. -/
  | filesAlone
  /-- The person acts alone in a lawsuit already filed. -/
  | actsInPendingSuit
  /-- The parent or the guardian files in the person's name. -/
  | representativeFiles
  deriving DecidableEq

def src (article : String) : Source where
  jurisdiction := .brcko
  rank := .law
  act := "Porodični zakon Brčko distrikta Bosne i Hercegovine"
  gazette := "Službeni glasnik Brčko distrikta BiH 23/07"
  article := article

/-- The court's finding of čl. 248 st. 1. -/
def able : OpenTerm Case where
  term := "za koje sud utvrdi da su sposobni shvatiti značenje i pravne posljedice svojih radnji"
  source := src "čl. 248 st. 1"
  decidedBy := "the court conducting the proceeding"
  why := "The law gives no test; the court determines the understanding of each person."

/-- čl. 248 st. 1: 'Dijete koje je navršilo 14 godina i osoba kojoj je ograničena poslovna sposobnost, za koje sud
utvrdi da su sposobni shvatiti značenje i pravne posljedice svojih radnji, mogu kao stranka ili sudionik u postupku
samostalno poduzimati parnične radnje.' It holds in every proceeding of čl. 245 st. 1. The child is a party to the
lawsuit on parentage (čl. 267), which starts by filing it (čl. 266 st. 1; the law on civil procedure 28/18, 6/21 čl. 152 st. 1
'Parnični postupak pokreće se tužbom'): filing is read as a procedural act of the party. -/
def mayActAlone : Norm Case Conduct where
  source := src "čl. 248 st. 1"
  scope := fun s =>
    ((s.isChild = true ∧ 14 ≤ s.age ∧ s.age < 18) ∨ s.capacityLimited = true) ∧ able.Holds s
  deontic := .permission fun _ c => c = .filesAlone ∨ c = .actsInPendingSuit

/-- čl. 60 st. 1: the child may sue 'do navršene 25. godine života'; st. 2: 'Ako je dijete maloljetno ili poslovno
nesposobno tužbu u njegovo ime podnosi majka odnosno otac, ako vrše roditeljsko pravo, odnosno staratelj uz saglasnost
Organa starateljstva.'; st. 3: 'Tužbu iz stava 1 ovog člana može podnijeti i maloljetno dijete, ako je steklo poslovnu
sposobnost prije punoljetstva.' So a minor files alone only with legal capacity.
'Poslovna sposobnost' is the full one: čl. 139 st. 1 and 3 use the bare words for it, st. 5 says 'ograničenu' for the
minor of 14, and čl. 61 to 64 end other people's time to sue when the child acquires it. -/
def onlyWithCapacity : Norm Case Conduct where
  source := src "čl. 60 st. 3"
  scope := fun s => s.matter = .establishParentage ∧ s.isChild = true ∧ s.age < 25 ∧
    (s.age < 18 ∨ s.capacityTaken = true)
  deontic := .duty fun s c => c = .filesAlone → s.age < 18 ∧ s.earlyCapacity = true

/-- A girl of 15, unmarried, files alone to have
paternity established. -/
def witness : Case where
  isChild := true
  age := 15
  earlyCapacity := false
  capacityLimited := false
  capacityTaken := false
  matter := .establishParentage

/-- The same girl in another proceeding under the family law. -/
def otherMatter : Case := { witness with matter := .other }

theorem unsettled (ho : Determined [able] otherMatter) :
    ¬ Settled mayActAlone onlyWithCapacity ∧ ¬ Settled onlyWithCapacity mayActAlone :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := otherMatter)
      ⟨by simp [otherMatter, witness], ho _ (by simp)⟩ (by simp [onlyWithCapacity, otherMatter]))
    (not_moreSpecific_of (t := { witness with age := 10 })
      (by simp [onlyWithCapacity, witness]) (by simp [mayActAlone, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness has turned 14; if the court finds her able to understand (open term), čl. 248 st. 1 allows her to act alone as a party; she
is a minor without legal capacity, so under čl. 60 st. 2 and 3 only her parent or guardian may file this lawsuit.
Neither article is the special one: čl. 248 covers every proceeding, čl. 60 also children under 14; `ho` serves only for this. -/
theorem conflict (h : Determined [able] witness) (ho : Determined [able] otherMatter) :
    GenuineConflict mayActAlone onlyWithCapacity := by
  refine ⟨witness, ⟨?_, ?_, .filesAlone, Or.inl rfl, ?_⟩, unsettled ho⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨by simp [witness], h _ (by simp)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [onlyWithCapacity, witness])
  · simp [witness]

/-- Čl. 248 st. 1 on the reading that 'u postupku' covers only acts in a lawsuit already filed. -/
def mayActInPendingSuit : Norm Case Conduct :=
  { mayActAlone with deontic := .permission fun _ c => c = .actsInPendingSuit }

/-- Control: on that reading nothing collides; the parent files and the child then takes the lawsuit over
(čl. 248 st. 3). -/
theorem no_collision_if_only_pending (s : Case) :
    ¬ Collide mayActInPendingSuit onlyWithCapacity s := by
  intro ⟨_, _, c, hc, hn⟩
  cases hc
  exact hn (fun h => by cases h)

/-- Čl. 60 st. 3 on the reading that the limited capacity every minor has from 14 (čl. 139 st. 5) is enough. -/
def anyCapacity : Norm Case Conduct :=
  { onlyWithCapacity with
    deontic := .duty fun s c => c = .filesAlone → s.age < 18 ∧ (s.earlyCapacity = true ∨ 14 ≤ s.age) }

/-- Control: on that reading nothing collides for a minor of 14 or more. -/
theorem no_collision_if_limited_capacity_enough (s : Case) (h14 : 14 ≤ s.age) (h18 : s.age < 18) :
    ¬ Collide mayActAlone anyCapacity s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨h18, Or.inr h14⟩

end BihLaw.Findings.Bih3706CrossCheck
