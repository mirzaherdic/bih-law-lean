import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpRizv2

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-rizv-2.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Županija Posavska Pravilnik o radu izvan punog radnog vremena (7/04) čl. 2 st. 1–2: which specialists may work in their profession in public health institutions outside full working time, by years of experience as a specialist and by a master's or doctoral degree.

* act: Pravilnik o uvjetima rada zdravstvenih djelatnika u javnim zdravstvenim ustanovama izvan punog radnog vremena, Narodne novine Županije Posavske 7/04; jurisdiction `canton-posavski`, rank `bylaw`;
  version: the corpus text of the original 7/04 (no amending act to 14/26).
* situation: A health worker who is a specialist (zdravstveni djelatnik - specijalist) and asks to work in his or her profession in a public health institution outside full working time, by years of work experience as a specialist and by whether he or she holds a master's or doctoral degree in medical sciences.
* measures: radno iskustvo u zvanju specijaliste (godina; čl. 2 st. 1: "zdravstveni djelatnici - specijalisti koji imaju najmanje 10 godina radnog iskustva u zvanju specijaliste").
* feature `degree` (yes/no): specijalist ima magisterij ili doktorat medicinskih znanosti (čl. 2 st. 1: "zdravstveni djelatnici - specijalisti sa magisterijem ili doktoratom medicinskih znanosti").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every specialist who would work in his or her profession in a public health institution outside full working time: čl. 1 says the rulebook sets the conditions such health workers must meet ('uvjeti koje moraju ispunjavati zdravstveni djelatnici'); čl. 2 names specialists only (čl. 1: "utvrđuju se uvjeti koje moraju ispunjavati zdravstveni djelatnici kako bi mogli obavljati poslove u svojoj struci u javnim zdravstvenim ustanovama izvan punog radnog vremena").
* reading: Measure: whole years of work experience as a specialist; 'najmanje 10 godina' and 'najmanje 5 godina' are at least (ge), as the words say.
* reading: The two dashes of st. 1 are two alternatives of one permission ('mogu obavljati:' followed by a list of who may), joined as one rule with `or`; the second dash needs no years ('bez posjedovanja deset godina radnog iskustva').
* reading: st. 2 ('Iznimno od odredbi iz stavka 1., točke 1.') is a further permission for specialists with at least five years; its reference to čl. 4 adds the director's conditions, which apply to every case of čl. 2 alike (čl. 4 first dash) and are left out of the grid.
* reading: All rules are permissions with one outcome ('may'); two permissions never collide. The value 'mayNot' is no rule's outcome: a specialist no rule reaches does not meet the conditions čl. 1 says must be met, so a gap of this grid is a case where the rulebook gives no permission, read in the record, not a defect by itself.
* not modelled (unsupported): čl. 2 st. 1, "ali ne dulje od jedne trećine punog radnog vremena": the one-third ceiling is a share of a measure that bounds the conduct (how long the specialist may work), not a condition on the case.
* not modelled (unsupported): čl. 4, "Ravnatelj zdravstvene ustanove izdaje odobrenje za rad izvan punog radnog vremena zdravstvenim djelatnicima iz članka 2. ovog Pravilnika nakon što utvrdi da su ispunjeni slijedeći uvjeti": the director's conditions are open terms (limited capacity, no effect on the organisation of work), not counts.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpRizv2

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o uvjetima rada zdravstvenih djelatnika u javnim zdravstvenim ustanovama izvan punog radnog vremena (Narodne novine Županije Posavske 7/04). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw, act := "Pravilnik o uvjetima rada zdravstvenih djelatnika u javnim zdravstvenim ustanovama izvan punog radnog vremena",
    gazette := "Narodne novine Županije Posavske 7/04", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- specijalist ima magisterij ili doktorat medicinskih znanosti (čl. 2 st. 1: "zdravstveni djelatnici - specijalisti sa magisterijem ili doktoratom medicinskih znanosti") -/
  degree : Bool
  deriving DecidableEq, Repr

/-- degree = false -/
def a0 : Features := ⟨false⟩
/-- degree = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what čl. 2 says of the specialist's work outside full working time. -/
inductive Outcome where
  /-- mogu obavljati -/
  | may
  /-- ne ispunjava uvjete iz članka 2. -/
  | mayNot
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radno iskustvo u zvanju specijaliste", unit := "godina" }]

/-- čl. 2 st. 1, its own conditions: "Poslove u svojoj struci izvan punog radnog vremena, ali ne dulje od jedne trećine punog radnog vremena mogu obavljati: - zdravstveni djelatnici - specijalisti koji imaju najmanje 10 godina radnog iskustva u zvanju specijaliste" | "Poslove u svojoj struci izvan punog radnog vremena, ali ne dulje od jedne trećine punog radnog vremena mogu obavljati: - zdravstveni djelatnici - specijalisti koji imaju najmanje 10 godina radnog iskustva u zvanju specijaliste, - zdravstveni djelatnici - specijalisti sa magisterijem ili doktoratom medicinskih znanosti, bez posjedovanja deset godina radnog iskustva u zvanju specijaliste." -/
def c2_1 : FRule Features Outcome :=
  ⟨"čl. 2 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .ge 10 "godina"))⟩, ⟨fun f => decide (f.degree = true), .always⟩], Outcome.may⟩
def g2_1 : FRule Features Outcome := c2_1
/-- čl. 2 st. 2, its own conditions: "poslove u svojoj struci izvan punog radnog vremena mogu obavljati i specijalisti sa najmanje 5 godina radnog iskustva u zvanju specijaliste" -/
def c2_2 : FRule Features Outcome :=
  ⟨"čl. 2 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .ge 5 "godina"))⟩], Outcome.may⟩
def g2_2 : FRule Features Outcome := c2_2

def rules : List (FRule Features Outcome) :=
  [g2_1, g2_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every specialist who would work in his or her profession in a public health institution outside full working time: čl. 1 says the rulebook sets the conditions such health workers must meet ('uvjeti koje moraju ispunjavati zdravstveni djelatnici'); čl. 2 names specialists only. -/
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

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[0]] := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

theorem text_reach_c2_1 : Text.g2_1.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g2_1.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c2_2 : Text.g2_2.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g2_2.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZpRizv2
