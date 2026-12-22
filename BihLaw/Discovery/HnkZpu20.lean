import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.HnkZpu20

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/hnk-zpu-20.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

HNK Zakon o prostornom uređenju čl. 20 st. 2–4: which body adopts an urban plan, by the kind of area (the urban area with the canton's seat, or a settlement of čl. 9) and by whether the spatial plan of a special-features area of the Županija sets the obligation to adopt it.

* act: Zakon o prostornom uređenju, Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25; jurisdiction `canton-hercegovacko-neretvanski`, rank `law`;
  version: the corpus text of 4/04 with 4/14 and 16/25 applied (not an official consolidated text; čl. 9 and čl. 20 are 4/04 text).
* situation: An urban plan (urbanistički plan) that čl. 9 makes mandatory in Hercegovačko-neretvanska županija, by the area it is made for (the urban area of the unit where the canton's seat is, or a settlement of urban type, of special significance for the Županija or whose building a planning document of a wider area provides for) and by whether the obligation to adopt it is set by the spatial plan of a special-features area for the Županija (čl. 14 st. 3, čl. 20 st. 4).
* measures: .
* feature `podrucje` (`sjediste` (alineja 5.), `naselje` (alineja 6.)): the area the urban plan is made for (čl. 9, counted as čl. 20 counts its indents) (čl. 9: "za urbano područje jedinice lokalne samouprave u kojemu je smješteno sjedište Županije - urbanistički plan").
* feature `posebna` (yes/no): obveza donošenja utvrđena prostornim planom područja posebnih obilježja za Županiju (čl. 20 st. 4: "čija je obveza donošenja utvrđena prostornim planom područja posebnih obilježja za Županiju").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: čl. 20 st. 2 and st. 3 name a body for each of the two indents of čl. 9 that require an urban plan, so every situation of the type has one.
* reading: The references 'alineja 5.' and 'alineja 6.' of čl. 20 are counted as čl. 20 counts them: the printed indent 'prostorni planovi općina' of čl. 9 is the end of the indent before it (corpus/notes/canton-hercegovacko-neretvanski.md, meta.json), so alineja 5 is the urban area with the canton's seat and alineja 6 the settlements.
* reading: The urban area with the canton's seat and the settlements of alineja 6 are kept apart (one enum): the seat is a settlement of urban type too, but čl. 9 gives it an indent of its own, read as the special one against alineja 6.
* reading: Whether the spatial plan of a special-features area sets the obligation (čl. 20 st. 4) crosses the area: such a plan 'po potrebi, utvrđuje obvezu izrade urbanističkih i detaljnih planova uređenja prostora za uža područja' (čl. 14 st. 3), and a narrower area within it may be a settlement of alineja 6, whose third case is a settlement 'čija je izgradnja predviđena dokumentom prostornog uređenja šireg područja'.
* reading: The outcomes exclude each other for one plan (Outcomes.exact): each paragraph names the one body that adopts it ('donosi'). st. 4 does not say it is an exception from st. 3, and st. 3 names none; for the detailed plans čl. 21 st. 4 and čl. 22 st. 5 do write the exception ('osim u slučajevim utvrđenim člankom 14.'). Whether st. 4 is meant as the special rule is left to the reader.
* not modelled (unsupported): čl. 21 st. 4, "Regulacijski plan donosi predstavničko tijelo jedinice lokalne samouprave, osim u slučajevim utvrđenim člankom 14., stavak 3. ovoga Zakona kada regulacijski plan donosi Skupština": a regulation plan, another document than the urban plan of the situation type; its exception for the special-features area is written in its own sentence, so nothing collides (read by hand; čl. 22 st. 5 likewise for the urban project).
* not modelled (unsupported): čl. 20 st. 5, "Sredstva za pripremu, izradu i praćenje provođenja urbanističkih planova osiguravaju se iz proračuna Županije za urbanističke planove iz stavka 2. i iz stavka 4. ovoga članka": the budget that pays, which follows the paragraph that applies; another outcome than the adopting body.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.HnkZpu20

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju (Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

/-- the area the urban plan is made for (čl. 9, counted as čl. 20 counts its indents) (čl. 9: "za urbano područje jedinice lokalne samouprave u kojemu je smješteno sjedište Županije - urbanistički plan"). -/
inductive PlanArea where
  /-- alineja 5. (čl. 20 st. 2) -/
  | sjediste
  /-- alineja 6. (čl. 20 st. 3) -/
  | naselje
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the area the urban plan is made for (čl. 9, counted as čl. 20 counts its indents) (čl. 9: "za urbano područje jedinice lokalne samouprave u kojemu je smješteno sjedište Županije - urbanistički plan") -/
  podrucje : PlanArea
  /-- obveza donošenja utvrđena prostornim planom područja posebnih obilježja za Županiju (čl. 20 st. 4: "čija je obveza donošenja utvrđena prostornim planom područja posebnih obilježja za Županiju") -/
  posebna : Bool
  deriving DecidableEq, Repr

/-- podrucje = sjediste, posebna = false -/
def a0 : Features := ⟨.sjediste, false⟩
/-- podrucje = sjediste, posebna = true -/
def a1 : Features := ⟨.sjediste, true⟩
/-- podrucje = naselje, posebna = false -/
def a2 : Features := ⟨.naselje, false⟩
/-- podrucje = naselje, posebna = true -/
def a3 : Features := ⟨.naselje, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the body that adopts the urban plan: the Skupština of the Županija or the representative body of the local self-government unit. -/
inductive Outcome where
  /-- Skupština -/
  | skupstina
  /-- predstavničko tijelo jedinice lokalne samouprave -/
  | predstavnicko
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 20 st. 2, its own conditions: "Urbanistički plan iz članka 9., stavka 1., alineja 5. ovoga Zakona donosi Skupština." -/
def c20_2 : FRule Features Outcome :=
  ⟨"čl. 20 st. 2", [⟨fun f => decide (f.podrucje = .sjediste), .always⟩], Outcome.skupstina⟩
def g20_2 : FRule Features Outcome := c20_2
/-- čl. 20 st. 3, its own conditions: "Urbanistički plan iz članka 9., stavka 1., alineja 6. donosi predstavničko tijelo jedinice lokalne samouprave nakon pribavljene suglasnosti Ministarstva o njegovoj usklađenosti s Prostornim planom Županije." -/
def c20_3 : FRule Features Outcome :=
  ⟨"čl. 20 st. 3", [⟨fun f => decide (f.podrucje = .naselje), .always⟩], Outcome.predstavnicko⟩
def g20_3 : FRule Features Outcome := c20_3
/-- čl. 20 st. 4, its own conditions: "Urbanistički plan i detaljni plan uređenja prostora iz članka 14., stavak 3. ovog Zakona čija je obveza donošenja utvrđena prostornim planom područja posebnih obilježja za Županiju donosi Skupština." -/
def c20_4 : FRule Features Outcome :=
  ⟨"čl. 20 st. 4", [⟨fun f => decide (f.posebna = true), .always⟩], Outcome.skupstina⟩
def g20_4 : FRule Features Outcome := c20_4

def rules : List (FRule Features Outcome) :=
  [g20_2, g20_3, g20_4]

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

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 20 st. 3", "čl. 20 st. 4"),
      ([], "čl. 20 st. 4", "čl. 20 st. 3")] := by decide

theorem text_reach_c20_2 : Text.g20_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_3 : Text.g20_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_4 : Text.g20_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An urban plan (urbanistički plan) that čl. 9 makes mandatory in Hercegovačko-neretvanska županija, by the area it is made for (the urban area of the unit where the canton's seat is, or a settlement of urban type, of special significance for the Županija or whose building a planning document of a wider area provides for) and by whether the obligation to adopt it is set by the spatial plan of a special-features area for the Županija (čl. 14 st. 3, čl. 20 st. 4). -/
structure UrbanPlan where
  /-- the area the urban plan is made for (čl. 9, counted as čl. 20 counts its indents) -/
  podrucje : PlanArea
  /-- obveza donošenja utvrđena prostornim planom područja posebnih obilježja za Županiju -/
  posebna : Bool
  deriving DecidableEq, Repr

/-- The measures of a `UrbanPlan`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading UrbanPlan where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.sjediste, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `UrbanPlan`. -/
def feat (s : UrbanPlan) : Features := ⟨s.podrucje, s.posebna⟩

/-- čl. 20 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c20_3 : Norm UrbanPlan Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 20 st. 3") Text.c20_3 []

/-- čl. 20 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c20_4 : Norm UrbanPlan Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 20 st. 4") Text.c20_4 []

theorem collide_c20_3_c20_4 : Collide n_c20_3 n_c20_4 ⟨.naselje, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 20 st. 3 only, one under čl. 20 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c20_3_c20_4 : GenuineConflictAt n_c20_3 n_c20_4 ⟨.naselje, true⟩ :=
  ⟨collide_c20_3_c20_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.naselje, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.sjediste, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.HnkZpu20
