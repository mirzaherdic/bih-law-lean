import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkMo12

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-mo-12.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Srednjobosanski law on peaceful assembly čl. 11 st. 1 and čl. 12: whether the police are given notice.

* act: Zakon o mirnom okupljanju, Službene novine Srednjobosanskog kantona 10/24; jurisdiction `canton-srednjobosanski`, rank `law`;
  version: Službene novine Srednjobosanskog kantona 10/24, as read in corpus/.
* situation: A peaceful assembly, by whether it is spontaneous, a meeting of an organisation in a closed room, a gathering for an interest without income in a closed room, and whether the organiser finds extra security measures needed.
* measures: .
* feature `spont` (yes/no): spontano okupljanje (čl. 12 st. 1 tač. a: "spontanog mirnog okupljanja").
* feature `org` (yes/no): sastanak ili okupljanje organizacije u zatvorenom prostoru (čl. 12 st. 1 tač. b: "koji se održavaju u zatvorenom prostoru").
* feature `interes` (yes/no): okupljanje radi privrednih, vjerskih i drugih interesa bez prihoda, u zatvorenom prostoru (čl. 12 st. 1 tač. d: "kojem je svrha ostvarivanje").
* feature `pogreb` (yes/no): uobičajena pogrebna povorka (čl. 12 st. 1 tač. c: "uobičajene pogrebne povorke").
* feature `mjere` (yes/no): organizator smatra da su potrebne dodatne sigurnosne mjere (čl. 12 st. 2: "potrebno poduzeti dodatne sigurnosne mjere").
* the search runs once per feature assignment (32, `assignments`), each a threshold grid.
* gap domain: every peaceful assembly (čl. 11 st. 1: "Organizator mirnog okupljanja dostavlja").
* exception read: čl. 12 st. 1 tač. b does not apply where mjere = true (čl. 12 st. 2: "Izuzetno od tačaka"): The paragraph names the items as the rule it is an exception to.
* exception read: čl. 12 st. 1 tač. c does not apply where mjere = true (čl. 12 st. 2: "Izuzetno od tačaka"): The paragraph names the items as the rule it is an exception to.
* reading: The general duty is the rule of every assembly; each item is a narrower case, and the exception names the items it takes back.
* reading: The organiser's own view ('smatra') is taken as a yes/no fact: the grid does not judge whether the view is right.
* reading: St. 2 takes back items b) and c) only; the item on spontaneous assemblies stands apart from it, so a spontaneous assembly stays free of notice also when it is a meeting of another freed kind. The crossing of the two is read so in the leads file.
* reading: St. 2 takes back items b) and c). In this law c) is the funeral procession; the gathering for an interest, which the sister laws print as c), is d). The reference is taken as printed.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkMo12

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o mirnom okupljanju (Službene novine Srednjobosanskog kantona 10/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o mirnom okupljanju",
    gazette := "Službene novine Srednjobosanskog kantona 10/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- spontano okupljanje (čl. 12 st. 1 tač. a: "spontanog mirnog okupljanja") -/
  spont : Bool
  /-- sastanak ili okupljanje organizacije u zatvorenom prostoru (čl. 12 st. 1 tač. b: "koji se održavaju u zatvorenom prostoru") -/
  org : Bool
  /-- okupljanje radi privrednih, vjerskih i drugih interesa bez prihoda, u zatvorenom prostoru (čl. 12 st. 1 tač. d: "kojem je svrha ostvarivanje") -/
  interes : Bool
  /-- uobičajena pogrebna povorka (čl. 12 st. 1 tač. c: "uobičajene pogrebne povorke") -/
  pogreb : Bool
  /-- organizator smatra da su potrebne dodatne sigurnosne mjere (čl. 12 st. 2: "potrebno poduzeti dodatne sigurnosne mjere") -/
  mjere : Bool
  deriving DecidableEq, Repr

/-- spont = false, org = false, interes = false, pogreb = false, mjere = false -/
def a0 : Features := ⟨false, false, false, false, false⟩
/-- spont = false, org = false, interes = false, pogreb = false, mjere = true -/
def a1 : Features := ⟨false, false, false, false, true⟩
/-- spont = false, org = false, interes = false, pogreb = true, mjere = false -/
def a2 : Features := ⟨false, false, false, true, false⟩
/-- spont = false, org = false, interes = false, pogreb = true, mjere = true -/
def a3 : Features := ⟨false, false, false, true, true⟩
/-- spont = false, org = false, interes = true, pogreb = false, mjere = false -/
def a4 : Features := ⟨false, false, true, false, false⟩
/-- spont = false, org = false, interes = true, pogreb = false, mjere = true -/
def a5 : Features := ⟨false, false, true, false, true⟩
/-- spont = false, org = false, interes = true, pogreb = true, mjere = false -/
def a6 : Features := ⟨false, false, true, true, false⟩
/-- spont = false, org = false, interes = true, pogreb = true, mjere = true -/
def a7 : Features := ⟨false, false, true, true, true⟩
/-- spont = false, org = true, interes = false, pogreb = false, mjere = false -/
def a8 : Features := ⟨false, true, false, false, false⟩
/-- spont = false, org = true, interes = false, pogreb = false, mjere = true -/
def a9 : Features := ⟨false, true, false, false, true⟩
/-- spont = false, org = true, interes = false, pogreb = true, mjere = false -/
def a10 : Features := ⟨false, true, false, true, false⟩
/-- spont = false, org = true, interes = false, pogreb = true, mjere = true -/
def a11 : Features := ⟨false, true, false, true, true⟩
/-- spont = false, org = true, interes = true, pogreb = false, mjere = false -/
def a12 : Features := ⟨false, true, true, false, false⟩
/-- spont = false, org = true, interes = true, pogreb = false, mjere = true -/
def a13 : Features := ⟨false, true, true, false, true⟩
/-- spont = false, org = true, interes = true, pogreb = true, mjere = false -/
def a14 : Features := ⟨false, true, true, true, false⟩
/-- spont = false, org = true, interes = true, pogreb = true, mjere = true -/
def a15 : Features := ⟨false, true, true, true, true⟩
/-- spont = true, org = false, interes = false, pogreb = false, mjere = false -/
def a16 : Features := ⟨true, false, false, false, false⟩
/-- spont = true, org = false, interes = false, pogreb = false, mjere = true -/
def a17 : Features := ⟨true, false, false, false, true⟩
/-- spont = true, org = false, interes = false, pogreb = true, mjere = false -/
def a18 : Features := ⟨true, false, false, true, false⟩
/-- spont = true, org = false, interes = false, pogreb = true, mjere = true -/
def a19 : Features := ⟨true, false, false, true, true⟩
/-- spont = true, org = false, interes = true, pogreb = false, mjere = false -/
def a20 : Features := ⟨true, false, true, false, false⟩
/-- spont = true, org = false, interes = true, pogreb = false, mjere = true -/
def a21 : Features := ⟨true, false, true, false, true⟩
/-- spont = true, org = false, interes = true, pogreb = true, mjere = false -/
def a22 : Features := ⟨true, false, true, true, false⟩
/-- spont = true, org = false, interes = true, pogreb = true, mjere = true -/
def a23 : Features := ⟨true, false, true, true, true⟩
/-- spont = true, org = true, interes = false, pogreb = false, mjere = false -/
def a24 : Features := ⟨true, true, false, false, false⟩
/-- spont = true, org = true, interes = false, pogreb = false, mjere = true -/
def a25 : Features := ⟨true, true, false, false, true⟩
/-- spont = true, org = true, interes = false, pogreb = true, mjere = false -/
def a26 : Features := ⟨true, true, false, true, false⟩
/-- spont = true, org = true, interes = false, pogreb = true, mjere = true -/
def a27 : Features := ⟨true, true, false, true, true⟩
/-- spont = true, org = true, interes = true, pogreb = false, mjere = false -/
def a28 : Features := ⟨true, true, true, false, false⟩
/-- spont = true, org = true, interes = true, pogreb = false, mjere = true -/
def a29 : Features := ⟨true, true, true, false, true⟩
/-- spont = true, org = true, interes = true, pogreb = true, mjere = false -/
def a30 : Features := ⟨true, true, true, true, false⟩
/-- spont = true, org = true, interes = true, pogreb = true, mjere = true -/
def a31 : Features := ⟨true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31], fun f => by cases f with | mk x0 x1 x2 x3 x4 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> decide⟩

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

