import BihLaw.Defects

/-!
# BIH-0408: membership in the Chamber of Engineers ends for "лицу из става 3." whose licence is revoked, but st. 3 names no person

Republika Srpska, Закон о уређењу простора и грађењу (Službeni glasnik Republike Srpske 40/13, 2/15, 106/15,
3/16, 104/18, 84/19; amendments applied in `corpus/`), čl. 172 st. 7: "Уколико се лицу из става 3. овог члана
одузме лиценца, престаје му чланство у Комори." St. 3 reads in full "Чланство у Комори је добровољно." and names
no person; the persons who may be members are named in st. 4 (licensed engineers and planners who are citizens of
the Republic) and st. 5 (engineers without a licence, under the statute). st. 6 uses the same words ("Лица из става
3. овог члана која немају држављанство Републике …"). 106/15 čl. 18 corrected the same slip in čl. 174 st. 2
("став 3." to "став 4.", the professions of čl. 172 st. 4) and left čl. 172 st. 6 and 7 as they were.

The finding rests on the **strict reading**: "лице из става N." is a person the paragraph names or describes, as
the act uses the formula throughout (čl. 172 st. 6, čl. 174 st. 2). The loose reading (the persons whose
membership st. 3 speaks of, i.e. members) is stated below (`loose`) and is not dead.
-/

namespace BihLaw.Findings.Bih0408

open BihLaw

/-- The paragraphs of čl. 172 a reference "лице из става N." could point to among those about membership. -/
inductive Paragraph where
  | st3 | st4 | st5
  deriving DecidableEq

/-- A natural person and the facts čl. 172 st. 3–7 turn on. -/
structure Person where
  /-- an engineer of an architectural, civil, mechanical, electrical, traffic, technological or other technical
  profession taking part in spatial arrangement and building, or a graduate spatial planner (st. 4) -/
  engineerOrPlanner : Bool
  /-- holds a licence issued under the act -/
  licensed : Bool
  /-- citizen of the Republic -/
  citizen : Bool
  /-- a member of the Chamber -/
  member : Bool
  /-- the licence is revoked ("одузме лиценца") -/
  licenceRevoked : Bool

/-- The descriptions of persons each paragraph gives, verbatim:
* st. 3: "Чланство у Комори је добровољно." No person or class of persons: the paragraph states a quality of
  membership;
* st. 4: "Чланови Коморе могу бити инжењери … као и дипломирани просторни планери којима је издата лиценца у
  складу са одредбама овог закона, ако су држављани Републике.";
* st. 5: "Инжењери који немају лиценцу могу постати чланови Коморе под условима одређеним статутом Коморе." -/
def descriptions : Paragraph → List (Person → Prop)
  | .st3 => []
  | .st4 => [fun p => p.engineerOrPlanner = true ∧ p.licensed = true ∧ p.citizen = true]
  | .st5 => [fun p => p.engineerOrPlanner = true ∧ p.licensed = false]

/-- "лице из става N.": a person the paragraph describes. -/
def From (n : Paragraph) (p : Person) : Prop := ∃ d ∈ descriptions n, d p

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о уређењу простора и грађењу",
    gazette := "Službeni glasnik Republike Srpske 40/13, 2/15 (Odluka Ustavnog suda RS), 106/15, 3/16 (ispravka), 104/18 (Odluka Ustavnog suda RS), 84/19",
    article }

/-- čl. 172 st. 7: "Уколико се лицу из става 3. овог члана одузме лиценца, престаје му чланство у Комори."

Conditions encoded, both binding the same person: the person is one "из става 3." (strict reading: a person st. 3
names or describes), and that person's licence is revoked. The consequence (membership ends) is encoded as the
Chamber's duty to treat the membership as ended; no exception is written elsewhere. -/
def membershipEnds : Norm Person Bool :=
  { source := src "čl. 172 st. 7",
    enacted := 20130524,
    scope := fun p => From .st3 p ∧ p.licenceRevoked = true,
    deontic := .duty fun _ ended => ended = true }

/-- St. 3 describes no person, so no person is one "из става 3." and the condition of st. 7 holds in no
situation. -/
theorem defect : DeadRule membershipEnds := by
  intro p ⟨⟨d, hd, _⟩, _⟩
  simp [descriptions] at hd

/-- The loose reading: "лице из става 3." as a member of the Chamber, the person whose membership st. 3 speaks of.
Then st. 7 governs a member whose licence is revoked: the rule is live. (On that reading st. 6, "Лица из става 3.
… која немају држављанство Републике могу постати чланови Коморе", would speak of members who may become
members.) -/
def loose : Norm Person Bool :=
  { membershipEnds with scope := fun p => p.member = true ∧ p.licenceRevoked = true }

theorem loose_live : ¬ DeadRule loose :=
  not_deadRule_of_scope (s := ⟨true, true, true, true, true⟩) ⟨rfl, rfl⟩

/-- Control: read with "става 4." (the reading 106/15 čl. 18 gave the same slip in čl. 174 st. 2), the rule is
live: a licensed engineer, a citizen, whose licence is revoked. -/
theorem repaired_live :
    ¬ DeadRule { membershipEnds with scope := fun p => From .st4 p ∧ p.licenceRevoked = true } :=
  not_deadRule_of_scope (s := ⟨true, true, true, true, true⟩)
    ⟨⟨_, List.mem_singleton.2 rfl, rfl, rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih0408
