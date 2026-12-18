import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpPou92

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-pou-92.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Županija Posavska Zakon o predškolskom odgoju i obrazovanju čl. 92 st. 2–3: what an educator without the prescribed qualification may do after the law's entry into force, by years of service.

* act: Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj, Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26; jurisdiction `canton-posavski`, rank `law`;
  version: the corpus text of 8/08 with 10/16, 11/22 and 6/26 applied (čl. 92 is the original 8/08 text, not amended).
* situation: An educator (odgojitelj) working with children when the law entered into force who does not have the higher education in preschool education st. 1 requires, by years of service and by whether the qualification held is post-secondary or secondary.
* measures: staž (godina; čl. 92 st. 2: "Odgojitelji koji imaju više od 20 godina staža").
* feature `lower` (yes/no): odgojitelj ima višu ili srednju stručnu spremu (čl. 92 st. 2: "sa višom i srednjom stručnom spremom").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every educator working when the law entered into force who lacks the prescribed type and level of qualification: st. 3 names them ('nemaju potrebnu vrstu i stupanj stručne spreme'), st. 2 a part of them (post-secondary or secondary qualification); the domain is read from st. 3, the paragraph that speaks of all of them (čl. 92 st. 3: "Odgojitelji koji nemaju potrebnu vrstu i stupanj stručne spreme").
* reading: Measure: years of service in whole years. 'više od 20 godina' is above 20 (gt), 'manje od 20 godina' below 20 (lt), as the words say. st. 2 says 'staža', st. 3 'radnog staža'; they are read as one measure (the educator's years of service), as the state Okvirni zakon čl. 54 st. 2 also says 'staža'.
* reading: The flag 'lower' is 'sa višom i srednjom stručnom spremom' of st. 2, read as 'post-secondary or secondary' (the conjunction joins two kinds of qualification no one holds at once). An educator of the domain without it holds a university degree of another field (the wrong 'vrsta').
* reading: The outcome is what each transitional paragraph allows the same educator; two paragraphs that met at one educator would give two different transitions, and an educator of the domain whom neither reaches falls back on st. 1 ('moraju imati visoku stručnu spremu u području predškolskog odgoja'), which allows no transition. The search is for an overlap or a gap; a gap is a case for st. 1, read in the record, not a defect by itself.
* not modelled (unsupported): čl. 92 st. 1, "odgojitelji koji rade s djecom u odgojno- obrazovnom procesu moraju imati visoku stručnu spremu u području predškolskog odgoja": the general requirement st. 2 and 3 depart from: no count; its relation to them (exceptions) is read in the record.
* not modelled (unsupported): čl. 92 st. 3, "steći visoku stručnu spremu u roku od šest (6) godina": the six-year period is an outcome value (a deadline counted from entry into force), not a condition.
* not modelled (unsupported): čl. 92 st. 4, "Ravnateljima izabranim prije stupanja na snagu ovoga Zakona mandat traje do njegova isteka": directors' mandates: another question, no count.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpPou92

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- odgojitelj ima višu ili srednju stručnu spremu (čl. 92 st. 2: "sa višom i srednjom stručnom spremom") -/
  lower : Bool
  deriving DecidableEq, Repr

/-- lower = false -/
def a0 : Features := ⟨false⟩
/-- lower = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what the transitional paragraph allows the educator. -/
inductive Outcome where
  /-- mogu ostati u odgojno-obrazovnom procesu do odlaska u mirovinu -/
  | stay
  /-- mogu nastaviti obavljanje poslova odgojitelja -/
  | qualify
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "staž", unit := "godina" }]

/-- čl. 92 st. 2, its own conditions: "Odgojitelji koji imaju više od 20 godina staža sa višom i srednjom stručnom spremom, mogu ostati u odgojno-obrazovnom procesu do odlaska u mirovinu." -/
def c92_2 : FRule Features Outcome :=
  ⟨"čl. 92 st. 2", [⟨fun f => decide (f.lower = true), (.atom (.cmp 0 .gt 20 "godina"))⟩], Outcome.stay⟩
def g92_2 : FRule Features Outcome := c92_2
/-- čl. 92 st. 3, its own conditions: "Odgojitelji koji nemaju potrebnu vrstu i stupanj stručne spreme, a imaju manje od 20 godina radnog staža, mogu nastaviti obavljanje poslova odgojitelja" -/
def c92_3 : FRule Features Outcome :=
  ⟨"čl. 92 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .lt 20 "godina"))⟩], Outcome.qualify⟩
def g92_3 : FRule Features Outcome := c92_3

def rules : List (FRule Features Outcome) :=
  [g92_2, g92_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every educator working when the law entered into force who lacks the prescribed type and level of qualification: st. 3 names them ('nemaju potrebnu vrstu i stupanj stručne spreme'), st. 2 a part of them (post-secondary or secondary qualification); the domain is read from st. 3, the paragraph that speaks of all of them. -/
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
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[20]] := by decide

/-- Text, a1: values of the domain with no outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .found [[20]] := by decide

theorem text_reach_c92_2 : Text.g92_2.Holds a1 (Logic.vecFun [21]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g92_2.cond a1) = .found [[21]] by decide)
    (List.Mem.head _)

theorem text_reach_c92_3 : Text.g92_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g92_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZpPou92
