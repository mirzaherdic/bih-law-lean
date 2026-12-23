import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZzz161

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zzz-161.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Tuzlanski kanton Zakon o zdravstvenoj zaštiti čl. 159 st. 2 and čl. 161 st. 1: whether private practice may be suspended or its right ends, by the event that befell the practitioner and the length of a prison sentence.

* act: Закон о здравственој заштити Тузланског кантона, Službene novine Tuzlanskog kantona 12/25, 2/26; jurisdiction `canton-tuzlanski`, rank `law`;
  version: the corpus text of 12/25 (Serbian edition, Cyrillic) with 2/26 applied; 2/26 did not change these articles.
* situation: One event in the life of a health worker in private practice in Tuzlanski kanton, with the prison sentence of a final judgment in whole months (0 where there is none).
* measures: kazna zatvora iz pravomoćne presude (mjesec; čl. 161 st. 1 tač. h: "осуђено на казну затвора дуже од шест мјесеци").
* feature `event` (`illness` (због болести), `office` (изабран или именован на сталну дужност), `consular` (запосли у конзуларном или дипломатском представништву), `judgment` (правомоћне судске одлуке), `licence` (одузимања лиценце), `employment` (заснује радни однос)): what befell the practitioner (čl. 159 st. 2: "Рад се може привремено обуставити због болести, ако је здравствени радник изабран или именован на сталну дужност у одређеним органима власти, ако за тај рад прима плату или ако се запосли у конзуларном или дипломатском представништву, у случају правомоћне судске одлуке или одузимања лиценце или због другог оправданог разлога.").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* no gap search: the two articles do not say that every event has an outcome: čl. 159 st. 2 closes with an open ground ('због другог оправданог разлога') and čl. 162 gives the Ministry a discretion, so a gap search would only report events the act leaves to them.
* reading: The act calls the licence 'одобрење за самосталан рад' (čl. 43 st. 5, čl. 134); its revocation by the chamber (čl. 135, 'одузимање лиценце') is read as one way in which the practitioner 'изгуби одобрење за самосталан рад-лиценца'. BIH-0678 records the doubt.
* reading: 'Правомоћна судска одлука' (čl. 159 st. 2) includes a final judgment to a prison sentence; 'дуже од шест мјесеци' is more than six whole months (gt).
* reading: 'Може привремено обуставити' and 'престаје' are read as two different fates of one practice: a right that has ended cannot be suspended and resumed.
* reading: Item ф) excepts by its own words the public office and the consular or diplomatic post of čl. 159 st. 2, so its rule is the event 'employment' only, which is any other employment or activity.
* not modelled (not a case): čl. 161 st. 1 tač. a, "умре": death is no ground of suspension under čl. 159 st. 2; nothing to compare.
* not modelled (unsupported): čl. 161 st. 1 tač. b, "изгуби трајно радну способност за обављање послова": permanent loss of working capacity against 'због болести': whether an illness is permanent is the open boundary between the two provisions, not a value of a feature; read: a suspension is temporary, so the two describe different states.
* not modelled (not a case): čl. 161 st. 1 tač. c, "изгуби пословну способност потпуно или дјелимично": not named by čl. 159 st. 2.
* not modelled (unsupported): čl. 161 st. 1 tač. g, "изгуби право располагања простором, односно одговарајућом медицинско-техничком опремом": could be brought under 'због другог оправданог разлога', an open term.
* not modelled (unsupported): čl. 159 st. 3, "ако је одсутан више од 30 радних дана непрекидно у току године": the absence in working days triggers a notice to the Ministry; it does not decide the fate of the practice and is another measure than the years of st. 5.
* not modelled (unsupported): čl. 159 st. 5, "Привремена обустава рада може трајати најдуже четири године.": a ceiling on the length of the suspension in years: one bound, with no second bound on the same measure in the act.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZzz161

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о здравственој заштити Тузланског кантона",
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

