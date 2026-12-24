import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZospi26

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zospi-26.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o slobodi pristupa informacijama čl. 26 st. 2, 5 and 6: the form in which an institution disposes of a request.

* act: Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine, Službeni glasnik BiH 61/23; jurisdiction `state`, rank `law`;
  version: 61/23 (never amended).
* situation: A request for access to information before an institution of BiH, by whether the same information was already received within 90 days, whether it is a request in the sense of čl. 23, whether the institution holds the information and can find who does, whether it seeks information in the sense of čl. 5, and whether it abuses the right.
* measures: .
* feature `sameWithin90` (yes/no): korisnik je istu informaciju već dobio, a nije protekao rok od 90 dana (čl. 26 st. 2 tač. a: "kad obavještava korisnika da je istu informaciju već dobio, a nije protekao rok od 90 dana računajući od dana podnošenja prethodnog zahtjeva").
* feature `notRequest` (yes/no): podnesak se ne smatra zahtjevom u smislu člana 23 (čl. 26 st. 2 tač. e: "kad obavještava podnosioca zahtjeva da se podnesak ne smatra zahtjevom u smislu člana 23. ovog zakona").
* feature `notHeld` (yes/no): institucija ne posjeduje informaciju i ne može utvrditi koja je posjeduje (čl. 26 st. 5: "ako ne posjeduje informaciju i ne može uz razumno uloženi trud utvrditi koja institucija BiH posjeduje informaciju").
* feature `notInformation` (yes/no): traži se informacija koja se ne smatra informacijom u smislu člana 5 (čl. 26 st. 6 tač. c: "se traži informacija koja se ne smatra informacijom u smislu člana 5. stav (1) tačka c) ovog zakona").
* feature `abuse` (yes/no): očito zloupotrebljava pravo na pristup informacijama (čl. 26 st. 6 tač. d: "očito zloupotrebljava pravo na pristup informacijama").
* the search runs once per feature assignment (32, `assignments`), each a threshold grid.
* no gap search: the cases of čl. 26 st. 2, 5 and 6 are not the act's whole list: a request met in full is granted by a decision under st. 4 and čl. 25 st. 1, which decides every other request; the gap was read by hand (documentation/leads/mh-1278-freedom-of-information.md).
* reading: One request is disposed of in one form: 'ne donosi rješenje' excludes 'rješenjem', and a conclusion (zaključak) that rejects is not a decision (rješenje) that refuses (Outcomes.exact).
* reading: The act says nowhere which paragraph or item comes first when a request meets two of them, so every pair of facts is admitted; whether two facts can really meet is read by hand for each raw collision (documentation/leads/mh-1278-freedom-of-information.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZospi26

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (Službeni glasnik BiH 61/23). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- korisnik je istu informaciju već dobio, a nije protekao rok od 90 dana (čl. 26 st. 2 tač. a: "kad obavještava korisnika da je istu informaciju već dobio, a nije protekao rok od 90 dana računajući od dana podnošenja prethodnog zahtjeva") -/
  sameWithin90 : Bool
  /-- podnesak se ne smatra zahtjevom u smislu člana 23 (čl. 26 st. 2 tač. e: "kad obavještava podnosioca zahtjeva da se podnesak ne smatra zahtjevom u smislu člana 23. ovog zakona") -/
  notRequest : Bool
  /-- institucija ne posjeduje informaciju i ne može utvrditi koja je posjeduje (čl. 26 st. 5: "ako ne posjeduje informaciju i ne može uz razumno uloženi trud utvrditi koja institucija BiH posjeduje informaciju") -/
  notHeld : Bool
  /-- traži se informacija koja se ne smatra informacijom u smislu člana 5 (čl. 26 st. 6 tač. c: "se traži informacija koja se ne smatra informacijom u smislu člana 5. stav (1) tačka c) ovog zakona") -/
  notInformation : Bool
  /-- očito zloupotrebljava pravo na pristup informacijama (čl. 26 st. 6 tač. d: "očito zloupotrebljava pravo na pristup informacijama") -/
  abuse : Bool
  deriving DecidableEq, Repr

/-- sameWithin90 = false, notRequest = false, notHeld = false, notInformation = false, abuse = false -/
def a0 : Features := ⟨false, false, false, false, false⟩
/-- sameWithin90 = false, notRequest = false, notHeld = false, notInformation = false, abuse = true -/
def a1 : Features := ⟨false, false, false, false, true⟩
/-- sameWithin90 = false, notRequest = false, notHeld = false, notInformation = true, abuse = false -/
def a2 : Features := ⟨false, false, false, true, false⟩
/-- sameWithin90 = false, notRequest = false, notHeld = false, notInformation = true, abuse = true -/
def a3 : Features := ⟨false, false, false, true, true⟩
/-- sameWithin90 = false, notRequest = false, notHeld = true, notInformation = false, abuse = false -/
def a4 : Features := ⟨false, false, true, false, false⟩
/-- sameWithin90 = false, notRequest = false, notHeld = true, notInformation = false, abuse = true -/
def a5 : Features := ⟨false, false, true, false, true⟩
/-- sameWithin90 = false, notRequest = false, notHeld = true, notInformation = true, abuse = false -/
def a6 : Features := ⟨false, false, true, true, false⟩
/-- sameWithin90 = false, notRequest = false, notHeld = true, notInformation = true, abuse = true -/
def a7 : Features := ⟨false, false, true, true, true⟩
/-- sameWithin90 = false, notRequest = true, notHeld = false, notInformation = false, abuse = false -/
def a8 : Features := ⟨false, true, false, false, false⟩
/-- sameWithin90 = false, notRequest = true, notHeld = false, notInformation = false, abuse = true -/
def a9 : Features := ⟨false, true, false, false, true⟩
/-- sameWithin90 = false, notRequest = true, notHeld = false, notInformation = true, abuse = false -/
def a10 : Features := ⟨false, true, false, true, false⟩
/-- sameWithin90 = false, notRequest = true, notHeld = false, notInformation = true, abuse = true -/
def a11 : Features := ⟨false, true, false, true, true⟩
/-- sameWithin90 = false, notRequest = true, notHeld = true, notInformation = false, abuse = false -/
def a12 : Features := ⟨false, true, true, false, false⟩
/-- sameWithin90 = false, notRequest = true, notHeld = true, notInformation = false, abuse = true -/
def a13 : Features := ⟨false, true, true, false, true⟩
/-- sameWithin90 = false, notRequest = true, notHeld = true, notInformation = true, abuse = false -/
def a14 : Features := ⟨false, true, true, true, false⟩
/-- sameWithin90 = false, notRequest = true, notHeld = true, notInformation = true, abuse = true -/
def a15 : Features := ⟨false, true, true, true, true⟩
/-- sameWithin90 = true, notRequest = false, notHeld = false, notInformation = false, abuse = false -/
def a16 : Features := ⟨true, false, false, false, false⟩
/-- sameWithin90 = true, notRequest = false, notHeld = false, notInformation = false, abuse = true -/
def a17 : Features := ⟨true, false, false, false, true⟩
/-- sameWithin90 = true, notRequest = false, notHeld = false, notInformation = true, abuse = false -/
def a18 : Features := ⟨true, false, false, true, false⟩
/-- sameWithin90 = true, notRequest = false, notHeld = false, notInformation = true, abuse = true -/
def a19 : Features := ⟨true, false, false, true, true⟩
/-- sameWithin90 = true, notRequest = false, notHeld = true, notInformation = false, abuse = false -/
def a20 : Features := ⟨true, false, true, false, false⟩
/-- sameWithin90 = true, notRequest = false, notHeld = true, notInformation = false, abuse = true -/
def a21 : Features := ⟨true, false, true, false, true⟩
/-- sameWithin90 = true, notRequest = false, notHeld = true, notInformation = true, abuse = false -/
def a22 : Features := ⟨true, false, true, true, false⟩
/-- sameWithin90 = true, notRequest = false, notHeld = true, notInformation = true, abuse = true -/
def a23 : Features := ⟨true, false, true, true, true⟩
/-- sameWithin90 = true, notRequest = true, notHeld = false, notInformation = false, abuse = false -/
def a24 : Features := ⟨true, true, false, false, false⟩
/-- sameWithin90 = true, notRequest = true, notHeld = false, notInformation = false, abuse = true -/
def a25 : Features := ⟨true, true, false, false, true⟩
/-- sameWithin90 = true, notRequest = true, notHeld = false, notInformation = true, abuse = false -/
def a26 : Features := ⟨true, true, false, true, false⟩
/-- sameWithin90 = true, notRequest = true, notHeld = false, notInformation = true, abuse = true -/
def a27 : Features := ⟨true, true, false, true, true⟩
/-- sameWithin90 = true, notRequest = true, notHeld = true, notInformation = false, abuse = false -/
def a28 : Features := ⟨true, true, true, false, false⟩
/-- sameWithin90 = true, notRequest = true, notHeld = true, notInformation = false, abuse = true -/
def a29 : Features := ⟨true, true, true, false, true⟩
/-- sameWithin90 = true, notRequest = true, notHeld = true, notInformation = true, abuse = false -/
def a30 : Features := ⟨true, true, true, true, false⟩
/-- sameWithin90 = true, notRequest = true, notHeld = true, notInformation = true, abuse = true -/
def a31 : Features := ⟨true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31], fun f => by cases f with | mk x0 x1 x2 x3 x4 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> decide⟩

