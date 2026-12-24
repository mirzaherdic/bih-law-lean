import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0813, cross-check (MH-1142)

Second formalization, written without reading `BihLaw.Findings.Bih0813` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1142 and the text in `corpus/` of the Zakon o prostornom uređenju of
Županija Zapadnohercegovačka (7/24, 23/25, "ZPU") and the federal Zakon o prostornom planiranju i korištenju zemljišta
na nivou Federacije BiH (2/06 to 72/24, "ZPP").

**The federal rule binds the canton.** The ZPP regulates planning "na nivou Federacije" (čl. 1), but čl. 23 st. 1 names
the bodies it speaks to: "Parlament, zakonodavno tijelo kantona ili općinsko vijeće", and st. 4 takes up "zakonodavna
tijela iz stava 1. ovog člana". Čl. 116a obliges the cantonal assemblies to bring their spatial planning laws into line
with it. The kinds of plan of ZPU čl. 15 are those of ZPP čl. 6 st. 2. No clause of the ZPP yields to cantonal law on the
length of a ban (čl. 24 st. 4 and čl. 29 st. 2 leave to the canton the preparing body and the procedure of adoption).

**The question** is whether the ban may still be applied in a given month. The conduct is that of the body applying it.
-/

namespace BihLaw.Findings.Bih0813CrossCheck

open BihLaw

/-- Who adopted the decision to make the plan and the ban (ZPP čl. 23 st. 1; ZPU čl. 12 st. 1). -/
inductive Body where
  | parlamentFederacije
  | skupstinaZupanije
  | vijeceJedinice
  deriving DecidableEq, Repr

/-- What the decision sets going ("izradi, izmjeni ili dopuni", ZPU čl. 12 st. 1). -/
inductive Step where
  | izrada
  | izmjena
  | dopuna
  deriving DecidableEq, Repr

/-- Development plans or detailed plans (ZPU čl. 15; ZPP čl. 6 st. 2). -/
inductive PlanKind where
  | razvojni
  | detaljni
  deriving DecidableEq, Repr

structure Situation where
  body : Body
  step : Step
  plan : PlanKind
  /-- the ban was adopted together with the decision to start making (amending, supplementing) the plan -/
  banWithDecision : Bool
  /-- the plot lies in the area, or part of it, for which the plan is made and the ban was imposed -/
  plotInBannedArea : Bool
  /-- full months for which the ban has already been applied -/
  monthsApplied : Nat
  /-- the plan (its amendment or supplement) has been adopted -/
  planAdopted : Bool
  /-- the works serve safety and the basic needs of the population (ZPU čl. 12 st. 2) -/
  safetyOrBasicNeeds : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- the ban is applied to the plot: building on it is refused because of the ban -/
  | applyBan
  /-- the ban is no longer applied -/
  | banEnded
  deriving DecidableEq, Repr

def zpu (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o prostornom uređenju"
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

def zpp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24"
    article }

/-- ZPU čl. 12 st. 1: a ban may be imposed "kada je to neophodno za budući razvoj naselja, izgradnju prometnica, uređenje
voda, zaštitu prirodnog i graditeljskog nasljeđa i slično". -/
def necessary : OpenTerm Situation :=
  { term := "kada je to neophodno za budući razvoj naselja, izgradnju prometnica, uređenje voda, zaštitu prirodnog i graditeljskog nasljeđa i slično"
    source := zpu "čl. 12 st. 1"
    decidedBy := "Skupština Županije, odnosno vijeće jedinice lokalne samouprave"
    why := "whether a ban is necessary for the future development of the area is the assembly's or council's judgement" }

/-- ZPU čl. 12 st. 2: "… se ne dozvoljava nikakva izgradnja, osim zahvata u prostoru koji se izvode u svrhu sigurnosti i
zadovoljenja osnovnih životnih potreba stanovništva". -/
def safetyWorks : Exception Situation :=
  { source := zpu "čl. 12 st. 2", holds := fun s => s.safetyOrBasicNeeds = true }

/-- ZPU čl. 12 st. 1: "Skupština Županije, odnosno vijeće jedinice lokalne samouprave mogu zabraniti građenje na
određenim dijelovima područja kada je to neophodno za …, prilikom donošenja odluka o pristupanju izradi, izmjeni ili
dopuni dokumenata prostornog uređenja"; st. 3: "Zabrana građenja iz stavka (1) ovog članka traje do usvajanja
odgovarajućeg dokumenta prostornog uređenja". The canton empowers the body to keep the ban until the plan is adopted;
the elapsed time is no condition. -/
def banUntilPlan : Norm Situation Conduct :=
  { source := zpu "čl. 12 st. 1-3"
    enacted := 20240330
    scope := fun s =>
      s.body ≠ .parlamentFederacije ∧ s.banWithDecision = true ∧ s.plotInBannedArea = true ∧ necessary.Holds s
    exceptions := [safetyWorks]
    deontic := .permission fun s c => c = .applyBan → s.planAdopted = false }

