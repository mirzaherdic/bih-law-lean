import BihLaw.Defeasible

/-!
# BIH-4457: whether the review ex officio postpones the enforcement of a decision for a civilian victim of war, Županija Zapadnohercegovačka

Formalized in MH-3789.

* "SZ": Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom of the canton. Čl. 148: 'O pravima civilnih žrtava rata rješava
  u prvom stupnju centar za socijalni rad …, a u drugom stupnju Ministarstvo.' Čl. 151 st. 1: 'Rješenje doneseno u prvom stupnju iz članka 148. ovog Zakona
  podliježe reviziji.' St. 2: the Ministry does it ex officio. St. 4: without an appeal the file goes there within eight days of the end of the time for
  appeal. St. 5: 'Revizija ne odlaže izvršenje rješenja.'
* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine čl. 39 st. 1: 'Rješenje o priznavanju prava, za podnosioce koji su
  zahtjev za ostvarivanje prava podnijeli nakon stupanja na snagu ovog zakona, podliježe reviziji.' St. 3: 'Reviziju, po službenoj dužnosti, vrši nadležni
  kantonalni organ uprave.' St. 6: the same eight days. St. 7: 'Revizija odlaže izvršenje rješenja.' Čl. 58: in force on the eighth day after publication
  (17. 8. 2023), applied from 1. 1. 2024.
* FBiH Zakon o upravnom postupku čl. 267 st. 1, st. 2 tač. 1: a decision 'izvršava se pošto postane izvršno'; a first-instance one becomes enforceable
  'istekom roka za žalbu, ako žalba nije izjavljena'.

**One review.** The same decision, the same body, the same file, the same eight days.

**'Ne odlaže'.** With the review out of the way a decision that is otherwise enforceable is enforced (ZUP čl. 267 st. 1): a duty of the bodies that pay
(`conflict`). If st. 5 only leaves the victim free to have it enforced, it is a permission of what FZ st. 7 rules out (`conflict_as_permission`).

**SZ čl. 10 and 134** apply the law on administrative procedure where SZ has no rule. Čl. 151 is such a rule, and FZ is not the procedure law.

**The reading taken**: the rights SZ regulates under the names the federal law uses are the rights of civilian victims both laws mean. For it: SZ čl. 1
regulates 'prava civilnih žrtava rata i članova njihovih obitelji'; the allowances have the same names and grounds (SZ čl. 135, FZ čl. 11 st. 1), the
municipal centre decides on them (SZ čl. 148, FZ čl. 12 st. 6, 38), and each law keeps one person from drawing the same right twice (SZ čl. 8 st. 1, FZ čl. 6
st. 1). FZ čl. 4 lets a canton widen the rights, not narrow them. Against it: SZ čl. 136 to 142 set amounts and a base of their own, and FZ čl. 11 st. 2 says
that its rights 'ostvaruju se po ovom zakonu'; so SZ may speak only of decisions on rights the canton gives of its own. Čl. 148 and 151 speak of
'prava civilnih žrtava rata', though, not of 'prava utvrđena ovim Zakonom'. No clause excludes that: it is the control
`no_collision_if_only_cantonal_rights`.

**Priority.** Two legal orders and no clause by which one yields ('ovim Zakonom' in SZ is SZ). FZ čl. 56 told the cantons to align their rules within six
months; it says which law was to follow, not that SZ gives way.
-/

namespace BihLaw.Findings.Bih4457

/-- A first-instance decision of a centre for social work (or municipal service) in the canton. -/
structure Decision where
  /-- it recognises a right of a civilian victim of war -/
  recognisesRight : Bool
  /-- the right is one under FZ, not one the canton gives of its own -/
  underFederalLaw : Bool
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- the day looked at, `YYYYMMDD` -/
  today : Nat
  /-- the time for appeal is over and no appeal was filed (ZUP čl. 267 st. 2 tač. 1), and the time for performance has run (st. 4) -/
  enforceableOtherwise : Bool
  /-- the review ex officio is not finished -/
  reviewOpen : Bool

/-- What the bodies that pay do with the decision while the review is open. -/
inductive Act where
  | enforce
  | wait
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- SZ čl. 151 st. 1 and 5 with čl. 148 (quoted above), for a decision the article reaches (`reach`). Conditions: a first-instance decision on such rights,
under review, which nothing else keeps from being enforced. Compliant: it is enforced. -/
def notPostponedFor (reach : Decision → Prop) : Norm Decision Act :=
  { source := cantonal "čl. 151 st. 1, 5"
    scope := fun d => d.recognisesRight = true ∧ d.reviewOpen = true ∧ d.enforceableOtherwise = true ∧ reach d
    deontic := .duty fun _ a => a = .enforce }

/-- The reading taken: the article reaches every decision on the rights of civilian victims. -/
def notPostponed : Norm Decision Act := notPostponedFor fun _ => True

/-- FZ čl. 39 st. 1, 3 and 7 with čl. 58 (quoted above). Conditions: a decision recognising a right under FZ, on a request filed after 17. 8. 2023, under
review, since the law is applied. Compliant: it is not enforced. -/
def postponed : Norm Decision Act :=
  { source := federal "čl. 39 st. 1, 3, 7"
    enacted := 20230817
    scope := fun d => d.recognisesRight = true ∧ d.underFederalLaw = true ∧ 20230817 < d.requested ∧ 20240101 ≤ d.today ∧ d.reviewOpen = true
    deontic := .duty fun _ a => a = .wait }

/-- A request of March 2025 in Široki Brijeg by a person hurt by a mine; in May the centre grants the personal disability allowance, nobody appeals, and in
July the file is with the cantonal Ministry for review. -/
def witness : Decision := ⟨true, true, 20250310, 20250715, true, true⟩

theorem postponed_applies : postponed.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨rfl, rfl, (by decide : 20230817 < 20250310), (by decide : 20240101 ≤ 20250715), rfl⟩

/-- The decision recognises a right and is under review, so both articles govern it; the time for appeal is over. The canton has it enforced now, the
Federation has it wait. -/
theorem conflict : GenuineConflict notPostponed postponed :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, trivial⟩, postponed_applies,
      fun _ ⟨h1, h2⟩ => Act.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- SZ čl. 151 st. 5 read as an effect only: the decision may be enforced during the review. -/
def mayBeEnforced : Norm Decision Act :=
  { notPostponed with deontic := .permission fun _ a => a = .enforce }

theorem conflict_as_permission : GenuineConflict mayBeEnforced postponed :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, trivial⟩, postponed_applies,
      .enforce, rfl, fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a request filed by the day FZ entered into force is outside its čl. 39. -/
theorem no_collision_older_request (d : Decision) (h : d.requested ≤ 20230817) : ¬ Collide notPostponed postponed d :=
  fun ⟨_, hb, _⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hb.1.2.2.1 h)

/-- Control: if čl. 151 reached only decisions on rights the canton gives of its own, no decision would fall under both articles. -/
theorem no_collision_if_only_cantonal_rights (d : Decision) :
    ¬ Collide (notPostponedFor fun d => d.underFederalLaw = false) postponed d :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.2.2.2.symm.trans hb.1.2.1)

end BihLaw.Findings.Bih4457
