import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZmo12

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zmo-12.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o mirnom okupljanju čl. 11 st. 1 and čl. 12: whether the police are notified of a peaceful assembly.

* act: Zakon o mirnom okupljanju, Službeni glasnik Brčko distrikta BiH 29/20; jurisdiction `brcko`, rank `law`;
  version: 29/20 (corpus/).
* situation: A peaceful assembly in the Distrikt: by whether it is spontaneous, a meeting of an organisation in a closed space, a gathering for economic, religious or like interests without income in a closed space, and whether the organiser finds additional security measures necessary.
* measures: .
* feature `spontaneous` (yes/no): a spontaneous assembly (čl. 12 st. 1 tač. a: "radi održavanja spontanog mirnog okupljanja").
* feature `meeting` (yes/no): a meeting of a party, union, organisation or association in a closed space (čl. 12 st. 1 tač. b: "radi održavanja sastanaka, tribina, okruglih stolova ili okupljanja registrovanih političkih stranaka, sindikalnih i drugih organizacija ili udruženja koji se održavaju u zatvorenom prostoru").
* feature `closedInterest` (yes/no): a gathering for economic, religious, cultural or like interests, without income, in a closed space (čl. 12 st. 1 tač. c: "kojem je svrha ostvarivanje privrednih, vjerskih, kulturnih, tradicionalnih, humanitarnih, sportskih, zabavnih i drugih interesa, a koje nema za cilj ostvarivanje prihoda i ako se održava u zatvorenom prostoru").
* feature `security` (yes/no): the organiser finds additional security measures necessary (čl. 12 st. 2: "kada smatra da je s obzirom na broj učesnika ili prirodu okupljanja potrebno preduzeti dodatne sigurnosne mjere").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: the general rule čl. 11 st. 1 covers every assembly that čl. 12 does not take out.
* exception read: čl. 11 st. 1 does not apply where spontaneous = true (čl. 12 st. 1 tač. a: "radi održavanja spontanog mirnog okupljanja"): Čl. 12 st. 1 lists the assemblies of which the police are not notified: exceptions to the general duty of čl. 11 st. 1.
* exception read: čl. 11 st. 1 does not apply where meeting = true (čl. 12 st. 1 tač. b: "radi održavanja sastanaka, tribina, okruglih stolova ili okupljanja registrovanih političkih stranaka, sindikalnih i drugih organizacija ili udruženja koji se održavaju u zatvorenom prostoru"): Čl. 12 st. 1 lists the assemblies of which the police are not notified: exceptions to the general duty of čl. 11 st. 1.
* exception read: čl. 11 st. 1 does not apply where closedInterest = true (čl. 12 st. 1 tač. c: "kojem je svrha ostvarivanje privrednih, vjerskih, kulturnih, tradicionalnih, humanitarnih, sportskih, zabavnih i drugih interesa, a koje nema za cilj ostvarivanje prihoda i ako se održava u zatvorenom prostoru"): Čl. 12 st. 1 lists the assemblies of which the police are not notified: exceptions to the general duty of čl. 11 st. 1.
* exception read: čl. 12 st. 1 tač. b does not apply where security = true (čl. 12 st. 2: "Izuzetno od stava 1 tački b) i c) ovog člana"): St. 2 names st. 1 b) and c) as the rules it is an exception to.
* exception read: čl. 12 st. 1 tač. c does not apply where security = true (čl. 12 st. 2: "Izuzetno od stava 1 tački b) i c) ovog člana"): St. 2 names st. 1 b) and c) as the rules it is an exception to.
* reading: Čl. 12 st. 1 is the exception to čl. 11 st. 1, although it does not name it: otherwise it would say nothing.
* not modelled (unsupported): čl. 11 st. 1, "najkasnije pet dana prije održavanja mirnog okupljanja": the time limit is a value of the duty, not a condition; read by hand.
* not modelled (unsupported): čl. 11 st. 3, "najkasnije 48 sati prije održavanja mirnog okupljanja": the same.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZmo12

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o mirnom okupljanju (Službeni glasnik Brčko distrikta BiH 29/20). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o mirnom okupljanju",
    gazette := "Službeni glasnik Brčko distrikta BiH 29/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- a spontaneous assembly (čl. 12 st. 1 tač. a: "radi održavanja spontanog mirnog okupljanja") -/
  spontaneous : Bool
  /-- a meeting of a party, union, organisation or association in a closed space (čl. 12 st. 1 tač. b: "radi održavanja sastanaka, tribina, okruglih stolova ili okupljanja registrovanih političkih stranaka, sindikalnih i drugih organizacija ili udruženja koji se održavaju u zatvorenom prostoru") -/
  meeting : Bool
  /-- a gathering for economic, religious, cultural or like interests, without income, in a closed space (čl. 12 st. 1 tač. c: "kojem je svrha ostvarivanje privrednih, vjerskih, kulturnih, tradicionalnih, humanitarnih, sportskih, zabavnih i drugih interesa, a koje nema za cilj ostvarivanje prihoda i ako se održava u zatvorenom prostoru") -/
  closedInterest : Bool
  /-- the organiser finds additional security measures necessary (čl. 12 st. 2: "kada smatra da je s obzirom na broj učesnika ili prirodu okupljanja potrebno preduzeti dodatne sigurnosne mjere") -/
  security : Bool
  deriving DecidableEq, Repr

