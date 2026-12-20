import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihVetNaknade20

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-vet-naknade-20.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede (51/11 …) čl. 20 and 22: whose revenue a charge of čl. 5-19 is, by who examined and which article charges it.

* act: Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; jurisdiction `fbih`, rank `bylaw`;
  version: 51/11 with 55/12, 5/16 and 62/21 applied (corpus/, MH-707); čl. 22 as 55/12 worded it.
* situation: A charge of čl. 5-19 for an examination and control carried out under the rulebook.
* measures: .
* feature `examiner` (`inspektor` (kantonalni veterinarski inspektori), `organizacija` (veterinari iz veterinarskih organizacija)): who carries out the examination and control (čl. 26) (čl. 26: "veterinarsko-zdravstveni pregled i kontrolu obavljaju kantonalni veterinarski inspektori i veterinari iz veterinarskih organizacija").
* feature `charge` (`c5do18` (naknade iz čl. 5. do 18.), `c19` (pošiljki iz uvoza)): the article that sets the charge (čl. 20: "naknade iz čl. 5. do 19. ovog pravilnika").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every charge of čl. 5-19: čl. 20 and 22 distribute them ('NAČIN RASPODJELE'), and čl. 26 names who examines (čl. 20: "naknade iz čl. 5. do 19. ovog pravilnika").
* reading: One charge has one owner: two different owners clash (Outcomes.exact).
* reading: čl. 20 names all charges of čl. 5-19 ('naknade iz čl. 5. do 19.'), so it tests only the examiner; čl. 22 (55/12) names those of čl. 5-18 only.
* reading: čl. 26 names the only two examiners; the feature has no third value.
* not modelled (unsupported): čl. 21 st. 1, "Naknade iz čl. 5. do 19. ovog pravilnika uplaćuju se prema odredbama važećeg Pravilnika o načinu naplate javnih prihoda": how a charge is paid (to the accounts the payment rulebook names, on the inspector's order), not whose revenue it is; read against čl. 22 by hand (semantic): čl. 22 is the special rule for the veterinary organisations' charges.
* not modelled (unsupported): čl. 21 st. 2, "umanjuju se za 90%": a reduction of the amount, not its owner.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihVetNaknade20

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- who carries out the examination and control (čl. 26) (čl. 26: "veterinarsko-zdravstveni pregled i kontrolu obavljaju kantonalni veterinarski inspektori i veterinari iz veterinarskih organizacija"). -/
inductive Examiner where
  /-- kantonalni veterinarski inspektori (čl. 26) -/
  | inspektor
  /-- veterinari iz veterinarskih organizacija (čl. 26) -/
  | organizacija
  deriving DecidableEq, Repr

/-- the article that sets the charge (čl. 20: "naknade iz čl. 5. do 19. ovog pravilnika"). -/
inductive ChargeArticle where
  /-- naknade iz čl. 5. do 18. (čl. 22) -/
  | c5do18
  /-- pošiljki iz uvoza (čl. 19) -/
  | c19
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- who carries out the examination and control (čl. 26) (čl. 26: "veterinarsko-zdravstveni pregled i kontrolu obavljaju kantonalni veterinarski inspektori i veterinari iz veterinarskih organizacija") -/
  examiner : Examiner
  /-- the article that sets the charge (čl. 20: "naknade iz čl. 5. do 19. ovog pravilnika") -/
  charge : ChargeArticle
  deriving DecidableEq, Repr

/-- examiner = inspektor, charge = c5do18 -/
def a0 : Features := ⟨.inspektor, .c5do18⟩
/-- examiner = inspektor, charge = c19 -/
def a1 : Features := ⟨.inspektor, .c19⟩
/-- examiner = organizacija, charge = c5do18 -/
def a2 : Features := ⟨.organizacija, .c5do18⟩
/-- examiner = organizacija, charge = c19 -/
def a3 : Features := ⟨.organizacija, .c19⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whose revenue the charge is. -/
inductive Outcome where
  /-- u iznosu od 80% su prihod budžeta kantona, a 20% prihodi Budžeta Federacije -/
  | budzeti
  /-- prihod veterinarske organizacije -/
  | organizacija
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 20, its own conditions: "Kad veterinarsko-zdravstveni pregled i kontrolu obavljaju nadležni kantonalni veterinarski inspektori, naknade iz čl. 5. do 19. ovog pravilnika u iznosu od 80% su prihod budžeta kantona, a 20% prihodi Budžeta Federacije." -/
def c20 : FRule Features Outcome :=
  ⟨"čl. 20", [⟨fun f => decide (f.examiner = .inspektor), .always⟩], Outcome.budzeti⟩
def g20 : FRule Features Outcome := c20
/-- čl. 22, its own conditions: "Kad veterinarsko - zdravstveni pregled i kontrolu obavljaju veterinari iz veterinarskih organizacija naknade iz čl. 5. do 18. ovog pravilnika su prihod veterinarske organizacije koja je izvršila pregled i kontrolu i uplaćuje se na račun veterinarske organizacije." -/
def c22 : FRule Features Outcome :=
  ⟨"čl. 22", [⟨fun f => decide (f.examiner = .organizacija) && decide (f.charge = .c5do18), .always⟩], Outcome.organizacija⟩
def g22 : FRule Features Outcome := c22

def rules : List (FRule Features Outcome) :=
  [g20, g22]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every charge of čl. 5-19: čl. 20 and 22 distribute them ('NAČIN RASPODJELE'), and čl. 26 names who examines. -/
def domain : Condition := .always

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

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: values of the domain with no outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .found [[]] := by decide

theorem text_reach_c20 : Text.g20.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c22 : Text.g22.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihVetNaknade20
