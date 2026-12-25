import BihLaw.Defeasible

/-!
# BIH-1563, second formalization (cross-check, MH-1432)

The conduct is whether the convicted accused takes an appeal to the Supreme Court of the Federation.

* Canton, čl. 51: "Odluke Županijskog suda donijete po žalbama na odluke općinskih sudova su konačne i obvezujuće." A final
  decision is one no further appeal lies against. The article makes no exception and names no other law.
* ZKP FBiH, čl. 333 st. 1: "Protiv presude vijeća žalbenog odjeljenja dozvoljena je žalba u slučaju ako je: a) vijeće žalbenog
  odjeljenja preinačilo prvostepenu presudu kojom je optuženi oslobođen od optužbe i izreklo presudu kojom se optuženi
  proglašava krivim; b) vijeće žalbenog odjeljenja u vezi sa žalbom na oslobađajuću presudu na raspravi donijelo presudu kojom
  se optuženi proglašava krivim." St. 2: the Supreme Court decides. The panel is the one of the second-instance court (čl. 25
  st. 3), for a municipal court the cantonal court (Zakon o sudovima u FBiH, čl. 28: "da odlučuje o žalbama protiv odluka
  općinskih sudova").
* Constitution of the Federation, čl. IV.C.15 st. 1: the Supreme Court is the highest court of appeal, "uključujući i
  odlučivanje o žalbama na odluke kantonalnih sudova u vezi sa pitanjima koja se tiču Ustava, zakona i drugih propisa Federacije
  i drugim pitanjima utvrđenim zakonodavstvom Federacije". Cantonal constitutions must conform to it (čl. V.4).

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation. The two norms are of
different legal orders, so no date is given: *lex posterior* does not reach across them.
-/

namespace BihLaw.Findings.Bih1563CrossCheck

open BihLaw

/-- The court that decided at first instance. -/
inductive FirstCourt where
  | municipal | cantonal
  deriving DecidableEq, Repr

/-- What the second-instance panel did with the judgment under appeal. -/
inductive Outcome where
  /-- appeal rejected, judgment confirmed (čl. 328) -/
  | confirmed
  /-- judgment quashed and the case sent back (čl. 330) -/
  | quashed
  /-- judgment changed without a hearing, the accused found guilty (čl. 329; čl. 333 st. 1 a) -/
  | changedToGuilty
  /-- new judgment after a hearing at second instance, the accused found guilty (čl. 332; čl. 333 st. 1 b) -/
  | guiltyAfterHearing
  /-- any other change -/
  | otherChange
  deriving DecidableEq, Repr

/-- A decision of the cantonal court of the canton or of the Supreme Court on an appeal. -/
structure Situation where
  firstCourt : FirstCourt
  /-- the case is a criminal one, under the ZKP -/
  criminal : Bool
  /-- the first-instance judgment acquitted the accused -/
  acquittedAtFirst : Bool
  outcome : Outcome
  deriving DecidableEq, Repr

/-- The accused appeals to the Supreme Court in time, or not. -/
inductive Conduct where
  | appealToSupremeCourt | noAppeal
  deriving DecidableEq, Repr

def Outcome.guilty : Outcome → Bool
  | .changedToGuilty | .guiltyAfterHearing => true
  | _ => false

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution, act := "Ustav Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
    article }

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article }

def ustav (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

/-- Čl. 51. Condition: a decision of the cantonal court on an appeal against a decision of a municipal court, in any
matter. Duty: it is final, so no appeal is taken against it. -/
def finalDecision : Norm Situation Conduct where
  source := zzh "čl. 51"
  scope s := s.firstCourt = .municipal
  deontic := .duty fun _ c => c = .noAppeal

/-- Čl. 333 st. 1 and 2. Conditions: a criminal case, an acquittal at first instance, and a second-instance judgment that finds
the accused guilty, by a change (a) or after a hearing (b). The first court may be either. Permission: an appeal, on which the
Supreme Court decides. -/
def thirdInstanceAppeal : Norm Situation Conduct where
  source := zkp "čl. 333 st. 1, 2"
  scope s := s.criminal = true ∧ s.acquittedAtFirst = true ∧ s.outcome.guilty = true
  deontic := .permission fun _ c => c = .appealToSupremeCourt

/-- Čl. IV.C.15 st. 1. Conditions: a decision of a cantonal court (here: on an appeal from a municipal court) in a matter where
federal legislation gives an appeal, which čl. 333 does. Permission: the appeal to the Supreme Court. Čl. V.4 gives it priority
over the cantonal constitution: "Ustavi kantona moraju biti u skladu sa ovim ustavom." -/
def highestCourtOfAppeal : Norm Situation Conduct where
  source := ustav "čl. IV.C.15 st. 1"
  scope s := s.firstCourt = .municipal ∧ s.criminal = true ∧ s.acquittedAtFirst = true ∧ s.outcome.guilty = true
  outranks src := src.jurisdiction = .canton "Zapadnohercegovački"
  deontic := .permission fun _ c => c = .appealToSupremeCourt

theorem unsettled : ¬ Settled thirdInstanceAppeal finalDecision ∧ ¬ Settled finalDecision thirdInstanceAppeal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Every conviction by the cantonal court of a person a municipal court acquitted is a case of the conflict. -/
theorem conflict_at {s : Situation} (hm : s.firstCourt = .municipal) (hc : s.criminal = true)
    (ha : s.acquittedAtFirst = true) (hg : s.outcome.guilty = true) :
    GenuineConflictAt thirdInstanceAppeal finalDecision s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hc, ha, hg⟩, Norm.applies_of_no_exceptions rfl hm,
    .appealToSupremeCourt, rfl, fun h => by cases h⟩, unsettled⟩

/-- Witness: the municipal court acquits; on the prosecutor's appeal the cantonal court changes the judgment and finds the
accused guilty. Čl. 333 st. 1 a) gives the accused an appeal to the Supreme Court; under čl. 51 the decision is final. -/
theorem conflict : GenuineConflict thirdInstanceAppeal finalDecision :=
  ⟨⟨.municipal, true, true, .changedToGuilty⟩, conflict_at rfl rfl rfl rfl⟩

/-- The same after a hearing before the cantonal court (st. 1 b). -/
theorem conflict_after_hearing : GenuineConflict thirdInstanceAppeal finalDecision :=
  ⟨⟨.municipal, true, true, .guiltyAfterHearing⟩, conflict_at rfl rfl rfl rfl⟩

/-- The jurisdiction the Constitution of the Federation gives the Supreme Court collides with čl. 51 too. -/
theorem conflict_constitution : GenuineConflict highestCourtOfAppeal finalDecision :=
  ⟨⟨.municipal, true, true, .changedToGuilty⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      .appealToSupremeCourt, rfl, fun h => by cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a judgment that confirms the acquittal gives no such appeal, and nothing collides. -/
theorem no_conflict_confirmed (f : FirstCourt) (c a : Bool) :
    ¬ GenuineConflictAt thirdInstanceAppeal finalDecision ⟨f, c, a, .confirmed⟩ := by
  intro h
  exact absurd (show false = true from h.1.1.1.2.2) (by decide)

end BihLaw.Findings.Bih1563CrossCheck
