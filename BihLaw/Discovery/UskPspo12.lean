import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskPspo12

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-pspo-12.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Pedagoški standardi i normativi za predškolski odgoj i obrazovanje čl. XII st. 4–5 and 7–8: an incumbent secretary or bookkeeper with a IV- or VI-level qualification, by years of work experience.

* act: Pedagoški standardi i normativi za predškolski odgoj i obrazovanje, Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25; jurisdiction `canton-unsko-sanski`, rank `bylaw`;
  version: the corpus text of 27/18 with 31/21, 26/22 and 25/25 applied (not an official consolidated text).
* situation: A person found in the post of secretary(-cashier) or bookkeeper of a preschool institution with a IV- or VI-level qualification, by the post and the years of work experience.
* measures: radno iskustvo (godina; čl. XII st. 4: "sa preko 25 godina radnog iskustva").
* feature `post` (`sekretar` (Sekretar), `knjigovodja` (Knjigovođa)): poslovi na kojima je zatečen (čl. XII st. 3: "Stručna sprema sekretara-blagajnika:").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every incumbent secretary or bookkeeper with a IV- or VI-level qualification: st. 4 and 7 give those 'sa preko 25 godina' the right to keep the post and st. 5 and 8 oblige those 's manje od 25 godina' to requalify (čl. XII st. 4: "Sekretar zatečen na poslovima i zadacima sekretara sa IV i VI stepenom stručne spreme").
* reading: Measure: the incumbent's work experience in whole years; 'sa preko 25 godina' strictly above, 's manje od 25 godina' strictly below, as the words say. The hole at exactly 25 years does not depend on the unit (both bands use the same number with strict endpoints).
* reading: St. 5 and 8 refer back to the incumbents of st. 4 and 7 ('iz prethodnog stava').
* reading: The outcome is the incumbent's position under the bylaw (keep the post by right, or requalify within four years); the search is for a gap.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskPspo12

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pedagoški standardi i normativi za predškolski odgoj i obrazovanje (Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25", article }

/-- poslovi na kojima je zatečen (čl. XII st. 3: "Stručna sprema sekretara-blagajnika:"). -/
inductive Post where
  /-- Sekretar (čl. XII st. 4) -/
  | sekretar
  /-- Knjigovođa (čl. XII st. 7) -/
  | knjigovodja
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- poslovi na kojima je zatečen (čl. XII st. 3: "Stručna sprema sekretara-blagajnika:") -/
  post : Post
  deriving DecidableEq, Repr

/-- post = sekretar -/
def a0 : Features := ⟨.sekretar⟩
/-- post = knjigovodja -/
def a1 : Features := ⟨.knjigovodja⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what the bylaw gives an incumbent with a IV-level qualification: the right to keep the post, or the duty to acquire the prescribed qualification within four years. -/
inductive Outcome where
  /-- ima pravo zadržati poziciju -/
  | zadrzava
  /-- obavezan je u roku od četiri godine steći kvalifikaciju -/
  | stjece
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radno iskustvo", unit := "godina" }]

/-- čl. XII st. 4, its own conditions: "Sekretar zatečen na poslovima i zadacima sekretara sa IV i VI stepenom stručne spreme sa preko 25 godina radnog iskustva ima pravo zadržati poziciju." -/
def cXII_4 : FRule Features Outcome :=
  ⟨"čl. XII st. 4", [⟨fun f => decide (f.post = .sekretar), (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.zadrzava⟩
def gXII_4 : FRule Features Outcome := cXII_4
/-- čl. XII st. 5, its own conditions: "Sekretar iz prethodnog stava s manje od 25 godina radnog iskustva obavezan je u roku od četiri godine steći kvalifikaciju u skladu s ovim pedagoškim standardima." -/
def cXII_5 : FRule Features Outcome :=
  ⟨"čl. XII st. 5", [⟨fun f => decide (f.post = .sekretar), (.atom (.cmp 0 .lt 25 "godina"))⟩], Outcome.stjece⟩
def gXII_5 : FRule Features Outcome := cXII_5
/-- čl. XII st. 7, its own conditions: "Knjigovođa zatečen na poslovima i zadacima knjigovođe sa IV i VI stepenom stručne spreme sa preko 25 godina radnog iskustva ima pravo zadržati poziciju." -/
def cXII_7 : FRule Features Outcome :=
  ⟨"čl. XII st. 7", [⟨fun f => decide (f.post = .knjigovodja), (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.zadrzava⟩
def gXII_7 : FRule Features Outcome := cXII_7
/-- čl. XII st. 8, its own conditions: "Knjigovođa iz prethodnog stava s manje od 25 godina radnog iskustva obavezan je u roku od četiri godine steći kvalifikaciju u skladu s ovim pedagoškim standardima." -/
def cXII_8 : FRule Features Outcome :=
  ⟨"čl. XII st. 8", [⟨fun f => decide (f.post = .knjigovodja), (.atom (.cmp 0 .lt 25 "godina"))⟩], Outcome.stjece⟩
def gXII_8 : FRule Features Outcome := cXII_8

def rules : List (FRule Features Outcome) :=
  [gXII_4, gXII_5, gXII_7, gXII_8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every incumbent secretary or bookkeeper with a IV- or VI-level qualification: st. 4 and 7 give those 'sa preko 25 godina' the right to keep the post and st. 5 and 8 oblige those 's manje od 25 godina' to requalify. -/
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
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[25]] := by decide

/-- Text, a1: values of the domain with no outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .found [[25]] := by decide

theorem text_reach_cXII_4 : Text.gXII_4.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.gXII_4.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

theorem text_reach_cXII_5 : Text.gXII_5.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.gXII_5.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_cXII_7 : Text.gXII_7.Holds a1 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.gXII_7.cond a1) = .found [[26]] by decide)
    (List.Mem.head _)

theorem text_reach_cXII_8 : Text.gXII_8.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.gXII_8.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskPspo12
