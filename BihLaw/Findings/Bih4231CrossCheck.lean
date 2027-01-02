import BihLaw.Defeasible

/-!
# BIH-4231, cross-check (MH-3942)

Second formalization, written without reading `BihLaw.Findings.Bih4231` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/fbih/pravilnik-o-kucnom-redu-kazneno-popravnog-zavoda-poluotvorenog-tipa-sarajevo/` and
`corpus/fbih/zakon-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine/`.

* House rules čl. 49 st. 3: "Dopisivanje sa drugim osuđenim licima je zabranjeno." St. 1 gives letters without limit "sa članovima uže porodice
  kao i sa drugim osobama za koje se ocjeni …"; st. 2 lists the close family; čl. 102 gives letters "sa članovima svoje porodice bez ograničenja i
  cenzure".
* Law čl. 86: "Osuđene osobe imaju pravo dopisivati se sa članovima svoje porodice bez ograničenja." It has no exception for a family member
  who is a prisoner. Čl. 100 st. 1 has the house rules regulate "dopisivanje" in more detail and names limits only for parcels, visits and privileges.
* "Drugim" in st. 3 contrasts with the writer, who is an "osuđena osoba" too: all prisoners but the writer. The other reading leaves out
  whoever st. 1 names. Then the ban still meets relatives outside the list of st. 2, since čl. 86 says "porodice" where čl. 87 and 88 say "uže
  porodice" (`conflict_if_close_family_left_out`).
* St. 1 and čl. 102 repeat the right and say nothing of prisoners; st. 3 says nothing of the family. Neither names the other as its exception;
  `no_conflict_if_family_excepted` is the reading in which čl. 102 limits the ban.
* The model counts as family, for the main theorem, only those the list of st. 2 names: they are family on any reading of čl. 86.
-/

namespace BihLaw.Findings.Bih4231CrossCheck

open BihLaw

/-- The addressee, as a relative of the prisoner who writes. -/
inductive Relation where
  | parent | sibling | spouse | child
  | grandparent
  | none
  deriving DecidableEq

/-- čl. 49 st. 2 of the house rules (those of its list the model needs). -/
def Relation.close : Relation → Bool
  | .parent | .sibling | .spouse | .child => true
  | _ => false

/-- A letter a prisoner of the prison in Sarajevo wants to write. -/
structure Letter where
  relation : Relation
  /-- the addressee is serving a sentence too -/
  addresseeIsPrisoner : Bool

def houseRules : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024",
    article := "čl. 49 st. 3" }

def executionLaw : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
    article := "čl. 86" }

/-- čl. 49 st. 3: no letters with other prisoners. Conduct: whether the two write to each other. -/
def ban : Norm Letter Bool :=
  { source := houseRules,
    enacted := 20241004,
    scope := fun l => l.addresseeIsPrisoner = true,
    deontic := .duty fun _ writes => writes = false }

/-- čl. 86: letters with the family without limit. -/
def familyLetters : Norm Letter Bool :=
  { source := executionLaw,
    enacted := 19981201,
    scope := fun l => l.relation.close = true,
    deontic := .permission fun _ _ => True }

/-- A letter to a brother who is serving a sentence in another prison. -/
def witness : Letter := ⟨.sibling, true⟩

theorem collide : Collide ban familyLetters witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, true, trivial, fun h => by cases h⟩

/-- A prisoner writes to a brother who is in prison too. The law allows it without limit, the house rules forbid it. The house rules are a
bylaw and neither text gives way to the other: the conflict is genuine. -/
theorem conflict : GenuineConflict ban familyLetters :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails familyLetters ban witness :=
  (superior_beats_posterior (a := familyLetters) (b := ban) rfl (by decide) (fun h => h) (fun h => h)
    collide.2.1 collide.1).2

/-! ## Controls -/

/-- The ban if "drugim" left out the close family of st. 1. -/
def banOnOthers : Norm Letter Bool :=
  { ban with scope := fun l => l.addresseeIsPrisoner = true ∧ l.relation.close = false }

/-- čl. 86 with a family that reaches beyond the close family. -/
def widerFamilyLetters : Norm Letter Bool :=
  { familyLetters with scope := fun l => l.relation ≠ .none }

/-- A letter to a grandfather in prison: the conflict stands on that reading too. -/
theorem conflict_if_close_family_left_out : GenuineConflict banOnOthers widerFamilyLetters :=
  ⟨⟨.grandparent, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (by decide : Relation.grandparent ≠ .none), true, trivial, fun h => by cases h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The ban if čl. 102 of the house rules took the family out of it. -/
def banUnlessFamily : Norm Letter Bool :=
  { ban with exceptions := [{ source := { houseRules with article := "čl. 102" }, holds := fun l => l.relation ≠ .none }] }

theorem no_conflict_if_family_excepted : ¬ GenuineConflict banUnlessFamily widerFamilyLetters :=
  fun ⟨_, hg⟩ => hg.1.1.2 _ (List.mem_singleton.2 rfl) hg.1.2.1.1

end BihLaw.Findings.Bih4231CrossCheck
