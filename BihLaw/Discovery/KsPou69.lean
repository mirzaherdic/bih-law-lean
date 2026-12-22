import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsPou69

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-pou-69.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS Zakon o predškolskom odgoju i obrazovanju čl. 69 st. 1–2: how long an educator with secondary or post-secondary education found in the post may stay, by years of service.

* act: Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo, Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22; jurisdiction `canton-sarajevo`, rank `law`;
  version: the corpus text of 26/08 with 21/09, 33/21 and 31/22 applied (čl. 69 is the original 26/08 text, not amended).
* situation: An employee with secondary or post-secondary (viša) education found working as an educator on the day the law entered into force, by years of service on that day.
* measures: staž na dan stupanja zakona na snagu (godina; čl. 69 st. 1: "imaju najmanje 20 godina staža").
* gap domain: every employee with secondary or post-secondary education found working as an educator on the day of entry into force, whatever the service (st. 1 and st. 2 name the same employees and sort them by service) (čl. 69 st. 1: "Zaposlenici koji imaju srednju ili višu stručnu spremu, a na dan stupanja na snagu ovog Zakona su zatečeni na poslovima odgajatelja").
* reading: Measure: years of service in whole years on the day of entry into force. 'najmanje 20 godina' is 20 or more (ge), 'manje od 20 godina' below 20 (lt).
* reading: The outcome is what each transitional paragraph allows the same employee: to stay without limit, or for at most four years. Two paragraphs that met at one educator would give two transitions; one whom neither reached would have none.
* not modelled (unsupported): čl. 69 st. 2, "Period od 4 godine je predviđen za stjecanje odgovarajuće stručne spreme VII stepena složenosti.": the purpose of the four years, an outcome value counted from entry into force, not a condition on service.
* not modelled (unsupported): čl. 69 st. 3, "Osnivač predškolske ustanove je dužan obezbijediti sredstva za sufinansiranje troškova doškolovavanja odgajatelja iz stava (2) ovog člana.": a duty of the founder: another question, no count.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsPou69

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- what the transitional paragraph allows the educator. -/
inductive Outcome where
  /-- mogu i dalje obavljati te poslove -/
  | stay
  /-- mogu nastaviti rad na poslovima odgajatelja u periodu ne dužem od 4 godine -/
  | fourYears
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "staž na dan stupanja zakona na snagu", unit := "godina" }]

/-- čl. 69 st. 1, its own conditions: "Zaposlenici koji imaju srednju ili višu stručnu spremu, a na dan stupanja na snagu ovog Zakona su zatečeni na poslovima odgajatelja i imaju najmanje 20 godina staža mogu i dalje obavljati te poslove." -/
def c69_1 : FRule Features Outcome :=
  ⟨"čl. 69 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .ge 20 "godina"))⟩], Outcome.stay⟩
def g69_1 : FRule Features Outcome := c69_1
/-- čl. 69 st. 2, its own conditions: "Zaposlenici koji imaju srednju ili višu stručnu spremu a na dan stupanja na snagu ovog Zakona su zatečeni na poslovima odgajatelja i imaju manje od 20 godina staža mogu nastaviti rad na poslovima odgajatelja u periodu ne dužem od 4 godine od dana stupanja na snagu ovog Zakona." -/
def c69_2 : FRule Features Outcome :=
  ⟨"čl. 69 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .lt 20 "godina"))⟩], Outcome.fourYears⟩
def g69_2 : FRule Features Outcome := c69_2

def rules : List (FRule Features Outcome) :=
  [g69_1, g69_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every employee with secondary or post-secondary education found working as an educator on the day of entry into force, whatever the service (st. 1 and st. 2 name the same employees and sort them by service). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c69_1 : Text.g69_1.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g69_1.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c69_2 : Text.g69_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g69_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsPou69