/-- ZPU čl. 37 st. 4, for detailed plans: "… donosi, po potrebi u skladu s odredbama članka 12. ovog Zakona i odluku o
zabrani građenja … Odluka o zabrani građenja primjenjuje se do donošenja detaljnog plana prostornog uređenja". It speaks
only of "izradi", and st. 2 of "izradu, odnosno izmjenu ili dopunu"; only making a plan is encoded. -/
def banUntilDetailedPlan : Norm Situation Conduct :=
  { banUntilPlan with
    source := zpu "čl. 37 st. 4"
    scope := fun s => banUntilPlan.scope s ∧ s.plan = .detaljni ∧ s.step = .izrada }

/-- ZPP čl. 23 st. 4: "Donošenjem odluke o pristupanju izradi planskog dokumenta zakonodavna tijela iz stava 1. ovog
člana, po potrebi, donose i odluku o zabrani građenja na prostoru ili dijelu prostora za koji se plan izrađuje. Odluka o
zabrani građenja primjenjuje se do donošenja planskog dokumenta a najduže u trajanju od dvije godine." St. 5 extends the
procedure to amendments ("Izmjena planskog dokumenta vrši se po postupku i na način predviđen za izradu"), so `step` is
no condition. Two years are 24 full months. -/
def banTwoYears : Norm Situation Conduct :=
  { source := zpp "čl. 23 st. 1, 4"
    enacted := 20060126
    scope := fun s => s.banWithDecision = true ∧ s.plotInBannedArea = true
    deontic := .duty fun s c => c = .applyBan → s.planAdopted = false ∧ s.monthsApplied < 24 }

/-- A municipal council decided to make a regulatory plan and banned building in its area; thirty months later the plan
is still not adopted, and someone wants to build an ordinary house there. -/
def witness : Situation :=
  { body := .vijeceJedinice, step := .izrada, plan := .detaljni, banWithDecision := true, plotInBannedArea := true
    monthsApplied := 30, planAdopted := false, safetyOrBasicNeeds := false }

theorem unsettled : ¬ Settled banUntilPlan banTwoYears ∧ ¬ Settled banTwoYears banUntilPlan :=
  unsettled_of_order_ne (by simp [banUntilPlan, banTwoYears, zpu, zpp]) id id

/-- Every ban of the canton's law that has run two years with the plan not adopted is in conflict: the canton lets it go
on, the federal law has ended it. -/
theorem conflict_after_two_years {s : Situation} (hb : s.body ≠ .parlamentFederacije) (hd : s.banWithDecision = true)
    (hp : s.plotInBannedArea = true) (hn : necessary.Holds s) (hw : s.safetyOrBasicNeeds = false)
    (hm : 24 ≤ s.monthsApplied) (ha : s.planAdopted = false) :
    GenuineConflictAt banUntilPlan banTwoYears s := by
  refine ⟨⟨⟨⟨hb, hd, hp, hn⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hd, hp⟩,
    .applyBan, fun _ => ha, fun h => ?_⟩, unsettled⟩
  · intro e he
    simp [banUntilPlan] at he
    subst he
    simp [safetyWorks, hw]
  · have := (h rfl).2
    omega

/-- Witness: the municipal council's ban in its thirty-first month, the regulatory plan not yet adopted. It rests on the
council's judgement that the ban was necessary (`necessary`). -/
theorem conflict (h : necessary.Holds witness) : GenuineConflict banUntilPlan banTwoYears :=
  ⟨witness, conflict_after_two_years (by decide) rfl rfl h rfl (by decide) rfl⟩

/-- The same under the special rule for detailed plans, ZPU čl. 37 st. 4. -/
theorem conflict_detailed_plan (h : necessary.Holds witness) :
    GenuineConflict banUntilDetailedPlan banTwoYears := by
  obtain ⟨⟨⟨hs, he⟩, hd, hc⟩, _⟩ :=
    conflict_after_two_years (s := witness) (by decide) rfl rfl h rfl (by decide) rfl
  exact ⟨witness, ⟨⟨⟨hs, rfl, rfl⟩, he⟩, hd, hc⟩,
    unsettled_of_order_ne (by simp [banUntilDetailedPlan, banTwoYears, zpu, zpp]) id id⟩

/-- Control: in the first two years the rules agree; everything the canton allows the federal law allows too. -/
theorem no_collision_within_two_years {s : Situation} (hm : s.monthsApplied < 24) :
    ¬ Collide banUntilPlan banTwoYears s := by
  intro ⟨_, _, c, hp, hn⟩
  exact hn fun hc => ⟨hp hc, hm⟩

end BihLaw.Findings.Bih0813CrossCheck
