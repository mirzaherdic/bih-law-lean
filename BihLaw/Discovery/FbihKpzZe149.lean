import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKpzZe149

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kpz-ze-149.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

House rules of the prison in Zenica čl. 149: who decides on damage a prisoner does not agree to pay, by its amount.

* act: Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica, not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017; jurisdiction `fbih`, rank `bylaw`;
  version: the text of 7. 12. 2017.
* situation: Damage a prisoner caused and does not agree to pay, by its amount in KM.
* measures: visina štete (KM; čl. 149 st. 1: "visina štete ne prelazi iznos od 300,00 KM").
* gap domain: every damage caused on purpose or by gross negligence that the prisoner does not agree to pay (čl. 145 st. 1: "Ako osuđena osoba prouzrokuje štetu Zavodu namjerno ili grubom nepažnjom dužna je istu nadoknaditi.").
* reading: Both paragraphs apply only when the prisoner does not agree to pay; the situation is restricted to that case for both alike.
* reading: Amounts are counted in whole KM; an amount of 300 KM and some fening behaves like 301.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKpzZe149

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica (not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica",
    gazette := "not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- how the damage is collected. -/
inductive Outcome where
  /-- donosi rješenje o naplati -/
  | director
  /-- pokrenuti postupak kod nadležnog suda -/
  | court
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "visina štete", unit := "KM" }]

/-- čl. 149 st. 1, its own conditions: "Ako visina štete ne prelazi iznos od 300,00 KM i ako osuđena osoba ne pristaje da je izmiri, direktor Zavoda donosi rješenje o naplati na osnovu zapisnika Komisije." -/
def c149_1 : FRule Features Outcome :=
  ⟨"čl. 149 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 300 "KM"))⟩], Outcome.director⟩
def g149_1 : FRule Features Outcome := c149_1
/-- čl. 149 st. 2, its own conditions: "Ako je visina štete pojedinačno veća od 300,00 KM i ako osuđena osoba ne pristaje da izvrši uplatu novčanih sredstava, Zavod će pokrenuti postupak kod nadležnog suda za naknadu štete." -/
def c149_2 : FRule Features Outcome :=
  ⟨"čl. 149 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 300 "KM"))⟩], Outcome.court⟩
def g149_2 : FRule Features Outcome := c149_2

def rules : List (FRule Features Outcome) :=
  [g149_1, g149_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every damage caused on purpose or by gross negligence that the prisoner does not agree to pay. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c149_1 : Text.g149_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g149_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c149_2 : Text.g149_2.Holds a0 (Logic.vecFun [301]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g149_2.cond a0) = .found [[301]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihKpzZe149
