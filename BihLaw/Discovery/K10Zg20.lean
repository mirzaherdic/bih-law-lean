import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Zg20

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-zg-20.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 Zakon o građenju čl. 20 st. 2, 4 and 9: who may carry out the supervision of the building, by whether the investor is a natural person building an individual residential or residential-business building for own needs with the qualifications of st. 9, and whether the investor is also the designer and the contractor.

* act: Zakon o građenju, Narodne novine Hercegbosanske županije 3/16; jurisdiction `canton-10`, rank `law`;
  version: the corpus text of 3/16 as published (no amending act found).
* situation: The supervision of the building of one building, by whether its investor is a natural person who invests in an individual residential or residential-business building for own needs and is a graduate engineer with five years or an engineer with ten years of experience and the professional exam in the field (čl. 20 st. 9), and whether the investor is at the same time the designer and the contractor (čl. 20 st. 4).
* measures: .
* feature `vlastiti` (yes/no): fizička osoba investitor individualnog stambenog ili stambeno-poslovnog objekta za svoje potrebe, s uvjetima iz stavka 9. (čl. 20 st. 9: "Fizička osoba koja je investitor individualnog stambenog objekta ili individualnog stambeno-poslovnog objekta za svoje potrebe").
* feature `izvodjac` (yes/no): investitor je ujedno projektant i izvođač (čl. 20 st. 4: "Investitor može biti ujedno projektant i izvođač").
* outcomes (MH-383): sets of who carries out the supervision of the building, lawful by membership (`PermOutcomes.oneOf`); each rule is a duty or a permission, and the clash is by stance (two duties: no common member; a permission and a duty: a member the duty does not list; two permissions: never). The values: the two ways the act gives for the supervision of the building: entrusted to another legal or natural person registered and qualified for supervision (čl. 20 st. 2 and 4, čl. 23 st. 1–2), or carried out by the investor himself or herself (čl. 20 st. 9). The act knows no third way.
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the article names no domain of investors it undertakes to decide in full beyond čl. 20 st. 2, the general duty of every investor; a gap search would find nothing that duty does not already cover.
* reading: The feature 'vlastiti' takes every condition of čl. 20 st. 9 together (a natural person, the investor of an individual residential or residential-business building, for own needs, a graduate engineer with five years or an engineer with ten years of experience and the exam, supervising in the field of his or her degree); the years of experience are not a measure here, since no other rule of the schedule names them.
* reading: 'Investitor može biti ujedno projektant i izvođač, ali nadzor mora povjeriti drugoj …' (čl. 20 st. 4) is read as a duty on the investor who is at the same time designer and contractor; its first clause is a permission (norm cl-20-4) that this schedule does not take. An investor of st. 9 who designs the building himself is its designer; he is its contractor where he builds it himself as a person registered for building (čl. 22 st. 1, 3).
* reading: čl. 20 st. 2 is every investor's general duty to entrust supervision to registered persons ('mora'); čl. 20 st. 9 ('može') is a permission to carry it out oneself. A permission clashes with a duty where it allows a conduct the duty does not make lawful; two duties with the same member never clash.
* reading: Neither st. 4 nor st. 9 names the other as its exception; each raw collision's priority verdict is reread against the article (leads file of MH-236).
* not modelled (unsupported): čl. 88 st. 2, "kaznit će se za prekršaj fizička osoba koja gradi za račun nepoznatog kupca ako nadzor ne povjeri": a penal provision whose outcome is a fine, not who supervises; it names only the builder for an unknown buyer and cites čl. 20 st. 4; read by hand (leads file).
* not modelled (unsupported): čl. 23 st. 9, "može vršiti nadzor iz svoje struke za objekte za koje nije predviđena kontrola projekta": a qualification of the supervising engineer (who may be chosen), not a rule on who the investor entrusts; read by hand (leads file).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Zg20

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o građenju (Narodne novine Hercegbosanske županije 3/16). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Hercegbosanske županije 3/16", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- fizička osoba investitor individualnog stambenog ili stambeno-poslovnog objekta za svoje potrebe, s uvjetima iz stavka 9. (čl. 20 st. 9: "Fizička osoba koja je investitor individualnog stambenog objekta ili individualnog stambeno-poslovnog objekta za svoje potrebe") -/
  vlastiti : Bool
  /-- investitor je ujedno projektant i izvođač (čl. 20 st. 4: "Investitor može biti ujedno projektant i izvođač") -/
  izvodjac : Bool
  deriving DecidableEq, Repr

