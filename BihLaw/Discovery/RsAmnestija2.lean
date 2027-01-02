import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsAmnestija2

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-amnestija-2.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS amnesty law čl. 2 to 4: reduction of the prison sentence, by a single sentence for several offences and by age.

* act: Zakon o amnestiji, Službeni glasnik Republike Srpske 61/18; jurisdiction `rs`, rank `law`;
  version: 61/18 as published (no amendment).
* situation: A person finally sentenced to prison whose offences are covered by the amnesty, by whether a single sentence was imposed and by age when the law entered into force.
* measures: navršene godine života (godina; čl. 4: "у вријеме ступања на снагу овог закона навршила 70 година живота").
* feature `single` (yes/no): jedinstvena kazna zatvora (čl. 3: "изречена јединствена казна затвора").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every final prison sentence for an offence the amnesty covers (čl. 2: "Лицима која су правоснажном пресудом осуђена на казну затвора, изречена казна умањује се за 25% од изречене казне затвора, за кривична дјела обухваћена амнестијом у складу са овим законом.").
* reading: 'навршила 70 година живота' is at least 70 completed years.
* reading: All three rules take a person outside the exclusions of čl. 5, which reaches them alike.
* reading: Čl. 2 and 4 name the sentence imposed, čl. 3 the sentences determined before for the offences covered: the base may differ, the share is compared here.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsAmnestija2

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o amnestiji (Službeni glasnik Republike Srpske 61/18). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o amnestiji",
    gazette := "Službeni glasnik Republike Srpske 61/18", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- jedinstvena kazna zatvora (čl. 3: "изречена јединствена казна затвора") -/
  single : Bool
  deriving DecidableEq, Repr

/-- single = false -/
def a0 : Features := ⟨false⟩
/-- single = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the share by which the sentence is reduced. -/
inductive Outcome where
  /-- 25% -/
  | p25
  /-- 40% -/
  | p40
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "navršene godine života", unit := "godina" }]

/-- čl. 2, its own conditions: "Лицима која су правоснажном пресудом осуђена на казну затвора, изречена казна умањује се за 25% од изречене казне затвора, за кривична дјела обухваћена амнестијом у складу са овим законом." -/
def c2 : FRule Features Outcome :=
  ⟨"čl. 2", [⟨fun _ => true, .always⟩], Outcome.p25⟩
def g2 : FRule Features Outcome := c2
/-- čl. 3, its own conditions: "Лицима којима је правоснажном пресудом изречена јединствена казна затвора, изречена казна умањује се за 25% претходно утврђене казне затвора, за кривична дјела обухваћена амнестијом у складу са овим законом." -/
def c3 : FRule Features Outcome :=
  ⟨"čl. 3", [⟨fun f => decide (f.single = true), .always⟩], Outcome.p25⟩
def g3 : FRule Features Outcome := c3
/-- čl. 4, its own conditions: "Лицима која су правоснажном пресудом осуђена на казну затвора, а која су у вријеме ступања на снагу овог закона навршила 70 година живота, изречена казна умањује се за 40% од изречене казне затвора." -/
def c4 : FRule Features Outcome :=
  ⟨"čl. 4", [⟨fun _ => true, (.atom (.cmp 0 .ge 70 "godina"))⟩], Outcome.p40⟩
def g4 : FRule Features Outcome := c4

def rules : List (FRule Features Outcome) :=
  [g2, g3, g4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every final prison sentence for an offence the amnesty covers. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([70], "čl. 2", "čl. 4"),
      ([70], "čl. 4", "čl. 2")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([70], "čl. 2", "čl. 4"),
      ([70], "čl. 3", "čl. 4"),
      ([70], "čl. 4", "čl. 2"),
      ([70], "čl. 4", "čl. 3")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c2 : Text.g2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c3 : Text.g3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c4 : Text.g4.Holds a0 (Logic.vecFun [70]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4.cond a0) = .found [[70]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A person finally sentenced to prison whose offences are covered by the amnesty, by whether a single sentence was imposed and by age when the law entered into force. -/
structure Amnestied where
  /-- jedinstvena kazna zatvora -/
  single : Bool
  /-- navršene godine života, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Amnestied`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Amnestied where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Amnestied`. -/
def feat (s : Amnestied) : Features := ⟨s.single⟩

/-- čl. 2, a duty with no exception written elsewhere. -/
abbrev n_c2 : Norm Amnestied Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 2") Text.c2 []

/-- čl. 4, a duty with no exception written elsewhere. -/
abbrev n_c4 : Norm Amnestied Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 4") Text.c4 []

/-- čl. 3, a duty with no exception written elsewhere. -/
abbrev n_c3 : Norm Amnestied Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 3") Text.c3 []

theorem collide_c2_c4 : Collide n_c2 n_c4 ⟨false, 70⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 4 is strictly narrower than čl. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c2_c4 : Settled n_c4 n_c2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c2_c4 : ¬ GenuineConflict n_c2 n_c4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c2_c4)

theorem collide_c3_c4 : Collide n_c3 n_c4 ⟨true, 70⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 3 only, one under čl. 4 only): no
priority rule settles the collision. -/
theorem genuine_c3_c4 : GenuineConflictAt n_c3 n_c4 ⟨true, 70⟩ :=
  ⟨collide_c3_c4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, 70⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsAmnestija2
