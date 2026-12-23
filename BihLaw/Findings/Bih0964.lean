import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0964: end of employment of a Kanton 10 civil servant at 65 or 40 years of service: on delivery of the 'pravomoćno' decision (čl. 66 st. 1 tač. b) and without waiting for the appeal (čl. 67 st. 2)

Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji (Narodne novine
Hercegbosanske županije 1/14, 5/16, 1/22, 10/22; both articles as 1/14 published them). Formalized in MH-901.

* Čl. 66 st. 1 tač. b: "Državnom službeniku prestaje radni odnos … kada navrši 65 godina života bez obzira na godine
  mirovinskog staža, odnosno kada navrši 40 godina mirovinskog staža bez obzira na godine života- na dan dostave pravomoćnog
  rješenja o prestanku radnog odnosa zbog ispunjenja navedenih uvjeta;"
* Čl. 67 st. 2: "Državni službenik iz stavka 1. ovoga članka može u roku od 15 dana od primitka rješenja o prestanku radnog
  odnosa da podnese žalbu Odboru za žalbe. Žalba odlaže izvršenje rješenja izuzev slučajeva prestanka radnog odnosa iz
  članka 66. stavak (1) točka b) ovog Zakona."

**'Pravomoćno'.** The FBiH Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22), which čl. 28 st. 3
applies to making and serving these decisions, defines it: "Rješenje protiv koga se ne može izjaviti žalba niti pokrenuti
upravni spor (pravomoćno rješenje)" (čl. 13). The decision on the appeal can be taken to court within 30 days (čl. 109 st. 4). In
case the word is a slip for 'konačno', the finding is proved on that meaning too (`conflict_if_konacno`): with an appeal
undecided the decision is neither.

**Which cases čl. 67 st. 2 governs.** Its last sentence says of all cases of tač. b that an appeal does not delay execution. By ZUP
čl. 267 st. 2 tač. 3 a first-instance decision then becomes enforceable "dostavom stranci, ako žalba ne odgađa izvršenje":
by its delivery, whether or not the person appeals. So the sentence settles from when the decision is carried out in every
case of tač. b, exactly the cases of čl. 66 st. 1 tač. b (`Reach.everyCase`).

**The conduct** is the day the head of the body treats as the last of the employment. Čl. 66: not before a decision that is
'pravomoćno' has been delivered. Čl. 67: when the decision is enforceable, at the end of the period the decision itself leaves,
if any (ZUP čl. 267 st. 4), and not later because of an appeal.

**Priority.** One act and one date, the same cases, no clause.

**Reading not taken** (`Reach.onlyOnAppeal`): čl. 67 st. 2 governs only the cases in which an appeal is lodged and is
the special rule there, čl. 66 fixing the day where none is. Then *lex specialis* settles the pair (`settled_if_only_on_appeal`).
Against it: whether a decision is 'pravomoćno' matters only through the remedies against it, so čl. 66 would give way in the
very cases for which it has the word; and the servant who appeals would leave before the one who does not
(`appealing_would_end_it_sooner`). The act says nothing for it. The cross-check has to weigh this.

Left out: the Agency's prior opinion (čl. 67 st. 1), taken as obtained.
-/

namespace BihLaw.Findings.Bih0964

open BihLaw

/-- The ground on which the employment ends (čl. 66 st. 1). -/
inductive Ground where
  /-- tač. b: 65 years of age, or 40 years of pensionable service -/
  | ageOrService
  /-- another point -/
  | other
  deriving DecidableEq

/-- An appeal against the decision. Days are counted on one calendar. -/
structure Appeal where
  /-- the day the decision on the appeal is served -/
  served : Nat
  /-- the day the court's final ruling is served, if the decision on the appeal is taken to court (čl. 109 st. 4) -/
  ruling : Option Nat

/-- A decision ending a civil servant's employment. -/
structure Case where
  ground : Ground
  /-- the day the first-instance decision is delivered to the servant -/
  delivered : Nat
  /-- days the decision itself leaves until it is carried out (ZUP čl. 267 st. 4) -/
  leaves : Nat
  appeal : Option Appeal

/-- What 'pravomoćno' in čl. 66 st. 1 tač. b means. -/
inductive Finality where
  /-- no appeal and no administrative dispute possible (ZUP čl. 13) -/
  | pravomocno
  /-- no appeal possible, as if the act said 'konačno' -/
  | konacno

