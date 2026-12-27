import BihLaw.Defects

/-!
# BIH-3345, second formalization (MH-2483)

Written from the claim and the articles alone (`corpus/canton-bosansko-podrinjski/zakon-o-javnom-okupljanju/`, 11/15).

The ban must be issued at least 48 hours before the assembly (čl. 16 st. 2), but nothing says when it must reach the
organiser. The 24 hours to appeal run from receipt (čl. 17 st. 1), so a ban received late can be appealed until shortly before
the assembly. The decision on the appeal must be issued at least 12 hours before the assembly (čl. 17 st. 3); unlike the law of
Kanton Sarajevo, this one does not speak of serving it.

Reading: "у року од најмање 12 сати прије одржавања" sets a latest moment, 12 hours before the assembly. The start meant is
the announced one; another time would be a new notice (čl. 14 st. 7), and the appeal body cannot move the assembly.
-/

namespace BihLaw.Findings.Bih3345CrossCheck

/-- A peaceful assembly that was announced and banned, and the appeal against the ban. Every moment is a number of hours
before the announced start: a larger number is an earlier moment, a negative one lies after the start. -/
structure Situation where
  /-- the gathering is a peaceful assembly or public protest (čl. 8) -/
  peacefulAssembly : Bool
  /-- the competent police body banned it by a decision under čl. 16 st. 1 -/
  bannedUnderArt16 : Bool
  /-- the appellant is the organiser ("организатор", čl. 17 st. 1), in person or through the representative of čl. 11 st. 2 -/
  byOrganiser : Bool
  /-- the ban is issued ("donijeti", čl. 16 st. 2) -/
  banIssued : Int
  /-- the organiser receives the ban ("po prijemu rješenja", čl. 17 st. 1) -/
  banReceived : Int
  /-- the appeal is filed -/
  appealFiled : Int
  deriving Repr, DecidableEq

/-- What the appeal body does with the appeal. -/
structure Decision where
  /-- hours before the start at which the decision on the appeal is issued -/
  issued : Int
  deriving Repr, DecidableEq

def source (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о јавном окупљању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/15"
    article }

/-- Čl. 16 st. 2: "Рјешење из става (1) овог члана мора се донијети најкасније 48 сати прије пријављеног почетка одржавања
мирног окупљања." -/
def BanInTime (s : Situation) : Prop :=
  48 ≤ s.banIssued

/-- Čl. 17 st. 1: the organiser appeals after receiving the ban and within 24 hours of receiving it. -/
def AppealInTime (s : Situation) : Prop :=
  s.banReceived ≤ s.banIssued ∧ s.appealFiled ≤ s.banReceived ∧ s.banReceived ≤ s.appealFiled + 24

instance (s : Situation) : Decidable (BanInTime s) := by unfold BanInTime; infer_instance
instance (s : Situation) : Decidable (AppealInTime s) := by unfold AppealInTime; infer_instance

/-- What complying takes. The decision is one on the appeal ("rješenje po žalbi"), so it is not issued before the appeal is
filed. Čl. 17 st. 3 then asks
that it be issued at least 12 hours before the assembly. -/
def Compliant (s : Situation) (c : Decision) : Prop :=
  c.issued ≤ s.appealFiled ∧ 12 ≤ c.issued

/-- Čl. 17 st. 3: "Поступак рјешавања по жалби је хитан, а рјешење по жалби се мора донијети у року од најмање 12 сати прије
одржавања мирног окупљања." St. 1: "Против рјешења из члана 16. овог закона организатор, може изјавити жалбу полицијском
комесару у Управи полиције у саставу Министарства … најкасније у року од 24 сата по пријему рјешења."

Conditions: a peaceful assembly, banned under čl. 16, and an appeal by the person čl. 17 st. 1 names, within its time limit.
The article has no condition on how long before the assembly the appeal is filed, and no exception. That the ban itself was
in time is not made a condition (the appeal lies against every ban of čl. 16); the witness meets it all the same. -/
def appealDecision : Norm Situation Decision :=
  { source := source "čl. 17 st. 3"
    scope := fun s => s.peacefulAssembly = true ∧ s.bannedUnderArt16 = true ∧ s.byOrganiser = true ∧ AppealInTime s
    deontic := .duty Compliant }

/-- The ban is issued 48 hours before the assembly, in time, and received 30 hours before it. The organiser appeals 20
hours later, within the 24 hours of čl. 17 st. 1 and 10 hours before the assembly. -/
def witness : Situation :=
  { peacefulAssembly := true, bannedUnderArt16 := true, byOrganiser := true
    banIssued := 48, banReceived := 30, appealFiled := 10 }

theorem witness_ban_in_time : BanInTime witness := by decide

/-- Every appeal the duty governs that is filed less than 12 hours before the start is a case of the defect. -/
theorem impossibleAt_of_late_appeal (s : Situation) (hs : appealDecision.scope s) (h : s.appealFiled < 12) :
    ImpossibleDutyAt appealDecision s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro c hc
  have h1 := hc.1
  have h2 : 12 ≤ c.issued := hc.2
  omega

/-- **BIH-3345.** In the witness situation the duty governs and no decision on the appeal meets it. -/
theorem defect : ImpossibleDuty appealDecision :=
  ⟨witness, impossibleAt_of_late_appeal witness ⟨rfl, rfl, rfl, by decide⟩ (by decide)⟩

/-- Control: an appeal filed 12 hours before the start or earlier can be decided in time, however short the time is. -/
theorem meetable_of_early_appeal (s : Situation) (h : 12 ≤ s.appealFiled) : ∃ c, Compliant s c :=
  ⟨⟨s.appealFiled⟩, Int.le_refl _, h⟩

/-- Control: were the duty read to cover only appeals filed 12 hours before the start or earlier, it could always be met. No
word of the article says so. -/
theorem no_defect_if_early_appeals_only :
    ¬ ImpossibleDuty { appealDecision with scope := fun s => appealDecision.scope s ∧ 12 ≤ s.appealFiled } :=
  not_impossibleDuty_of_meetable (compliant := Compliant) rfl fun s ha => meetable_of_early_appeal s ha.1.2

end BihLaw.Findings.Bih3345CrossCheck
