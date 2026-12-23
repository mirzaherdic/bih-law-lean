import BihLaw.Defects

/-!
# BIH-0730: mandatory suspension for criminal offences "из члана 120. став (1) овог Закона", an article that names no offence

Bosansko-podrinjski kanton Goražde, Закон о средњем образовању и одгоју (Službene novine Bosansko-podrinjskog kantona
Goražde 10/11, 5/16, 9/20, 4/24, 6/25; the amending laws applied in `corpus/`, no official consolidated text), čl. 117a
st. 1, inserted by 4/24 čl. 7: "Радник школе привремено се суспендује са послова и радних задатака које врши ако је
против њега покренут кривични поступак за дјела из члана 120. став (1) овог Закона, до окончања кривичног поступка."
Formalized in MH-761.

Čl. 120, one unnumbered paragraph, as printed in 10/11 and never amended: "Наставници и стручни сарадници имају право и
дужност да организују и обављају непосредан образовно-одгојни рад, прате, подстичу и помажу развој ученика, стручно се
усавршавају и извршавају друге задатке утврђене овим Законом и правилима школе." It names no criminal offence. The act's
list of offences is čl. 117 st. 1 (unfitness to work with children), which čl. 136 item а) and čl. 144 st. 1 cite.

Modelling choices.
* A situation is a school worker or another person and the offences for which criminal proceedings are pending against them
  (none: no proceedings).
* "дјела из члана N" are the criminal offences article N names (`named`). "став (1)" of čl. 120 is read as its only
  paragraph; read as a paragraph that does not exist, it names no offence either.
* The reference is to "овог Закона", so čl. 120 of another act (the criminal code) is not meant.
* Čl. 117a st. 2 (discretionary suspension) has a second, disciplinary branch and is not claimed dead.
-/

namespace BihLaw.Findings.Bih0730

open BihLaw

/-- Criminal offences, by the groups čl. 117 st. 1 lists, and any other. -/
inductive Offence where
  /-- против уставног поретка -/
  | constitutionalOrder
  /-- против живота и тијела -/
  | lifeAndBody
  /-- против слободе и права човјека и грађанина -/
  | freedomsAndRights
  /-- против сполне слободе и морала -/
  | sexualFreedom
  /-- против брака, породице и младежи -/
  | familyAndYouth
  /-- против здравља људи -/
  | health
  /-- против опште сигурности људи и имовине -/
  | generalSafety
  /-- против јавног реда и правног промета -/
  | publicOrder
  /-- против правосуђа -/
  | judiciary
  /-- против радних односа -/
  | labourRelations
  /-- кривична дјела подмићивања -/
  | bribery
  /-- против службене и друге одговорне функције -/
  | officialDuty
  /-- против човјечности и вриједности заштићених међународним правом -/
  | humanity
  /-- an offence of no group listed -/
  | other
  deriving DecidableEq

/-- The provisions čl. 117a st. 1 could cite. -/
inductive Provision where
  /-- čl. 117 st. 1: unfitness to work with children, as a control -/
  | art117
  /-- čl. 120: rights and duties of teachers, the article cited -/
  | art120
  deriving DecidableEq

/-- The criminal offences a provision names. -/
def named : Provision → List Offence
  | .art117 => [.constitutionalOrder, .lifeAndBody, .freedomsAndRights, .sexualFreedom, .familyAndYouth, .health,
      .generalSafety, .publicOrder, .judiciary, .labourRelations, .bribery, .officialDuty, .humanity]
  | .art120 => []

/-- A person and the criminal proceedings pending against them. -/
structure Situation where
  /-- "Радник школе" -/
  schoolWorker : Bool
  /-- The offences for which criminal proceedings have been brought and not ended. -/
  chargedWith : List Offence

/-- čl. 117a st. 1 (quoted above), with the provision it cites as a parameter: `suspension .art120` is the rule as
written.

Conditions encoded: a worker of the school; criminal proceedings are brought against them and not ended ("до окончања
кривичног поступка"); the proceedings are for an offence of the cited provision. No exception is written elsewhere.
Conduct: whether the worker is suspended ("привремено се суспендује"). `enacted`: 4/24 in force 8 May 2024. -/
def suspension (ref : Provision) : Norm Situation Bool :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25",
        article := "čl. 117a st. 1" },
    enacted := 20240508,
    scope := fun s => s.schoolWorker = true ∧ ∃ o ∈ s.chargedWith, o ∈ named ref,
    deontic := .duty fun _ suspended => suspended = true }

/-- Čl. 120 names no offence, so no proceedings are for an offence "из члана 120. став (1)": the conditions of the
mandatory suspension hold in no situation. -/
theorem defect : DeadRule (suspension .art120) := by
  intro _ ⟨_, _, _, ho⟩
  exact nomatch ho

/-- Control: with "члана 117." the rule lives: a teacher indicted for a sexual offence against a pupil. -/
theorem repaired_live : ¬ DeadRule (suspension .art117) :=
  not_deadRule_of_scope (s := ⟨true, [.sexualFreedom]⟩) ⟨rfl, .sexualFreedom, by decide, by decide⟩

end BihLaw.Findings.Bih0730