/-- the form in which the request is disposed of. -/
inductive Outcome where
  /-- ne donosi rješenje -/
  | noDecision
  /-- zaključkom -/
  | conclusion
  /-- rješenjem -/
  | decision
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 26 st. 2 tač. a, its own conditions: "kad obavještava korisnika da je istu informaciju već dobio, a nije protekao rok od 90 dana računajući od dana podnošenja prethodnog zahtjeva" -/
def c26_2_a : FRule Features Outcome :=
  ⟨"čl. 26 st. 2 tač. a", [⟨fun f => decide (f.sameWithin90 = true), .always⟩], Outcome.noDecision⟩
def g26_2_a : FRule Features Outcome := c26_2_a
/-- čl. 26 st. 2 tač. e, its own conditions: "kad obavještava podnosioca zahtjeva da se podnesak ne smatra zahtjevom u smislu člana 23. ovog zakona" -/
def c26_2_e : FRule Features Outcome :=
  ⟨"čl. 26 st. 2 tač. e", [⟨fun f => decide (f.notRequest = true), .always⟩], Outcome.noDecision⟩
def g26_2_e : FRule Features Outcome := c26_2_e
/-- čl. 26 st. 5, its own conditions: "Institucija BiH će zaključkom u zakonskom roku odbaciti zahtjev s uputom o mogućnosti podnošenja žalbe Žalbenom vijeću ako ne posjeduje informaciju i ne može uz razumno uloženi trud utvrditi koja institucija BiH posjeduje informaciju" -/
def c26_5 : FRule Features Outcome :=
  ⟨"čl. 26 st. 5", [⟨fun f => decide (f.notHeld = true), .always⟩], Outcome.conclusion⟩
