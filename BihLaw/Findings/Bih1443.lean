import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1443: end of employment of a Posavina civil servant after an unsatisfactory probation: without waiting for the appeal (čl. 34 st. 3 tač. b) and on the day the decision is final (čl. 48 tač. f)

Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj (Narodne novine Županije Posavske 9/13,
11/13, 2/14, 6/17; the three articles as 9/13 published them). Formalized in MH-1032. The shape of BIH-0964 (Kanton 10).

* Čl. 34 st. 3 tač. b: 'nezadovoljavajuća – rukovoditelj tijela državne službe razrješava dužnosti državnog službenika, koji gubi
  status državnog službenika, bez prava primanja naknade zbog prestanka radnog odnosa. Razriješeni državni službenik ima pravo podnijeti
  priziv Povjerenstvu za prizive u roku od 8 dana od dana prijema rješenja. Priziv na rješenje o razrješenju državnog službenika ne
  odlaže izvršenje rješenja.'
* Čl. 48 tač. f: 'Državnom službeniku prestaje radni odnos u tijelu državne službe u sljedećim slučajevima: … nezadovoljavajućim probnim
  periodom - na dan konačnosti rješenja o prestanku radnog odnosa;'
* Čl. 49 st. 2: 'Priziv odlaže izvršenje rješenja osim u slučaju prestanka radnog odnosa na temelju članka 48.b).'

**One end.** The dismissal of čl. 34 is the end of the employment: the person 'gubi status državnog službenika', the same sentence
speaks of 'prestanka radnog odnosa', and by čl. 1 st. 3 a civil servant is the person placed on the post; the act knows no employment in a
civil service body but as civil servant or employee (čl. 1 st. 1). Čl. 48 tač. f names the same event by its ground.

