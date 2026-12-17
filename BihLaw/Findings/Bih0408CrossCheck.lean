import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0408, cross-check (MH-537)

Second formalization, written without reading `BihLaw.Findings.Bih0408` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-537 and the text in
`corpus/rs/zakon-o-uredjenju-prostora-i-gradjenju/` (40/13 with the later acts applied by the project;
čl. 172 is the text of 40/13, amended by none of them).

**The texts** (Закон о уређењу простора и грађењу, Službeni glasnik Republike Srpske 40/13, 2/15,
106/15, 3/16, 104/18, 84/19), čl. 172:

* st. 3: "Чланство у Комори је добровољно."
* st. 4: "Чланови Коморе могу бити инжењери архитектонске, грађевинске, машинске, електротехничке,
  саобраћајне, технолошке струке и других техничких струка које учествују у уређењу простора и
  грађењу, као и дипломирани просторни планери којима је издата лиценца у складу са одредбама овог
  закона, ако су држављани Републике."
* st. 5: "Инжењери који немају лиценцу могу постати чланови Коморе под условима одређеним статутом
  Коморе."
* st. 6: "Лица из става 3. овог члана која немају држављанство Републике могу постати чланови Коморе
  само на основу реципроцитета."
* st. 7: "Уколико се лицу из става 3. овог члана одузме лиценца, престаје му чланство у Комори."

čl. 174 st. 2 of 40/13 organised the Chamber by "занимања из члана 172. став 3."; 106/15 čl. 18 replaced
"став 3." by "став 4." there (the edit list of the corpus), and left st. 6 and 7 of čl. 172 as they were.

**Who is a person 'из става 3.'** "Лице из става N" is a person st. N describes. St. 3 is one sentence
about membership being voluntary: it describes no person and no class of persons (`namedIn .st3`). The
persons st. 4 describes are licensed engineers and planners who are citizens; st. 5, engineers without
a licence.

**The dead rule.** St. 7's condition is a person of st. 3 whose licence is revoked; no person is of
st. 3 (`defect`). St. 6 is dead for the same reason (`st6_dead`).

**Readings.**

* *As written.* What was meant is st. 4: st. 7 speaks of a licence, which only st. 4's persons hold
  ("којима је издата лиценца"), and st. 6 of non-citizens, the counterpart of st. 4's "ако су
  држављани Републике". The legislator itself read the parallel "из члана 172. став 3." of čl. 174
  st. 2 so and corrected it to st. 4 in 106/15. The repaired st. 7 is live (`repaired_live`). The defect
  does not rest on what was meant.
* *'Лица из става 3.' as the Chamber's members* (the persons whose membership st. 3 speaks of) is not
  taken: st. 3 names membership, not persons; and st. 6, read so, would let *members* "постати чланови"
  on reciprocity, which makes no sense, while the same words in st. 6 and 7 must name the same persons.
  Read so, st. 7 would be live (`members_reading_live`): the finding rests on the reading as written.
-/

namespace BihLaw.Findings.Bih0408CrossCheck

open BihLaw

/-- A person and the Chamber (čl. 172). -/
structure Person where
  /-- an engineer of the professions of st. 4 or a graduate spatial planner -/
  engineerOrPlanner : Bool
  /-- holds a licence issued under the act (st. 4: "којима је издата лиценца") -/
  licensed : Bool
  /-- a citizen of the Republic (st. 4, 6) -/
  citizen : Bool
  /-- a member of the Chamber -/
  member : Bool
  /-- the licence has been revoked (st. 7: "одузме лиценца") -/
  licenceRevoked : Bool

/-- The Chamber's record of the consequence st. 7 attaches: membership ended. -/
structure Outcome where
  membershipEnded : Bool

/-- Paragraphs of čl. 172 that a "лице из става …" may cite. -/
inductive Paragraph where
  | st3
  | st4
  | st5
  deriving DecidableEq, Repr

/-- The persons each paragraph describes, as its words do:
* st. 3, "Чланство у Комори је добровољно.": none;
* st. 4: licensed engineers of the listed professions and planners, if citizens;
* st. 5: engineers without a licence. -/
def namedIn : Paragraph → Person → Prop
  | .st3, _ => False
  | .st4, p => p.engineerOrPlanner = true ∧ p.licensed = true ∧ p.citizen = true
  | .st5, p => p.engineerOrPlanner = true ∧ p.licensed = false

def zupg (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о уређењу простора и грађењу",
    gazette := "Službeni glasnik Republike Srpske 40/13, 2/15 (Odluka Ustavnog suda RS), 106/15, 3/16 (ispravka), 104/18 (Odluka Ustavnog suda RS), 84/19",
    article }

/-- čl. 172 st. 7 for the persons of paragraph `k`: "Уколико се лицу из става 3. овог члана одузме
лиценца, престаје му чланство у Комори." Conditions: the person is of st. `k` (as written, st. 3) and
the licence is revoked. -/
def membershipEnds (k : Paragraph) : Norm Person Outcome :=
  { source := zupg "čl. 172 st. 7"
    enacted := 20130524
    scope := fun p => namedIn k p ∧ p.licenceRevoked = true
    deontic := .duty fun _ o => o.membershipEnded = true }

/-- st. 7 as written. -/
def st7 : Norm Person Outcome := membershipEnds .st3

/-- No person is of st. 3, which names none: st. 7 applies to nothing. -/
theorem defect : DeadRule st7 := by
  intro p ⟨h, _⟩
  exact h

/-- čl. 172 st. 6: "Лица из става 3. овог члана која немају држављанство Републике могу постати
чланови Коморе само на основу реципроцитета." (the permission to join on reciprocity) -/
def st6 : Norm Person Outcome :=
  { source := zupg "čl. 172 st. 6"
    enacted := 20130524
    scope := fun p => namedIn .st3 p ∧ p.citizen = false
    deontic := .permission fun _ _ => True }

theorem st6_dead : DeadRule st6 := by
  intro p ⟨h, _⟩
  exact h

/-- A licensed engineer, citizen of the Republic, whose licence is revoked. -/
def revokedEngineer : Person :=
  { engineerOrPlanner := true, licensed := true, citizen := true, member := true,
    licenceRevoked := true }

/-- The repaired st. 7, citing st. 4: live. -/
theorem repaired_live : ¬ DeadRule (membershipEnds .st4) :=
  not_deadRule_of_scope (s := revokedEngineer) ⟨⟨rfl, rfl, rfl⟩, rfl⟩

/-- The reading not taken: 'лице из става 3.' as a member of the Chamber. -/
def st7MembersReading : Norm Person Outcome :=
  { st7 with scope := fun p => p.member = true ∧ p.licenceRevoked = true }

/-- Read so, st. 7 would be live: the finding rests on the reading as written. -/
theorem members_reading_live : ¬ DeadRule st7MembersReading :=
  not_deadRule_of_scope (s := revokedEngineer) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0408CrossCheck