/-- čl. 11 st. 1, its own conditions: "(1) Organizator mirnog okupljanja dostavlja mjesno nadležnoj policijskoj stanici (u daljnjem tekstu: policijska stanica), obavještenje o održavanju mirnog okupljanja (u daljnjem tekstu: obavještenje) najkasnije pet dana prije održavanja mirnog okupljanja." -/
def c11_1 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1", [⟨fun _ => true, .always⟩], Outcome.da⟩
def g11_1 : FRule Features Outcome := c11_1
/-- čl. 12 st. 1 tač. a, its own conditions: "a) radi održavanja spontanog mirnog okupljanja;" -/
def c12_1_a : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. a", [⟨fun f => decide (f.spont = true), .always⟩], Outcome.ne⟩
def g12_1_a : FRule Features Outcome := c12_1_a
/-- čl. 12 st. 1 tač. b, its own conditions: "b) radi održavanja sastanaka, tribina, seminara, okruglih stolova ili okupljanja registrovanih političkih stranaka, sindikalnih i drugih organizacija ili udruženja koji se održavaju u zatvorenom prostoru;" -/
def c12_1_b : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. b", [⟨fun f => decide (f.org = true), .always⟩], Outcome.ne⟩
/-- čl. 12 st. 1 tač. b as the grid takes it, minus its exceptions (čl. 12 st. 2: "Izuzetno od tačaka"). -/
def g12_1_b : FRule Features Outcome := c12_1_b.minus [(fun f => decide (f.mjere = true))]
/-- čl. 12 st. 1 tač. c, its own conditions: "c) uobičajene pogrebne povorke;" -/
def c12_1_c : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. c", [⟨fun f => decide (f.pogreb = true), .always⟩], Outcome.ne⟩
/-- čl. 12 st. 1 tač. c as the grid takes it, minus its exceptions (čl. 12 st. 2: "Izuzetno od tačaka"). -/
def g12_1_c : FRule Features Outcome := c12_1_c.minus [(fun f => decide (f.mjere = true))]
/-- čl. 12 st. 1 tač. d, its own conditions: "d) kojem je svrha ostvarivanje privrednih, vjerskih, kulturnih, tradicionalnih, humanitarnih, sportskih, zabavnih i drugih interesa, a koje nemaju za cilj ostvarivanje prihoda i ako se održavaju u zatvorenom prostoru." -/
def c12_1_d : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. d", [⟨fun f => decide (f.interes = true), .always⟩], Outcome.ne⟩
def g12_1_d : FRule Features Outcome := c12_1_d
/-- čl. 12 st. 2, its own conditions: "(2) Izuzetno od tačaka b) i c) stava (1) ovog člana, organizator mirnog okupljanja obavještava policiju o održavanju mirnog okupljanja kada smatra da je, s obzirom na broj učesnika ili prirodu okupljanja, potrebno poduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." | "(2) Izuzetno od tačaka b) i c) stava (1) ovog člana, organizator mirnog okupljanja obavještava policiju o održavanju mirnog okupljanja kada smatra da je, s obzirom na broj učesnika ili prirodu okupljanja, potrebno poduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." -/
def c12_2 : FRule Features Outcome :=
  ⟨"čl. 12 st. 2", [⟨fun f => decide (f.org = true) && decide (f.mjere = true), .always⟩, ⟨fun f => decide (f.pogreb = true) && decide (f.mjere = true), .always⟩], Outcome.da⟩
