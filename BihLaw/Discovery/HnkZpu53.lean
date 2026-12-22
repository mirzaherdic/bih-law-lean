import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.HnkZpu53

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/hnk-zpu-53.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

HNK Zakon o prostornom uređenju čl. 53 st. 1–2: which body issues the urban planning consent, by whether the building or intervention is of significance for the Županija, runs over two or more local self-government units, or may considerably affect the environment.

* act: Zakon o prostornom uređenju, Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25; jurisdiction `canton-hercegovacko-neretvanski`, rank `law`;
  version: the corpus text of 4/04 with 4/14 and 16/25 applied (not an official consolidated text; čl. 53 is 4/04 text).
* situation: A request for an urban planning consent (urbanistička suglasnost) in Hercegovačko-neretvanska županija, by the three cases čl. 53 st. 2 lists for the Ministry.
* measures: .
* feature `znacaj` (yes/no): građevina ili zahvat od značenja za Županiju (the Government's regulation of st. 3) (čl. 53 st. 2: "zahvate u prostoru od značenja za Županiju").
* feature `vise` (yes/no): na prostorima dviju ili više jedinica lokalne samouprave (čl. 53 st. 2: "na prostorima dviju ili više jedinica lokalne samouprave").
* feature `okolis` (yes/no): može u znatnoj mjeri utjecati na okoliš Županije (the Government's regulation of st. 3) (čl. 53 st. 2: "koji mogu u znatnoj mjeri utjecati na okoliš Županije").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: čl. 53 st. 1 is the general rule for every urban planning consent, so a gap search over the features would list no case without a body.
* exception read: čl. 53 st. 1 does not apply where znacaj = true (čl. 53 st. 2: "Iznimno od stavka 1. ovoga članka, Ministarstvo"): st. 2 says expressly that it is an exception from st. 1 ('Iznimno od stavka 1.'), so st. 1 does not govern the cases st. 2 lists
* exception read: čl. 53 st. 1 does not apply where vise = true (čl. 53 st. 2: "Iznimno od stavka 1. ovoga članka, Ministarstvo"): st. 2 says expressly that it is an exception from st. 1 ('Iznimno od stavka 1.'), so st. 1 does not govern the cases st. 2 lists
* exception read: čl. 53 st. 1 does not apply where okolis = true (čl. 53 st. 2: "Iznimno od stavka 1. ovoga članka, Ministarstvo"): st. 2 says expressly that it is an exception from st. 1 ('Iznimno od stavka 1.'), so st. 1 does not govern the cases st. 2 lists
* reading: 'od značenja za Županiju' and the works that may considerably affect the environment are yes/no features fixed by the Government's regulation of čl. 53 st. 3, not in corpus/; the answers hold for any such list.
* reading: The three indents of st. 2 are alternatives with one outcome, the Ministry, and may overlap; they are written as one rule.
* reading: The outcomes exclude each other for one consent (Outcomes.exact): each paragraph names the one body that issues it ('izdaje'). In st. 2 the local body gives an opinion only.
* not modelled (unsupported): čl. 76, "gradnjom za koju urbanističku suglasnost izdaje Ministarstvo ili služba za upravu jedinice lokalne samouprave uz prethodno pribavljenu suglasnost Ministarstva": the inspector's competence, another outcome; it names a consent of the unit's service with the Ministry's prior consent, which čl. 53 does not provide for (leads file).
* not modelled (unsupported): čl. 51 st. 5, "zahtjev za izdavanjem urbanističke suglasnosti ne mora se podnositi za građevinu koja se namjerava graditi u urbanim cjelinama gdje su donijeti detaljni planovi uređenja prostora": whether a consent is needed at all, compared with the Zakon o gradnji (another act) by reading.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.HnkZpu53

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju (Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- građevina ili zahvat od značenja za Županiju (the Government's regulation of st. 3) (čl. 53 st. 2: "zahvate u prostoru od značenja za Županiju") -/
  znacaj : Bool
  /-- na prostorima dviju ili više jedinica lokalne samouprave (čl. 53 st. 2: "na prostorima dviju ili više jedinica lokalne samouprave") -/
  vise : Bool
  /-- može u znatnoj mjeri utjecati na okoliš Županije (the Government's regulation of st. 3) (čl. 53 st. 2: "koji mogu u znatnoj mjeri utjecati na okoliš Županije") -/
  okolis : Bool
  deriving DecidableEq, Repr

/-- znacaj = false, vise = false, okolis = false -/
def a0 : Features := ⟨false, false, false⟩
/-- znacaj = false, vise = false, okolis = true -/
def a1 : Features := ⟨false, false, true⟩
/-- znacaj = false, vise = true, okolis = false -/
def a2 : Features := ⟨false, true, false⟩
/-- znacaj = false, vise = true, okolis = true -/
def a3 : Features := ⟨false, true, true⟩
/-- znacaj = true, vise = false, okolis = false -/
def a4 : Features := ⟨true, false, false⟩
/-- znacaj = true, vise = false, okolis = true -/
def a5 : Features := ⟨true, false, true⟩
/-- znacaj = true, vise = true, okolis = false -/
def a6 : Features := ⟨true, true, false⟩
/-- znacaj = true, vise = true, okolis = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- the body that issues the urban planning consent: the local self-government unit's administrative body on whose area the building is requested, or the Ministry. -/
inductive Outcome where
  /-- tijelo uprave jedinice lokalne samouprave -/
  | lokalno
  /-- Ministarstvo -/
  | ministarstvo
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 53 st. 1, its own conditions: "Urbanističku suglasnost izdaje tijelo uprave jedinice lokalne samouprave, nadležno za poslove prostornog uređenja, na čijem se području zahtijeva gradnja." -/
def c53_1 : FRule Features Outcome :=
  ⟨"čl. 53 st. 1", [⟨fun _ => true, .always⟩], Outcome.lokalno⟩
/-- čl. 53 st. 1 as the grid takes it, minus its exceptions (čl. 53 st. 2: "Iznimno od stavka 1. ovoga članka, Ministarstvo"; čl. 53 st. 2: "Iznimno od stavka 1. ovoga članka, Ministarstvo"; čl. 53 st. 2: "Iznimno od stavka 1. ovoga članka, Ministarstvo"). -/
def g53_1 : FRule Features Outcome := c53_1.minus [(fun f => decide (f.znacaj = true)), (fun f => decide (f.vise = true)), (fun f => decide (f.okolis = true))]
/-- čl. 53 st. 2, its own conditions: "Iznimno od stavka 1. ovoga članka, Ministarstvo, nakon pribavljenog mišljenju tijela uprave jedinice lokalne samouprave mjerodavnog za poslove prostornog uređenja, izdaje urbanističku suglasnost za:
- izgradnju građevina, odnosno za zahvate u prostoru od značenja za Županiju" | "- izgradnju građevina, odnosno za zahvate u prostoru koji će se odvijati na prostorima dviju ili više jedinica lokalne samouprave" | "- izgradnju i obavljanje djelatnosti i zahvata koji mogu u znatnoj mjeri utjecati na okoliš Županije" -/
def c53_2 : FRule Features Outcome :=
  ⟨"čl. 53 st. 2", [⟨fun f => decide (f.znacaj = true), .always⟩, ⟨fun f => decide (f.vise = true), .always⟩, ⟨fun f => decide (f.okolis = true), .always⟩], Outcome.ministarstvo⟩
def g53_2 : FRule Features Outcome := c53_2

def rules : List (FRule Features Outcome) :=
  [g53_1, g53_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 53 st. 1, its own conditions: "Urbanističku suglasnost izdaje tijelo uprave jedinice lokalne samouprave, nadležno za poslove prostornog uređenja, na čijem se području zahtijeva gradnja." -/
def c53_1 : FRule Features Outcome :=
  ⟨"čl. 53 st. 1", [⟨fun _ => true, .always⟩], Outcome.lokalno⟩
def g53_1 : FRule Features Outcome := c53_1
/-- čl. 53 st. 2, its own conditions: "Iznimno od stavka 1. ovoga članka, Ministarstvo, nakon pribavljenog mišljenju tijela uprave jedinice lokalne samouprave mjerodavnog za poslove prostornog uređenja, izdaje urbanističku suglasnost za:
- izgradnju građevina, odnosno za zahvate u prostoru od značenja za Županiju" | "- izgradnju građevina, odnosno za zahvate u prostoru koji će se odvijati na prostorima dviju ili više jedinica lokalne samouprave" | "- izgradnju i obavljanje djelatnosti i zahvata koji mogu u znatnoj mjeri utjecati na okoliš Županije" -/
def c53_2 : FRule Features Outcome :=
  ⟨"čl. 53 st. 2", [⟨fun f => decide (f.znacaj = true), .always⟩, ⟨fun f => decide (f.vise = true), .always⟩, ⟨fun f => decide (f.okolis = true), .always⟩], Outcome.ministarstvo⟩
def g53_2 : FRule Features Outcome := c53_2

def rules : List (FRule Features Outcome) :=
  [g53_1, g53_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c53_1 : Text.g53_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g53_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c53_2 : Text.g53_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g53_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 53 st. 1", "čl. 53 st. 2"),
      ([], "čl. 53 st. 2", "čl. 53 st. 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 53 st. 1", "čl. 53 st. 2"),
      ([], "čl. 53 st. 2", "čl. 53 st. 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 53 st. 1", "čl. 53 st. 2"),
      ([], "čl. 53 st. 2", "čl. 53 st. 1")] := by decide

/-- Noexc, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) =
    .found [([], "čl. 53 st. 1", "čl. 53 st. 2"),
      ([], "čl. 53 st. 2", "čl. 53 st. 1")] := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 53 st. 1", "čl. 53 st. 2"),
      ([], "čl. 53 st. 2", "čl. 53 st. 1")] := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 53 st. 1", "čl. 53 st. 2"),
      ([], "čl. 53 st. 2", "čl. 53 st. 1")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 53 st. 1", "čl. 53 st. 2"),
      ([], "čl. 53 st. 2", "čl. 53 st. 1")] := by decide

theorem noexc_reach_c53_1 : Noexc.g53_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g53_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c53_2 : Noexc.g53_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g53_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A request for an urban planning consent (urbanistička suglasnost) in Hercegovačko-neretvanska županija, by the three cases čl. 53 st. 2 lists for the Ministry. -/
structure UrbanConsent where
  /-- građevina ili zahvat od značenja za Županiju (the Government's regulation of st. 3) -/
  znacaj : Bool
  /-- na prostorima dviju ili više jedinica lokalne samouprave -/
  vise : Bool
  /-- može u znatnoj mjeri utjecati na okoliš Županije (the Government's regulation of st. 3) -/
  okolis : Bool
  deriving DecidableEq, Repr

/-- The measures of a `UrbanConsent`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading UrbanConsent where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `UrbanConsent`. -/
def feat (s : UrbanConsent) : Features := ⟨s.znacaj, s.vise, s.okolis⟩

/-- čl. 53 st. 1, a duty with its exceptions čl. 53 st. 2, čl. 53 st. 2, čl. 53 st. 2. -/
abbrev n_c53_1 : Norm UrbanConsent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 53 st. 1") Text.c53_1 [(src "čl. 53 st. 2", fun f => decide (f.znacaj = true)), (src "čl. 53 st. 2", fun f => decide (f.vise = true)), (src "čl. 53 st. 2", fun f => decide (f.okolis = true))]

/-- čl. 53 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c53_2 : Norm UrbanConsent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 53 st. 2") Text.c53_2 []

/-- Without the exceptions čl. 53 st. 1 and čl. 53 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c53_1_c53_2 : ∀ s, ¬ Collide n_c53_1 n_c53_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.HnkZpu53
