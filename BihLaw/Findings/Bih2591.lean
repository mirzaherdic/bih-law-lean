import BihLaw.Defeasible

/-!
# BIH-2591: whether the review ex officio postpones the enforcement of a decision for a civilian victim of war, Kanton Sarajevo

Formalized in MH-3068.

* Kanton Sarajevo Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ) čl. 121 st. 1: 'Rješenje donijeto u
  prvom stepenu o priznavanju prava iz oblasti zaštite civilnih žrtava rata podliježe reviziji koju po službenoj dužnosti vrši Kantonalno
  ministarstvo.' St. 3: without an appeal the file goes to the Ministry within 8 days of the end of the time for appeal. St. 4: 'Revizija ne
  odlaže izvršenje rješenja.'
* FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (FZ) čl. 39 st. 1: 'Rješenje o priznavanju prava, za podnosioce koji
  su zahtjev za ostvarivanje prava podnijeli nakon stupanja na snagu ovog zakona, podliježe reviziji.' St. 3: 'Reviziju, po službenoj dužnosti,
  vrši nadležni kantonalni organ uprave.' St. 7: 'Revizija odlaže izvršenje rješenja.'
* FZ čl. 58: in force on the eighth day after publication (17. 8. 2023), applied from 1. 1. 2024.
* FBiH Zakon o upravnom postupku čl. 267 st. 1, st. 2 tač. 1: a decision 'izvršava se pošto postane izvršno'; a first-instance one becomes
  enforceable 'istekom roka za žalbu, ako žalba nije izjavljena'.

**One review.** Both laws mean the same step: the same decision, the same body, the same file, the same eight days. The review of KZ čl. 122 (after
an improvement in health) is another thing.

**'Ne odlaže'.** With the review out of the way a decision that is otherwise enforceable is enforced (ZUP čl. 267 st. 1): a duty of the bodies that
pay (`conflict`). If st. 4 only leaves the victim free to have it enforced, it is a permission of what FZ st. 7 rules out
(`conflict_as_permission`).

**KZ čl. 1 and 3.** KZ čl. 1 names the law 36/99 as 'Federalni zakon'. Čl. 121 does not use that term: it covers every decision 'iz oblasti zaštite
civilnih žrtava rata'. KZ čl. 3 ('primjenjuju se odredbe Zakona o upravnom postupku, ako Federalnim zakonom nije drugačije uređeno') makes the
procedure law give way, not čl. 121. The other readings are controls: `no_collision_if_only_old_rights`, `settled_if_cl3_reaches_cl121`.

**Priority.** Two legal orders. FZ čl. 56 tells the cantons to align their rules within six months; it is no clause by which one norm yields.
-/

namespace BihLaw.Findings.Bih2591

/-- A first-instance decision of a municipal body in Kanton Sarajevo. -/
structure Decision where
  /-- it recognises a right from the field of the protection of civilian victims of war -/
  recognisesRight : Bool
  /-- the right is one under FZ, not one the law 36/99 gave -/
  underNewLaw : Bool
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- the day looked at, `YYYYMMDD` -/
  today : Nat
  /-- the time for appeal is over and no appeal was filed (ZUP čl. 267 st. 2 tač. 1) -/
  enforceableOtherwise : Bool
  /-- the review ex officio is not finished -/
  reviewOpen : Bool

/-- What the bodies that pay do with the decision while the review is open. -/
inductive Act where
  | enforce
  | wait
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- KZ čl. 121 st. 1 and 4 (quoted above). Conditions: a first-instance decision recognising such a right, under review, which nothing else keeps
from being enforced. Compliant: it is enforced. -/
def notPostponed : Norm Decision Act :=
  { source := cantonal "čl. 121 st. 1, 4"
    scope := fun d => d.recognisesRight = true ∧ d.reviewOpen = true ∧ d.enforceableOtherwise = true
    deontic := .duty fun _ a => a = .enforce }

/-- FZ čl. 39 st. 1, 3 and 7 with čl. 58 (quoted above). Conditions: a decision recognising a right, on a request filed after 17. 8. 2023, under
review, since the law is applied. Compliant: it is not enforced. -/
def postponed : Norm Decision Act :=
  { source := federal "čl. 39 st. 1, 3, 7"
    enacted := 20230817
    scope := fun d => d.recognisesRight = true ∧ 20230817 < d.requested ∧ 20240101 ≤ d.today ∧ d.reviewOpen = true
    deontic := .duty fun _ a => a = .wait }

/-- A request of March 2025 in a Sarajevo municipality; in June the personal disability allowance is granted, nobody appeals, and in July the file is
with the cantonal Ministry for review. -/
def witness : Decision := ⟨true, true, 20250310, 20250715, true, true⟩

theorem postponed_applies : postponed.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨rfl, (by decide : 20230817 < 20250310), (by decide : 20240101 ≤ 20250715), rfl⟩

/-- The decision recognises a right and is under review, so both articles govern it; the time for appeal is over. The canton has it enforced now, the
Federation has it wait. -/
theorem conflict : GenuineConflict notPostponed postponed :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, postponed_applies,
      fun _ ⟨h1, h2⟩ => Act.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- KZ čl. 121 st. 4 read as an effect only: the decision may be enforced during the review. -/
def mayBeEnforced : Norm Decision Act :=
  { notPostponed with deontic := .permission fun _ a => a = .enforce }

theorem conflict_as_permission : GenuineConflict mayBeEnforced postponed :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, postponed_applies,
      .enforce, rfl, fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a request filed by the day FZ entered into force is outside its čl. 39. -/
theorem no_collision_older_request (d : Decision) (h : d.requested ≤ 20230817) : ¬ Collide notPostponed postponed d :=
  fun ⟨_, hb, _⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hb.1.2.1 h)

/-- The reading not taken: čl. 121 speaks only of rights under the law 36/99, which KZ čl. 1 calls the federal law. -/
def notPostponedOldRights : Norm Decision Act :=
  { notPostponed with scope := fun d => notPostponed.scope d ∧ d.underNewLaw = false }

/-- Control: on that reading nothing collides for a right under FZ. -/
theorem no_collision_if_only_old_rights (d : Decision) (h : d.underNewLaw = true) : ¬ Collide notPostponedOldRights postponed d :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1.2)

/-- The other reading not taken: KZ čl. 3 makes the canton's own rules of procedure give way to the federal law on victims too. -/
def notPostponedYielding : Norm Decision Act :=
  { notPostponed with yields := fun src => src = federal "čl. 39 st. 1, 3, 7" }

/-- Control: then the federal rule prevails and the pair is settled. -/
theorem settled_if_cl3_reaches_cl121 : Settled postponed notPostponedYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih2591
