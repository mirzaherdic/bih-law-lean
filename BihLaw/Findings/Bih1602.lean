import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1602: the first stage of realising a spatial plan, for which the programme of measures is adopted: four years (čl. 16 st. 8) and two years (čl. 23 st. 4) in one decree

Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (Službene novine Federacije BiH 63/04, 50/07, 84/10; the text in
`corpus/` is 63/04 with both amendments applied, not an official consolidated text). Formalized in MH-1170.

* čl. 16 st. 8: "Projiciranje osnovne koncepcije prostornog razvoja daje se za čitav planski period, a posebno za prvu etapu - period od
  četiri godine, za koji se donosi program mjera."
* čl. 23 st. 4: "Program mjera i aktivnosti za provođenje Prostornog plana radi se za prvu etapu realizacije, odnosno za dvogodišnji
  period."
* čl. 47 st. 1 (urban plan): "Prostorna osnova se priprema i izrađuje na način utvrđen u čl. 12. do 17. ove uredbe."
* čl. 52 st. 3 (urban plan; content of its programme of measures): "dinamika realizacije Urbnanističkog plana, sa posebno razrađenom prvom
  etapom realizacije u dvogodišnjem periodu".

**How it arose.** 50/07 changed two years to four in both provisions; 84/10 čl. 2 put čl. 23 st. 4 back to two and left čl. 16 st. 8.

**One stage, one programme.** Both provisions speak of the 'prva etapa' of one plan and of the programme of measures for that stage. It is not
the four-year 'Program mjera za unapređenje stanja u prostoru' of čl. 23 st. 5: that one is adopted on the report made after four years, so it
is no programme for the first stage. The law keeps the two apart as well (čl. 12 st. 1; čl. 14 st. 3 and 15 st. 2, 'Program mjera i aktivnosti
za provedbu plana').

**Conduct**: the lengths, in years, that the plan's makers give to the whole projection, the first stage, its projection and its programme.

**What it rests on.** Each provision fixes the length of the stage and ties the programme to it. It is enough for the conflict that both fix
the stage (`clash_on_stage`), or that both fix the programme's period (`clash_on_programme`). Only if čl. 16 st. 8 fixed nothing but the
length of the projection, and čl. 23 st. 4 nothing but that of the programme, could both be followed (`compatible_if_unrelated`); but
the first says 'za koji se donosi program mjera' and the second 'za prvu etapu realizacije, odnosno'.

**Priority.** One act, the same conditions, no clause of either gives way: nothing settles the pair (`unsettled_within_act`). Provisions of one
act, amendments included, are not ordered by *lex posterior* (`docs/method/formalizing.md`).
-/

namespace BihLaw.Findings.Bih1602

open BihLaw

/-- The planning documents the four provisions concern. -/
inductive Document where
  /-- a 'Prostorni plan' (čl. 10 to 26: the content common to all spatial plans) -/
  | spatialPlan
  /-- an 'Urbanistički plan' (čl. 47, 52) -/
  | urbanPlan
  deriving DecidableEq

/-- A plan being made under the decree. -/
structure Plan where
  document : Document
  /-- the 'planski period' set in the decision to start the plan (čl. 16 st. 7), in years -/
  planPeriod : Nat

/-- The periods the plan is given, in years. -/
structure Periods where
  /-- the period the basic concept is projected for as a whole -/
  wholeProjection : Nat
  /-- the length of the first stage ('prva etapa') -/
  firstStage : Nat
  /-- the period of the separate projection for the first stage -/
  stageProjection : Nat
  /-- the period of the programme of measures made for the first stage -/
  programme : Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata",
    gazette := "Službene novine Federacije BiH 63/04, 50/07, 84/10", article }

/-- What čl. 16 st. 8 asks: a projection for the whole plan period and one for the first stage, which is a period of four years, for which
the programme of measures is adopted. -/
def fourYears (p : Plan) (c : Periods) : Prop :=
  c.wholeProjection = p.planPeriod ∧ c.stageProjection = c.firstStage ∧ c.firstStage = 4 ∧ c.programme = c.firstStage

