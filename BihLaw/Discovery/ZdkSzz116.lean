import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZdkSzz116

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zdk-szz-116.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zenica-Doboj Zakon o socijalnoj zaštiti čl. 116 st. 4–6: the day from which the cash aid of an unemployed mother runs, by whether the request came within the 60 days of st. 5.

* act: Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24); jurisdiction `canton-zenicko-dobojski`, rank `law`;
  version: the official consolidated text 4/25, as read in corpus/.
* situation: A request of an unemployed mother for the cash aid of čl. 106, by whether it was made within 60 days of the birth. The mothers of čl. 116 st. 7 (single, or after a Caesarean section, and prevented) are left out.
* measures: .
* feature `inTime` (yes/no): zahtjev podnesen u roku od 60 dana od dana porođaja (čl. 116 st. 5: "stranka podnosi zahtjev u roku od 60 dana od dana porođaja").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every request of an unemployed mother for the cash aid (čl. 116 st. 5: "stranka podnosi zahtjev u roku od 60 dana od dana porođaja").
* reading: The limit is a yes/no feature, not a threshold: the 60 days are written in st. 5, to which st. 4 refers by number and st. 6 only by 'ovog roka'. In time means up to and with the 60th day, late means after it.
* reading: The two starting days are read as outcomes that exclude each other, also where the birth fell on the first day of the month of the request.
* not modelled (unsupported): čl. 116 st. 7, "najkasnije do mjesec dana od dana isteka roka za podnošenje zahtjeva": an exception for mothers who were prevented, with a month as its unit and a choice of the body ('može joj se priznati').

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZdkSzz116

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- zahtjev podnesen u roku od 60 dana od dana porođaja (čl. 116 st. 5: "stranka podnosi zahtjev u roku od 60 dana od dana porođaja") -/
  inTime : Bool
  deriving DecidableEq, Repr

/-- inTime = false -/
def a0 : Features := ⟨false⟩
/-- inTime = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the day from which the aid runs. -/
inductive Outcome where
  /-- od dana rođenja djeteta -/
  | birth
  /-- od prvog dana u mjesecu u kojem je zahtjev podnesen -/
  | month
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 116 st. 4, its own conditions: "ženi-majci koja nije u radnom odnosu pravo na novčanu pomoć pripada od dana rođenja djeteta ukoliko je zahtjev podnesen u roku koji je propisan u stavu (5) ovog člana" -/
def c116_4 : FRule Features Outcome :=
  ⟨"čl. 116 st. 4", [⟨fun f => decide (f.inTime = true), .always⟩], Outcome.birth⟩
def g116_4 : FRule Features Outcome := c116_4
/-- čl. 116 st. 6, its own conditions: "Ukoliko stranka podnese zahtjev po isteku ovog roka, pravo joj teče od prvog dana u mjesecu u kojem je zahtjev podnesen." -/
def c116_6 : FRule Features Outcome :=
  ⟨"čl. 116 st. 6", [⟨fun f => decide (f.inTime = false), .always⟩], Outcome.month⟩
def g116_6 : FRule Features Outcome := c116_6

def rules : List (FRule Features Outcome) :=
  [g116_4, g116_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every request of an unemployed mother for the cash aid. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c116_4 : Text.g116_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g116_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c116_6 : Text.g116_6.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g116_6.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZdkSzz116
