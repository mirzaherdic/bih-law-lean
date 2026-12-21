import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhZpu50

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-zpu-50.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽZH Zakon o prostornom uređenju čl. 50 st. 1–3 tač. a: which body issues the location permit, by whether the work is planned in the area of several municipalities and whether it is a building for which the Ministry issues the building permit (Zakon o građenju čl. 47).

* act: Zakon o prostornom uređenju, Narodne novine Županije Zapadnohercegovačke 7/24, 23/25; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: the corpus text of 7/24 with the Zakon o izmjenama i dopunama 23/25 applied (not an official consolidated text; čl. 50 as 23/25 čl. 3 replaced it, in force 29. 10. 2025).
* situation: A request for a location permit for an intervention in space (zahvat u prostoru) in Županija Zapadnohercegovačka that is not a mining or geological work of čl. 50 st. 3 tač. b, and for which the Ministry has not transferred its competence under čl. 50 st. 5, by whether the intervention is planned in the area of several municipalities (čl. 50 st. 2) and whether it is a building for which the Ministry issues the building permit (čl. 50 st. 3 tač. a, with the list of the Zakon o građenju čl. 47).
* measures: .
* feature `vise` (yes/no): zahvat u prostoru koji se planira izvesti na području više općina (čl. 50 st. 2: "za zahvate u prostoru koji se planiraju izvesti na području više općina").
* feature `ministarstvo` (yes/no): objekt za koji građevnu dozvolu izdaje Ministarstvo (čl. 50 st. 3 tač. a: "za objekte za koje građevnu dozvolu izdaje Ministarstvo").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: čl. 50 st. 1 is the general rule for every location permit ('ako ovim ili posebnim zakonom nije drugačije određeno'), so every request has a body by st. 1 unless an exception applies; a gap search over the two features would list no case st. 1 does not reach.
* exception read: čl. 50 st. 1 does not apply where vise = true (čl. 50 st. 2: "Lokacijsku dozvolu za zahvate u prostoru koji se planiraju izvesti na području više općina izdaje nadležna gradska odnosno općinska služba, kojoj je podnesen zahtjev"): st. 1 yields to what 'ovim ili posebnim zakonom' determines otherwise; st. 2 names the body for interventions planned in the area of several municipalities, so st. 1 governs the interventions in one municipality only
* exception read: čl. 50 st. 1 does not apply where ministarstvo = true (čl. 50 st. 3: "Iznimno od stavka (1) ovog članka Ministarstvo"): st. 3 says expressly that it is an exception from st. 1 ('Iznimno od stavka (1)'), so st. 1 does not govern the buildings of st. 3 tač. a
* reading: Every situation is a request for a location permit for an intervention that is not a mining or geological work of st. 3 tač. b (another list, with the 25 ha bound and the reservation for works 'regulirani drugim propisima') and for which the Ministry has not used its power of st. 5 to transfer its competence for a single intervention; these restrictions apply to every rule alike.
* reading: Whether the intervention is planned in several municipalities and whether it is a building whose building permit the Ministry issues (the Zakon o građenju čl. 47 st. 1–2, e.g. a regional road, a power line of 35 to 220 kV, a regional gas pipeline) are yes/no features with the paragraphs' own words. The two cross: a regional road or a power line commonly runs through several municipalities, a sports aerodrome or a power plant of 10 MW may lie in one, and a local road may cross a municipal boundary.
* reading: The outcomes exclude each other for one location permit (Outcomes.exact): each paragraph names the one body that issues it ('izdaje'). st. 2 gives the permit to the city/municipal service to which the request was submitted, in agreement with the other services; st. 3 gives it to the Ministry, after the opinion of the competent city/municipal service.
* reading: st. 3 is an exception from st. 1 only ('Iznimno od stavka (1) ovog članka'); it names no exception from st. 2, and st. 2 names no exception for the buildings of st. 3. Both paragraphs stand in čl. 50 as 23/25 replaced it, so neither is later. Whether st. 2 is a part of the municipal competence of st. 1 that the exception of st. 3 reaches is a reading the text does not settle (as in BIH-0547, where the USK law excepted from one item only).
* not modelled (unsupported): čl. 50 st. 3 tač. b, "za geološka istraživanja u svrhu eksploatacije mineralnih sirovina do 25 hektara": mining and geological works are another list (hectares are not a unit the grid takes, and works 'regulirani drugim propisima' are excepted); not in the situation type.
* not modelled (unsupported): čl. 50 st. 5, "Ministarstvo može prenijeti nadležnost za izdavanje lokacijske dozvole nadležnoj gradskoj odnosno općinskoj službi": a power of the Ministry for single interventions, which decides the body by its own act; transferred cases are left out of the situation type.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhZpu50

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju (Narodne novine Županije Zapadnohercegovačke 7/24, 23/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- zahvat u prostoru koji se planira izvesti na području više općina (čl. 50 st. 2: "za zahvate u prostoru koji se planiraju izvesti na području više općina") -/
  vise : Bool
  /-- objekt za koji građevnu dozvolu izdaje Ministarstvo (čl. 50 st. 3 tač. a: "za objekte za koje građevnu dozvolu izdaje Ministarstvo") -/
  ministarstvo : Bool
  deriving DecidableEq, Repr

/-- vise = false, ministarstvo = false -/
def a0 : Features := ⟨false, false⟩
/-- vise = false, ministarstvo = true -/
def a1 : Features := ⟨false, true⟩
/-- vise = true, ministarstvo = false -/
def a2 : Features := ⟨true, false⟩
/-- vise = true, ministarstvo = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the body that issues the location permit: the city/municipal service on whose area the intervention is planned, the city/municipal service to which the request was submitted (in agreement with the services of the other units), or the Ministry. -/
inductive Outcome where
  /-- na čijem se području planira zahvat u prostoru -/
  | sluzbaPodrucja
  /-- kojoj je podnesen zahtjev za izdavanje lokacijske dozvole -/
  | sluzbaZahtjeva
  /-- Ministarstvo -/
  | ministarstvo
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 50 st. 1, its own conditions: "Lokacijsku dozvolu izdaje gradska odnosno općinska služba uprave nadležna za poslove prostornog uređenja na čijem se području planira zahvat u prostoru (u daljnjem tekstu: nadležna gradska odnosno općinska služba), ako ovim ili posebnim zakonom nije drugačije određeno." -/
def c50_1 : FRule Features Outcome :=
  ⟨"čl. 50 st. 1", [⟨fun _ => true, .always⟩], Outcome.sluzbaPodrucja⟩
/-- čl. 50 st. 1 as the grid takes it, minus its exceptions (čl. 50 st. 2: "Lokacijsku dozvolu za zahvate u prostoru koji se planiraju izvesti na području više općina izdaje nadležna gradska odnosno općinska služba, kojoj je podnesen zahtjev"; čl. 50 st. 3: "Iznimno od stavka (1) ovog članka Ministarstvo"). -/
def g50_1 : FRule Features Outcome := c50_1.minus [(fun f => decide (f.vise = true)), (fun f => decide (f.ministarstvo = true))]
/-- čl. 50 st. 2, its own conditions: "Lokacijsku dozvolu za zahvate u prostoru koji se planiraju izvesti na području više općina izdaje nadležna gradska odnosno općinska služba, kojoj je podnesen zahtjev za izdavanje lokacijske dozvole, u suglasnosti s nadležnim službama ostalih jedinica lokalne samouprave na području kojih se planira zahvat u prostoru." -/
def c50_2 : FRule Features Outcome :=
  ⟨"čl. 50 st. 2", [⟨fun f => decide (f.vise = true), .always⟩], Outcome.sluzbaZahtjeva⟩
def g50_2 : FRule Features Outcome := c50_2
/-- čl. 50 st. 3 tač. a, its own conditions: "a) za objekte za koje građevnu dozvolu izdaje Ministarstvo," -/
def c50_3_a : FRule Features Outcome :=
  ⟨"čl. 50 st. 3 tač. a", [⟨fun f => decide (f.ministarstvo = true), .always⟩], Outcome.ministarstvo⟩
def g50_3_a : FRule Features Outcome := c50_3_a

def rules : List (FRule Features Outcome) :=
  [g50_1, g50_2, g50_3_a]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 50 st. 1, its own conditions: "Lokacijsku dozvolu izdaje gradska odnosno općinska služba uprave nadležna za poslove prostornog uređenja na čijem se području planira zahvat u prostoru (u daljnjem tekstu: nadležna gradska odnosno općinska služba), ako ovim ili posebnim zakonom nije drugačije određeno." -/
def c50_1 : FRule Features Outcome :=
  ⟨"čl. 50 st. 1", [⟨fun _ => true, .always⟩], Outcome.sluzbaPodrucja⟩
def g50_1 : FRule Features Outcome := c50_1
/-- čl. 50 st. 2, its own conditions: "Lokacijsku dozvolu za zahvate u prostoru koji se planiraju izvesti na području više općina izdaje nadležna gradska odnosno općinska služba, kojoj je podnesen zahtjev za izdavanje lokacijske dozvole, u suglasnosti s nadležnim službama ostalih jedinica lokalne samouprave na području kojih se planira zahvat u prostoru." -/
def c50_2 : FRule Features Outcome :=
  ⟨"čl. 50 st. 2", [⟨fun f => decide (f.vise = true), .always⟩], Outcome.sluzbaZahtjeva⟩
def g50_2 : FRule Features Outcome := c50_2
/-- čl. 50 st. 3 tač. a, its own conditions: "a) za objekte za koje građevnu dozvolu izdaje Ministarstvo," -/
def c50_3_a : FRule Features Outcome :=
  ⟨"čl. 50 st. 3 tač. a", [⟨fun f => decide (f.ministarstvo = true), .always⟩], Outcome.ministarstvo⟩
def g50_3_a : FRule Features Outcome := c50_3_a

def rules : List (FRule Features Outcome) :=
  [g50_1, g50_2, g50_3_a]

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

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 50 st. 2", "čl. 50 st. 3 tač. a"),
      ([], "čl. 50 st. 3 tač. a", "čl. 50 st. 2")] := by decide