def g12_2 : FRule Features Outcome := c12_2

def rules : List (FRule Features Outcome) :=
  [g11_1, g12_1_a, g12_1_b, g12_1_c, g12_1_d, g12_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every peaceful assembly. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 11 st. 1, its own conditions: "(1) Organizator mirnog okupljanja dostavlja mjesno nadležnoj policijskoj stanici (u daljnjem tekstu: policijska stanica), obavještenje o održavanju mirnog okupljanja (u daljnjem tekstu: obavještenje) najkasnije pet dana prije održavanja mirnog okupljanja." -/
def c11_1 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1", [⟨fun _ => true, .always⟩], Outcome.da⟩
def g11_1 : FRule Features Outcome := c11_1
/-- čl. 12 st. 1 tač. a, its own conditions: "a) radi održavanja spontanog mirnog okupljanja;" -/
def c12_1_a : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. a", [⟨fun f => decide (f.spont = true), .always⟩], Outcome.ne⟩
def g12_1_a : FRule Features Outcome := c12_1_a
/-- čl. 12 st. 1 tač. b, its own conditions: "b) radi održavanja sastanaka, tribina, seminara, okruglih stolova ili okupljanja registrovanih političkih stranaka, sindikalnih i drugih organizacija ili udruženja koji se održavaju u zatvorenom prostoru;" -/
def c12_1_b : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. b", [⟨fun f => decide (f.org = true), .always⟩], Outcome.ne⟩
def g12_1_b : FRule Features Outcome := c12_1_b
/-- čl. 12 st. 1 tač. c, its own conditions: "c) uobičajene pogrebne povorke;" -/
def c12_1_c : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. c", [⟨fun f => decide (f.pogreb = true), .always⟩], Outcome.ne⟩
def g12_1_c : FRule Features Outcome := c12_1_c
/-- čl. 12 st. 1 tač. d, its own conditions: "d) kojem je svrha ostvarivanje privrednih, vjerskih, kulturnih, tradicionalnih, humanitarnih, sportskih, zabavnih i drugih interesa, a koje nemaju za cilj ostvarivanje prihoda i ako se održavaju u zatvorenom prostoru." -/
def c12_1_d : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. d", [⟨fun f => decide (f.interes = true), .always⟩], Outcome.ne⟩
def g12_1_d : FRule Features Outcome := c12_1_d
/-- čl. 12 st. 2, its own conditions: "(2) Izuzetno od tačaka b) i c) stava (1) ovog člana, organizator mirnog okupljanja obavještava policiju o održavanju mirnog okupljanja kada smatra da je, s obzirom na broj učesnika ili prirodu okupljanja, potrebno poduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." | "(2) Izuzetno od tačaka b) i c) stava (1) ovog člana, organizator mirnog okupljanja obavještava policiju o održavanju mirnog okupljanja kada smatra da je, s obzirom na broj učesnika ili prirodu okupljanja, potrebno poduzeti dodatne sigurnosne mjere za osiguranje mirnog okupljanja." -/
def c12_2 : FRule Features Outcome :=
  ⟨"čl. 12 st. 2", [⟨fun f => decide (f.org = true) && decide (f.mjere = true), .always⟩, ⟨fun f => decide (f.pogreb = true) && decide (f.mjere = true), .always⟩], Outcome.da⟩
def g12_2 : FRule Features Outcome := c12_2

def rules : List (FRule Features Outcome) :=
  [g11_1, g12_1_a, g12_1_b, g12_1_c, g12_1_d, g12_2]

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
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

/-- Text, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1")] := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

/-- Text, a16: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1")] := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1")] := by decide