/-- spontaneous = false, meeting = false, closedInterest = false, security = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- spontaneous = false, meeting = false, closedInterest = false, security = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- spontaneous = false, meeting = false, closedInterest = true, security = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- spontaneous = false, meeting = false, closedInterest = true, security = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- spontaneous = false, meeting = true, closedInterest = false, security = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- spontaneous = false, meeting = true, closedInterest = false, security = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- spontaneous = false, meeting = true, closedInterest = true, security = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- spontaneous = false, meeting = true, closedInterest = true, security = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- spontaneous = true, meeting = false, closedInterest = false, security = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- spontaneous = true, meeting = false, closedInterest = false, security = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- spontaneous = true, meeting = false, closedInterest = true, security = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- spontaneous = true, meeting = false, closedInterest = true, security = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- spontaneous = true, meeting = true, closedInterest = false, security = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- spontaneous = true, meeting = true, closedInterest = false, security = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- spontaneous = true, meeting = true, closedInterest = true, security = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- spontaneous = true, meeting = true, closedInterest = true, security = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- whether the police are notified. -/
inductive Outcome where
  /-- dostavlja Policiji obavještenje -/
  | notified
  /-- ne dostavlja obavještenje -/
  | notNotified
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 11 st. 1, its own conditions: "Organizator mirnog okupljanja dostavlja Policiji obavještenje o održavanju mirnog okupljanja" -/
def c11_1 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1", [⟨fun _ => true, .always⟩], Outcome.notified⟩
/-- čl. 11 st. 1 as the grid takes it, minus its exceptions (čl. 12 st. 1 tač. a: "radi održavanja spontanog mirnog okupljanja"; čl. 12 st. 1 tač. b: "radi održavanja sastanaka, tribina, okruglih stolova ili okupljanja registrovanih političkih stranaka, sindikalnih i drugih organizacija ili udruženja koji se održavaju u zatvorenom prostoru"; čl. 12 st. 1 tač. c: "kojem je svrha ostvarivanje privrednih, vjerskih, kulturnih, tradicionalnih, humanitarnih, sportskih, zabavnih i drugih interesa, a koje nema za cilj ostvarivanje prihoda i ako se održava u zatvorenom prostoru"). -/
def g11_1 : FRule Features Outcome := c11_1.minus [(fun f => decide (f.spontaneous = true)), (fun f => decide (f.meeting = true)), (fun f => decide (f.closedInterest = true))]
/-- čl. 12 st. 1 tač. a, its own conditions: "radi održavanja spontanog mirnog okupljanja" -/
def c12_1_a : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. a", [⟨fun f => decide (f.spontaneous = true), .always⟩], Outcome.notNotified⟩
def g12_1_a : FRule Features Outcome := c12_1_a
/-- čl. 12 st. 1 tač. b, its own conditions: "radi održavanja sastanaka, tribina, okruglih stolova ili okupljanja registrovanih političkih stranaka, sindikalnih i drugih organizacija ili udruženja koji se održavaju u zatvorenom prostoru" -/
def c12_1_b : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. b", [⟨fun f => decide (f.meeting = true), .always⟩], Outcome.notNotified⟩
/-- čl. 12 st. 1 tač. b as the grid takes it, minus its exceptions (čl. 12 st. 2: "Izuzetno od stava 1 tački b) i c) ovog člana"). -/
def g12_1_b : FRule Features Outcome := c12_1_b.minus [(fun f => decide (f.security = true))]
/-- čl. 12 st. 1 tač. c, its own conditions: "kojem je svrha ostvarivanje privrednih, vjerskih, kulturnih, tradicionalnih, humanitarnih, sportskih, zabavnih i drugih interesa, a koje nema za cilj ostvarivanje prihoda i ako se održava u zatvorenom prostoru" -/
def c12_1_c : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. c", [⟨fun f => decide (f.closedInterest = true), .always⟩], Outcome.notNotified⟩
/-- čl. 12 st. 1 tač. c as the grid takes it, minus its exceptions (čl. 12 st. 2: "Izuzetno od stava 1 tački b) i c) ovog člana"). -/
def g12_1_c : FRule Features Outcome := c12_1_c.minus [(fun f => decide (f.security = true))]
/-- čl. 12 st. 2, its own conditions: "Izuzetno od stava 1 tački b) i c) ovog člana organizator mirnog okupljanja obavještava Policiju o održavanju mirnog okupljanja kada smatra da je s obzirom na broj učesnika ili prirodu okupljanja potrebno preduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." | "Izuzetno od stava 1 tački b) i c) ovog člana organizator mirnog okupljanja obavještava Policiju o održavanju mirnog okupljanja kada smatra da je s obzirom na broj učesnika ili prirodu okupljanja potrebno preduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." -/
def c12_2 : FRule Features Outcome :=
  ⟨"čl. 12 st. 2", [⟨fun f => decide (f.meeting = true) && decide (f.security = true), .always⟩, ⟨fun f => decide (f.closedInterest = true) && decide (f.security = true), .always⟩], Outcome.notified⟩
