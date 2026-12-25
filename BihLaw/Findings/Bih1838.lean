import BihLaw.Defeasible

/-!
# BIH-1838 (rejected): wrong name of a settlement corrected by the registry service ex officio (FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 27 st. 3) vs corrections on the party's written request (FBiH Zakon o matičnim knjigama čl. 47 st. 5)

Settled in MH-1344: the law itself lets a regulation issued under it name cases in which the decision is made ex officio.

* Instruction tač. 27 st. 3 (inserted by 6/15, in force 29. 1. 2015): 'Ako je u matičnu knjigu naziv naseljenog mjesta upisan sa dva ili više
  različitih naziva ili je pogrešno upisan naziv naseljenog mjesta, u tom slučaju matična služba općine i grada može po službenoj dužnosti
  donositi rješenje o ispravci naziva tog mjesta prema nazivu utvrđenom u zakonu …' St. 5: also on the party's request.
* Law čl. 47 st. 5: 'Ispravke podataka iz st. 1. i 4. ovog člana obavljaju se na osnovu pismenog zahtjeva stranke.'
* Law čl. 2 st. 3: 'Činjenice i podaci upisani u matične knjige … mogu se mijenjati ili ispravljati ili upisivati novi podaci samo na osnovu
  odgovarajućih rješenja … Ta rješenja donose se na pismeni zahtjev stranaka, a izuzetno i po službenoj dužnosti u slučajevima utvrđenim ovim
  zakonom i po propisima donesenim na osnovu tog zakona.'
* Law čl. 69: 'a upis, ispravka i promjena podataka u matičnim knjigama po zahtjevu stranaka ili po službenoj dužnosti obavljaju se isključivo
  na način utvrđen u članu 2. stav 3. ovog zakona u okviru provedenog upravnog postupka.'

Why čl. 2 st. 3 reaches corrections under čl. 47.
* It speaks of data being corrected ('ispravljati'), and čl. 69 of a correction ('ispravka') ex officio in the way of čl. 2 st. 3.
* 'Ovim zakonom i po propisima': cases named by a regulation count too. If a case had to be named by the law, čl. 69 would have no correction
  to speak of: the law names no correction by a decision made ex officio (čl. 46 st. 2 is a correction by the registrar without a decision,
  čl. 51 an annulment).
* Čl. 47 st. 5 repeats the rule of čl. 2 st. 3 (the party's written request) and does not exclude its exception. Čl. 2 st. 3, 47 and 69 were
  written by one act (80/14 čl. 1, 15, 21), so neither is the later word.
* The instruction is such a regulation: it was issued under čl. 79 st. 1 tač. 1) of the law.
So čl. 2 st. 3 is an exception to čl. 47 st. 5, and it holds wherever tač. 27 st. 3 applies. Without it the two would collide
(`collide_without_exception`).
-/

namespace BihLaw.Findings.Bih1838

open BihLaw

/-- What is wrong with the datum. -/
inductive Ground where
  /-- entered differently in the registers or in the registers and other documents (čl. 47 st. 1 tač. 1) -/
  | differs
  /-- wrongly copied (čl. 47 st. 1 tač. 2, 3) -/
  | miscopied
  /-- wrong in another way -/
  | otherwise
  deriving DecidableEq, Repr

/-- A wrong datum in a closed basic entry. -/
structure WrongDatum where
  ground : Ground
  /-- the datum is the name of a settlement -/
  settlementName : Bool
  deriving DecidableEq, Repr

/-- The decision on the correction. -/
structure Decision where
  /-- made on the party's written request; otherwise ex officio -/
  onRequest : Bool
  deriving DecidableEq, Repr

def instruction (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Instruction tač. 27 st. 3 (quoted above). Condition encoded: the datum is the name of a settlement, entered differently or wrongly. Allows: a
decision ex officio. -/
def exOfficio : Norm WrongDatum Decision :=
  { source := instruction "čl. 27 st. 3"
    enacted := 20150129
    scope := fun w => w.settlementName = true
    deontic := .permission fun _ d => d.onRequest = false }

/-- Law čl. 2 st. 3 (quoted above): a case that a regulation issued under the law names for a decision ex officio. Tač. 27 st. 3 names one. -/
def namedByRegulation : Exception WrongDatum :=
  { source := law "čl. 2 st. 3"
    holds := exOfficio.scope }

/-- Law čl. 47 st. 5 (quoted above). Conditions encoded: a ground of čl. 47 st. 1. Exception: čl. 2 st. 3. Compliant: the decision is made on the
party's written request. -/
def onRequest : Norm WrongDatum Decision :=
  { source := law "čl. 47 st. 5"
    enacted := 20141002
    scope := fun w => w.ground ≠ .otherwise
    exceptions := [namedByRegulation]
    deontic := .duty fun _ d => d.onRequest = true }

/-- Wherever the instruction lets the service act ex officio, the law's exception has already lifted the need for a request. -/
theorem no_conflict : ¬ GenuineConflict exOfficio onRequest :=
  fun ⟨_, hg⟩ => not_genuine_of_defeated (Or.inr ⟨namedByRegulation, List.Mem.head _, hg.1.1.1⟩) hg

/-- Control: for any other datum, such as a date of birth, the request is still needed. -/
theorem request_needed_otherwise (g : Ground) (h : g ≠ .otherwise) : onRequest.applies ⟨g, false⟩ := by
  refine ⟨h, fun e he => ?_⟩
  cases he with
  | head => exact fun hs => Bool.noConfusion hs
  | tail _ h' => cases h'

/-- Čl. 47 st. 5 on the rejected reading: čl. 2 st. 3 does not reach it. -/
def onRequestAlways : Norm WrongDatum Decision := { onRequest with exceptions := [] }

/-- Control: only without the exception do the two collide. -/
theorem collide_without_exception : Collide exOfficio onRequestAlways ⟨.differs, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (fun h => Ground.noConfusion h),
    ⟨false⟩, rfl, fun h => Bool.noConfusion h⟩

end BihLaw.Findings.Bih1838