/-- Text, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a")] := by decide

/-- Text, a20: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Text, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

/-- Text, a24: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1")] := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a")] := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a")] := by decide

/-- Text, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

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

/-- Text, a16: every value of the domain has an outcome. -/
theorem text_gaps_16 : checkGaps (Text.schedule.at a16) Text.domain = .none := by decide

/-- Text, a17: every value of the domain has an outcome. -/
theorem text_gaps_17 : checkGaps (Text.schedule.at a17) Text.domain = .none := by decide

/-- Text, a18: every value of the domain has an outcome. -/
theorem text_gaps_18 : checkGaps (Text.schedule.at a18) Text.domain = .none := by decide

/-- Text, a19: every value of the domain has an outcome. -/
theorem text_gaps_19 : checkGaps (Text.schedule.at a19) Text.domain = .none := by decide

/-- Text, a20: every value of the domain has an outcome. -/
theorem text_gaps_20 : checkGaps (Text.schedule.at a20) Text.domain = .none := by decide

/-- Text, a21: every value of the domain has an outcome. -/
theorem text_gaps_21 : checkGaps (Text.schedule.at a21) Text.domain = .none := by decide

/-- Text, a22: every value of the domain has an outcome. -/
theorem text_gaps_22 : checkGaps (Text.schedule.at a22) Text.domain = .none := by decide