def g12_2 : FRule Features Outcome := c12_2

def rules : List (FRule Features Outcome) :=
  [g11_1, g12_1_a, g12_1_b, g12_1_c, g12_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 11 st. 1, its own conditions: "Organizator mirnog okupljanja dostavlja Policiji obavještenje o održavanju mirnog okupljanja" -/
def c11_1 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1", [⟨fun _ => true, .always⟩], Outcome.notified⟩
def g11_1 : FRule Features Outcome := c11_1
/-- čl. 12 st. 1 tač. a, its own conditions: "radi održavanja spontanog mirnog okupljanja" -/
def c12_1_a : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. a", [⟨fun f => decide (f.spontaneous = true), .always⟩], Outcome.notNotified⟩
def g12_1_a : FRule Features Outcome := c12_1_a
/-- čl. 12 st. 1 tač. b, its own conditions: "radi održavanja sastanaka, tribina, okruglih stolova ili okupljanja registrovanih političkih stranaka, sindikalnih i drugih organizacija ili udruženja koji se održavaju u zatvorenom prostoru" -/
def c12_1_b : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. b", [⟨fun f => decide (f.meeting = true), .always⟩], Outcome.notNotified⟩
def g12_1_b : FRule Features Outcome := c12_1_b
/-- čl. 12 st. 1 tač. c, its own conditions: "kojem je svrha ostvarivanje privrednih, vjerskih, kulturnih, tradicionalnih, humanitarnih, sportskih, zabavnih i drugih interesa, a koje nema za cilj ostvarivanje prihoda i ako se održava u zatvorenom prostoru" -/
def c12_1_c : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. c", [⟨fun f => decide (f.closedInterest = true), .always⟩], Outcome.notNotified⟩
def g12_1_c : FRule Features Outcome := c12_1_c
/-- čl. 12 st. 2, its own conditions: "Izuzetno od stava 1 tački b) i c) ovog člana organizator mirnog okupljanja obavještava Policiju o održavanju mirnog okupljanja kada smatra da je s obzirom na broj učesnika ili prirodu okupljanja potrebno preduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." | "Izuzetno od stava 1 tački b) i c) ovog člana organizator mirnog okupljanja obavještava Policiju o održavanju mirnog okupljanja kada smatra da je s obzirom na broj učesnika ili prirodu okupljanja potrebno preduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." -/
def c12_2 : FRule Features Outcome :=
  ⟨"čl. 12 st. 2", [⟨fun f => decide (f.meeting = true) && decide (f.security = true), .always⟩, ⟨fun f => decide (f.closedInterest = true) && decide (f.security = true), .always⟩], Outcome.notified⟩
def g12_2 : FRule Features Outcome := c12_2

def rules : List (FRule Features Outcome) :=
  [g11_1, g12_1_a, g12_1_b, g12_1_c, g12_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a")] := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a")] := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a")] := by decide

