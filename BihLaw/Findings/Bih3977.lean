import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3977 (rejected): yearly full report of a centre for inclusive practice in Unsko-sanski kanton: to the director in August (Pedagoški standardi i normativi za osnovno obrazovanje čl. 29 st. 2) vs in June (čl. 29 st. 4 tač. d)

Formalized in MH-3213. Act: Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24), čl. 29.

* st. 2: 'Dva puta godišnje podnosi izvještaj o radu Centra (u decembru i junu) direktoru ustanove pri kojoj djeluje Centar te jednom godišnje
  predaje cjelovit izvještaj o radu i plan rada za narednu godinu Centra direktoru (u augustu).'
* st. 4 tač. d: 'prikupljanje izvještaja o radu svih kabineta dva puta godišnje (u decembru i junu) te jednom godišnje te dostavljanje cjelovitog
  izvještaja o radu Centra direktoru ustanove pri kojoj Centar djeluje (u junu)'.

**Reading.** Each provision orders a delivery in its month; neither forbids another one. 'Jednom godišnje' says how often the August duty falls due.
St. 2 itself has the coordinator report to the same director in June as well, so a full report in June and one in August, with the plan, meets
both (`not_genuine`). An inference from the words, no clause. The reading not taken: 'jednom godišnje' allows a single full report a year
(`conflict_if_exactly_once`).
-/

namespace BihLaw.Findings.Bih3977

/-- A year of a centre's work. -/
structure CentreYear where
  hasCoordinator : Bool
  deriving Repr

/-- In which months the coordinator hands the director a full report. -/
structure Deliveries where
  june : Bool
  august : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

/-- st. 2, quoted above: a full report in August. -/
def inAugust : Norm CentreYear Deliveries :=
  { source := src "čl. 29 st. 2"
    enacted := 20240619
    scope := fun s => s.hasCoordinator = true
    deontic := .duty fun _ c => c.august = true }

/-- st. 4 tač. d, quoted above: a full report in June. -/
def inJune : Norm CentreYear Deliveries :=
  { source := src "čl. 29 st. 4 tač. d"
    enacted := 20240619
    scope := fun s => s.hasCoordinator = true
    deontic := .duty fun _ c => c.june = true }

/-- A coordinator who hands over a full report in June and again in August honours both, in every situation. -/
theorem not_genuine : ¬ GenuineConflict inAugust inJune := fun ⟨_, ⟨_, _, h⟩, _⟩ =>
  h { june := true, august := true } ⟨rfl, rfl⟩

/-- The reading not taken: one full report a year and no more, handed over in August. -/
def onlyInAugust : Norm CentreYear Deliveries :=
  { inAugust with deontic := .duty fun _ c => c.august = true ∧ c.june = false }

/-- Control: on that reading the two collide, and nothing in the act orders them. -/
theorem conflict_if_exactly_once : GenuineConflict onlyInAugust inJune :=
  ⟨{ hasCoordinator := true },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, fun _ ⟨h1, h2⟩ =>
      Bool.noConfusion (h2.symm.trans h1.2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3977
