import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Uredba4

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-uredba-4.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 decree on admission to public-sector employment čl. 4 st. 2–3, čl. 5 tač. b, d, čl. 16: whether a public notice is needed, by the length of the fixed term.

* act: Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji, Narodne novine Hercegbosanske županije 4/23; jurisdiction `canton-10`, rank `bylaw`;
  version: the text as published (4/23); no amendment found (MH-974).
* situation: A fixed-term employment with an employer of čl. 1 st. 1, by its length in months (with the expired contract, where one is extended), whether an earlier fixed-term contract for the post has expired while the need remains, whether that contract followed a public notice, whether the person is a trainee, whether it is the only one for the post in the calendar year, and whether a disaster or epidemic is declared.
* measures: ukupno trajanje radnog odnosa na određeno vrijeme (mjesec; čl. 5 tač. b: "b) prijema u radni odnos na određeno vrijeme najdulje do šest (6) mjeseci, jednokratno u tijeku jedne kalendarske godine za konkretno radno mjesto,").
* feature `expired` (yes/no): istekao je ugovor o radu na određeno vrijeme, a potreba za istim radnim mjestom postoji (čl. 4 st. 2: "kada dolazi do isteka ugovora o radu na određeno vrijeme").
* feature `noticed` (yes/no): ugovor koji je istekao zaključen je nakon javnog oglasa (čl. 4 st. 3: "nakon provođenja javnog oglasa").
* feature `trainee` (yes/no): prima se vježbenik (čl. 16: "u slučajevima prijema vježbenika").
* feature `once` (yes/no): jednokratni prijem u kalendarskoj godini za radno mjesto (čl. 5 tač. b: "jednokratno u tijeku jedne kalendarske godine za konkretno radno mjesto").
* feature `disaster` (yes/no): proglašeno je stanje nesreće ili epidemije (čl. 5 tač. d: "za vrijeme proglašenog stanja prirodne ili druge nesreće ili epidemije zarazne bolesti u Županiji").
* the search runs once per feature assignment (32, `assignments`), each a threshold grid.
* no gap search: every other admission falls under the general rule of čl. 4 st. 1, so a gap search over these special rules would list only the cases st. 1 governs.
* reading: The length in months. In čl. 4 st. 3 it is the expired and the extended contract together ('ukupno trajanje ugovora koji je istekao i produženog ugovora'), in čl. 5 tač. d the total for the post; in tač. b the one contract. 'najdulje do' and 'ne može biti duže od' are inclusive.
* reading: The outcome is whether a (new) public notice must come first: the duty to hold one and the permission or rule to employ without one clash (Outcomes.exact).
* reading: Čl. 5 is an express exception to čl. 4 ('Iznimno od odredbe članka 4.'), so a raw collision of čl. 4 st. 2 with tač. b or d is settled by the act's own words, whatever the grid's verdict; the words do not name čl. 16.
* not modelled (unsupported): čl. 4 st. 1, "vrši se na temelju provedene procedure obveznog javnog oglašavanja za prijem u radni odnos": the general rule for every admission; čl. 5 is its express exception, so it would collide only with rules that name it.
* not modelled (unsupported): čl. 5 tač. a, "otkaza s ponudom izmijenjenog ugovora o radu za radno mjesto koje podrazumijeva iste uvjete glede stručne spreme i radnog iskustva": a comparison of two posts' conditions, no length; read by hand.
* not modelled (unsupported): čl. 5 tač. c, "prijema u radni odnos na određeno vrijeme po programima zapošljavanja javnih službi za upošljavanje": no length of its own; it meets čl. 16 as tač. b does and was read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Uredba4

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji (Narodne novine Hercegbosanske županije 4/23). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw, act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 4/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- istekao je ugovor o radu na određeno vrijeme, a potreba za istim radnim mjestom postoji (čl. 4 st. 2: "kada dolazi do isteka ugovora o radu na određeno vrijeme") -/
  expired : Bool
  /-- ugovor koji je istekao zaključen je nakon javnog oglasa (čl. 4 st. 3: "nakon provođenja javnog oglasa") -/
  noticed : Bool
  /-- prima se vježbenik (čl. 16: "u slučajevima prijema vježbenika") -/
  trainee : Bool
  /-- jednokratni prijem u kalendarskoj godini za radno mjesto (čl. 5 tač. b: "jednokratno u tijeku jedne kalendarske godine za konkretno radno mjesto") -/
  once : Bool
  /-- proglašeno je stanje nesreće ili epidemije (čl. 5 tač. d: "za vrijeme proglašenog stanja prirodne ili druge nesreće ili epidemije zarazne bolesti u Županiji") -/
  disaster : Bool
  deriving DecidableEq, Repr

