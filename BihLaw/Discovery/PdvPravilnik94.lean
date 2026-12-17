import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.PdvPravilnik94

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/pdv-pravilnik-94.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Pravilnik o primjeni Zakona o PDV čl. 94 st. 5–6: whether a foreign taxable person's request for a VAT refund may be lodged, by the VAT amount claimed and whether the request covers one calendar year.

* act: Pravilnik o primjeni Zakona o porezu na dodatu vrijednost, Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26; jurisdiction `state`, rank `bylaw`;
  version: the corpus text of 93/05 with the thirteen amending rulebooks applied by scripts/corpus/tax_bylaws.py (not an official consolidated text).
* situation: A request of a foreign taxable person for a VAT refund under čl. 53 of the Law (čl. 94 st. 1), by the amount of VAT claimed, in fening, and by whether the request is lodged for a period of one calendar year (čl. 94 st. 6).
* measures: iznos PDV-a za koji se traži povrat (fening; čl. 94 st. 6: "iznos PDV-a za koji se traži povrat ne može biti manji od 100 konvertibilnih maraka").
* feature `annual` (yes/no): zahtjev se podnosi za period od jedne kalendarske godine (čl. 94 st. 6: "ukoliko se zahtjev za povrat PDV podnosi za period od jedne kalendarske godine").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every request for a VAT refund of a foreign taxable person, whatever the amount claimed (st. 1: the right to a refund under čl. 53 of the Law is exercised by such a request) (čl. 94 st. 1: "Strani porezni obveznik ostvaruje pravo na povrat iz člana 53. Zakona putem zahtjeva za povrat PDV").
* exception read: čl. 94 st. 5 (a contrario) does not apply where annual = true (čl. 94 st. 6: "Izuzetno od stava (5) ovog člana, ukoliko se zahtjev za povrat PDV podnosi za period od jedne kalendarske godine"): st. 6 states itself an exception to st. 5 ('Izuzetno od stava (5) ovog člana') for a request lodged for one calendar year, and gives such a request its own floor of 100 KM; so the exclusion of amounts up to 800 KM is read for the other requests only
* reading: One measure, the VAT amount claimed, in whole fening (amounts of VAT carry fening; the thresholds 800 and 100 KM are 80.000 and 10.000 fening exactly, so whole KM would give the same answers). 'konvertibilnih maraka' is the currency written out, KM.
* reading: The outcome is whether the request may be lodged for the amount: st. 5 'podnosi se samo za iznose PDV-a veće od 800 konvertibilnih maraka' and st. 6 'iznos PDV-a … ne može biti manji od 100 konvertibilnih maraka'. Two different outcomes for one request is a clash (Outcomes.exact).
* reading: St. 5 is read a contrario on its own words: 'samo' ('only for amounts above 800 KM') makes the paragraph exclusive, so a request for 800 KM or less is not lodged (čl. 94 st. 5 (a contrario)). St. 6 is read a contrario too: it states the floor of an annual request ('ne može biti manji od 100'), so an annual request for 100 KM or more may be lodged (čl. 94 st. 6 (a contrario)); without that reading st. 6 would only forbid, and 'Izuzetno od stava (5)' would have no effect for annual requests between 100 and 800 KM.
* reading: St. 6 opens 'Izuzetno od stava (5) ovog člana': it is read as an exception to the a contrario part of st. 5 for annual requests (the `unless`). St. 5's own words (amounts above 800 KM may be lodged) give the same outcome as st. 6 for an annual request and need no exception. The noexc variant drops the exception and shows the collision it removes.
* reading: The period of the request (st. 3: at least three months, at most a calendar year) is taken only as the yes/no feature st. 6 names; whether the request is quarterly or for a shorter last quarter does not change the outcome under st. 5–6.
* not modelled (unsupported): čl. 94 st. 1, "Zahtjev za povrat PDV u ime stranog poreznog obveznika podnosi njegov zastupnik.": who lodges the request and on which form: another question than the amount, with no threshold.
* not modelled (unsupported): čl. 94 st. 2, "strani porezni obveznik prilaže originale poreznih faktura": documents to attach: another conduct.
* not modelled (unsupported): čl. 94 st. 3, "Zahtjev za povrat PDV se podnosi za period koji obuhvata najmanje tri mjeseca, a najviše kalendarsku godinu.": bounds on the period a request covers (months, calendar quarters, a calendar year): another measure and outcome; only the yes/no fact that the period is one calendar year enters the schedule (feature annual).
* not modelled (unsupported): čl. 94 st. 4, "Zahtjev za povrat PDV podnosi se najkasnije do 30. juna tekuće za prethodnu kalendarsku godinu": a time limit counted to a date of the current year (a computed date relative to the year claimed), another measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.PdvPravilnik94

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- zahtjev se podnosi za period od jedne kalendarske godine (čl. 94 st. 6: "ukoliko se zahtjev za povrat PDV podnosi za period od jedne kalendarske godine") -/
  annual : Bool
  deriving DecidableEq, Repr