theorem text_reach_c11_1 : Text.g11_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_a : Text.g12_1_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_b : Text.g12_1_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_c : Text.g12_1_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_2 : Text.g12_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) = .none := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. c")] := by decide

/-- Noexc, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1")] := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b")] := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. c")] := by decide

/-- Noexc, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1")] := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1")] := by decide

/-- Noexc, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. c")] := by decide

/-- Noexc, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1")] := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b")] := by decide

/-- Noexc, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. c")] := by decide

theorem noexc_reach_c11_1 : Noexc.g11_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g11_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_1_a : Noexc.g12_1_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_1_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_1_b : Noexc.g12_1_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_1_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_1_c : Noexc.g12_1_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_1_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_2 : Noexc.g12_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A peaceful assembly in the Distrikt: by whether it is spontaneous, a meeting of an organisation in a closed space, a gathering for economic, religious or like interests without income in a closed space, and whether the organiser finds additional security measures necessary. -/
structure Assembly where
  /-- a spontaneous assembly -/
  spontaneous : Bool
  /-- a meeting of a party, union, organisation or association in a closed space -/
  meeting : Bool
  /-- a gathering for economic, religious, cultural or like interests, without income, in a closed space -/
  closedInterest : Bool
  /-- the organiser finds additional security measures necessary -/
  security : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Assembly`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Assembly where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Assembly`. -/
def feat (s : Assembly) : Features := ⟨s.spontaneous, s.meeting, s.closedInterest, s.security⟩

/-- čl. 12 st. 1 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c12_1_a : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 tač. a") Text.c12_1_a []

/-- čl. 12 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c12_2 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 2") Text.c12_2 []

/-- čl. 11 st. 1, a duty with its exceptions čl. 12 st. 1 tač. a, čl. 12 st. 1 tač. b, čl. 12 st. 1 tač. c. -/
abbrev n_c11_1 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 1") Text.c11_1 [(src "čl. 12 st. 1 tač. a", fun f => decide (f.spontaneous = true)), (src "čl. 12 st. 1 tač. b", fun f => decide (f.meeting = true)), (src "čl. 12 st. 1 tač. c", fun f => decide (f.closedInterest = true))]

/-- čl. 12 st. 1 tač. c, a duty with its exceptions čl. 12 st. 2. -/
abbrev n_c12_1_c : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 tač. c") Text.c12_1_c [(src "čl. 12 st. 2", fun f => decide (f.security = true))]

/-- čl. 12 st. 1 tač. b, a duty with its exceptions čl. 12 st. 2. -/
abbrev n_c12_1_b : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 tač. b") Text.c12_1_b [(src "čl. 12 st. 2", fun f => decide (f.security = true))]

theorem collide_c12_1_a_c12_2 : Collide n_c12_1_a n_c12_2 ⟨true, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 st. 1 tač. a only, one under čl. 12 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c12_1_a_c12_2 : GenuineConflictAt n_c12_1_a n_c12_2 ⟨true, false, true, true⟩ :=
  ⟨collide_c12_1_a_c12_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 11 st. 1 and čl. 12 st. 1 tač. c collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c11_1_c12_1_c : ∀ s, ¬ Collide n_c11_1 n_c12_1_c s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 12 st. 1 tač. c and čl. 12 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c12_1_c_c12_2 : ∀ s, ¬ Collide n_c12_1_c n_c12_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 11 st. 1 and čl. 12 st. 1 tač. b collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c11_1_c12_1_b : ∀ s, ¬ Collide n_c11_1 n_c12_1_b s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 12 st. 1 tač. b and čl. 12 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c12_1_b_c12_2 : ∀ s, ¬ Collide n_c12_1_b n_c12_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 11 st. 1 and čl. 12 st. 1 tač. a collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c11_1_c12_1_a : ∀ s, ¬ Collide n_c11_1 n_c12_1_a s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BrckoZmo12