/-- expired = false, noticed = false, trainee = false, once = false, disaster = false -/
def a0 : Features := ⟨false, false, false, false, false⟩
/-- expired = false, noticed = false, trainee = false, once = false, disaster = true -/
def a1 : Features := ⟨false, false, false, false, true⟩
/-- expired = false, noticed = false, trainee = false, once = true, disaster = false -/
def a2 : Features := ⟨false, false, false, true, false⟩
/-- expired = false, noticed = false, trainee = false, once = true, disaster = true -/
def a3 : Features := ⟨false, false, false, true, true⟩
/-- expired = false, noticed = false, trainee = true, once = false, disaster = false -/
def a4 : Features := ⟨false, false, true, false, false⟩
/-- expired = false, noticed = false, trainee = true, once = false, disaster = true -/
def a5 : Features := ⟨false, false, true, false, true⟩
/-- expired = false, noticed = false, trainee = true, once = true, disaster = false -/
def a6 : Features := ⟨false, false, true, true, false⟩
/-- expired = false, noticed = false, trainee = true, once = true, disaster = true -/
def a7 : Features := ⟨false, false, true, true, true⟩
/-- expired = false, noticed = true, trainee = false, once = false, disaster = false -/
def a8 : Features := ⟨false, true, false, false, false⟩
/-- expired = false, noticed = true, trainee = false, once = false, disaster = true -/
def a9 : Features := ⟨false, true, false, false, true⟩
/-- expired = false, noticed = true, trainee = false, once = true, disaster = false -/
def a10 : Features := ⟨false, true, false, true, false⟩
/-- expired = false, noticed = true, trainee = false, once = true, disaster = true -/
def a11 : Features := ⟨false, true, false, true, true⟩
/-- expired = false, noticed = true, trainee = true, once = false, disaster = false -/
def a12 : Features := ⟨false, true, true, false, false⟩
/-- expired = false, noticed = true, trainee = true, once = false, disaster = true -/
def a13 : Features := ⟨false, true, true, false, true⟩
/-- expired = false, noticed = true, trainee = true, once = true, disaster = false -/
def a14 : Features := ⟨false, true, true, true, false⟩
/-- expired = false, noticed = true, trainee = true, once = true, disaster = true -/
def a15 : Features := ⟨false, true, true, true, true⟩
/-- expired = true, noticed = false, trainee = false, once = false, disaster = false -/
def a16 : Features := ⟨true, false, false, false, false⟩
/-- expired = true, noticed = false, trainee = false, once = false, disaster = true -/
def a17 : Features := ⟨true, false, false, false, true⟩
/-- expired = true, noticed = false, trainee = false, once = true, disaster = false -/
def a18 : Features := ⟨true, false, false, true, false⟩
/-- expired = true, noticed = false, trainee = false, once = true, disaster = true -/
def a19 : Features := ⟨true, false, false, true, true⟩
/-- expired = true, noticed = false, trainee = true, once = false, disaster = false -/
def a20 : Features := ⟨true, false, true, false, false⟩
/-- expired = true, noticed = false, trainee = true, once = false, disaster = true -/
def a21 : Features := ⟨true, false, true, false, true⟩
/-- expired = true, noticed = false, trainee = true, once = true, disaster = false -/
def a22 : Features := ⟨true, false, true, true, false⟩
/-- expired = true, noticed = false, trainee = true, once = true, disaster = true -/
def a23 : Features := ⟨true, false, true, true, true⟩
/-- expired = true, noticed = true, trainee = false, once = false, disaster = false -/
def a24 : Features := ⟨true, true, false, false, false⟩
/-- expired = true, noticed = true, trainee = false, once = false, disaster = true -/
def a25 : Features := ⟨true, true, false, false, true⟩
/-- expired = true, noticed = true, trainee = false, once = true, disaster = false -/
def a26 : Features := ⟨true, true, false, true, false⟩
/-- expired = true, noticed = true, trainee = false, once = true, disaster = true -/
def a27 : Features := ⟨true, true, false, true, true⟩
/-- expired = true, noticed = true, trainee = true, once = false, disaster = false -/
def a28 : Features := ⟨true, true, true, false, false⟩
/-- expired = true, noticed = true, trainee = true, once = false, disaster = true -/
def a29 : Features := ⟨true, true, true, false, true⟩
/-- expired = true, noticed = true, trainee = true, once = true, disaster = false -/
def a30 : Features := ⟨true, true, true, true, false⟩
/-- expired = true, noticed = true, trainee = true, once = true, disaster = true -/
def a31 : Features := ⟨true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31], fun f => by cases f with | mk x0 x1 x2 x3 x4 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> decide⟩

