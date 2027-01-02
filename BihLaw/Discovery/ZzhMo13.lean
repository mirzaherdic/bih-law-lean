import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhMo13

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-mo-13.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zapadnohercegovački law on peaceful assembly čl. 12 st. 1 and čl. 13: whether the police are given notice.

* act: Zakon o mirnom okupljanju, Narodne novine Županije Zapadnohercegovačke 17/24; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: Narodne novine Županije Zapadnohercegovačke 17/24, as read in corpus/.
* situation: A peaceful assembly, by whether it is spontaneous, a meeting of an organisation in a closed room, a gathering for an interest without income in a closed room, and whether the organiser finds extra security measures needed.
* measures: .
* feature `spont` (yes/no): spontano okupljanje (čl. 13 st. 1 tač. a: "spontanog mirnog okupljanja").
* feature `org` (yes/no): sastanak ili okupljanje organizacije u zatvorenom prostoru (čl. 13 st. 1 tač. b: "koji se održavaju u zatvorenom prostoru").
* feature `interes` (yes/no): okupljanje radi privrednih, vjerskih i drugih interesa bez prihoda, u zatvorenom prostoru (čl. 13 st. 1 tač. c: "kojem je svrha ostvarivanje").
* feature `mjere` (yes/no): organizator smatra da su potrebne dodatne sigurnosne mjere (čl. 13 st. 2: "potrebno poduzeti dodatne sigurnosne mjere").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* gap domain: every peaceful assembly (čl. 12 st. 1: "Organizator mirnog okupljanja dostavlja").
* exception read: čl. 13 st. 1 tač. b does not apply where mjere = true (čl. 13 st. 2: "Izuzetno od stavka"): The paragraph names the items as the rule it is an exception to.
* exception read: čl. 13 st. 1 tač. c does not apply where mjere = true (čl. 13 st. 2: "Izuzetno od stavka"): The paragraph names the items as the rule it is an exception to.
* reading: The general duty is the rule of every assembly; each item is a narrower case, and the exception names the items it takes back.
* reading: The organiser's own view ('smatra') is taken as a yes/no fact: the grid does not judge whether the view is right.
* reading: St. 2 takes back items b) and c) only; the item on spontaneous assemblies stands apart from it, so a spontaneous assembly stays free of notice also when it is a meeting of another freed kind. The crossing of the two is read so in the leads file.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhMo13

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o mirnom okupljanju (Narodne novine Županije Zapadnohercegovačke 17/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o mirnom okupljanju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- spontano okupljanje (čl. 13 st. 1 tač. a: "spontanog mirnog okupljanja") -/
  spont : Bool
  /-- sastanak ili okupljanje organizacije u zatvorenom prostoru (čl. 13 st. 1 tač. b: "koji se održavaju u zatvorenom prostoru") -/
  org : Bool
  /-- okupljanje radi privrednih, vjerskih i drugih interesa bez prihoda, u zatvorenom prostoru (čl. 13 st. 1 tač. c: "kojem je svrha ostvarivanje") -/
  interes : Bool
  /-- organizator smatra da su potrebne dodatne sigurnosne mjere (čl. 13 st. 2: "potrebno poduzeti dodatne sigurnosne mjere") -/
  mjere : Bool
  deriving DecidableEq, Repr

/-- spont = false, org = false, interes = false, mjere = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- spont = false, org = false, interes = false, mjere = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- spont = false, org = false, interes = true, mjere = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- spont = false, org = false, interes = true, mjere = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- spont = false, org = true, interes = false, mjere = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- spont = false, org = true, interes = false, mjere = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- spont = false, org = true, interes = true, mjere = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- spont = false, org = true, interes = true, mjere = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- spont = true, org = false, interes = false, mjere = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- spont = true, org = false, interes = false, mjere = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- spont = true, org = false, interes = true, mjere = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- spont = true, org = false, interes = true, mjere = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- spont = true, org = true, interes = false, mjere = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- spont = true, org = true, interes = false, mjere = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- spont = true, org = true, interes = true, mjere = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- spont = true, org = true, interes = true, mjere = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- whether notice is given. -/
inductive Outcome where
  /-- dostavlja -/
  | da
  /-- ne dostavlja se -/
  | ne
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 12 st. 1, its own conditions: "(1) Organizator mirnog okupljanja dostavlja obavijest o održavanju mirnog okupljanja (u daljnjem tekstu: obavijest), mjesno nadležnoj Policijskoj upravi, a ako se održava na području dvije ili više policijskih uprava, onda Upravi policije najkasnije pet dana prije održavanja mirnog okupljanja." -/
def c12_1 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1", [⟨fun _ => true, .always⟩], Outcome.da⟩
def g12_1 : FRule Features Outcome := c12_1
/-- čl. 13 st. 1 tač. a, its own conditions: "a) kod održavanja spontanog mirnog okupljanja;" -/
def c13_1_a : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. a", [⟨fun f => decide (f.spont = true), .always⟩], Outcome.ne⟩
def g13_1_a : FRule Features Outcome := c13_1_a
/-- čl. 13 st. 1 tač. b, its own conditions: "b) kod održavanja sastanaka, tribina, okruglih stolova ili okupljanja registriranih političkih stranaka, sindikalnih i drugih organizacija ili udruga koji se održavaju u zatvorenom prostoru;" -/
def c13_1_b : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. b", [⟨fun f => decide (f.org = true), .always⟩], Outcome.ne⟩
/-- čl. 13 st. 1 tač. b as the grid takes it, minus its exceptions (čl. 13 st. 2: "Izuzetno od stavka"). -/
def g13_1_b : FRule Features Outcome := c13_1_b.minus [(fun f => decide (f.mjere = true))]
/-- čl. 13 st. 1 tač. c, its own conditions: "c) kojem je svrha ostvarivanje gospodarskih, vjerskih, kulturnih, tradicionalnih, humanitarnih, sportskih, zabavnih i drugih interesa, a koje nema za cilj ostvarivanje prihoda i ako se održava u zatvorenom prostoru." -/
def c13_1_c : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. c", [⟨fun f => decide (f.interes = true), .always⟩], Outcome.ne⟩
/-- čl. 13 st. 1 tač. c as the grid takes it, minus its exceptions (čl. 13 st. 2: "Izuzetno od stavka"). -/
def g13_1_c : FRule Features Outcome := c13_1_c.minus [(fun f => decide (f.mjere = true))]
/-- čl. 13 st. 2, its own conditions: "(2) Izuzetno od stavka (1) točke b) i c) ovog članka organizator mirnog okupljanja obavještava policijsko tijelo o održavanju mirnog okupljanja kada smatra da je s obzirom na broj sudionika ili prirodu okupljanja potrebno poduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." | "(2) Izuzetno od stavka (1) točke b) i c) ovog članka organizator mirnog okupljanja obavještava policijsko tijelo o održavanju mirnog okupljanja kada smatra da je s obzirom na broj sudionika ili prirodu okupljanja potrebno poduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." -/
def c13_2 : FRule Features Outcome :=
  ⟨"čl. 13 st. 2", [⟨fun f => decide (f.org = true) && decide (f.mjere = true), .always⟩, ⟨fun f => decide (f.interes = true) && decide (f.mjere = true), .always⟩], Outcome.da⟩
def g13_2 : FRule Features Outcome := c13_2

def rules : List (FRule Features Outcome) :=
  [g12_1, g13_1_a, g13_1_b, g13_1_c, g13_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every peaceful assembly. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 12 st. 1, its own conditions: "(1) Organizator mirnog okupljanja dostavlja obavijest o održavanju mirnog okupljanja (u daljnjem tekstu: obavijest), mjesno nadležnoj Policijskoj upravi, a ako se održava na području dvije ili više policijskih uprava, onda Upravi policije najkasnije pet dana prije održavanja mirnog okupljanja." -/
def c12_1 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1", [⟨fun _ => true, .always⟩], Outcome.da⟩
def g12_1 : FRule Features Outcome := c12_1
/-- čl. 13 st. 1 tač. a, its own conditions: "a) kod održavanja spontanog mirnog okupljanja;" -/
def c13_1_a : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. a", [⟨fun f => decide (f.spont = true), .always⟩], Outcome.ne⟩
def g13_1_a : FRule Features Outcome := c13_1_a
/-- čl. 13 st. 1 tač. b, its own conditions: "b) kod održavanja sastanaka, tribina, okruglih stolova ili okupljanja registriranih političkih stranaka, sindikalnih i drugih organizacija ili udruga koji se održavaju u zatvorenom prostoru;" -/
def c13_1_b : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. b", [⟨fun f => decide (f.org = true), .always⟩], Outcome.ne⟩
def g13_1_b : FRule Features Outcome := c13_1_b
/-- čl. 13 st. 1 tač. c, its own conditions: "c) kojem je svrha ostvarivanje gospodarskih, vjerskih, kulturnih, tradicionalnih, humanitarnih, sportskih, zabavnih i drugih interesa, a koje nema za cilj ostvarivanje prihoda i ako se održava u zatvorenom prostoru." -/
def c13_1_c : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. c", [⟨fun f => decide (f.interes = true), .always⟩], Outcome.ne⟩
def g13_1_c : FRule Features Outcome := c13_1_c
/-- čl. 13 st. 2, its own conditions: "(2) Izuzetno od stavka (1) točke b) i c) ovog članka organizator mirnog okupljanja obavještava policijsko tijelo o održavanju mirnog okupljanja kada smatra da je s obzirom na broj sudionika ili prirodu okupljanja potrebno poduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." | "(2) Izuzetno od stavka (1) točke b) i c) ovog članka organizator mirnog okupljanja obavještava policijsko tijelo o održavanju mirnog okupljanja kada smatra da je s obzirom na broj sudionika ili prirodu okupljanja potrebno poduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." -/
def c13_2 : FRule Features Outcome :=
  ⟨"čl. 13 st. 2", [⟨fun f => decide (f.org = true) && decide (f.mjere = true), .always⟩, ⟨fun f => decide (f.interes = true) && decide (f.mjere = true), .always⟩], Outcome.da⟩
def g13_2 : FRule Features Outcome := c13_2

def rules : List (FRule Features Outcome) :=
  [g12_1, g13_1_a, g13_1_b, g13_1_c, g13_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every peaceful assembly. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1")] := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1")] := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1")] := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1")] := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. a", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. a")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. a", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. a")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. a", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. a")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: every value of the domain has an outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .none := by decide