/-- vlastiti = false, izvodjac = false -/
def a0 : Features := ⟨false, false⟩
/-- vlastiti = false, izvodjac = true -/
def a1 : Features := ⟨false, true⟩
/-- vlastiti = true, izvodjac = false -/
def a2 : Features := ⟨true, false⟩
/-- vlastiti = true, izvodjac = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- who carries out the supervision of the building. -/
inductive Outcome where
  /-- povjeriti (čl. 20 st. 4: "nadzor mora povjeriti drugoj pravnoj ili fizičkoj osobi") -/
  | povjereno
  /-- sama projektirati i obavljati nadzor građenja (čl. 20 st. 9: "može sama projektirati i obavljati nadzor građenja") -/
  | sam
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 20 st. 2, its own conditions: "Projektiranje, kontrolu projekta, građenje i nadzor nad građenjem investitor mora povjeriti osobama registriranim za obavljanje tih djelatnosti." A duty ("mora povjeriti"). -/
def c20_2 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 20 st. 2", [⟨fun _ => true, .always⟩], (.duty, [Outcome.povjereno])⟩
def g20_2 : FRule Features (Stance × List Outcome) := c20_2
/-- čl. 20 st. 4, its own conditions: "Investitor može biti ujedno projektant i izvođač, ali nadzor mora povjeriti drugoj pravnoj ili fizičkoj osobi koje ispunjava uvjete za nadzor prema ovom Zakonu." A duty ("nadzor mora povjeriti"). -/
def c20_4 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 20 st. 4", [⟨fun f => decide (f.izvodjac = true), .always⟩], (.duty, [Outcome.povjereno])⟩
def g20_4 : FRule Features (Stance × List Outcome) := c20_4
/-- čl. 20 st. 9, its own conditions: "Fizička osoba koja je investitor individualnog stambenog objekta ili individualnog stambeno-poslovnog objekta za svoje potrebe može sama projektirati i obavljati nadzor građenja iz oblasti za koju ima visoku stručnu spremu ili višu stručnu spremu, ako je diplomirani inženjer s radnim iskustvom od pet godina ili inženjer s radnim iskustvom od deset godina i s položenim stručnim ispitom." A permission ("može"). -/
def c20_9 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 20 st. 9", [⟨fun f => decide (f.vlastiti = true), .always⟩], (.permission, [Outcome.sam])⟩
def g20_9 : FRule Features (Stance × List Outcome) := c20_9

def rules : List (FRule Features (Stance × List Outcome)) :=
  [g20_2, g20_4, g20_9]

def schedule : FSchedule Features (Stance × List Outcome) :=
  { measures := measures, rules := rules, clash := (PermOutcomes.oneOf Outcome).clashS }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 20 st. 2", "čl. 20 st. 9"),
      ([], "čl. 20 st. 9", "čl. 20 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 20 st. 2", "čl. 20 st. 9"),
      ([], "čl. 20 st. 4", "čl. 20 st. 9"),
      ([], "čl. 20 st. 9", "čl. 20 st. 2"),
      ([], "čl. 20 st. 9", "čl. 20 st. 4")] := by decide

theorem text_reach_c20_2 : Text.g20_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_4 : Text.g20_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_9 : Text.g20_9.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_9.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The supervision of the building of one building, by whether its investor is a natural person who invests in an individual residential or residential-business building for own needs and is a graduate engineer with five years or an engineer with ten years of experience and the professional exam in the field (čl. 20 st. 9), and whether the investor is at the same time the designer and the contractor (čl. 20 st. 4). -/
structure Supervision where
  /-- fizička osoba investitor individualnog stambenog ili stambeno-poslovnog objekta za svoje potrebe, s uvjetima iz stavka 9. -/
  vlastiti : Bool
  /-- investitor je ujedno projektant i izvođač -/
  izvodjac : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Supervision`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Supervision where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Supervision`. -/
def feat (s : Supervision) : Features := ⟨s.vlastiti, s.izvodjac⟩

/-- čl. 20 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c20_2 : Norm Supervision Outcome :=
  fmnorm (PermOutcomes.oneOf Outcome) reading feat (src "čl. 20 st. 2") Text.c20_2 []

/-- čl. 20 st. 9, a permission with no exception written elsewhere. -/
abbrev n_c20_9 : Norm Supervision Outcome :=
  fmnorm (PermOutcomes.oneOf Outcome) reading feat (src "čl. 20 st. 9") Text.c20_9 []

/-- čl. 20 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c20_4 : Norm Supervision Outcome :=
  fmnorm (PermOutcomes.oneOf Outcome) reading feat (src "čl. 20 st. 4") Text.c20_4 []

theorem collide_c20_2_c20_9 : Collide n_c20_2 n_c20_9 ⟨true, false⟩ :=
  (fmcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 20 st. 9 is strictly narrower than čl. 20 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c20_2_c20_9 : Settled n_c20_9 n_c20_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c20_2_c20_9 : ¬ GenuineConflict n_c20_2 n_c20_9 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c20_2_c20_9)

theorem collide_c20_4_c20_9 : Collide n_c20_4 n_c20_9 ⟨true, true⟩ :=
  (fmcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 20 st. 4 only, one under čl. 20 st. 9 only): no
priority rule settles the collision. -/
theorem genuine_c20_4_c20_9 : GenuineConflictAt n_c20_4 n_c20_9 ⟨true, true⟩ :=
  ⟨collide_c20_4_c20_9, unsettled_within_act_of_incomparable rfl
    (not_fmmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (not_fmmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.K10Zg20
