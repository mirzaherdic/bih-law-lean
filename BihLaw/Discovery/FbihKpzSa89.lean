import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKpzSa89

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kpz-sa-89.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

House rules of the prison in Sarajevo čl. 89 st. 1: part of the sentence to be served before the first benefit outside the prison, by the sentence, the offence and the person.

* act: Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo, not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024; jurisdiction `fbih`, rank `bylaw`;
  version: the text of 4. 10. 2024.
* situation: A prisoner who asks for a benefit used outside the prison, by the length of the sentence in years, the offence and the person.
* measures: trajanje kazne zatvora (godina; čl. 89 st. 1 tač. b: "Nakon izdržane jedne trećine izrečene kazne zatvora sljedećim osuđenim osobama osuđenim na kaznu zatvora od 5 do 10 godina koje nisu počinile krivična djela iz tačke a), alineja 1) i 2) i koje nisu višestruki povratnici, alkoholičari i ovisnici o drogama").
* feature `listed` (yes/no): krivično djelo iz tačke a) alineja 1) (čl. 89 st. 1 tač. a 1: "za krivično djelo genocida, zločina protiv čovječnosti, ratnog zločina, terorizma").
* feature `risk` (yes/no): alkoholičar, ovisnik o drogama ili višestruki povratnik (čl. 89 st. 1 tač. a 3: "Alkoholičarima, ovisnicima o drogama i višestrukim povratnicima").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: čl. 89 st. 2 is a residual rule ('ostalim osuđenim osobama', after a quarter) and takes every case st. 1 leaves.
* reading: 'od 5 do 10 godina' includes both ends; tač. a 1) says 'do 10', 2) 'dužu od 10'.
* reading: 'alineja 1) i 2)': 2) names a length and no offence, so only the offences of 1) are meant.
* reading: 'i' in the list of persons (alcoholics, addicts, repeat offenders) joins kinds of persons, as 'ili' in čl. 90 st. 1 c of the law.
* reading: Tač. a) is one rule with three alternatives, its items 1) to 3): the outcome stands in their common lead-in ('Nakon izdržane jedne polovine …').
* not modelled (unsupported): čl. 89 st. 2, "Nakon izdržane jedne četvrtine izrečene kazne zatvora ostalim osuđenim osobama.": 'ostalim osuđenim osobama': a residual rule without a condition of its own.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKpzSa89

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo (not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo iz tačke a) alineja 1) (čl. 89 st. 1 tač. a 1: "za krivično djelo genocida, zločina protiv čovječnosti, ratnog zločina, terorizma") -/
  listed : Bool
  /-- alkoholičar, ovisnik o drogama ili višestruki povratnik (čl. 89 st. 1 tač. a 3: "Alkoholičarima, ovisnicima o drogama i višestrukim povratnicima") -/
  risk : Bool
  deriving DecidableEq, Repr

/-- listed = false, risk = false -/
def a0 : Features := ⟨false, false⟩
/-- listed = false, risk = true -/
def a1 : Features := ⟨false, true⟩
/-- listed = true, risk = false -/
def a2 : Features := ⟨true, false⟩
/-- listed = true, risk = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the part of the sentence before which no benefit is granted. -/
inductive Outcome where
  /-- jedne polovine -/
  | half
  /-- jedne trećine -/
  | third
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne zatvora", unit := "godina" }]

/-- čl. 89 st. 1 tač. a, its own conditions: "Nakon izdržane jedne polovine izrečene kazne zatvora sljedećim osuđenim osobama:
1) Osobama osuđenim na kaznu zatvora do 10 godina za krivično djelo genocida, zločina protiv čovječnosti, ratnog zločina, terorizma" | "2) Svim osobama osuđenim na kaznu zatvora dužu od 10 godina, bez obzira na vrstu krivičnog djela" | "3) Alkoholičarima, ovisnicima o drogama i višestrukim povratnicima" -/
def c89_1_a : FRule Features Outcome :=
  ⟨"čl. 89 st. 1 tač. a", [⟨fun f => decide (f.listed = true), (.atom (.cmp 0 .le 10 "godina"))⟩, ⟨fun _ => true, (.atom (.cmp 0 .gt 10 "godina"))⟩, ⟨fun f => decide (f.risk = true), .always⟩], Outcome.half⟩
def g89_1_a : FRule Features Outcome := c89_1_a
/-- čl. 89 st. 1 tač. b, its own conditions: "Nakon izdržane jedne trećine izrečene kazne zatvora sljedećim osuđenim osobama osuđenim na kaznu zatvora od 5 do 10 godina koje nisu počinile krivična djela iz tačke a), alineja 1) i 2) i koje nisu višestruki povratnici, alkoholičari i ovisnici o drogama" -/
def c89_1_b : FRule Features Outcome :=
  ⟨"čl. 89 st. 1 tač. b", [⟨fun f => decide (f.listed = false) && decide (f.risk = false), (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.third⟩
def g89_1_b : FRule Features Outcome := c89_1_b

def rules : List (FRule Features Outcome) :=
  [g89_1_a, g89_1_b]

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

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c89_1_a : Text.g89_1_a.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g89_1_a.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c89_1_b : Text.g89_1_b.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g89_1_b.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihKpzSa89
