import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2322: naturalised person who does not send the information asked for in the review: citizenship may be withdrawn (Zakon o državljanstvu BiH čl. 44 st. 3) vs it cannot be lost if the person becomes stateless (čl. 17)

Formalized in MH-1757. Zakon o državljanstvu Bosne i Hercegovine (official consolidated text 22/16).

* Čl. 17: 'Državljanstvo BiH se ne može izgubiti ako bi lice koje je u pitanju time ostalo bez državljanstva (apatrid), osim u slučaju
  utvrđenim članom 23. tačka a)' (citizenship obtained by fraud).
* Čl. 44 st. 1: the Ministry reviews the status of persons 'koja su stekla državljanstvo BiH naturalizacijom, a koja prethodno nisu imala dodijeljen
  jedinstveni matični broj, ili kojima je na teritoriji Bosne i Hercegovine dodijeljen novi jedinstveni matični broj …, u periodu poslije 6. aprila
  1992. godine, a prije 1. januara 2006. godine'. St. 2: at its request they must send all needed information within the period it sets.
* Čl. 44 st. 3: 'Ako se lice o kome se radi ne povinuje zahtjevu za dostavom informacija iz stava (2), Ministarstvo mu može oduzeti državljanstvo BiH.'
* Čl. 44 st. 4: 'Ako lice time ne ostaje bez državljanstva, Ministarstvo može svojom odlukom oduzeti državljanstvo BiH u slijedećim slučajevima: …'

**Withdrawal is a loss.** Čl. 18 lists it among the ways citizenship ends, and the one exception of čl. 17 is itself a ground of withdrawal.

**Priority.** One act, no clause between the two. The conditions cross: čl. 44 st. 3 also reaches those who hold another citizenship, čl. 17 all
citizens and every way of losing citizenship.

**Čl. 17 as a limit on the power** (docs/method/conflicts.md, "A ban on using a power the same act gives"). So read, nothing collides
(`not_genuine_if_limit`), and st. 3 keeps its other cases (`still_allows_dual`). For it: citizenship is withdrawn only on listed grounds, čl. 17
names a result and no ground, and by excepting one ground of withdrawal it shows that it reaches the others. Against it: the rule asks for
another ban of the act that shows this, and the nearest, čl. 44 st. 4, writes the bar on statelessness into its own grounds while st. 3, the
paragraph before, does not. (St. 4 needs the words for its tač. b, fraud, which čl. 17 would let through; for the other points they repeat čl. 17.)
The fourth condition is not met as the rule words it, so the pair is not settled here; the finding says that it rests on this.

Modelling choices.
* Conduct: whether the Ministry withdraws the citizenship.
-/

namespace BihLaw.Findings.Bih2322

open BihLaw

structure Person where
  /-- naturalised after 6 April 1992 and before 1 January 2006 -/
  naturalisedInPeriod : Bool
  /-- had no personal number before, or was given a new one in BiH -/
  numberCondition : Bool
  /-- the Ministry asked for information and set a period -/
  asked : Bool
  /-- the information was sent within it -/
  sentInTime : Bool
  /-- holds another citizenship -/
  holdsOther : Bool
  /-- obtained the citizenship by fraud, false information or concealment (čl. 23 tač. a) -/
  byFraud : Bool
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- Čl. 17 (quoted above). Conditions encoded: no other citizenship. Exception: čl. 23 tač. a. Compliant: no withdrawal. -/
def bar : Norm Person Bool :=
  { source := law "čl. 17"
    scope := fun s => s.holdsOther = false
    exceptions := [{ source := law "čl. 23 tač. a", holds := fun s => s.byFraud = true }]
    deontic := .duty fun _ withdraws => withdraws = false }

/-- Čl. 44 st. 3 with st. 1 and 2 (quoted above). Conditions encoded: a person under review; asked for information; did not send it in time.
Allowed: the withdrawal. -/
def withdrawal : Norm Person Bool :=
  { source := law "čl. 44 st. 3"
    scope := fun s => s.naturalisedInPeriod = true ∧ s.numberCondition = true ∧ s.asked = true ∧ s.sentInTime = false
    deontic := .permission fun _ withdraws => withdraws = true }

/-- A man naturalised in 1994 who gave up his earlier citizenship and did not answer the Ministry in time. -/
def silent : Person := ⟨true, true, true, false, false, false⟩

/-- The same man with a second citizenship. -/
def dual : Person := { silent with holdsOther := true }

/-- The same man, who answered. -/
def answered : Person := { silent with sentInTime := true }

theorem bar_applies : bar.applies silent := by
  refine ⟨rfl, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h' => cases h'

/-- Witness: `silent`. Čl. 44 st. 3 lets the Ministry withdraw his citizenship for not answering; čl. 17 forbids it, since he has no other and
did not obtain it by fraud. The two articles are read side by side, neither as a limit on the other. -/
theorem conflict : GenuineConflict withdrawal bar :=
  ⟨silent,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, bar_applies, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := dual) ⟨rfl, rfl, rfl, rfl⟩ fun h => Bool.noConfusion h)
      (not_moreSpecific_of (t := answered) rfl fun h => Bool.noConfusion h.2.2.2)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 44 st. 3 with čl. 17 as a limit: the cases čl. 17 governs are taken out. -/
def limited : Norm Person Bool :=
  { withdrawal with exceptions := [{ source := law "čl. 17", holds := bar.applies }] }

/-- Control: on that reading nothing collides, and the finding would be rejected. -/
theorem not_genuine_if_limit : ¬ GenuineConflict limited bar :=
  fun ⟨_, ⟨hp, hb, _⟩, _⟩ => hp.2 _ (List.Mem.head _) hb

/-- The limit leaves st. 3 the persons who hold another citizenship. -/
theorem still_allows_dual : limited.applies dual := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion hh.1
  | tail _ h' => cases h'

/-- Control: nothing collides where the person holds another citizenship. -/
theorem no_collision_if_holds_other (s : Person) (h : s.holdsOther = true) : ¬ Collide withdrawal bar s :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1)

end BihLaw.Findings.Bih2322