theorem text_reach_c50_1 : Text.g50_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c50_2 : Text.g50_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c50_3_a : Text.g50_3_a.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_3_a.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 50 st. 1", "čl. 50 st. 3 tač. a"),
      ([], "čl. 50 st. 3 tač. a", "čl. 50 st. 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 50 st. 1", "čl. 50 st. 2"),
      ([], "čl. 50 st. 2", "čl. 50 st. 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 50 st. 1", "čl. 50 st. 2"),
      ([], "čl. 50 st. 1", "čl. 50 st. 3 tač. a"),
      ([], "čl. 50 st. 2", "čl. 50 st. 1"),
      ([], "čl. 50 st. 2", "čl. 50 st. 3 tač. a"),
      ([], "čl. 50 st. 3 tač. a", "čl. 50 st. 1"),
      ([], "čl. 50 st. 3 tač. a", "čl. 50 st. 2")] := by decide

theorem noexc_reach_c50_1 : Noexc.g50_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g50_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c50_2 : Noexc.g50_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g50_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c50_3_a : Noexc.g50_3_a.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g50_3_a.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A request for a location permit for an intervention in space (zahvat u prostoru) in Županija Zapadnohercegovačka that is not a mining or geological work of čl. 50 st. 3 tač. b, and for which the Ministry has not transferred its competence under čl. 50 st. 5, by whether the intervention is planned in the area of several municipalities (čl. 50 st. 2) and whether it is a building for which the Ministry issues the building permit (čl. 50 st. 3 tač. a, with the list of the Zakon o građenju čl. 47). -/
structure LocationPermitRequest where
  /-- zahvat u prostoru koji se planira izvesti na području više općina -/
  vise : Bool
  /-- objekt za koji građevnu dozvolu izdaje Ministarstvo -/
  ministarstvo : Bool
  deriving DecidableEq, Repr