/-- The first day on which a decision that is final has been delivered. Without an appeal: when the 15 days of čl. 67 st. 2 have
passed (a court action needs an appeal first). With one: the service of the decision on it for 'konačno'; for 'pravomoćno'
30 days later, or the court's ruling. -/
def Case.finalDay (k : Case) (f : Finality) : Nat :=
  match k.appeal with
  | none => k.delivered + 15
  | some a => match f with
    | .konacno => a.served
    | .pravomocno => a.ruling.getD (a.served + 30)

/-- Which cases the last sentence of čl. 67 st. 2 governs. -/
inductive Reach where
  /-- every case of tač. b (taken; ZUP čl. 267 st. 2 tač. 3) -/
  | everyCase
  /-- only those in which an appeal is lodged -/
  | onlyOnAppeal

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22", article }

/-- Čl. 66 st. 1 tač. b (quoted above). Condition: the ground is tač. b. Compliant: the employment does not end before a final
decision has been delivered. -/
def onFinality (f : Finality) : Norm Case Nat :=
  { source := src "čl. 66 st. 1 tač. b",
    enacted := 20140121,
    scope := fun k => k.ground = .ageOrService,
    deontic := .duty fun k day => k.finalDay f ≤ day }

/-- Čl. 67 st. 2, last sentence (quoted above), on the ground it names. Compliant: the employment ends when the delivered decision
says, not later. -/
def withoutDelay (r : Reach) : Norm Case Nat :=
  { source := src "čl. 67 st. 2",
    enacted := 20140121,
    scope := fun k => k.ground = .ageOrService ∧ match r with
      | .everyCase => True
      | .onlyOnAppeal => k.appeal.isSome = true,
    deontic := .duty fun k day => day ≤ k.delivered + k.leaves }

/-- Delivered on day 0, leaving 15 days; an appeal whose decision is served on day 45 and not taken to court. -/
def witness : Case :=
  { ground := .ageOrService, delivered := 0, leaves := 15, appeal := some { served := 45, ruling := none } }

/-- The provisions collide in every case of tač. b in which the decision is final only after the day it is to be carried out. -/
theorem collide_of (f : Finality) (k : Case) (hg : k.ground = .ageOrService)
    (hd : k.delivered + k.leaves < k.finalDay f) : Collide (onFinality f) (withoutDelay .everyCase) k := by
  refine ⟨Norm.applies_of_no_exceptions rfl hg, Norm.applies_of_no_exceptions rfl ⟨hg, trivial⟩, ?_⟩
  intro day ⟨h1, h2⟩
  have h1 : k.finalDay f ≤ day := h1
  have h2 : day ≤ k.delivered + k.leaves := h2
  omega

theorem unsettled (f : Finality) :
    ¬ Settled (onFinality f) (withoutDelay .everyCase) ∧ ¬ Settled (withoutDelay .everyCase) (onFinality f) :=
  unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨h, trivial⟩, fun h => h.1⟩)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a civil servant turns 65; the decision ending the employment is delivered on day 0 and leaves 15
days. The servant appeals; the decision on the appeal is served on day 45 and can be taken to court until day 75. By čl. 67
st. 2 the appeal holds nothing back, and the employment ends on day 15 at the latest. By čl. 66 st. 1 tač. b it ends only once a
'pravomoćno' decision has been delivered, not before day 75. In between the head cannot both keep the servant at work and on
pay and treat the employment as ended. -/
theorem conflict : GenuineConflict (onFinality .pravomocno) (withoutDelay .everyCase) :=
  ⟨witness, collide_of _ witness rfl (by decide), unsettled _⟩

/-- The same if 'pravomoćno' is a slip for 'konačno': the decision is final on day 45 only. -/
theorem conflict_if_konacno : GenuineConflict (onFinality .konacno) (withoutDelay .everyCase) :=
  ⟨witness, collide_of _ witness rfl (by decide), unsettled _⟩

/-- The reading not taken: if čl. 67 st. 2 governs only cases with an appeal, it is the special rule and prevails. -/
theorem settled_if_only_on_appeal (f : Finality) : Settled (withoutDelay .onlyOnAppeal) (onFinality f) := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact ⟨{ witness with appeal := none }, rfl, fun h => Bool.noConfusion h.2⟩

/-- What that reading leads to: of two decisions delivered on one day and leaving no further time, the one not appealed ends the
employment after 15 days (čl. 66), the appealed one at once (čl. 67). -/
theorem appealing_would_end_it_sooner (f : Finality) (k : Case) (hn : k.appeal = none) (hl : k.leaves = 0) :
    k.delivered + k.leaves < k.finalDay f := by
  unfold Case.finalDay
  rw [hn, hl]
  show k.delivered + 0 < k.delivered + 15
  omega

end BihLaw.Findings.Bih0964
