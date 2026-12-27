import BihLaw.Defects

/-!
# BIH-3344, second formalization (MH-2483)

Written from the claim and the articles alone (`corpus/canton-sarajevo/zakon-o-javnom-okupljanju/`; 32/09 with 11/11 applied
by the project, which leaves čl. 10, 16 and 17 as they were).

A ban may be issued up to 24 hours before the assembly where the notice was a late one (čl. 10 st. 4, čl. 16 st. 2). The
organiser has 24 hours from receipt to appeal (čl. 17 st. 1), so the time to appeal can run until the assembly begins. The
decision on the appeal must be issued and served at least 12 hours before the assembly (čl. 17 st. 4).

Reading: "u roku od najmanje 12 sati prije održavanja" sets a latest moment, 12 hours before the assembly. The start meant is
the announced one; another time would be a new notice (čl. 11 st. 7), and the appeal body cannot move the assembly.
-/

namespace BihLaw.Findings.Bih3344CrossCheck

/-- A peaceful assembly that was announced and banned, and the appeal against the ban. Every moment is a number of hours
before the announced start: a larger number is an earlier moment, a negative one lies after the start. -/
structure Situation where
  /-- the gathering is a peaceful assembly or public protest (čl. 8) -/
  peacefulAssembly : Bool
  /-- the competent police body banned it by a decision under čl. 16 st. 1 -/
  bannedUnderArt16 : Bool
  /-- the appellant is the organiser or its representative ("organizator, odnosno njegov zastupnik", čl. 17 st. 1) -/
  byOrganiser : Bool
  /-- the police took the notice as one of čl. 10 st. 4 (filed late, up to 48 hours before the start, with reasons). Whether
  the reasons are "naročito opravdani" decides only how late the ban may be; the duty does not depend on it. -/
  lateNotice : Bool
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
  /-- hours before the start at which it is served on the appellant ("dostaviti podnosiocu žalbe") -/
  served : Int
  deriving Repr, DecidableEq

def source (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o javnom okupljanju"
    gazette := "Službene novine Kantona Sarajevo 32/09, 11/11"
    article }

/-- Čl. 16 st. 2: "Rješenje iz stava (1) ovog člana mora se donijeti najkasnije 48 sati, a ukoliko se radi o slučaju iz člana
10. stav (4) ovog Zakona najkasnije 24 sata prije prijavljenog početka održavanja mirnog okupljanja." -/
def BanInTime (s : Situation) : Prop :=
  (if s.lateNotice then 24 else 48) ≤ s.banIssued

/-- Čl. 17 st. 1: the organiser appeals after receiving the ban and within 24 hours of receiving it. -/
def AppealInTime (s : Situation) : Prop :=
  s.banReceived ≤ s.banIssued ∧ s.appealFiled ≤ s.banReceived ∧ s.banReceived ≤ s.appealFiled + 24

instance (s : Situation) : Decidable (BanInTime s) := by unfold BanInTime; infer_instance
instance (s : Situation) : Decidable (AppealInTime s) := by unfold AppealInTime; infer_instance

/-- What complying takes. The decision is one on the appeal ("rješenje po žalbi"), so it is not issued before the appeal is
filed, and it is not served before it is issued. Čl. 17 st. 4 then
asks that it be both issued and served at least 12 hours before the assembly. -/
def Compliant (s : Situation) (c : Decision) : Prop :=
  c.issued ≤ s.appealFiled ∧ c.served ≤ c.issued ∧ 12 ≤ c.issued ∧ 12 ≤ c.served

/-- Čl. 17 st. 4: "Postupak rješavanja po žalbi je hitan, a rješenje po žalbi se mora donijeti i dostaviti podnosiocu žalbe u
roku od najmanje 12 sati prije održavanja mirnog okupljanja." St. 1: "Protiv rješenja iz člana 16. ovog Zakona organizator,
odnosno njegov zastupnik, može izjaviti žalbu najkasnije u roku od 24 sata po prijemu rješenja."

Conditions: a peaceful assembly, banned under čl. 16, and an appeal by the person čl. 17 st. 1 names, within its time limit.
The article has no condition on how long before the assembly the appeal is filed, and no exception. That the ban itself was
in time is not made a condition (the appeal lies against every ban of čl. 16); the witness meets it all the same. -/
def appealDecision : Norm Situation Decision :=
  { source := source "čl. 17 st. 4"
    scope := fun s => s.peacefulAssembly = true ∧ s.bannedUnderArt16 = true ∧ s.byOrganiser = true ∧ AppealInTime s
    deontic := .duty Compliant }

/-- A late notice; the ban is issued and served 24 hours before the assembly, the last moment čl. 16 st. 2 allows. The
organiser appeals 14 hours later, within the 24 hours of čl. 17 st. 1 and 10 hours before the assembly. -/
def witness : Situation :=
  { peacefulAssembly := true, bannedUnderArt16 := true, byOrganiser := true, lateNotice := true
    banIssued := 24, banReceived := 24, appealFiled := 10 }

theorem witness_ban_in_time : BanInTime witness := by decide

/-- Every appeal the duty governs that is filed less than 12 hours before the start is a case of the defect. -/
theorem impossibleAt_of_late_appeal (s : Situation) (hs : appealDecision.scope s) (h : s.appealFiled < 12) :
    ImpossibleDutyAt appealDecision s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro c hc
  have h1 := hc.1
  have h2 : 12 ≤ c.issued := hc.2.2.1
  omega

/-- **BIH-3344.** In the witness situation the duty governs and no decision on the appeal meets it. -/
theorem defect : ImpossibleDuty appealDecision :=
  ⟨witness, impossibleAt_of_late_appeal witness ⟨rfl, rfl, rfl, by decide⟩ (by decide)⟩

/-- Control: an appeal filed 12 hours before the start or earlier can be decided in time, however short the time is. -/
theorem meetable_of_early_appeal (s : Situation) (h : 12 ≤ s.appealFiled) : ∃ c, Compliant s c :=
  ⟨⟨s.appealFiled, s.appealFiled⟩, Int.le_refl _, Int.le_refl _, h, h⟩

/-- Control: were the duty read to cover only appeals filed 12 hours before the start or earlier, it could always be met. No
word of the article says so. -/
theorem no_defect_if_early_appeals_only :
    ¬ ImpossibleDuty { appealDecision with scope := fun s => appealDecision.scope s ∧ 12 ≤ s.appealFiled } :=
  not_impossibleDuty_of_meetable (compliant := Compliant) rfl fun s ha => meetable_of_early_appeal s ha.1.2

end BihLaw.Findings.Bih3344CrossCheck