/-- annual = false -/
def a0 : Features := ⟨false⟩
/-- annual = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the request may be lodged for the amount claimed. -/
inductive Outcome where
  /-- podnosi se -/
  | podnosi
  /-- ne može biti -/
  | neMoze
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos PDV-a za koji se traži povrat", unit := "fening" }]

/-- čl. 94 st. 5, its own conditions: "Zahtjev za povrat PDV podnosi se samo za iznose PDV-a veće od 800 konvertibilnih maraka." -/
def c94_5 : FRule Features Outcome :=
  ⟨"čl. 94 st. 5", [⟨fun _ => true, (.atom (.cmp 0 .gt 80000 "fening"))⟩], Outcome.podnosi⟩
def g94_5 : FRule Features Outcome := c94_5
/-- čl. 94 st. 5 (a contrario), its own conditions: "Zahtjev za povrat PDV podnosi se samo za iznose PDV-a veće od 800 konvertibilnih maraka." -/
def c94_5_ac : FRule Features Outcome :=
  ⟨"čl. 94 st. 5 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .le 80000 "fening"))⟩], Outcome.neMoze⟩
/-- čl. 94 st. 5 (a contrario) as the grid takes it, minus its exceptions (čl. 94 st. 6: "Izuzetno od stava (5) ovog člana, ukoliko se zahtjev za povrat PDV podnosi za period od jedne kalendarske godine"). -/
def g94_5_ac : FRule Features Outcome := c94_5_ac.minus [(fun f => decide (f.annual = true))]
/-- čl. 94 st. 6, its own conditions: "Izuzetno od stava (5) ovog člana, ukoliko se zahtjev za povrat PDV podnosi za period od jedne kalendarske godine, iznos PDV-a za koji se traži povrat ne može biti manji od 100 konvertibilnih maraka." -/
def c94_6 : FRule Features Outcome :=
  ⟨"čl. 94 st. 6", [⟨fun f => decide (f.annual = true), (.atom (.cmp 0 .lt 10000 "fening"))⟩], Outcome.neMoze⟩
def g94_6 : FRule Features Outcome := c94_6
/-- čl. 94 st. 6 (a contrario), its own conditions: "Izuzetno od stava (5) ovog člana, ukoliko se zahtjev za povrat PDV podnosi za period od jedne kalendarske godine, iznos PDV-a za koji se traži povrat ne može biti manji od 100 konvertibilnih maraka." -/
def c94_6_ac : FRule Features Outcome :=
  ⟨"čl. 94 st. 6 (a contrario)", [⟨fun f => decide (f.annual = true), (.atom (.cmp 0 .ge 10000 "fening"))⟩], Outcome.podnosi⟩
def g94_6_ac : FRule Features Outcome := c94_6_ac

def rules : List (FRule Features Outcome) :=
  [g94_5, g94_5_ac, g94_6, g94_6_ac]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every request for a VAT refund of a foreign taxable person, whatever the amount claimed (st. 1: the right to a refund under čl. 53 of the Law is exercised by such a request). -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "iznos PDV-a za koji se traži povrat", unit := "fening" }]

/-- čl. 94 st. 5, its own conditions: "Zahtjev za povrat PDV podnosi se samo za iznose PDV-a veće od 800 konvertibilnih maraka." -/
def c94_5 : FRule Features Outcome :=
  ⟨"čl. 94 st. 5", [⟨fun _ => true, (.atom (.cmp 0 .gt 80000 "fening"))⟩], Outcome.podnosi⟩
def g94_5 : FRule Features Outcome := c94_5
/-- čl. 94 st. 5 (a contrario), its own conditions: "Zahtjev za povrat PDV podnosi se samo za iznose PDV-a veće od 800 konvertibilnih maraka." -/
def c94_5_ac : FRule Features Outcome :=
  ⟨"čl. 94 st. 5 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .le 80000 "fening"))⟩], Outcome.neMoze⟩