def g26_5 : FRule Features Outcome := c26_5
/-- čl. 26 st. 6 tač. c, its own conditions: "se traži informacija koja se ne smatra informacijom u smislu člana 5. stav (1) tačka c) ovog zakona" -/
def c26_6_c : FRule Features Outcome :=
  ⟨"čl. 26 st. 6 tač. c", [⟨fun f => decide (f.notInformation = true), .always⟩], Outcome.decision⟩
def g26_6_c : FRule Features Outcome := c26_6_c
/-- čl. 26 st. 6 tač. d, its own conditions: "jedan ili više međusobno povezanih podnosilaca putem jednog ili više funkcionalno povezanih zahtjeva očito zloupotrebljava pravo na pristup informacijama" -/
def c26_6_d : FRule Features Outcome :=
  ⟨"čl. 26 st. 6 tač. d", [⟨fun f => decide (f.abuse = true), .always⟩], Outcome.decision⟩
def g26_6_d : FRule Features Outcome := c26_6_d

def rules : List (FRule Features Outcome) :=
  [g26_2_a, g26_2_e, g26_5, g26_6_c, g26_6_d]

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
    .found [([], "čl. 26 st. 5", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 5")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 26 st. 5", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 5")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 26 st. 5", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 5"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 5")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. e")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. e")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. e")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 26 st. 2 tač. e", "čl. 26 st. 5"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. e")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 26 st. 2 tač. e", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 5")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 26 st. 2 tač. e", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 5")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 26 st. 2 tač. e", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 5"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 5")] := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. a")] := by decide

/-- Text, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. a")] := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. a")] := by decide

/-- Text, a20: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 5"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. a")] := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 5")] := by decide

/-- Text, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 5")] := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 5"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 5")] := by decide

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. e")] := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. e")] := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. e")] := by decide