/-- Text, a11: every value of the domain has an outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .none := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text, a13: every value of the domain has an outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .none := by decide

/-- Text, a14: every value of the domain has an outcome. -/
theorem text_gaps_14 : checkGaps (Text.schedule.at a14) Text.domain = .none := by decide

/-- Text, a15: every value of the domain has an outcome. -/
theorem text_gaps_15 : checkGaps (Text.schedule.at a15) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c12_1 : Text.g12_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_a : Text.g13_1_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_b : Text.g13_1_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_c : Text.g13_1_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_2 : Text.g13_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) = .none := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. c", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. c")] := by decide

/-- Noexc, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1")] := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. b", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. b")] := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. b", "čl. 13 st. 2"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. c", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. b"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. c")] := by decide

/-- Noexc, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1")] := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1")] := by decide

/-- Noexc, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1")] := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. a", "čl. 13 st. 2"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. c", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. a"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. c")] := by decide

/-- Noexc, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1")] := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. a", "čl. 13 st. 2"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. b", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. a"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. b")] := by decide

/-- Noexc, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1")] := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1 tač. a"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. b"),
      ([], "čl. 12 st. 1", "čl. 13 st. 1 tač. c"),
      ([], "čl. 13 st. 1 tač. a", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. a", "čl. 13 st. 2"),
      ([], "čl. 13 st. 1 tač. b", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. b", "čl. 13 st. 2"),
      ([], "čl. 13 st. 1 tač. c", "čl. 12 st. 1"),
      ([], "čl. 13 st. 1 tač. c", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. a"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. b"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 tač. c")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc, a4: every value of the domain has an outcome. -/
theorem noexc_gaps_4 : checkGaps (Noexc.schedule.at a4) Noexc.domain = .none := by decide

/-- Noexc, a5: every value of the domain has an outcome. -/
theorem noexc_gaps_5 : checkGaps (Noexc.schedule.at a5) Noexc.domain = .none := by decide

/-- Noexc, a6: every value of the domain has an outcome. -/
theorem noexc_gaps_6 : checkGaps (Noexc.schedule.at a6) Noexc.domain = .none := by decide

/-- Noexc, a7: every value of the domain has an outcome. -/
theorem noexc_gaps_7 : checkGaps (Noexc.schedule.at a7) Noexc.domain = .none := by decide

/-- Noexc, a8: every value of the domain has an outcome. -/
theorem noexc_gaps_8 : checkGaps (Noexc.schedule.at a8) Noexc.domain = .none := by decide

/-- Noexc, a9: every value of the domain has an outcome. -/
theorem noexc_gaps_9 : checkGaps (Noexc.schedule.at a9) Noexc.domain = .none := by decide

/-- Noexc, a10: every value of the domain has an outcome. -/
theorem noexc_gaps_10 : checkGaps (Noexc.schedule.at a10) Noexc.domain = .none := by decide

/-- Noexc, a11: every value of the domain has an outcome. -/
theorem noexc_gaps_11 : checkGaps (Noexc.schedule.at a11) Noexc.domain = .none := by decide

/-- Noexc, a12: every value of the domain has an outcome. -/
theorem noexc_gaps_12 : checkGaps (Noexc.schedule.at a12) Noexc.domain = .none := by decide

/-- Noexc, a13: every value of the domain has an outcome. -/
theorem noexc_gaps_13 : checkGaps (Noexc.schedule.at a13) Noexc.domain = .none := by decide

/-- Noexc, a14: every value of the domain has an outcome. -/
theorem noexc_gaps_14 : checkGaps (Noexc.schedule.at a14) Noexc.domain = .none := by decide

/-- Noexc, a15: every value of the domain has an outcome. -/
theorem noexc_gaps_15 : checkGaps (Noexc.schedule.at a15) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c12_1 : Noexc.g12_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c13_1_a : Noexc.g13_1_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g13_1_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c13_1_b : Noexc.g13_1_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g13_1_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c13_1_c : Noexc.g13_1_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g13_1_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c13_2 : Noexc.g13_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g13_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A peaceful assembly, by whether it is spontaneous, a meeting of an organisation in a closed room, a gathering for an interest without income in a closed room, and whether the organiser finds extra security measures needed. -/
structure Assembly where
  /-- spontano okupljanje -/
  spont : Bool
  /-- sastanak ili okupljanje organizacije u zatvorenom prostoru -/
  org : Bool
  /-- okupljanje radi privrednih, vjerskih i drugih interesa bez prihoda, u zatvorenom prostoru -/
  interes : Bool
  /-- organizator smatra da su potrebne dodatne sigurnosne mjere -/
  mjere : Bool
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
def feat (s : Assembly) : Features := ⟨s.spont, s.org, s.interes, s.mjere⟩

/-- čl. 12 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c12_1 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1") Text.c12_1 []

/-- čl. 13 st. 1 tač. c, a duty with its exceptions čl. 13 st. 2. -/
abbrev n_c13_1_c : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1 tač. c") Text.c13_1_c [(src "čl. 13 st. 2", fun f => decide (f.mjere = true))]

/-- čl. 13 st. 1 tač. b, a duty with its exceptions čl. 13 st. 2. -/
abbrev n_c13_1_b : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1 tač. b") Text.c13_1_b [(src "čl. 13 st. 2", fun f => decide (f.mjere = true))]

/-- čl. 13 st. 1 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c13_1_a : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1 tač. a") Text.c13_1_a []

/-- čl. 13 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c13_2 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 2") Text.c13_2 []

theorem collide_c12_1_c13_1_c : Collide n_c12_1 n_c13_1_c ⟨false, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 13 st. 1 tač. c is strictly narrower than čl. 12 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c12_1_c13_1_c : Settled n_c13_1_c n_c12_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c12_1_c13_1_c : ¬ GenuineConflict n_c12_1 n_c13_1_c :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c12_1_c13_1_c)

theorem collide_c12_1_c13_1_b : Collide n_c12_1 n_c13_1_b ⟨false, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 13 st. 1 tač. b is strictly narrower than čl. 12 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c12_1_c13_1_b : Settled n_c13_1_b n_c12_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c12_1_c13_1_b : ¬ GenuineConflict n_c12_1 n_c13_1_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c12_1_c13_1_b)

theorem collide_c12_1_c13_1_a : Collide n_c12_1 n_c13_1_a ⟨true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 13 st. 1 tač. a is strictly narrower than čl. 12 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c12_1_c13_1_a : Settled n_c13_1_a n_c12_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c12_1_c13_1_a : ¬ GenuineConflict n_c12_1 n_c13_1_a :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c12_1_c13_1_a)

theorem collide_c13_1_a_c13_2 : Collide n_c13_1_a n_c13_2 ⟨true, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 13 st. 1 tač. a only, one under čl. 13 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c13_1_a_c13_2 : GenuineConflictAt n_c13_1_a n_c13_2 ⟨true, false, true, true⟩ :=
  ⟨collide_c13_1_a_c13_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 13 st. 1 tač. c and čl. 13 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c13_1_c_c13_2 : ∀ s, ¬ Collide n_c13_1_c n_c13_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 13 st. 1 tač. b and čl. 13 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c13_1_b_c13_2 : ∀ s, ¬ Collide n_c13_1_b n_c13_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.ZzhMo13