/-- čl. 16 st. 8 (quoted above). Condition encoded: the document is a spatial plan, whose basic concept čl. 16 regulates. -/
def concept : Norm Plan Periods :=
  { source := src "čl. 16 st. 8",
    scope := fun p => p.document = .spatialPlan,
    deontic := .duty fourYears }

/-- čl. 23 st. 4 (quoted above). Condition encoded: the document is a spatial plan. Compliant: the programme is made for the first stage,
'odnosno' for a two-year period. -/
def programme : Norm Plan Periods :=
  { source := src "čl. 23 st. 4",
    scope := fun p => p.document = .spatialPlan,
    deontic := .duty fun _ c => c.programme = c.firstStage ∧ c.firstStage = 2 }

/-- A spatial plan for twenty years. -/
def witness : Plan := { document := .spatialPlan, planPeriod := 20 }

/-- The two collide on every spatial plan. -/
theorem collide_of (p : Plan) (h : p.document = .spatialPlan) : Collide concept programme p := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨⟨_, _, h4, _⟩, _, h2⟩
  omega

theorem unsettled : ¬ Settled concept programme ∧ ¬ Settled programme concept :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a spatial plan is made for twenty years. Under čl. 16 st. 8 its basic concept is worked out separately for a first
stage of four years, for which the programme of measures is adopted; under čl. 23 st. 4 the programme for the first stage is made for two
years. The stage, and the programme for it, cannot be both. -/
theorem conflict : GenuineConflict concept programme :=
  ⟨witness, collide_of witness rfl, unsettled⟩

/-! ### What the conflict rests on -/

/-- Enough that both provisions fix the length of the first stage, whatever čl. 16 st. 8 says of the programme. -/
theorem clash_on_stage (c : Periods) : ¬ (c.firstStage = 4 ∧ (c.programme = c.firstStage ∧ c.firstStage = 2)) := by
  omega

/-- Enough that both provisions fix the period of the programme, whatever they say of the stage. -/
theorem clash_on_programme (c : Periods) : ¬ (c.programme = 4 ∧ c.programme = 2) := by
  omega

/-- The reading not taken: čl. 16 st. 8 fixes only the projection and čl. 23 st. 4 only the programme. Then both can be followed. -/
theorem compatible_if_unrelated (p : Plan) :
    ∃ c : Periods, (c.wholeProjection = p.planPeriod ∧ c.stageProjection = 4) ∧ c.programme = 2 :=
  ⟨⟨p.planPeriod, 2, 4, 2⟩, ⟨rfl, rfl⟩, rfl⟩

/-- Control: with two years in čl. 16 st. 8 too, as before 50/07, one set of periods follows both. -/
theorem compatible_if_repaired (p : Plan) :
    ∃ c : Periods, (c.wholeProjection = p.planPeriod ∧ c.stageProjection = c.firstStage ∧ c.firstStage = 2 ∧
      c.programme = c.firstStage) ∧ (c.programme = c.firstStage ∧ c.firstStage = 2) :=
  ⟨⟨p.planPeriod, 2, 2, 2⟩, ⟨rfl, rfl, rfl, rfl⟩, rfl, rfl⟩

/-! ### The urban plan -/

/-- čl. 47 st. 1 with čl. 16 st. 8 (quoted above): the spatial basis of an urban plan is made in the way of čl. 12 to 17. That this takes in
the length of the first stage is a reading: 'na način' may mean the procedure only. -/
def urbanConcept : Norm Plan Periods :=
  { source := src "čl. 47 st. 1",
    scope := fun p => p.document = .urbanPlan,
    deontic := .duty fourYears }

/-- čl. 52 st. 3 (quoted above): the programme of measures of an urban plan works out separately the first stage, in a two-year period. -/
def urbanProgramme : Norm Plan Periods :=
  { source := src "čl. 52 st. 3",
    scope := fun p => p.document = .urbanPlan,
    deontic := .duty fun _ c => c.firstStage = 2 }

/-- The same split for the urban plan, on the reading of čl. 47 st. 1 stated above. -/
theorem conflict_urban : GenuineConflict urbanConcept urbanProgramme := by
  refine ⟨⟨.urbanPlan, 20⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c ⟨⟨_, _, h4, _⟩, h2⟩
  have h2' : c.firstStage = 2 := h2
  omega

end BihLaw.Findings.Bih1602
