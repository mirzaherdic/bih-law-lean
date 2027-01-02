import BihLaw.Defeasible

/-!
# BIH-4426, cross-check (MH-3957): urgent aid enforced at once, and the review that postpones enforcement

Written from the articles, before the first module was opened. Zakon o socijalnoj skrbi (NN HBŽ 5/98, 6/23).

* Čl. 174 st. 1 (5/98): 'Kad se radi o ostvarivanju socijalne skrbi, u iznimno žurnim slučajevim kao što je poduzimanje mjera radi otklanjanja neposredne opasnosti za
  život i zdravlje ljudi, posebice djece, odnosno radi podmirenja osnovnih životnih potreba samca ili obitelji ili radi osiguravanja javnog mira i sigurnosti,
  centar za socijalnu skrb može donijeti rješenje i usmeno i narediti izvršenje rješenja bez odgode.'
* Čl. 174a st. 1 (6/23): 'Rješenje doneseno u prvome stupnju, kojim je priznato pravo na temelju ovoga zakona, podliježe reviziji osim prava na jednokratnu pomoć.'
  St. 2: 'Reviziju po službenoj dužnosti obavlja …'. St. 4: the file goes to the reviewing body within eight days after the period for appeal. St. 5: 'Revizija odgađa
  izvršenje rješenja.'

**Time.** On the widest view a decision subject to review is not enforced until reviewed; on the narrowest the review postpones only from the day it begins. The
witness does not depend on it: home care that goes on while the review is pending.

**Priority.** One act, so no *posterior*. Čl. 174 compared whole also covers urgent one-off aid and urgent measures that grant no right; čl. 174a every ordinary grant.
The conditions cross (`conflict`). Two other readings:
* Čl. 174 taken only for decisions subject to review is the special rule and prevails (`settled_if_urgent_grants_alone`).
* Čl. 174a is the limit of čl. 174, and only one-off aid is enforced at once (`no_conflict_if_review_limits`). For it: čl. 174a names its one exception, and čl. 180
  st. 3, on appeals, has 'osim ako Zakonom nije drukčije određeno' where čl. 174a has nothing. Against it: it would stop aid against a danger to life.
No clause decides among the three. The four conditions of `conflicts.md`, "A ban on using a power the same act gives", are not all met: the grounds are examples ('kao
što je'), and a review that gave way to urgency would still postpone every ordinary grant.
-/

namespace BihLaw.Findings.Bih4426CrossCheck

structure Decision where
  /-- A first-instance decision of the centre in the realisation of social care. -/
  firstInstance : Bool
  /-- It recognises a right under this act. -/
  grantsRight : Bool
  /-- The right is one-off aid (čl. 46). -/
  oneOffAid : Bool
  /-- An extremely urgent case: to avert an immediate danger to life or health, to meet basic needs, or for public peace and safety. -/
  extremelyUrgent : Bool
  /-- The review is pending. -/
  reviewPending : Bool

/-- What the centre does while the review is pending. -/
inductive Conduct where
  | enforce
  | wait
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := article }

/-- Čl. 174a st. 1: what is subject to review. -/
def Reviewed (s : Decision) : Prop := s.firstInstance = true ∧ s.grantsRight = true ∧ s.oneOffAid = false

/-- Čl. 174 st. 1: in an extremely urgent case the centre may have its decision enforced without delay. -/
def atOnce : Norm Decision Conduct :=
  { source := src "čl. 174 st. 1"
    enacted := 19980405
    scope := fun s => s.firstInstance = true ∧ s.extremelyUrgent = true
    deontic := .permission fun _ c => c = .enforce }

/-- Čl. 174a st. 1 and 5: while the review of a decision subject to it is pending, the decision is not enforced. -/
def postponed : Norm Decision Conduct :=
  { source := src "čl. 174a st. 1, 5"
    enacted := 20230802
    scope := fun s => Reviewed s ∧ s.reviewPending = true
    deontic := .duty fun _ c => c = .wait }

/-- Home care granted to a bedridden person in danger of life, ordered to begin at once; the file is now with the reviewing body. -/
def witness : Decision :=
  { firstInstance := true, grantsRight := true, oneOffAid := false, extremelyUrgent := true, reviewPending := true }

theorem collide : Collide atOnce postponed witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩,
    .enforce, rfl, fun h => Conduct.noConfusion h⟩

/-- The witness: urgent home care, a right and no one-off aid. Čl. 174 lets the centre have it carried out at once; čl. 174a stops it until the review ends. Urgent one-off
aid falls only under the first, an ordinary grant only under the second; one act, no clause on priority. -/
theorem conflict : GenuineConflict atOnce postponed :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with oneOffAid := true }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1.2.2))
      (not_moreSpecific_of (t := { witness with extremelyUrgent := false }) ⟨⟨rfl, rfl, rfl⟩, rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- Čl. 174 for decisions subject to review alone. -/
def atOnceReviewed : Norm Decision Conduct :=
  { atOnce with scope := fun s => (s.firstInstance = true ∧ s.extremelyUrgent = true) ∧ Reviewed s ∧ s.reviewPending = true }

/-- Compared for the shared cases alone, the rule on urgent cases is the special one and prevails. -/
theorem settled_if_urgent_grants_alone : Settled atOnceReviewed postponed :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with extremelyUrgent := false }, ⟨⟨rfl, rfl, rfl⟩, rfl⟩, fun h => Bool.noConfusion h.1.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 174 if the review limits it. -/
def atOnceLimited : Norm Decision Conduct :=
  { atOnce with exceptions := [{ source := src "čl. 174a st. 1, 5", holds := fun s => Reviewed s ∧ s.reviewPending = true }] }

/-- If čl. 174a limits čl. 174, nothing collides. -/
theorem no_conflict_if_review_limits : ¬ GenuineConflict atOnceLimited postponed :=
  fun ⟨_, hc, _⟩ => hc.1.2 _ (List.mem_singleton.mpr rfl) hc.2.1.1

end BihLaw.Findings.Bih4426CrossCheck
