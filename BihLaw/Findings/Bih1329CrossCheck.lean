import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1329, cross-check (MH-1318)

Second formalization, written without reading `BihLaw.Findings.Bih1329` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/canton-10/zakon-o-radu/articles.jsonl`.

**Čl. 60 st. 1**: "Poslodavac ne može odbiti uposliti ženu zbog njezine trudnoće niti može za vrijeme trudnoće,
korištenja porodiljnog dopusta, te za vrijeme korištenja prava iz čl. 63., 64. i 65. ovoga zakona otkazati ugovor o
radu ženi, odnosno radniku koji se koristi nekim od spomenutih prava." St. 2: the end of a fixed-term contract is not
a dismissal. St. 1 names no ground of dismissal and no exception; čl. 168 st. 1 item 38 fines its breach.

**Čl. 97 st. 1**: "Poslodavac može otkazati ugovor o radu radniku, bez obveze poštivanja otkaznog roka, u slučaju da
je radnik odgovoran za teži prijestup ili za težu povredu radnih obveza iz ugovora o radu, a koji su takve prirode da
ne bi bilo utemeljeno očekivati od poslodavca da nastavi radni odnos." Čl. 100: within 60 days of learning of the
fact and at most a year from the breach. Čl. 101: the worker must be heard. No exception for the protected persons.

**No priority.** One act, so no *lex posterior*. The conditions cross: a protected worker need not have breached
anything, and a worker in breach need not be protected, so neither is the more special in the formal sense
(`unsettled`). Čl. 1 yields only to other laws and treaties, so it does not order two articles of this law; it is
in the scopes as `otherLaw = false`.

**Readings.**

* Čl. 71 st. 1 protects a worker unfit through an injury at work from dismissal "osim ako je počinio teži prijestup
  ili težu povredu radne obveze". Čl. 60 st. 1 has no such words. *A contrario* the ban of čl. 60 is absolute, and
  a court may well read čl. 97 as giving way to it. That is an argument from the structure of the act, not a clause
  that orders the two articles; čl. 97 st. 1 says nothing of čl. 60. It names the likely outcome, and shows that the
  legislator writes the link between the two rules where it wants one.
* The other carve-out of čl. 97 st. 1, the consent for a union representative (čl. 103 st. 1), is an `Exception`;
  the witness is no representative.
* The serious breach is an open term: `conflict` takes its determination as a hypothesis, in the witness and, to show
  that čl. 97 is not merely a part of čl. 60, for an unprotected worker in the same position (`ordinary`).
-/

namespace BihLaw.Findings.Bih1329CrossCheck

open BihLaw

/-- Why a worker is protected by čl. 60 st. 1. -/
inductive Protection where
  | none
  | pregnancy
  /-- on maternity leave (čl. 62), also a father who uses it -/
  | maternityLeave
  /-- using a right of čl. 63, 64 or 65 (half time, breastfeeding breaks) -/
  | parentalRight
  deriving Repr, DecidableEq

/-- A worker, and the breach. -/
structure Situation where
  protection : Protection
  /-- another law or a treaty provides otherwise (čl. 1) -/
  otherLaw : Bool
  /-- union representative, in office or within six months after (čl. 103 st. 1) -/
  unionRepresentative : Bool
  /-- days since the employer learned of the fact (čl. 100) -/
  daysSinceKnown : Nat
  /-- no more than a year has passed since the breach (čl. 100) -/
  withinYearOfBreach : Bool
  deriving Repr, DecidableEq

/-- What the employer does. -/
structure Conduct where
  dismisses : Bool
  /-- the worker could answer the charge (čl. 101) -/
  heard : Bool
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article := article }

/-- Čl. 1: "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno". The law
gives way to another law or a treaty. -/
def yieldsToOther (src : Source) : Prop :=
  src.rank ≠ .bylaw ∧ src.act ≠ "Zakon o radu"

/-- "teži prijestup ili … teža povreda radnih obveza iz ugovora o radu, a koji su takve prirode da ne bi bilo
utemeljeno očekivati od poslodavca da nastavi radni odnos" (K10 čl. 97 st. 1): a judgment on the facts, for the
court in a dispute (čl. 102 puts the burden of proof on the employer); kinds of breach may be set by a collective
agreement or rulebook (čl. 97 st. 4). -/
def seriousBreach : OpenTerm Situation :=
  { term := "teži prijestup ili za težu povredu radnih obveza iz ugovora o radu, a koji su takve prirode da ne bi bilo utemeljeno očekivati od poslodavca da nastavi radni odnos",
    source := cantonSource "čl. 97 st. 1",
    decidedBy := "the employer, and the court in a dispute over the dismissal",
    why := "whether a breach is serious and continued employment cannot be expected is weighed case by case" }

/-- Čl. 97 st. 1 with čl. 100 and 101: a worker responsible for a serious breach may be dismissed without notice, in
time and after being heard; čl. 103 st. 1 takes out the union representative (consent needed). -/
def dismissalForBreach : Norm Situation Conduct :=
  { source := cantonSource "čl. 97 st. 1",
    enacted := 20220921,
    scope := fun s => s.otherLaw = false ∧ seriousBreach.Holds s ∧ s.daysSinceKnown ≤ 60 ∧
      s.withinYearOfBreach = true,
    exceptions := [ { source := cantonSource "čl. 103 st. 1", holds := fun s => s.unionRepresentative = true } ],
    yields := yieldsToOther,
    deontic := .permission fun _ c => c.dismisses = true ∧ c.heard = true }

/-- Čl. 60 st. 1: no dismissal during pregnancy, maternity leave or the use of the rights of čl. 63-65. -/
def protectedNoDismissal : Norm Situation Conduct :=
  { source := cantonSource "čl. 60 st. 1",
    enacted := 20220921,
    scope := fun s => s.otherLaw = false ∧ s.protection ≠ .none,
    yields := yieldsToOther,
    deontic := .duty fun _ c => c.dismisses = false }

/-- A pregnant worker, no union representative; the employer learned of the breach 20 days ago. -/
def witness : Situation :=
  { protection := .pregnancy, otherLaw := false, unionRepresentative := false, daysSinceKnown := 20,
    withinYearOfBreach := true }

/-- The same case of a worker without the protection of čl. 60. -/
def ordinary : Situation := { witness with protection := .none }

/-- A pregnant worker where the time limit of čl. 100 has run out: čl. 60 governs, čl. 97 does not. -/
def tooLate : Situation := { witness with daysSinceKnown := 61 }

theorem collide (h : Determined [seriousBreach] witness) :
    Collide dismissalForBreach protectedNoDismissal witness := by
  refine ⟨⟨⟨rfl, h _ (List.mem_singleton.2 rfl), by decide, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, fun hp => by cases hp⟩,
    ⟨true, true⟩, ⟨rfl, rfl⟩, fun hc => by cases hc⟩
  intro e he
  rw [List.mem_singleton.1 he]
  intro hp
  cases hp

/-- The conditions cross, the act is one, and čl. 1 reaches only other acts. -/
theorem unsettled (h : Determined [seriousBreach] ordinary) :
    ¬ Settled dismissalForBreach protectedNoDismissal ∧ ¬ Settled protectedNoDismissal dismissalForBreach := by
  have hab : ¬ MoreSpecific dismissalForBreach protectedNoDismissal :=
    not_moreSpecific_of (t := ordinary) ⟨rfl, h _ (List.mem_singleton.2 rfl), by decide, rfl⟩ (fun hs => hs.2 rfl)
  have hba : ¬ MoreSpecific protectedNoDismissal dismissalForBreach :=
    not_moreSpecific_of (t := tooLate) ⟨rfl, fun hp => by cases hp⟩ (fun hs => absurd hs.2.2.1 (by decide))
  constructor
  · intro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hab hp.2.2
    | posterior => exact hp.2.2.1 rfl
    | superior => cases hr
    | express => exact hp.elim (fun hy => hy.2 rfl) (fun ho => ho.1)
  · intro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hba hp.2.2
    | posterior => exact hp.2.2.1 rfl
    | superior => cases hr
    | express => exact hp.elim (fun hy => hy.2 rfl) (fun ho => ho.1)

/-- In the witness, once the breach is determined to be serious, čl. 97 allows the dismissal of the pregnant worker
and čl. 60 forbids it; nothing in the act says which gives way. -/
theorem conflict (h : Determined [seriousBreach] witness) (h' : Determined [seriousBreach] ordinary) :
    GenuineConflict dismissalForBreach protectedNoDismissal :=
  ⟨witness, collide h, unsettled h'⟩

end BihLaw.Findings.Bih1329CrossCheck