**The conduct** is the day the head of the body treats as the last of the employment. Čl. 34: the decision is enforceable by its delivery,
whether or not the person appeals (FBiH Zakon o upravnom postupku čl. 267 st. 2 tač. 3: 'dostavom stranci, ako žalba ne odgađa
izvršenje', applied by čl. 20 st. 3), so the employment ends when the decision says, not later because of an appeal. Čl. 48 tač. f: not
before the decision is final: 8 days after delivery without an appeal, else when the decision on the appeal is served.

**Priority.** One act and one date, the same ground, no clause. Čl. 49 st. 2 would give way to čl. 34 as the general rule on
appeals, so the pair is stated with čl. 48 tač. f.

**Readings not taken**, both for the cross-check to weigh:
* two acts (`compatible_if_two_acts`): the person leaves the duty at once and stays employed until finality. Čl. 41 st. 3 tač. c has two such
  steps for surplus staff ('razrješava dužnosti … i donosi rješenje o prestanku radnog odnosa'); čl. 34 has one, with the loss of status.
* čl. 34 governs only the cases with an appeal and is the special rule there (`settled_if_only_on_appeal`). But the loss of status
  does not depend on an appeal, and the person who appeals would leave before the one who does not
  (`appealing_would_end_it_sooner`).

Left out: the opinion of the Commission (čl. 49 st. 1), taken as obtained; a prolonged probation (čl. 34 st. 4), which only comes earlier.
-/

namespace BihLaw.Findings.Bih1443

open BihLaw

/-- The ground on which the employment ends (čl. 48). -/
inductive Ground where
  /-- tač. f: an unsatisfactory probation -/
  | probation
  | other
  deriving DecidableEq

/-- A decision ending a civil servant's employment. Days are counted on one calendar. -/
structure Case where
  ground : Ground
  /-- the day the first-instance decision is delivered -/
  delivered : Nat
  /-- days the decision itself leaves until it is carried out (ZUP čl. 267 st. 4) -/
  leaves : Nat
  /-- the day the decision on the appeal is served, if an appeal is lodged -/
  appealServed : Option Nat

/-- The day the decision is final. Without an appeal: when the 8 days of čl. 34 st. 3 tač. b have passed. -/
def Case.finalDay (k : Case) : Nat := k.appealServed.getD (k.delivered + 8)

/-- Which cases the last sentence of čl. 34 st. 3 tač. b governs. -/
inductive Reach where
  /-- every dismissal after an unsatisfactory probation (taken) -/
  | everyCase
  | onlyOnAppeal

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

/-- Čl. 34 st. 3 tač. b (quoted above). Condition: the ground is an unsatisfactory probation. Compliant: the employment ends when the
delivered decision says, not later. -/
def withoutDelay (r : Reach) : Norm Case Nat :=
  { source := src "čl. 34 st. 3 tač. b",
    enacted := 20131128,
    scope := fun k => k.ground = .probation ∧ match r with
      | .everyCase => True
      | .onlyOnAppeal => k.appealServed.isSome = true,
    deontic := .duty fun k day => day ≤ k.delivered + k.leaves }

/-- Čl. 48 tač. f (quoted above). Condition: the same ground. Compliant: the employment does not end before the decision is final. -/
def onFinality : Norm Case Nat :=
  { source := src "čl. 48 tač. f",
    enacted := 20131128,
    scope := fun k => k.ground = .probation,
    deontic := .duty fun k day => k.finalDay ≤ day }

/-- They collide in every case of this ground in which the decision is final only after the day it is to be carried out. -/
theorem collide_of (k : Case) (hg : k.ground = .probation) (hd : k.delivered + k.leaves < k.finalDay) :
    Collide (withoutDelay .everyCase) onFinality k := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hg, trivial⟩, Norm.applies_of_no_exceptions rfl hg, ?_⟩
  intro day ⟨h1, h2⟩
  have h1 : day ≤ k.delivered + k.leaves := h1
  have h2 : k.finalDay ≤ day := h2
  omega

theorem unsettled :
    ¬ Settled (withoutDelay .everyCase) onFinality ∧ ¬ Settled onFinality (withoutDelay .everyCase) :=
  unsettled_within_act rfl rfl (fun _ => ⟨fun h => h.1, fun h => ⟨h, trivial⟩⟩)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Delivered on day 0, leaving 15 days; the decision on the appeal is served on day 45. -/
def witness : Case := { ground := .probation, delivered := 0, leaves := 15, appealServed := some 45 }

/-- The witness in words: a civil servant is graded unsatisfactory at the end of the probation; the decision is delivered on day 0 and
leaves 15 days. The person appeals on day 5 and the decision on the appeal is served on day 45. By čl. 34 st. 3 tač. b the appeal
holds nothing back: the status is lost on day 15 at the latest. By čl. 48 tač. f the employment ends only when the decision is
final, on day 45. In between the head cannot both keep the person employed and on pay and treat the employment as ended. -/
theorem conflict : GenuineConflict (withoutDelay .everyCase) onFinality :=
  ⟨witness, collide_of witness rfl (by decide), unsettled⟩

/-- The reading not taken: if čl. 34 governs only cases with an appeal, it is the special rule and prevails. -/
theorem settled_if_only_on_appeal : Settled (withoutDelay .onlyOnAppeal) onFinality := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact ⟨{ witness with appealServed := none }, rfl, fun h => Bool.noConfusion h.2⟩

/-- What that reading leads to: with no further time left in the decision, the person who does not appeal stays employed for 8 days
(čl. 48), the one who appeals leaves at once (čl. 34). -/
theorem appealing_would_end_it_sooner (k : Case) (hn : k.appealServed = none) (hl : k.leaves = 0) :
    k.delivered + k.leaves < k.finalDay := by
  unfold Case.finalDay
  rw [hn, hl]
  show k.delivered + 0 < k.delivered + 8
  omega

/-- What the head does if leaving the duty and the end of the employment are two acts. -/
structure TwoActs where
  offDuty : Nat
  employmentEnds : Nat

/-- The other reading not taken: then both can always be honoured. -/
theorem compatible_if_two_acts (k : Case) :
    ∃ c : TwoActs, c.offDuty ≤ k.delivered + k.leaves ∧ k.finalDay ≤ c.employmentEnds :=
  ⟨⟨k.delivered, k.finalDay⟩, Nat.le_add_right _ _, Nat.le_refl _⟩

end BihLaw.Findings.Bih1443
