import BihLaw.Defeasible

/-!
# BIH-4283 (rejected): a secondary-school employee moving to another secondary school without a competition (ŽZH primary school law čl. 79, secondary school law čl. 86 and 88)

Zakon o odgoju i obrazovanju u srednjoj školi (Narodne novine Županije Zapadnohercegovačke 20/17, 11/24, 13/24 (ispravka)) and Zakon o odgoju i
obrazovanju u osnovnoj školi (20/17, 11/24, 17/24); the amendments applied in the corpus. Formalized in MH-3499.

* Secondary čl. 86 st. 1: 'Radni odnos u srednjoj školi zasniva se, u pravilu, ugovorom o radu na temelju javnog natječaja.' St. 3 and 4: without a
  competition 'pod sljedećim uvjetima', items a) to e). Item d) is since 11/24 the move 's jednog radnog mjesta na drugo radno mjesto u istoj školi'.
* Secondary čl. 88 st. 1: 'Zaposlenici primljeni na neodređeno vrijeme u osnovnim i srednjim školama Županije mogu prijeći iz jedne škole u drugu na
  slobodno radno mjesto za koje je potrebna isti smjer i stupanj stručne spreme na razini Županije. … Ministarstvo donosi rješenje …'; st. 2: for no more
  hours than in the former school, and only where the post cannot be filled under čl. 87 st. 2 and 3; st. 4: once.
* Primary čl. 79 says the same in the same words, with its čl. 78 for čl. 87.

**Why it is no defect.** The candidate read čl. 88 as 11/24 printed it: replaced by a rule on moves inside one school. The correction 13/24 says
that the new text is čl. 88a and that čl. 88 stays. So the secondary law itself allows the move by a decision of the Ministry. That rule is narrower than
čl. 86, which covers every taking on of an employee, in the same act: it prevails (`settled`). Čl. 86 then does not reach the move, and the primary law
allows nothing the secondary law forbids (`not_genuine`). That čl. 88 is the special rule is an inference from its words, not a clause; čl. 87 st. 4
and 5 support it ('Mogu prijeći u drugu školu u skladu s člankom 88. ovog Zakona').

Modelling choice. Čl. 86 is encoded as one rule for every taking on: a competition, or a case of st. 4. 'U pravilu' is left out, which makes čl. 86 stricter.
-/

namespace BihLaw.Findings.Bih4283

open BihLaw

/-- A secondary school considers taking a person on for a post. -/
structure Engagement where
  /-- employed for an indefinite term in another primary or secondary school of the canton -/
  indefiniteElsewhere : Bool
  /-- the post is vacant and needs the person's field and level of qualification -/
  vacantSameQualification : Bool
  /-- the person's indefinite employment covers at least the hours of the move -/
  hoursCovered : Bool
  /-- the post can be filled with an unassigned employee (secondary čl. 87 st. 2 and 3, primary čl. 78 st. 2 and 3) -/
  fillableFromRegister : Bool
  /-- the person has used the right to move before -/
  movedBefore : Bool
  /-- the Ministry granted the person's request by a decision -/
  ministryGranted : Bool
  /-- a case of secondary čl. 86 st. 4 a) to e), with the Ministry's prior consent (st. 3) -/
  listedCase : Bool
  deriving Repr

inductive Conduct where
  | takeOnAfterCompetition
  | takeOnWithoutCompetition
  | doNotTakeOn
  deriving DecidableEq, Repr

def secondary (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u srednjoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24, 13/24 (ispravka)", article }

def primary (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u osnovnoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24, 17/24", article }

/-- The conditions of secondary čl. 88 st. 1, 2 and 4, and of primary čl. 79 st. 1, 2 and 4. -/
def Move (s : Engagement) : Prop :=
  s.indefiniteElsewhere = true ∧ s.vacantSameQualification = true ∧ s.hoursCovered = true ∧ s.fillableFromRegister = false ∧
    s.movedBefore = false ∧ s.ministryGranted = true

/-- Secondary čl. 86 st. 1, 3 and 4 taken alone: every taking on needs a competition or a listed case. Dated by 11/24, which wrote
item d) of st. 4. -/
def competitionRule : Norm Engagement Conduct :=
  { source := secondary "čl. 86 st. 1, 3, 4", enacted := 20240605, scope := fun _ => True
    deontic := .duty fun s c => c = .takeOnWithoutCompetition → s.listedCase = true }

/-- Secondary čl. 88: the move to another school, allowed by the Ministry's decision. -/
def moveSecondary : Norm Engagement Conduct :=
  { source := secondary "čl. 88 st. 1, 2, 4", enacted := 20171124, scope := Move
    deontic := .permission fun _ c => c = .takeOnWithoutCompetition }

/-- Primary čl. 79: the same words, also for the staff of secondary schools. -/
def movePrimary : Norm Engagement Conduct :=
  { source := primary "čl. 79 st. 1, 2, 4", enacted := 20171124, scope := Move
    deontic := .permission fun _ c => c = .takeOnWithoutCompetition }

/-- A teacher of gymnasium A, with a full load, whom the Ministry lets move to a vacant post of the same kind in gymnasium B. -/
def teacher : Engagement :=
  { indefiniteElsewhere := true, vacantSameQualification := true, hoursCovered := true, fillableFromRegister := false,
    movedBefore := false, ministryGranted := true, listedCase := false }

theorem teacher_moves : Move teacher := ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Čl. 86 and čl. 88 taken alone point apart for the teacher. -/
theorem collide : Collide moveSecondary competitionRule teacher :=
  ⟨Norm.applies_of_no_exceptions rfl teacher_moves, Norm.applies_of_no_exceptions rfl trivial,
    .takeOnWithoutCompetition, rfl, fun h => Bool.noConfusion (h rfl)⟩

/-- Every move is a taking on; a person without a job in a school is taken on under čl. 86 only. -/
theorem more_specific : MoreSpecific moveSecondary competitionRule :=
  ⟨fun _ _ => trivial, { teacher with indefiniteElsewhere := false }, trivial, fun h => Bool.noConfusion h.1⟩

/-- *Lex specialis* within the secondary law: čl. 88 prevails over čl. 86. -/
theorem settled : Settled moveSecondary competitionRule :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 86 as it reads beside čl. 88 of its own act: the move is an exception. -/
def competitionRuleInAct : Norm Engagement Conduct :=
  { competitionRule with exceptions := [{ source := secondary "čl. 88", holds := Move }] }

/-- The rejection: the secondary law does not forbid what primary čl. 79 allows. -/
theorem not_genuine : ¬ GenuineConflict movePrimary competitionRuleInAct :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h.1.1.1⟩) h

/-! ## Control -/

/-- On the text the candidate was recorded on, without čl. 88, the primary law's permission meets the bare čl. 86, later and wider, and the conflict is
genuine: the rejection rests on the correction 13/24. -/
theorem conflict_without_cl88 : GenuineConflict movePrimary competitionRule :=
  ⟨teacher,
    ⟨Norm.applies_of_no_exceptions rfl teacher_moves, Norm.applies_of_no_exceptions rfl trivial,
      .takeOnWithoutCompetition, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, more_specific⟩ ⟨rfl, rfl, by decide, by decide⟩⟩

end BihLaw.Findings.Bih4283