/-- The measures of a `LocationPermitRequest`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading LocationPermitRequest where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `LocationPermitRequest`. -/
def feat (s : LocationPermitRequest) : Features := ⟨s.vise, s.ministarstvo⟩

/-- čl. 50 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c50_2 : Norm LocationPermitRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 50 st. 2") Text.c50_2 []

/-- čl. 50 st. 3 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c50_3_a : Norm LocationPermitRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 50 st. 3 tač. a") Text.c50_3_a []

/-- čl. 50 st. 1, a duty with its exceptions čl. 50 st. 2, čl. 50 st. 3. -/
abbrev n_c50_1 : Norm LocationPermitRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 50 st. 1") Text.c50_1 [(src "čl. 50 st. 2", fun f => decide (f.vise = true)), (src "čl. 50 st. 3", fun f => decide (f.ministarstvo = true))]

theorem collide_c50_2_c50_3_a : Collide n_c50_2 n_c50_3_a ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 50 st. 2 only, one under čl. 50 st. 3 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c50_2_c50_3_a : GenuineConflictAt n_c50_2 n_c50_3_a ⟨true, true⟩ :=
  ⟨collide_c50_2_c50_3_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 50 st. 1 and čl. 50 st. 3 tač. a collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c50_1_c50_3_a : ∀ s, ¬ Collide n_c50_1 n_c50_3_a s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 50 st. 1 and čl. 50 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c50_1_c50_2 : ∀ s, ¬ Collide n_c50_1 n_c50_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.ZzhZpu50