/-- Text, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 5"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. e")] := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 5")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 5")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([], "čl. 26 st. 2 tač. a", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 5"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 5", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. c"),
      ([], "čl. 26 st. 5", "čl. 26 st. 6 tač. d"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 6 tač. c", "čl. 26 st. 5"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. a"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 2 tač. e"),
      ([], "čl. 26 st. 6 tač. d", "čl. 26 st. 5")] := by decide

theorem text_reach_c26_2_a : Text.g26_2_a.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_2_a.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_2_e : Text.g26_2_e.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_2_e.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_5 : Text.g26_5.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_5.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_6_c : Text.g26_6_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_6_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_6_d : Text.g26_6_d.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_6_d.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A request for access to information before an institution of BiH, by whether the same information was already received within 90 days, whether it is a request in the sense of čl. 23, whether the institution holds the information and can find who does, whether it seeks information in the sense of čl. 5, and whether it abuses the right. -/
structure Request where
  /-- korisnik je istu informaciju već dobio, a nije protekao rok od 90 dana -/
  sameWithin90 : Bool
  /-- podnesak se ne smatra zahtjevom u smislu člana 23 -/
  notRequest : Bool
  /-- institucija ne posjeduje informaciju i ne može utvrditi koja je posjeduje -/
  notHeld : Bool
  /-- traži se informacija koja se ne smatra informacijom u smislu člana 5 -/
  notInformation : Bool
  /-- očito zloupotrebljava pravo na pristup informacijama -/
  abuse : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Request`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Request where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Request`. -/
def feat (s : Request) : Features := ⟨s.sameWithin90, s.notRequest, s.notHeld, s.notInformation, s.abuse⟩

/-- čl. 26 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c26_5 : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 5") Text.c26_5 []

/-- čl. 26 st. 6 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c26_6_d : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 6 tač. d") Text.c26_6_d []

/-- čl. 26 st. 6 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c26_6_c : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 6 tač. c") Text.c26_6_c []

/-- čl. 26 st. 2 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c26_2_e : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 2 tač. e") Text.c26_2_e []

/-- čl. 26 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c26_2_a : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 2 tač. a") Text.c26_2_a []

theorem collide_c26_5_c26_6_d : Collide n_c26_5 n_c26_6_d ⟨false, false, true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 5 only, one under čl. 26 st. 6 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c26_5_c26_6_d : GenuineConflictAt n_c26_5 n_c26_6_d ⟨false, false, true, false, true⟩ :=
  ⟨collide_c26_5_c26_6_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_5_c26_6_c : Collide n_c26_5 n_c26_6_c ⟨false, false, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 5 only, one under čl. 26 st. 6 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c26_5_c26_6_c : GenuineConflictAt n_c26_5 n_c26_6_c ⟨false, false, true, true, false⟩ :=
  ⟨collide_c26_5_c26_6_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_2_e_c26_6_d : Collide n_c26_2_e n_c26_6_d ⟨false, true, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 2 tač. e only, one under čl. 26 st. 6 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c26_2_e_c26_6_d : GenuineConflictAt n_c26_2_e n_c26_6_d ⟨false, true, false, false, true⟩ :=
  ⟨collide_c26_2_e_c26_6_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_2_e_c26_6_c : Collide n_c26_2_e n_c26_6_c ⟨false, true, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 2 tač. e only, one under čl. 26 st. 6 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c26_2_e_c26_6_c : GenuineConflictAt n_c26_2_e n_c26_6_c ⟨false, true, false, true, false⟩ :=
  ⟨collide_c26_2_e_c26_6_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_2_e_c26_5 : Collide n_c26_2_e n_c26_5 ⟨false, true, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 2 tač. e only, one under čl. 26 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c26_2_e_c26_5 : GenuineConflictAt n_c26_2_e n_c26_5 ⟨false, true, true, false, false⟩ :=
  ⟨collide_c26_2_e_c26_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_2_a_c26_6_d : Collide n_c26_2_a n_c26_6_d ⟨true, false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 2 tač. a only, one under čl. 26 st. 6 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c26_2_a_c26_6_d : GenuineConflictAt n_c26_2_a n_c26_6_d ⟨true, false, false, false, true⟩ :=
  ⟨collide_c26_2_a_c26_6_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_2_a_c26_6_c : Collide n_c26_2_a n_c26_6_c ⟨true, false, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 2 tač. a only, one under čl. 26 st. 6 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c26_2_a_c26_6_c : GenuineConflictAt n_c26_2_a n_c26_6_c ⟨true, false, false, true, false⟩ :=
  ⟨collide_c26_2_a_c26_6_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_2_a_c26_5 : Collide n_c26_2_a n_c26_5 ⟨true, false, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 2 tač. a only, one under čl. 26 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c26_2_a_c26_5 : GenuineConflictAt n_c26_2_a n_c26_5 ⟨true, false, true, false, false⟩ :=
  ⟨collide_c26_2_a_c26_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BihZospi26