/-- whether the employment follows a (new) public notice. -/
inductive Outcome where
  /-- provesti postupak javnog oglašavanja -/
  | oglas
  /-- bez provedene procedure obveznog javnog oglašavanja -/
  | bezOglasa
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "ukupno trajanje radnog odnosa na određeno vrijeme", unit := "mjesec" }]

/-- čl. 4 st. 2, its own conditions: "Poslodavac je dužan provesti postupak javnog oglašavanja za prijem u radni odnos i u slučajevima kada dolazi do isteka ugovora o radu na određeno vrijeme" -/
def c4_2 : FRule Features Outcome :=
  ⟨"čl. 4 st. 2", [⟨fun f => decide (f.expired = true), .always⟩], Outcome.oglas⟩
def g4_2 : FRule Features Outcome := c4_2
/-- čl. 4 st. 3, its own conditions: "U slučaju isteka ugovora o radu na određeno vrijeme nakon provođenja javnog oglasa, ako kod poslodavca još uvijek postoji potreba za upošljavanje na isto radno mjesto, ugovor se može produžiti bez provođenja ponovnog javnog oglasa, s tim da ukupno trajanje ugovora koji je istekao i produženog ugovora ne može biti duže od dvanaest mjeseci." -/
def c4_3 : FRule Features Outcome :=
  ⟨"čl. 4 st. 3", [⟨fun f => decide (f.expired = true) && decide (f.noticed = true), (.atom (.cmp 0 .le 12 "mjesec"))⟩], Outcome.bezOglasa⟩
def g4_3 : FRule Features Outcome := c4_3
/-- čl. 5 tač. b, its own conditions: "b) prijema u radni odnos na određeno vrijeme najdulje do šest (6) mjeseci, jednokratno u tijeku jedne kalendarske godine za konkretno radno mjesto," -/
def c5_b : FRule Features Outcome :=
  ⟨"čl. 5 tač. b", [⟨fun f => decide (f.once = true), (.atom (.cmp 0 .le 6 "mjesec"))⟩], Outcome.bezOglasa⟩
