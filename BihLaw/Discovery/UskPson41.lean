import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskPson41

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-pson-41.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Pedagoški standardi i normativi za osnovno obrazovanje čl. 41 st. 4 tač. a, b, d, e: an incumbent school secretary or bookkeeper with a IV-level qualification, by years of work experience.

* act: Pedagoški standardi i normativi za osnovno obrazovanje, Službeni glasnik Unsko-sanskog kantona 20/24; jurisdiction `canton-unsko-sanski`, rank `bylaw`;
  version: 20/24 as published (no amending act found, BIH-0270).
* situation: A person found in the post of school secretary or bookkeeper (zatečen na poslovima) with a IV-level qualification, by the post and the years of work experience.
* measures: radno iskustvo (godina; čl. 41 st. 4 tač. a: "sa preko 25 godina radnog iskustva").
* feature `post` (`sekretar` (Sekretar), `knjigovodja` (Knjigovođa)): poslovi na kojima je zatečen (čl. 41 st. 1: "Sekretar-blagajnik 1 Knjigovođa 0,33-1").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every incumbent secretary or bookkeeper with a IV-level qualification: tač. a and d give those 'sa preko 25 godina' the right to keep the post and tač. b and e oblige those 's manje od 25 godina' to requalify, so the paragraph settles the position of each such incumbent (čl. 41 st. 4 tač. a: "Sekretar zatečen na poslovima i zadacima sekretara škole sa IV stepenom stručne spreme").
* reading: Measure: the incumbent's work experience in whole years. 'sa preko 25 godina' is strictly above 25 (MH-508) and 's manje od 25 godina' strictly below, as the words say; the same bylaw writes 'do' and 'od' where it means inclusive bounds (čl. 40 st. 5, čl. 41 st. 3), so neither endpoint is read as inclusive here. Counted in months or days the hole is still the single value of exactly 25 years: both bands use the same number with strict endpoints, so it is not an artefact of the unit.
* reading: Tač. b and e refer back to the incumbents of tač. a and d ('iz prethodnog stava', 'iz stava 4'): the same IV-level incumbents.
* reading: The outcome is the incumbent's position under the bylaw; the right to keep the post (a permission, 'ima pravo') and the duty to requalify within four years answer the same question for the same person, and only one applies. The search here is for a gap; an overlap is impossible by the endpoints.
* reading: The law's own transitional rule for secretaries (Zakon o osnovnom odgoju i obrazovanju čl. 167, BIH-0285) is another act and not searched here.
* not modelled (unsupported): čl. 41 st. 4 tač. a, "Za obavljanje poslova sekretara škole potreban je VI ili VII stepen stručne spreme (pravni ili ekonomski).": the qualification required for the post: no measure; its incumbents with a lower qualification are what the rules sort.
* not modelled (unsupported): čl. 41 st. 4 tač. c, "Za obavljanje poslova knjigovođe potreban je VI ili VII stepen stručne spreme ekonomskog smjera.": the qualification required for the post: no measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskPson41

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

/-- poslovi na kojima je zatečen (čl. 41 st. 1: "Sekretar-blagajnik 1 Knjigovođa 0,33-1"). -/
inductive Post where
  /-- Sekretar (čl. 41 st. 4 tač. a) -/
  | sekretar
  /-- Knjigovođa (čl. 41 st. 4 tač. d) -/
  | knjigovodja
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- poslovi na kojima je zatečen (čl. 41 st. 1: "Sekretar-blagajnik 1 Knjigovođa 0,33-1") -/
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

/-- čl. 41 st. 4 tač. a, its own conditions: "Sekretar zatečen na poslovima i zadacima sekretara škole sa IV stepenom stručne spreme sa preko 25 godina radnog iskustva ima pravo zadržati poziciju." -/
def c41_4_a : FRule Features Outcome :=
  ⟨"čl. 41 st. 4 tač. a", [⟨fun f => decide (f.post = .sekretar), (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.zadrzava⟩
def g41_4_a : FRule Features Outcome := c41_4_a
/-- čl. 41 st. 4 tač. b, its own conditions: "Sekretar iz prethodnog stava s manje od 25 godina radnog iskustva obavezan je u roku od četiri godine steći kvalifikaciju u skladu s ovim pedagoškim standardima." -/
def c41_4_b : FRule Features Outcome :=
  ⟨"čl. 41 st. 4 tač. b", [⟨fun f => decide (f.post = .sekretar), (.atom (.cmp 0 .lt 25 "godina"))⟩], Outcome.stjece⟩
def g41_4_b : FRule Features Outcome := c41_4_b
/-- čl. 41 st. 4 tač. d, its own conditions: "Knjigovođa zatečen na poslovima i zadacima knjigovođe sa IV stepenom stručne spreme sa preko 25 godina radnog iskustva ima pravo zadržati poziciju." -/
def c41_4_d : FRule Features Outcome :=
  ⟨"čl. 41 st. 4 tač. d", [⟨fun f => decide (f.post = .knjigovodja), (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.zadrzava⟩
def g41_4_d : FRule Features Outcome := c41_4_d
/-- čl. 41 st. 4 tač. e, its own conditions: "Knjigovođa iz stava 4 s manje od 25 godina radnog iskustva obavezan je u roku od četiri godine steći kvalifikaciju u skladu s ovim pedagoškim standardima." -/
def c41_4_e : FRule Features Outcome :=
  ⟨"čl. 41 st. 4 tač. e", [⟨fun f => decide (f.post = .knjigovodja), (.atom (.cmp 0 .lt 25 "godina"))⟩], Outcome.stjece⟩
def g41_4_e : FRule Features Outcome := c41_4_e

def rules : List (FRule Features Outcome) :=
  [g41_4_a, g41_4_b, g41_4_d, g41_4_e]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every incumbent secretary or bookkeeper with a IV-level qualification: tač. a and d give those 'sa preko 25 godina' the right to keep the post and tač. b and e oblige those 's manje od 25 godina' to requalify, so the paragraph settles the position of each such incumbent. -/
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

theorem text_reach_c41_4_a : Text.g41_4_a.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_4_a.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_4_b : Text.g41_4_b.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_4_b.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_4_d : Text.g41_4_d.Holds a1 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_4_d.cond a1) = .found [[26]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_4_e : Text.g41_4_e.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_4_e.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskPson41
