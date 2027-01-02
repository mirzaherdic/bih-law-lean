import BihLaw.Defeasible

/-!
# BIH-3057: extension of family residence for an unmarried adult child of citizens of BiH, neither at school nor incapable of work: refused (state Zakon o strancima čl. 50 st. 1, 4 tač. b, 5, 84 st. 1 tač. a) vs may be approved (rulebook on foreigners čl. 28 st. 16)

Formalized in MH-2120.

**The law.** Čl. 50 st. 1: residence for family reunification may be approved to 'članovima uže porodice', among them those of a citizen of BiH with residence in BiH (tač. a). St. 4 tač. b: these are 'djeca do 18 godina ili punoljetna izdržavana djeca koja su na redovnom školovanju do 26 godina ili poslovno ili radno
nesposobna punoljetna djeca, koja žive u zajedničkom domaćinstvu, … koja nisu osnovala vlastitu porodicu'. St. 5: the residence 'može se produžiti pod istim uslovima pod kojim je boravak odobren'. Čl. 84 st. 1 tač. a: the application 'za produženje privremenog boravka odbija se ako: a) ne ispunjava opće uslove …
i posebne uslove propisane ovim zakonom za svaki osnov privremenog boravka'.

**The rulebook**, čl. 28 st. 16: 'Produženje prethodno odobrenog privremenog boravka može se odobriti punoljetnom djetetu čija su oba roditelja državljani BiH ako punoljetno dijete nije u braku, a živi u zajedničkom domaćinstvu sa roditeljima i nema vlastitih izvora prihoda'. It asks for neither schooling nor incapacity. It stands in the
article on family reunification and continues the residence of that ground (law čl. 48 st. 5: an extension only 'po istom osnovu').

**The doubt: 'pod istim uslovima'.** It could mean the conditions as they were when the child, then a minor, was approved (`no_collision_if_conditions_at_approval`). Not taken, on the law's own words: čl. 84 st. 1 tač. a has the special conditions tested for the extension too, in the present tense ('ne ispunjava'), and čl. 96
st. 1 tač. l cancels even a running residence when the foreigner 'više ne ispunjava opće ili posebne uslove za odobrenje ili produženje privremenog boravka'.

**Another ground.** Čl. 50 st. 7 lets an adult with three years of such residence apply on another ground. That is another application, not this extension.

**Priority.** A bylaw against its law: *specialis* and *posterior* do not reach across ranks, so dates are not given.
-/

namespace BihLaw.Findings.Bih3057

open BihLaw

/-- An application of a child of citizens of BiH to extend residence approved for family reunification. -/
structure Application where
  /-- age in completed years -/
  age : Nat
  /-- both parents are citizens of BiH -/
  bothParentsCitizens : Bool
  /-- 'izdržavana': maintained by the parents; 'nema vlastitih izvora prihoda' -/
  dependent : Bool
  /-- 'na redovnom školovanju' -/
  atSchool : Bool
  /-- 'poslovno ili radno nesposobna' -/
  incapable : Bool
  /-- 'žive u zajedničkom domaćinstvu' -/
  commonHousehold : Bool
  /-- married -/
  married : Bool
  /-- has founded a family of its own -/
  ownFamily : Bool
  /-- was a member of the close family when the residence was approved -/
  memberAtApproval : Bool
  /-- the Council of Ministers approves in the interest of BiH (čl. 84 st. 9) -/
  councilApproves : Bool
  /-- every other condition of the law is met and no other ground of refusal exists -/
  othersMet : Bool
  deriving Repr

/-- What the Service for Foreigners' Affairs decides on the application. -/
inductive Decision where
  | approve
  | refuse
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article }

/-- Čl. 50 st. 4 tač. b (quoted above): the child belongs to the close family. -/
def CloseFamily (s : Application) : Prop :=
  (s.age < 18 ∨ (s.dependent = true ∧ s.atSchool = true ∧ s.age ≤ 26) ∨ s.incapable = true) ∧
    s.commonHousehold = true ∧ s.ownFamily = false

/-- Čl. 84 st. 9: 'Izuzetno od stava (1) ovog člana, Vijeće ministara može …, ako je to u interesu BiH, odobriti strancu privremeni boravak u BiH.' -/
def councilCase : Exception Application :=
  { source := lawSource "čl. 84 st. 9", holds := fun s => s.councilApproves = true }

/-- Čl. 50 st. 4 tač. b, 5 with čl. 84 st. 1 tač. a (quoted above). Conditions: at the extension the child is not of the close family. Compliant: refusing. -/
def refuse : Norm Application Decision :=
  { source := lawSource "čl. 50 st. 4 tač. b, 5, čl. 84 st. 1 tač. a"
    scope := fun s => ¬ CloseFamily s
    exceptions := [councilCase]
    deontic := .duty fun _ c => c = .refuse }

/-- Rulebook čl. 28 st. 16 (quoted above). Conditions: of age, both parents citizens, unmarried, in the common household, without income, everything else met. Allowed: approving the extension. -/
def mayExtend : Norm Application Decision :=
  { source := rulebookSource "čl. 28 st. 16"
    scope := fun s => 18 ≤ s.age ∧ s.bothParentsCitizens = true ∧ s.married = false ∧ s.commonHousehold = true ∧
      s.dependent = true ∧ s.othersMet = true
    deontic := .permission fun _ c => c = .approve }

/-- Witness: a healthy, unmarried 22-year-old, approved as a minor, who has finished school and lives without income with the parents, both citizens of BiH. -/
def witness : Application :=
  { age := 22, bothParentsCitizens := true, dependent := true, atSchool := false, incapable := false, commonHousehold := true,
    married := false, ownFamily := false, memberAtApproval := true, councilApproves := false, othersMet := true }

theorem not_close_family : ¬ CloseFamily witness := by
  rintro ⟨h | ⟨_, h, _⟩ | h, _⟩
  · exact absurd h (by decide)
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h

theorem collide : Collide mayExtend refuse witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl, rfl, rfl⟩, ⟨not_close_family, ?_⟩,
    .approve, rfl, fun h => Decision.noConfusion h⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Bool.noConfusion h

/-- A healthy 22-year-old who has left school asks to extend the residence for living with the parents, citizens of BiH. Under the law an adult child belongs to the close family only at school up to 26 or when incapable, and the extension is refused when that condition is not met; the rulebook lets it be approved. -/
theorem conflict : GenuineConflict mayExtend refuse :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails refuse mayExtend witness :=
  (superior_beats_posterior (a := refuse) (b := mayExtend) rfl (by decide) (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- The reading not taken: an extension asks only whether the child was of the close family when the residence was approved. -/
def refuseIfAtApproval : Norm Application Decision :=
  { refuse with scope := fun s => s.memberAtApproval = false }

/-- Control: on that reading the law orders no refusal for a child approved as a minor. -/
theorem no_collision_if_conditions_at_approval (s : Application) (h : s.memberAtApproval = true) :
    ¬ Collide mayExtend refuseIfAtApproval s :=
  fun hc => Bool.noConfusion ((show _ = false from hc.2.1.1).symm.trans h)

/-- Control: for a child the law counts as close family nothing collides. -/
theorem no_collision_if_close_family (s : Application) (h : CloseFamily s) : ¬ Collide mayExtend refuse s :=
  fun hc => hc.2.1.1 h

end BihLaw.Findings.Bih3057