/-- what befell the practitioner (čl. 159 st. 2: "Рад се може привремено обуставити због болести, ако је здравствени радник изабран или именован на сталну дужност у одређеним органима власти, ако за тај рад прима плату или ако се запосли у конзуларном или дипломатском представништву, у случају правомоћне судске одлуке или одузимања лиценце или због другог оправданог разлога."). -/
inductive PracticeEventKind where
  /-- због болести (čl. 159 st. 2) -/
  | illness
  /-- изабран или именован на сталну дужност (čl. 159 st. 2) -/
  | office
  /-- запосли у конзуларном или дипломатском представништву (čl. 159 st. 2) -/
  | consular
  /-- правомоћне судске одлуке (čl. 159 st. 2) -/
  | judgment
  /-- одузимања лиценце (čl. 159 st. 2) -/
  | licence
  /-- заснује радни однос (čl. 161 st. 1 tač. f) -/
  | employment
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- what befell the practitioner (čl. 159 st. 2: "Рад се може привремено обуставити због болести, ако је здравствени радник изабран или именован на сталну дужност у одређеним органима власти, ако за тај рад прима плату или ако се запосли у конзуларном или дипломатском представништву, у случају правомоћне судске одлуке или одузимања лиценце или због другог оправданог разлога.") -/
  event : PracticeEventKind
  deriving DecidableEq, Repr

/-- event = illness -/
def a0 : Features := ⟨.illness⟩
/-- event = office -/
def a1 : Features := ⟨.office⟩
/-- event = consular -/
def a2 : Features := ⟨.consular⟩
/-- event = judgment -/
def a3 : Features := ⟨.judgment⟩
/-- event = licence -/
def a4 : Features := ⟨.licence⟩
/-- event = employment -/
def a5 : Features := ⟨.employment⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what happens to the private practice. -/
inductive Outcome where
  /-- привремено обуставити -/
  | suspended
  /-- престаје -/
  | ended
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "kazna zatvora iz pravomoćne presude", unit := "mjesec" }]

/-- čl. 159 st. 2, its own conditions: "Рад се може привремено обуставити због болести, ако је здравствени радник изабран или именован на сталну дужност у одређеним органима власти, ако за тај рад прима плату или ако се запосли у конзуларном или дипломатском представништву, у случају правомоћне судске одлуке или одузимања лиценце или због другог оправданог разлога." | "Рад се може привремено обуставити због болести, ако је здравствени радник изабран или именован на сталну дужност у одређеним органима власти, ако за тај рад прима плату или ако се запосли у конзуларном или дипломатском представништву, у случају правомоћне судске одлуке или одузимања лиценце или због другог оправданог разлога." | "Рад се може привремено обуставити због болести, ако је здравствени радник изабран или именован на сталну дужност у одређеним органима власти, ако за тај рад прима плату или ако се запосли у конзуларном или дипломатском представништву, у случају правомоћне судске одлуке или одузимања лиценце или због другог оправданог разлога." | "Рад се може привремено обуставити због болести, ако је здравствени радник изабран или именован на сталну дужност у одређеним органима власти, ако за тај рад прима плату или ако се запосли у конзуларном или дипломатском представништву, у случају правомоћне судске одлуке или одузимања лиценце или због другог оправданог разлога." | "Рад се може привремено обуставити због болести, ако је здравствени радник изабран или именован на сталну дужност у одређеним органима власти, ако за тај рад прима плату или ако се запосли у конзуларном или дипломатском представништву, у случају правомоћне судске одлуке или одузимања лиценце или због другог оправданог разлога." -/
def c159_2 : FRule Features Outcome :=
  ⟨"čl. 159 st. 2", [⟨fun f => decide (f.event = .illness), .always⟩, ⟨fun f => decide (f.event = .office), .always⟩, ⟨fun f => decide (f.event = .consular), .always⟩, ⟨fun f => decide (f.event = .judgment), .always⟩, ⟨fun f => decide (f.event = .licence), .always⟩], Outcome.suspended⟩