def g5_b : FRule Features Outcome := c5_b
/-- čl. 5 tač. d, its own conditions: "d) prijem u radni odnos na određeno vrijeme najdalje do dvanaest (12) mjeseci ukupno za konkretno radno mjesto, za vrijeme proglašenog stanja prirodne ili druge nesreće ili epidemije zarazne bolesti u Županiji" -/
def c5_d : FRule Features Outcome :=
  ⟨"čl. 5 tač. d", [⟨fun f => decide (f.disaster = true), (.atom (.cmp 0 .le 12 "mjesec"))⟩], Outcome.bezOglasa⟩
def g5_d : FRule Features Outcome := c5_d
/-- čl. 16, its own conditions: "Postupak prijema u radni odnos propisan ovom uredbom, podrazumijeva i provođenje procedure obveznog javnog oglašavanja i u slučajevima prijema vježbenika." -/
def c16 : FRule Features Outcome :=
  ⟨"čl. 16", [⟨fun f => decide (f.trainee = true), .always⟩], Outcome.oglas⟩
def g16 : FRule Features Outcome := c16

def rules : List (FRule Features Outcome) :=
  [g4_2, g4_3, g5_b, g5_d, g16]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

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

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([0], "čl. 5 tač. d", "čl. 16"),
      ([0], "čl. 16", "čl. 5 tač. d")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([0], "čl. 5 tač. b", "čl. 16"),
      ([0], "čl. 16", "čl. 5 tač. b")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([0], "čl. 5 tač. b", "čl. 16"),
      ([0], "čl. 5 tač. d", "čl. 16"),
      ([0], "čl. 16", "čl. 5 tač. b"),
      ([0], "čl. 16", "čl. 5 tač. d"),
      ([7], "čl. 5 tač. d", "čl. 16"),
      ([7], "čl. 16", "čl. 5 tač. d")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([0], "čl. 5 tač. d", "čl. 16"),
      ([0], "čl. 16", "čl. 5 tač. d")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([0], "čl. 5 tač. b", "čl. 16"),
      ([0], "čl. 16", "čl. 5 tač. b")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([0], "čl. 5 tač. b", "čl. 16"),
      ([0], "čl. 5 tač. d", "čl. 16"),
      ([0], "čl. 16", "čl. 5 tač. b"),
      ([0], "čl. 16", "čl. 5 tač. d"),
      ([7], "čl. 5 tač. d", "čl. 16"),
      ([7], "čl. 16", "čl. 5 tač. d")] := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([0], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([0], "čl. 5 tač. d", "čl. 4 st. 2")] := by decide