def g94_5_ac : FRule Features Outcome := c94_5_ac
/-- čl. 94 st. 6, its own conditions: "Izuzetno od stava (5) ovog člana, ukoliko se zahtjev za povrat PDV podnosi za period od jedne kalendarske godine, iznos PDV-a za koji se traži povrat ne može biti manji od 100 konvertibilnih maraka." -/
def c94_6 : FRule Features Outcome :=
  ⟨"čl. 94 st. 6", [⟨fun f => decide (f.annual = true), (.atom (.cmp 0 .lt 10000 "fening"))⟩], Outcome.neMoze⟩
def g94_6 : FRule Features Outcome := c94_6
/-- čl. 94 st. 6 (a contrario), its own conditions: "Izuzetno od stava (5) ovog člana, ukoliko se zahtjev za povrat PDV podnosi za period od jedne kalendarske godine, iznos PDV-a za koji se traži povrat ne može biti manji od 100 konvertibilnih maraka." -/
def c94_6_ac : FRule Features Outcome :=
  ⟨"čl. 94 st. 6 (a contrario)", [⟨fun f => decide (f.annual = true), (.atom (.cmp 0 .ge 10000 "fening"))⟩], Outcome.podnosi⟩
def g94_6_ac : FRule Features Outcome := c94_6_ac

def rules : List (FRule Features Outcome) :=
  [g94_5, g94_5_ac, g94_6, g94_6_ac]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every request for a VAT refund of a foreign taxable person, whatever the amount claimed (st. 1: the right to a refund under čl. 53 of the Law is exercised by such a request). -/
def domain : Condition := .always

end Noexc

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

theorem text_reach_c94_5 : Text.g94_5.Holds a0 (Logic.vecFun [80001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_5.cond a0) = .found [[80001]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_5_ac : Text.g94_5_ac.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_5_ac.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_6 : Text.g94_6.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_6.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_6_ac : Text.g94_6_ac.Holds a1 (Logic.vecFun [10000]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_6_ac.cond a1) = .found [[10000]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([10000], "čl. 94 st. 5 (a contrario)", "čl. 94 st. 6 (a contrario)"),
      ([10000], "čl. 94 st. 6 (a contrario)", "čl. 94 st. 5 (a contrario)")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c94_5 : Noexc.g94_5.Holds a0 (Logic.vecFun [80001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g94_5.cond a0) = .found [[80001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c94_5_ac : Noexc.g94_5_ac.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g94_5_ac.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c94_6 : Noexc.g94_6.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g94_6.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c94_6_ac : Noexc.g94_6_ac.Holds a1 (Logic.vecFun [10000]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g94_6_ac.cond a1) = .found [[10000]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A request of a foreign taxable person for a VAT refund under čl. 53 of the Law (čl. 94 st. 1), by the amount of VAT claimed, in fening, and by whether the request is lodged for a period of one calendar year (čl. 94 st. 6). -/
structure RefundRequest where
  /-- zahtjev se podnosi za period od jedne kalendarske godine -/
  annual : Bool
  /-- iznos PDV-a za koji se traži povrat, in fening -/
  vat : Nat
  deriving DecidableEq, Repr

/-- The measures of a `RefundRequest`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading RefundRequest where
  measures := Text.measures
  read s _ := s.vat
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `RefundRequest`. -/
def feat (s : RefundRequest) : Features := ⟨s.annual⟩

/-- čl. 94 st. 5 (a contrario), a duty with its exceptions čl. 94 st. 6. -/
abbrev n_c94_5_ac : Norm RefundRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 94 st. 5 (a contrario)") Text.c94_5_ac [(src "čl. 94 st. 6", fun f => decide (f.annual = true))]

/-- čl. 94 st. 6 (a contrario), a duty with no exception written elsewhere. -/
abbrev n_c94_6_ac : Norm RefundRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 94 st. 6 (a contrario)") Text.c94_6_ac []

/-- Without the exceptions čl. 94 st. 5 (a contrario) and čl. 94 st. 6 (a contrario) collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c94_5_ac_c94_6_ac : ∀ s, ¬ Collide n_c94_5_ac n_c94_6_ac s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.PdvPravilnik94
