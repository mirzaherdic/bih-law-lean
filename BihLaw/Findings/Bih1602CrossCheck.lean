import BihLaw.Defeasible

/-!
# BIH-1602, cross-check (MH-1479)

Second, blind formalization of BIH-1602: the first stage of realising a spatial plan, for which the
programme of measures is adopted, is a period of four years (Uredba o jedinstvenoj metodologiji za izradu
planskih dokumenata, Službene novine Federacije BiH 63/04, 50/07, 84/10, čl. 16 st. 8) and a two-year period
(čl. 23 st. 4). Written from the claim and the articles in `corpus/` only, before opening the first module or
the finding's explanation.

## The texts

* čl. 16 st. 8: "Projiciranje osnovne koncepcije prostornog razvoja daje se za čitav planski period, a posebno
  za prvu etapu - period od četiri godine, za koji se donosi program mjera."
* čl. 23 st. 4: "Program mjera i aktivnosti za provođenje Prostornog plana radi se za prvu etapu realizacije,
  odnosno za dvogodišnji period."
* čl. 11: making a spatial plan has two phases, the Prostorna osnova (whose basic conception čl. 16 governs)
  and the plan (whose decision on implementation, with the programme, čl. 23 governs). Both belong to every
  plan (čl. 26 st. 1).
* čl. 27: čl. 10 to 27 are the basic content of the spatial plan of every kind; čl. 39 st. 1: a plan of an area
  of special features draws "određeni sadržaji" from them.
* čl. 47 st. 1: the Prostorna osnova of an urban plan "se priprema i izrađuje na način utvrđen u čl. 12. do 17.
  ove uredbe"; čl. 52 st. 3: the urban plan's programme contains "dinamika realizacije Urbnanističkog plana, sa
  posebno razrađenom prvom etapom realizacije u dvogodišnjem periodu".

The amendments show how the two parted: 63/04 had two years in both; 50/07 čl. 7 and 8 made both four; 84/10
čl. 2 returned only čl. 23 st. 4 to two. The situation is therefore one governed by the text after 84/10.

## Readings

* *One stage, not two.* Both paragraphs speak of the first stage ("prva etapa") and tie the same programme to
  it, so they define one period.
* *Successive programmes do not reconcile them.* čl. 23 st. 3 asks for new programmes "svake dvije godine", so
  two two-year programmes could cover four years. But čl. 23 st. 4 makes the first stage itself ("odnosno")
  two years; `stage_alone_clashes` proves the collision on the length of the stage only.
* *čl. 23 st. 5 is another programme.* The four-year "Program mjera za unapređenje stanja u prostoru" is
  adopted on the report made after four years; it is not the programme for the first stage.
* *No priority clause.* Neither paragraph yields to the other, and both are in one act, whose amendments are
  not ordered by *lex posterior*.
-/

namespace BihLaw.Findings.Bih1602CrossCheck

open BihLaw

/-- The kinds of planning document (Zakon 2/06 čl. 6 st. 2). -/
inductive PlanKind where
  | federation
  | canton
  | municipality
  /-- spatial plan of an area of special features (čl. 37 to 39) -/
  | specialArea
  | urban
  /-- zoning plan, regulation plan, urban project (čl. 56) -/
  | detailed
  deriving DecidableEq, Repr

/-- A planning document being prepared and made. -/
structure Situation where
  kind : PlanKind
  /-- the decree's text as amended by 84/10 governs the making of the plan -/
  after8410 : Bool
  /-- for an area of special features: the contents drawn from čl. 10 to 27 (čl. 39 st. 1) include the
  projection by stages and the programme of measures -/
  drawsStageContent : Bool

/-- How the plan's makers fix the first stage, in years. -/
structure Conduct where
  /-- length of the first stage of realisation -/
  firstStage : Nat
  /-- period of the programme of measures made for the first stage -/
  programme : Nat