/-- Text, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) =
    .found [([0], "čl. 4 st. 2", "čl. 5 tač. b"),
      ([0], "čl. 5 tač. b", "čl. 4 st. 2")] := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([0], "čl. 4 st. 2", "čl. 5 tač. b"),
      ([0], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([0], "čl. 5 tač. b", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. d", "čl. 4 st. 2"),
      ([7], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([7], "čl. 5 tač. d", "čl. 4 st. 2")] := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([0], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([0], "čl. 5 tač. d", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. d", "čl. 16"),
      ([0], "čl. 16", "čl. 5 tač. d")] := by decide

/-- Text, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) =
    .found [([0], "čl. 4 st. 2", "čl. 5 tač. b"),
      ([0], "čl. 5 tač. b", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. b", "čl. 16"),
      ([0], "čl. 16", "čl. 5 tač. b")] := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([0], "čl. 4 st. 2", "čl. 5 tač. b"),
      ([0], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([0], "čl. 5 tač. b", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. b", "čl. 16"),
      ([0], "čl. 5 tač. d", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. d", "čl. 16"),
      ([0], "čl. 16", "čl. 5 tač. b"),
      ([0], "čl. 16", "čl. 5 tač. d"),
      ([7], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([7], "čl. 5 tač. d", "čl. 4 st. 2"),
      ([7], "čl. 5 tač. d", "čl. 16"),
      ([7], "čl. 16", "čl. 5 tač. d")] := by decide

/-- Text, a24: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) =
    .found [([0], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([0], "čl. 4 st. 3", "čl. 4 st. 2")] := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([0], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([0], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([0], "čl. 4 st. 3", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. d", "čl. 4 st. 2")] := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([0], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([0], "čl. 4 st. 2", "čl. 5 tač. b"),
      ([0], "čl. 4 st. 3", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. b", "čl. 4 st. 2"),
      ([7], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([7], "čl. 4 st. 3", "čl. 4 st. 2")] := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([0], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([0], "čl. 4 st. 2", "čl. 5 tač. b"),
      ([0], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([0], "čl. 4 st. 3", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. b", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. d", "čl. 4 st. 2"),
      ([7], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([7], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([7], "čl. 4 st. 3", "čl. 4 st. 2"),
      ([7], "čl. 5 tač. d", "čl. 4 st. 2")] := by decide

/-- Text, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) =
    .found [([0], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([0], "čl. 4 st. 3", "čl. 4 st. 2"),
      ([0], "čl. 4 st. 3", "čl. 16"),
      ([0], "čl. 16", "čl. 4 st. 3")] := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([0], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([0], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([0], "čl. 4 st. 3", "čl. 4 st. 2"),
      ([0], "čl. 4 st. 3", "čl. 16"),
      ([0], "čl. 5 tač. d", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. d", "čl. 16"),
      ([0], "čl. 16", "čl. 4 st. 3"),
      ([0], "čl. 16", "čl. 5 tač. d")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([0], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([0], "čl. 4 st. 2", "čl. 5 tač. b"),
      ([0], "čl. 4 st. 3", "čl. 4 st. 2"),
      ([0], "čl. 4 st. 3", "čl. 16"),
      ([0], "čl. 5 tač. b", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. b", "čl. 16"),
      ([0], "čl. 16", "čl. 4 st. 3"),
      ([0], "čl. 16", "čl. 5 tač. b"),
      ([7], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([7], "čl. 4 st. 3", "čl. 4 st. 2"),
      ([7], "čl. 4 st. 3", "čl. 16"),
      ([7], "čl. 16", "čl. 4 st. 3")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([0], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([0], "čl. 4 st. 2", "čl. 5 tač. b"),
      ([0], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([0], "čl. 4 st. 3", "čl. 4 st. 2"),
      ([0], "čl. 4 st. 3", "čl. 16"),
      ([0], "čl. 5 tač. b", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. b", "čl. 16"),
      ([0], "čl. 5 tač. d", "čl. 4 st. 2"),
      ([0], "čl. 5 tač. d", "čl. 16"),
      ([0], "čl. 16", "čl. 4 st. 3"),
      ([0], "čl. 16", "čl. 5 tač. b"),
      ([0], "čl. 16", "čl. 5 tač. d"),
      ([7], "čl. 4 st. 2", "čl. 4 st. 3"),
      ([7], "čl. 4 st. 2", "čl. 5 tač. d"),
      ([7], "čl. 4 st. 3", "čl. 4 st. 2"),
      ([7], "čl. 4 st. 3", "čl. 16"),
      ([7], "čl. 5 tač. d", "čl. 4 st. 2"),
      ([7], "čl. 5 tač. d", "čl. 16"),
      ([7], "čl. 16", "čl. 4 st. 3"),
      ([7], "čl. 16", "čl. 5 tač. d")] := by decide

theorem text_reach_c4_2 : Text.g4_2.Holds a16 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_2.cond a16) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c4_3 : Text.g4_3.Holds a24 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_3.cond a24) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c5_b : Text.g5_b.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_b.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c5_d : Text.g5_d.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_d.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c16 : Text.g16.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A fixed-term employment with an employer of čl. 1 st. 1, by its length in months (with the expired contract, where one is extended), whether an earlier fixed-term contract for the post has expired while the need remains, whether that contract followed a public notice, whether the person is a trainee, whether it is the only one for the post in the calendar year, and whether a disaster or epidemic is declared. -/
structure FixedTermAdmission where
  /-- istekao je ugovor o radu na određeno vrijeme, a potreba za istim radnim mjestom postoji -/
  expired : Bool
  /-- ugovor koji je istekao zaključen je nakon javnog oglasa -/
  noticed : Bool
  /-- prima se vježbenik -/
  trainee : Bool
  /-- jednokratni prijem u kalendarskoj godini za radno mjesto -/
  once : Bool
  /-- proglašeno je stanje nesreće ili epidemije -/
  disaster : Bool
  /-- ukupno trajanje radnog odnosa na određeno vrijeme, in mjesec -/
  months : Nat
  deriving DecidableEq, Repr

/-- The measures of a `FixedTermAdmission`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading FixedTermAdmission where
  measures := Text.measures
  read s _ := s.months
  build x := ⟨false, false, false, false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `FixedTermAdmission`. -/
def feat (s : FixedTermAdmission) : Features := ⟨s.expired, s.noticed, s.trainee, s.once, s.disaster⟩

/-- čl. 5 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c5_d : Norm FixedTermAdmission Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5 tač. d") Text.c5_d []

/-- čl. 16, a duty with no exception written elsewhere. -/
abbrev n_c16 : Norm FixedTermAdmission Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16") Text.c16 []

/-- čl. 5 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c5_b : Norm FixedTermAdmission Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5 tač. b") Text.c5_b []

/-- čl. 4 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c4_2 : Norm FixedTermAdmission Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 4 st. 2") Text.c4_2 []

/-- čl. 4 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c4_3 : Norm FixedTermAdmission Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 4 st. 3") Text.c4_3 []

theorem collide_c5_d_c16 : Collide n_c5_d n_c16 ⟨false, false, true, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 tač. d only, one under čl. 16 only): no
priority rule settles the collision. -/
theorem genuine_c5_d_c16 : GenuineConflictAt n_c5_d n_c16 ⟨false, false, true, false, true, 0⟩ :=
  ⟨collide_c5_d_c16, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, false, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c5_b_c16 : Collide n_c5_b n_c16 ⟨false, false, true, true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 tač. b only, one under čl. 16 only): no
priority rule settles the collision. -/
theorem genuine_c5_b_c16 : GenuineConflictAt n_c5_b n_c16 ⟨false, false, true, true, false, 0⟩ :=
  ⟨collide_c5_b_c16, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c4_2_c5_d : Collide n_c4_2 n_c5_d ⟨true, false, false, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 4 st. 2 only, one under čl. 5 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c4_2_c5_d : GenuineConflictAt n_c4_2 n_c5_d ⟨true, false, false, false, true, 0⟩ :=
  ⟨collide_c4_2_c5_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c4_2_c5_b : Collide n_c4_2 n_c5_b ⟨true, false, false, true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 4 st. 2 only, one under čl. 5 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c4_2_c5_b : GenuineConflictAt n_c4_2 n_c5_b ⟨true, false, false, true, false, 0⟩ :=
  ⟨collide_c4_2_c5_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c4_2_c4_3 : Collide n_c4_2 n_c4_3 ⟨true, true, false, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 4 st. 3 is strictly narrower than čl. 4 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c4_2_c4_3 : Settled n_c4_3 n_c4_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c4_2_c4_3 : ¬ GenuineConflict n_c4_2 n_c4_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c4_2_c4_3)

theorem collide_c4_3_c16 : Collide n_c4_3 n_c16 ⟨true, true, true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 4 st. 3 only, one under čl. 16 only): no
priority rule settles the collision. -/
theorem genuine_c4_3_c16 : GenuineConflictAt n_c4_3 n_c16 ⟨true, true, true, false, false, 0⟩ :=
  ⟨collide_c4_3_c16, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, true, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.K10Uredba4