def g159_2 : FRule Features Outcome := c159_2
/-- čl. 161 st. 1 tač. d, its own conditions: "изгуби одобрење за самосталан рад-лиценца" -/
def c161_1_d : FRule Features Outcome :=
  ⟨"čl. 161 st. 1 tač. d", [⟨fun f => decide (f.event = .licence), .always⟩], Outcome.ended⟩
def g161_1_d : FRule Features Outcome := c161_1_d
/-- čl. 161 st. 1 tač. f, its own conditions: "заснује радни однос, односно почне обављати другу самосталну дјелатност" -/
def c161_1_f : FRule Features Outcome :=
  ⟨"čl. 161 st. 1 tač. f", [⟨fun f => decide (f.event = .employment), .always⟩], Outcome.ended⟩
def g161_1_f : FRule Features Outcome := c161_1_f
/-- čl. 161 st. 1 tač. h, its own conditions: "буде правомоћном судском пресудом осуђено на казну затвора дуже од шест мјесеци" -/
def c161_1_h : FRule Features Outcome :=
  ⟨"čl. 161 st. 1 tač. h", [⟨fun f => decide (f.event = .judgment), (.atom (.cmp 0 .gt 6 "mjesec"))⟩], Outcome.ended⟩
def g161_1_h : FRule Features Outcome := c161_1_h

def rules : List (FRule Features Outcome) :=
  [g159_2, g161_1_d, g161_1_f, g161_1_h]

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
    .found [([7], "čl. 159 st. 2", "čl. 161 st. 1 tač. h"),
      ([7], "čl. 161 st. 1 tač. h", "čl. 159 st. 2")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([0], "čl. 159 st. 2", "čl. 161 st. 1 tač. d"),
      ([0], "čl. 161 st. 1 tač. d", "čl. 159 st. 2")] := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

theorem text_reach_c159_2 : Text.g159_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g159_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c161_1_d : Text.g161_1_d.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g161_1_d.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c161_1_f : Text.g161_1_f.Holds a5 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g161_1_f.cond a5) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c161_1_h : Text.g161_1_h.Holds a3 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g161_1_h.cond a3) = .found [[7]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One event in the life of a health worker in private practice in Tuzlanski kanton, with the prison sentence of a final judgment in whole months (0 where there is none). -/
structure PracticeEvent where
  /-- what befell the practitioner -/
  event : PracticeEventKind
  /-- kazna zatvora iz pravomoćne presude, in mjesec -/
  prison : Nat
  deriving DecidableEq, Repr

/-- The measures of a `PracticeEvent`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading PracticeEvent where
  measures := Text.measures
  read s _ := s.prison
  build x := ⟨.illness, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `PracticeEvent`. -/
def feat (s : PracticeEvent) : Features := ⟨s.event⟩

/-- čl. 159 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c159_2 : Norm PracticeEvent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 159 st. 2") Text.c159_2 []

/-- čl. 161 st. 1 tač. h, a duty with no exception written elsewhere. -/
abbrev n_c161_1_h : Norm PracticeEvent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 161 st. 1 tač. h") Text.c161_1_h []

/-- čl. 161 st. 1 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c161_1_d : Norm PracticeEvent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 161 st. 1 tač. d") Text.c161_1_d []

theorem collide_c159_2_c161_1_h : Collide n_c159_2 n_c161_1_h ⟨.judgment, 7⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 161 st. 1 tač. h is strictly narrower than čl. 159 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c159_2_c161_1_h : Settled n_c161_1_h n_c159_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.illness, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c159_2_c161_1_h : ¬ GenuineConflict n_c159_2 n_c161_1_h :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c159_2_c161_1_h)

theorem collide_c159_2_c161_1_d : Collide n_c159_2 n_c161_1_d ⟨.licence, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 161 st. 1 tač. d is strictly narrower than čl. 159 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c159_2_c161_1_d : Settled n_c161_1_d n_c159_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.illness, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c159_2_c161_1_d : ¬ GenuineConflict n_c159_2 n_c161_1_d :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c159_2_c161_1_d)

end BihLaw.Discovery.TkZzz161