/-- A spatial plan with the basic content of čl. 10 to 27: of the Federation, a canton or a municipality
(čl. 27), or of an area of special features so far as its content is drawn from them (čl. 39 st. 1). -/
def Situation.SpatialPlan (s : Situation) : Prop :=
  s.kind = .federation ∨ s.kind = .canton ∨ s.kind = .municipality ∨
    (s.kind = .specialArea ∧ s.drawsStageContent = true)

def uredba (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata",
    gazette := "Službene novine Federacije BiH 63/04, 50/07, 84/10", article }

/-- čl. 16 st. 8: "… a posebno za prvu etapu - period od četiri godine, za koji se donosi program mjera."
Conditions: a spatial plan is made under the text in force. Compliant: the first stage is four years and the
programme is adopted for that period. -/
def conceptStage : Norm Situation Conduct :=
  { source := uredba "čl. 16 st. 8"
    scope := fun s => s.after8410 = true ∧ s.SpatialPlan
    deontic := .duty fun _ c => c.firstStage = 4 ∧ c.programme = 4 }

/-- čl. 23 st. 4: "Program mjera i aktivnosti za provođenje Prostornog plana radi se za prvu etapu realizacije,
odnosno za dvogodišnji period." Conditions: a spatial plan is made under the text in force. Compliant: the
programme is made for the first stage, which is two years. -/
def programmeStage : Norm Situation Conduct :=
  { source := uredba "čl. 23 st. 4"
    scope := fun s => s.after8410 = true ∧ s.SpatialPlan
    deontic := .duty fun _ c => c.firstStage = 2 ∧ c.programme = 2 }

/-- The witness: after 84/10 a canton makes its spatial plan, first the Prostorna osnova with the basic
conception, then the plan with its decision on implementation. -/
def witness : Situation :=
  { kind := .canton, after8410 := true, drawsStageContent := false }

/-- The cantonal plan of `witness` is a spatial plan with the basic content of čl. 10 to 27, so čl. 16 st. 8
requires a first stage and programme of four years and čl. 23 st. 4 one of two years. No plan meets both; the
conditions are the same and the act is one, so no rule settles them. -/
theorem conflict : GenuineConflict conceptStage programmeStage := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inl rfl)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inl rfl)⟩
  · intro c ⟨h4, h2⟩
    have h4 := h4.1
    have h2 := h2.1
    omega

/-- The collision does not need the programme to cover the whole stage: the length of the first stage alone
cannot be both, so successive two-year programmes (čl. 23 st. 3) do not reconcile the paragraphs. -/
theorem stage_alone_clashes (c : Conduct) : ¬ (c.firstStage = 4 ∧ c.firstStage = 2) := by
  omega

/-! ## The urban plan -/

/-- čl. 47 st. 1 with čl. 16 st. 8: the urban plan's Prostorna osnova is made "na način utvrđen u čl. 12. do
17.", so its first stage too is four years, the period of its programme. -/
def urbanConceptStage : Norm Situation Conduct :=
  { source := uredba "čl. 47 st. 1 (čl. 16 st. 8)"
    scope := fun s => s.after8410 = true ∧ s.kind = .urban
    deontic := .duty fun _ c => c.firstStage = 4 ∧ c.programme = 4 }

/-- čl. 52 st. 3: the urban plan's programme contains the dynamics "sa posebno razrađenom prvom etapom
realizacije u dvogodišnjem periodu". It fixes the stage; it says nothing of the programme's own period. -/
def urbanProgrammeStage : Norm Situation Conduct :=
  { source := uredba "čl. 52 st. 3"
    scope := fun s => s.after8410 = true ∧ s.kind = .urban
    deontic := .duty fun _ c => c.firstStage = 2 }

/-- The same collision for an urban plan made after 84/10. -/
theorem conflict_urban : GenuineConflict urbanConceptStage urbanProgrammeStage := by
  refine ⟨{ witness with kind := .urban }, ⟨?_, ?_, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · intro c ⟨h4, h2⟩
    have h4 := h4.1
    have h2 : c.firstStage = 2 := h2
    omega

end BihLaw.Findings.Bih1602CrossCheck
