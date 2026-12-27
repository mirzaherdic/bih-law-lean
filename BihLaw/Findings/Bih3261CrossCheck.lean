import BihLaw.Defeasible

/-!
# BIH-3261, second formalization (MH-2409)

Made from the claim and the articles in `corpus/`, before the first module was opened.

A cantonal court in Kanton 10, deciding an appeal, convicts a person the municipal court acquitted.
The constitution of the canton makes that decision final; the Federation's law on criminal
procedure allows an appeal against it, on which the Supreme Court of the Federation decides.
-/

namespace BihLaw.Findings.Bih3261CrossCheck

/-- The court whose decision it is. -/
inductive Court where
  | municipal
  | cantonal
  | supreme
  deriving DecidableEq

/-- What the court decided on. -/
inductive Instance where
  | first
  | onAppealAgainstMunicipalCourt
  | onOtherAppeal
  deriving DecidableEq

/-- A decision of a court. -/
structure Decision where
  court : Court
  /-- The municipal or cantonal court is one of Kanton 10. -/
  inCanton : Bool
  inst : Instance
  /-- A judgment of a panel of the appeals division in criminal proceedings (čl. 25 st. 3, 333). -/
  criminalAppealJudgment : Bool
  /-- The first-instance judgment acquitted the accused. -/
  acquittedAtFirst : Bool
  /-- This judgment declares the accused guilty. -/
  declaresGuilty : Bool
  /-- The panel altered the first judgment (čl. 333 st. 1 tač. a). -/
  altered : Bool
  /-- The panel gave its own judgment at a hearing, on an appeal against the acquittal (tač. b). -/
  atHearing : Bool
  /-- The case turns on a question of the Constitution, laws or other rules of the Federation. -/
  federalQuestion : Bool

/-- What can follow: a timely ordinary appeal of a person entitled to it is taken up and decided,
or the decision stands without one. -/
inductive Course where
  | ordinaryAppeal
  | stands
  deriving DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96, 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98",
    article := "čl. 50" }

def procedureSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 333 st. 1; čl. 333 st. 2" }

def federationSource : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article := "čl. IV.C.15 st. 1" }

/-- Ustav Hercegbosanske županije čl. 50: 'Odluke županijskih sudova donesene po žalbama i odluke
općinskih sudova su konačne i obvezujuće.' As printed it also makes every decision of a municipal
court final ('i odluke'; the Posavina text has 'na odluke'). The case here is a decision of the
cantonal court on an appeal against a municipal court, which falls under both wordings. -/
def canton : Norm Decision Course :=
  { source := cantonSource
    scope := fun s => s.inCanton = true ∧ (s.court = .municipal ∨
      (s.court = .cantonal ∧ s.inst ≠ .first))
    deontic := .duty fun _ c => c = .stands }

/-- FBiH Zakon o krivičnom postupku čl. 333 st. 1: 'Protiv presude vijeća žalbenog odjeljenja
dozvoljena je žalba u slučaju ako je: a) vijeće žalbenog odjeljenja preinačilo prvostepenu presudu
kojom je optuženi oslobođen od optužbe i izreklo presudu kojom se optuženi proglašava krivim;
b) vijeće žalbenog odjeljenja u vezi sa žalbom na oslobađajuću presudu na raspravi donijelo presudu
kojom se optuženi proglašava krivim.' St. 2: 'O žalbi protiv drugostepene presude odlučuje Vrhovni
sud Federacije …'. The law binds municipal and cantonal courts alike (čl. 1). -/
def procedure : Norm Decision Course :=
  { source := procedureSource
    scope := fun s => s.court ≠ .municipal ∧ s.inst ≠ .first ∧ s.criminalAppealJudgment = true ∧
      s.acquittedAtFirst = true ∧ s.declaresGuilty = true ∧ (s.altered = true ∨ s.atHearing = true)
    deontic := .permission fun _ c => c = .ordinaryAppeal }

/-- The cantonal court alters the acquittal by a municipal court of the canton and convicts. -/
def convictedOnAppeal : Decision :=
  { court := .cantonal, inCanton := true, inst := .onAppealAgainstMunicipalCourt,
    criminalAppealJudgment := true, acquittedAtFirst := true, declaresGuilty := true,
    altered := true, atHearing := false, federalQuestion := true }

theorem canton_applies : canton.applies convictedOnAppeal :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, by decide⟩⟩

/-- A municipal court of the canton acquits; on the prosecutor's appeal the cantonal court alters the
judgment and declares the accused guilty. It is a decision of the cantonal court on an appeal, so
čl. 50 makes it final; it is a judgment of čl. 333 st. 1 tač. a, so an appeal to the Supreme Court is
allowed. The norms belong to two legal orders and neither gives way to the other. -/
theorem conflict : GenuineConflict procedure canton :=
  ⟨convictedOnAppeal,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl, rfl, Or.inl rfl⟩, canton_applies,
      .ordinaryAppeal, rfl, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same with a judgment given at a hearing (tač. b). -/
theorem conflict_at_hearing :
    GenuineConflictAt procedure canton { convictedOnAppeal with altered := false, atHearing := true } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl, rfl, Or.inr rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, by decide⟩⟩, .ordinaryAppeal, rfl, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Ustav FBiH čl. IV.C.15 st. 1: 'Vrhovni sud najviši je žalbeni sud Federacije, uključujući i
odlučivanje o žalbama na odluke kantonalnih sudova u vezi sa pitanjima koja se tiču Ustava, zakona i
drugih propisa Federacije i drugim pitanjima utvrđenim zakonodavstvom Federacije, osim onih iz
nadležnosti Ustavnog suda.' With čl. V.4 ('Ustavi kantona moraju biti u skladu sa ovim ustavom')
it shows which side is the higher one. -/
def federation : Norm Decision Course :=
  { source := federationSource
    scope := fun s => s.court = .cantonal ∧ s.federalQuestion = true
    deontic := .permission fun _ c => c = .ordinaryAppeal }

theorem conflict_federation : GenuineConflict federation canton :=
  ⟨convictedOnAppeal,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, canton_applies, .ordinaryAppeal, rfl, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- 'Konačne' is read as: no ordinary appeal is left. If it said only that the decision binds and
that the courts of the canton have finished with it, čl. 50 would forbid no appeal to the Supreme
Court and nothing would collide. The article has no such words, and appeals to the Supreme Court
are the only ordinary remedy its rule on decisions of the cantonal court can exclude. -/
theorem no_collision_if_final_within_canton :
    ¬ GenuineConflict procedure { canton with deontic := .duty fun _ _ => True } := by
  intro ⟨_, ⟨_, _, _, _, h⟩, _⟩
  exact h trivial

/-- Where the first judgment was no acquittal, čl. 333 gives no appeal and nothing collides. -/
theorem no_collision_without_acquittal {s : Decision} (h : s.acquittedAtFirst = false) :
    ¬ GenuineConflictAt procedure canton s := by
  intro ⟨⟨hp, _, _⟩, _⟩
  have := hp.1.2.2.2.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih3261CrossCheck