/-- Text, a23: every value of the domain has an outcome. -/
theorem text_gaps_23 : checkGaps (Text.schedule.at a23) Text.domain = .none := by decide

/-- Text, a24: every value of the domain has an outcome. -/
theorem text_gaps_24 : checkGaps (Text.schedule.at a24) Text.domain = .none := by decide

/-- Text, a25: every value of the domain has an outcome. -/
theorem text_gaps_25 : checkGaps (Text.schedule.at a25) Text.domain = .none := by decide

/-- Text, a26: every value of the domain has an outcome. -/
theorem text_gaps_26 : checkGaps (Text.schedule.at a26) Text.domain = .none := by decide

/-- Text, a27: every value of the domain has an outcome. -/
theorem text_gaps_27 : checkGaps (Text.schedule.at a27) Text.domain = .none := by decide

/-- Text, a28: every value of the domain has an outcome. -/
theorem text_gaps_28 : checkGaps (Text.schedule.at a28) Text.domain = .none := by decide

/-- Text, a29: every value of the domain has an outcome. -/
theorem text_gaps_29 : checkGaps (Text.schedule.at a29) Text.domain = .none := by decide

/-- Text, a30: every value of the domain has an outcome. -/
theorem text_gaps_30 : checkGaps (Text.schedule.at a30) Text.domain = .none := by decide

/-- Text, a31: every value of the domain has an outcome. -/
theorem text_gaps_31 : checkGaps (Text.schedule.at a31) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c11_1 : Text.g11_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_a : Text.g12_1_a.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_a.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_b : Text.g12_1_b.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_b.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_c : Text.g12_1_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_d : Text.g12_1_d.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_d.cond a4) = .found [[]] by decide)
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
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

/-- Noexc, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1")] := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b")] := by decide

/-- Noexc, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. c")] := by decide

/-- Noexc, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

/-- Noexc, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

/-- Noexc, a16: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_16 : checkOverlaps (Noexc.schedule.at a16) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1")] := by decide

/-- Noexc, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_17 : checkOverlaps (Noexc.schedule.at a17) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1")] := by decide

/-- Noexc, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_18 : checkOverlaps (Noexc.schedule.at a18) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Noexc, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_19 : checkOverlaps (Noexc.schedule.at a19) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. c")] := by decide

/-- Noexc, a20: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_20 : checkOverlaps (Noexc.schedule.at a20) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Noexc, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_21 : checkOverlaps (Noexc.schedule.at a21) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Noexc, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_22 : checkOverlaps (Noexc.schedule.at a22) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Noexc, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_23 : checkOverlaps (Noexc.schedule.at a23) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

/-- Noexc, a24: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_24 : checkOverlaps (Noexc.schedule.at a24) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1")] := by decide

/-- Noexc, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_25 : checkOverlaps (Noexc.schedule.at a25) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b")] := by decide

/-- Noexc, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_26 : checkOverlaps (Noexc.schedule.at a26) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1")] := by decide

/-- Noexc, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_27 : checkOverlaps (Noexc.schedule.at a27) =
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

