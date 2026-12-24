import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsSzz149

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-szz-149.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton Sarajevo Zakon o socijalnoj zaštiti čl. 149 st. 1–2: pay compensation of an employed mother, by the months of employment before maternity leave.

* act: Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25; jurisdiction `canton-sarajevo`, rank `law`;
  version: the corpus text of 38/14 with the amendments to 13/25 applied (čl. 149 as 13/25 čl. 3 replaced it).
* situation: An employed mother on maternity leave whose employer pays her no compensation (čl. 149 st. 3), by the whole months of employment and insurance before the leave.
* measures: mjeseci zaposlenja prije porodiljskog odsustva (mjesec; čl. 149 st. 1: "najmanje 12 mjeseci prije odlaska na porodiljsko odsustvo ima zaključen ugovor o radu").
* gap domain: every employed mother absent from work because of pregnancy, birth and care of the child (čl. 148 st. 1) (čl. 148 st. 1: "može ostvariti pravo na naknadu umjesto plaće").
* reading: The grid counts whole months of employment before the leave; 'najmanje 12 mjeseci' is 12 or more (ge), 'manje od 12 mjeseci' is below 12 (lt).
* reading: The two rules give a right to a fixed amount, which the authority must grant: read as fixing the share, not as a choice.
* reading: Mothers whose employer pays the compensation (st. 3) are left out of the situation type, for both rules alike.
* not modelled (unsupported): čl. 153 st. 1, "utvrđuje se u iznosu od 30% prosječne plaće": a share of another pay (the canton's average), for half-time work after the leave: another case and a computed amount.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsSzz149

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the pay compensation as a share of the lowest federal pay. -/
inductive Outcome where
  /-- 60% najniže federalne plaće -/
  | p60
  /-- 30% najniže federalne plaće -/
  | p30
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "mjeseci zaposlenja prije porodiljskog odsustva", unit := "mjesec" }]

/-- čl. 149 st. 1, its own conditions: "Žena - majka u radnom odnosu koja najmanje 12 mjeseci prije odlaska na porodiljsko odsustvo ima zaključen ugovor o radu ili rješenje o zasnivanju radnog odnosa i prijavu na obavezno osiguranje po osnovu radnog odnosa, u skladu sa uslovima propisanim ovim zakonom, ostvaruje naknadu plaće u iznosu 60% najniže federalne plaće." -/
def c149_1 : FRule Features Outcome :=
  ⟨"čl. 149 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .ge 12 "mjesec"))⟩], Outcome.p60⟩
def g149_1 : FRule Features Outcome := c149_1
/-- čl. 149 st. 2, its own conditions: "Žena - majka u radnom odnosu koja manje od 12 mjeseci prije odlaska na porodiljsko odsustvo ima zaključen ugovor o radu ili rješenje o zasnivanju radnog odnosa i prijavu na obavezno osiguranje po osnovu radnog odnosa, u skladu sa uslovima propisanim ovim zakonom, ostvaruje naknadu plaće u iznosu 30% najniže federalne plaće." -/
def c149_2 : FRule Features Outcome :=
  ⟨"čl. 149 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .lt 12 "mjesec"))⟩], Outcome.p30⟩
def g149_2 : FRule Features Outcome := c149_2

def rules : List (FRule Features Outcome) :=
  [g149_1, g149_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every employed mother absent from work because of pregnancy, birth and care of the child (čl. 148 st. 1). -/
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

theorem text_reach_c149_1 : Text.g149_1.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g149_1.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c149_2 : Text.g149_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g149_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsSzz149
