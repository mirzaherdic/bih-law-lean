import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkPou57a

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-pou-57a.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o predškolskom odgoju i obrazovanju čl. 57a st. 2–3: an employee of a preschool institution finally sentenced to serve a prison term, by the length of the term.

* act: Закон о предшколском одгоју и образовању, Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25; jurisdiction `canton-tuzlanski`, rank `law`;
  version: the corpus text of 10/20 (consolidated text) with 5/22, 5/25 and 18/25 applied (not an official consolidated text as a whole; čl. 57a as 5/22 wrote it).
* situation: An employee of a preschool institution finally sentenced to serve a prison term (čl. 57a st. 2 and 3 name the same persons), by the length of the term in whole months.
* measures: trajanje kazne zatvora na čije je izdržavanje zaposlenik pravomoćno osuđen (mjesec; čl. 57a st. 2: "pravomoćnom presudom osuđen na izdržavanje kazne zatvora u trajanju dužem od tri mjeseca").
* gap domain: every employee of a preschool institution finally sentenced to serve a prison term, whatever its length (st. 2 and st. 3 speak of the same employees and sort them by the length of the term) (čl. 57a st. 2: "Zaposleniku predškolske ustanove koji je pravomoćnom presudom osuđen na izdržavanje kazne zatvora").
* reading: One measure, the length of the prison term the employee is finally sentenced to serve, counted in whole months; 'dužem od tri mjeseca' (st. 2) is more than three, 'kraćem od tri mjeseca' (st. 3) is fewer than three. A term pronounced in months and days (three months and ten days) is more than three months; the grid on whole months decides every term in whole months, and exactly three months is the boundary both paragraphs name.
* reading: Two different outcomes for one employee would be a clash (Outcomes.exact): termination of the contract without notice (st. 2) and suspension for the term served plus at most 15 days (st. 3) answer the same question for the same employees.
* reading: St. 2 applies to every employee of the institution sentenced to a prison term, not only to the persons unfit under st. 1 (its words: 'Zaposleniku predškolske ustanove koji je …'); st. 1 (unfitness for work with children for listed offences) orders nothing by itself and is in `outside`.
* not modelled (unsupported): čl. 57a st. 1, "Za rad sa djecom nepodobna je osoba koja je pravomoćnom presudom osuđena na kaznu zatvora": a status (unfitness for work with children for listed offences), not an outcome sorted by the length of the term; st. 4 (dismissal where unfitness is found later and was concealed) and st. 5 (the director) build on it.
* not modelled (unsupported): čl. 57a st. 3, "Nakon izdržane kazne zatvora zaposlenik je dužan u roku od 15 dana od dana izdržane kazne javiti se na posao": the 15-day period after the term is served: another measure, a time limit counted from an event (read by the impossible_duty technique).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkPou57a

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о предшколском одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о предшколском одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- what the paragraph orders for the sentenced employee. -/
inductive Outcome where
  /-- otkazat će se ugovor o radu -/
  | otkaz
  /-- donijet će odluku o suspenziji -/
  | suspenzija
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne zatvora na čije je izdržavanje zaposlenik pravomoćno osuđen", unit := "mjesec" }]

/-- čl. 57a st. 2, its own conditions: "Zaposleniku predškolske ustanove koji je pravomoćnom presudom osuđen na izdržavanje kazne zatvora u trajanju dužem od tri mjeseca, danom pravomoćnosti presude otkazat će se ugovor o radu" -/
def c57a_2 : FRule Features Outcome :=
  ⟨"čl. 57a st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "mjesec"))⟩], Outcome.otkaz⟩
def g57a_2 : FRule Features Outcome := c57a_2
/-- čl. 57a st. 3, its own conditions: "Ako je zaposlenik predškolske ustanove pravomoćnom presudom osuđen na izdržavanje kazne zatvora u trajanju kraćem od tri mjeseca, u tom slučaju, za period izdržavanja kazne zatvora i period od najduže 15 dana nakon izdržane kazne zatvora, ravnatelj predškolske ustanove donijet će odluku o suspenziji zaposlenika" -/
def c57a_3 : FRule Features Outcome :=
  ⟨"čl. 57a st. 3", [⟨fun _ => true, (.atom (.cmp 0 .lt 3 "mjesec"))⟩], Outcome.suspenzija⟩
def g57a_3 : FRule Features Outcome := c57a_3

def rules : List (FRule Features Outcome) :=
  [g57a_2, g57a_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every employee of a preschool institution finally sentenced to serve a prison term, whatever its length (st. 2 and st. 3 speak of the same employees and sort them by the length of the term). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[3]] := by decide

theorem text_reach_c57a_2 : Text.g57a_2.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g57a_2.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c57a_3 : Text.g57a_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g57a_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.TkPou57a