/-- Noexc, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_28 : checkOverlaps (Noexc.schedule.at a28) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Noexc, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_29 : checkOverlaps (Noexc.schedule.at a29) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

/-- Noexc, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_30 : checkOverlaps (Noexc.schedule.at a30) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1")] := by decide

/-- Noexc, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_31 : checkOverlaps (Noexc.schedule.at a31) =
    .found [([], "čl. 11 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. c"),
      ([], "čl. 11 st. 1", "čl. 12 st. 1 tač. d"),
      ([], "čl. 12 st. 1 tač. a", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. a", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. b", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. c", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. c", "čl. 12 st. 2"),
      ([], "čl. 12 st. 1 tač. d", "čl. 11 st. 1"),
      ([], "čl. 12 st. 1 tač. d", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. c"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1 tač. d")] := by decide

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

/-- Noexc, a16: every value of the domain has an outcome. -/
theorem noexc_gaps_16 : checkGaps (Noexc.schedule.at a16) Noexc.domain = .none := by decide

/-- Noexc, a17: every value of the domain has an outcome. -/
theorem noexc_gaps_17 : checkGaps (Noexc.schedule.at a17) Noexc.domain = .none := by decide

/-- Noexc, a18: every value of the domain has an outcome. -/
theorem noexc_gaps_18 : checkGaps (Noexc.schedule.at a18) Noexc.domain = .none := by decide

/-- Noexc, a19: every value of the domain has an outcome. -/
theorem noexc_gaps_19 : checkGaps (Noexc.schedule.at a19) Noexc.domain = .none := by decide

/-- Noexc, a20: every value of the domain has an outcome. -/
theorem noexc_gaps_20 : checkGaps (Noexc.schedule.at a20) Noexc.domain = .none := by decide

/-- Noexc, a21: every value of the domain has an outcome. -/
theorem noexc_gaps_21 : checkGaps (Noexc.schedule.at a21) Noexc.domain = .none := by decide

/-- Noexc, a22: every value of the domain has an outcome. -/
theorem noexc_gaps_22 : checkGaps (Noexc.schedule.at a22) Noexc.domain = .none := by decide

/-- Noexc, a23: every value of the domain has an outcome. -/
theorem noexc_gaps_23 : checkGaps (Noexc.schedule.at a23) Noexc.domain = .none := by decide

/-- Noexc, a24: every value of the domain has an outcome. -/
theorem noexc_gaps_24 : checkGaps (Noexc.schedule.at a24) Noexc.domain = .none := by decide

/-- Noexc, a25: every value of the domain has an outcome. -/
theorem noexc_gaps_25 : checkGaps (Noexc.schedule.at a25) Noexc.domain = .none := by decide

/-- Noexc, a26: every value of the domain has an outcome. -/
theorem noexc_gaps_26 : checkGaps (Noexc.schedule.at a26) Noexc.domain = .none := by decide

/-- Noexc, a27: every value of the domain has an outcome. -/
theorem noexc_gaps_27 : checkGaps (Noexc.schedule.at a27) Noexc.domain = .none := by decide

/-- Noexc, a28: every value of the domain has an outcome. -/
theorem noexc_gaps_28 : checkGaps (Noexc.schedule.at a28) Noexc.domain = .none := by decide

/-- Noexc, a29: every value of the domain has an outcome. -/
theorem noexc_gaps_29 : checkGaps (Noexc.schedule.at a29) Noexc.domain = .none := by decide

/-- Noexc, a30: every value of the domain has an outcome. -/
theorem noexc_gaps_30 : checkGaps (Noexc.schedule.at a30) Noexc.domain = .none := by decide

/-- Noexc, a31: every value of the domain has an outcome. -/
theorem noexc_gaps_31 : checkGaps (Noexc.schedule.at a31) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c11_1 : Noexc.g11_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g11_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_1_a : Noexc.g12_1_a.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_1_a.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_1_b : Noexc.g12_1_b.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_1_b.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_1_c : Noexc.g12_1_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_1_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_1_d : Noexc.g12_1_d.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_1_d.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_2 : Noexc.g12_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_2.cond a3) = .found [[]] by decide)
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
  /-- uobičajena pogrebna povorka -/
  pogreb : Bool
  /-- organizator smatra da su potrebne dodatne sigurnosne mjere -/
  mjere : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Assembly`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Assembly where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Assembly`. -/
def feat (s : Assembly) : Features := ⟨s.spont, s.org, s.interes, s.pogreb, s.mjere⟩

/-- čl. 11 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c11_1 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 1") Text.c11_1 []

/-- čl. 12 st. 1 tač. c, a duty with its exceptions čl. 12 st. 2. -/
abbrev n_c12_1_c : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 tač. c") Text.c12_1_c [(src "čl. 12 st. 2", fun f => decide (f.mjere = true))]

/-- čl. 12 st. 1 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c12_1_d : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 tač. d") Text.c12_1_d []

/-- čl. 12 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c12_2 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 2") Text.c12_2 []

/-- čl. 12 st. 1 tač. b, a duty with its exceptions čl. 12 st. 2. -/
abbrev n_c12_1_b : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 tač. b") Text.c12_1_b [(src "čl. 12 st. 2", fun f => decide (f.mjere = true))]

/-- čl. 12 st. 1 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c12_1_a : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 tač. a") Text.c12_1_a []

theorem collide_c11_1_c12_1_c : Collide n_c11_1 n_c12_1_c ⟨false, false, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 12 st. 1 tač. c is strictly narrower than čl. 11 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c11_1_c12_1_c : Settled n_c12_1_c n_c11_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c11_1_c12_1_c : ¬ GenuineConflict n_c11_1 n_c12_1_c :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c11_1_c12_1_c)

theorem collide_c11_1_c12_1_d : Collide n_c11_1 n_c12_1_d ⟨false, false, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 12 st. 1 tač. d is strictly narrower than čl. 11 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c11_1_c12_1_d : Settled n_c12_1_d n_c11_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c11_1_c12_1_d : ¬ GenuineConflict n_c11_1 n_c12_1_d :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c11_1_c12_1_d)

theorem collide_c12_1_d_c12_2 : Collide n_c12_1_d n_c12_2 ⟨false, false, true, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 st. 1 tač. d only, one under čl. 12 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c12_1_d_c12_2 : GenuineConflictAt n_c12_1_d n_c12_2 ⟨false, false, true, true, true⟩ :=
  ⟨collide_c12_1_d_c12_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c11_1_c12_1_b : Collide n_c11_1 n_c12_1_b ⟨false, true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 12 st. 1 tač. b is strictly narrower than čl. 11 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c11_1_c12_1_b : Settled n_c12_1_b n_c11_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c11_1_c12_1_b : ¬ GenuineConflict n_c11_1 n_c12_1_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c11_1_c12_1_b)

theorem collide_c11_1_c12_1_a : Collide n_c11_1 n_c12_1_a ⟨true, false, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 12 st. 1 tač. a is strictly narrower than čl. 11 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c11_1_c12_1_a : Settled n_c12_1_a n_c11_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c11_1_c12_1_a : ¬ GenuineConflict n_c11_1 n_c12_1_a :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c11_1_c12_1_a)

theorem collide_c12_1_a_c12_2 : Collide n_c12_1_a n_c12_2 ⟨true, false, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 st. 1 tač. a only, one under čl. 12 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c12_1_a_c12_2 : GenuineConflictAt n_c12_1_a n_c12_2 ⟨true, false, false, true, true⟩ :=
  ⟨collide_c12_1_a_c12_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 12 st. 1 tač. c and čl. 12 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c12_1_c_c12_2 : ∀ s, ¬ Collide n_c12_1_c n_c12_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 12 st. 1 tač. b and čl. 12 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c12_1_b_c12_2 : ∀ s, ¬ Collide n_c12_1_b n_c12_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.SbkMo12
