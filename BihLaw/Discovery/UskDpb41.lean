import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskDpb41

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-dpb-41.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Una-Sana law on veterans' supplementary rights čl. 41 st. 2: extra annual leave by months of war service and by status.

* act: Zakon o dopunskim pravima branilaca i članova njihovih porodica, Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: the corpus text of 31/20 with the changes to 13/26 applied (not an official consolidated text; čl. 41 st. 2 as 31/20 published it).
* situation: An employed veteran, by the whole months of taking part in the war and by whether they are a disabled war veteran or hold a war honour.
* measures: učešće u odbrambeno-oslobodilačkom ratu (mjeseci) (mjesec; čl. 41 st. 2 tač. c: "učešće u odbrambeno-oslobodilačkom ratu više od 30 mjeseci").
* feature `invalid` (yes/no): ratni vojni invalid ili dobitnik ratnog priznanja ili odlikovanja (čl. 41 st. 2 tač. d: "ratni vojni invalidi i dobitnici ratnih priznanja i odlikovanja").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every employed veteran with at least 12 months of service, where the first band begins; a veteran with less is left out (items a to c give nothing below 12 months) (čl. 41 st. 2 tač. a: "učešće u odbrambeno-oslobodilačkom ratu 12-18 mjeseci").
* reading: A band with a dash ('12-18 mjeseci') holds both its ends. Item c begins above 30 ('više od 30'), so the drafter counts 30 in item b: the upper end belongs to the band, and by the same reading 18 belongs to item a; 18 is also the first number of item b.
* reading: The grid counts whole months. A service of 18 months and some days lies above 18 and falls in item b only.
* reading: 'Iznosi' fixes the increase: each item is read as a duty of the employer to grant that number of days, within the maximum of st. 4.
* reading: Item d gives three days 'bez obzira na period'. It is not written as an exception of items a and b, so the grid keeps it as a rule beside them: its collisions with them are raw hits for the reader (the special rule for the disabled and decorated).
* not modelled (unsupported): čl. 41 st. 3, "propisano uvećanje godišnjeg odmora ne može prelaziti propisani maksimum trajanja godišnjeg odmora": a ceiling on the whole leave, set by another act; it limits every item alike.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskDpb41

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o dopunskim pravima branilaca i članova njihovih porodica (Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica",
    gazette := "Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- ratni vojni invalid ili dobitnik ratnog priznanja ili odlikovanja (čl. 41 st. 2 tač. d: "ratni vojni invalidi i dobitnici ratnih priznanja i odlikovanja") -/
  invalid : Bool
  deriving DecidableEq, Repr

/-- invalid = false -/
def a0 : Features := ⟨false⟩
/-- invalid = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the increase of the annual leave. -/
inductive Outcome where
  /-- 1 dan -/
  | jedan
  /-- 2 dana -/
  | dva
  /-- 3 dana -/
  | tri
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "učešće u odbrambeno-oslobodilačkom ratu (mjeseci)", unit := "mjesec" }]

/-- čl. 41 st. 2 tač. a, its own conditions: "učešće u odbrambeno-oslobodilačkom ratu 12-18 mjeseci – iznosi 1 dan" -/
def c41_2_a : FRule Features Outcome :=
  ⟨"čl. 41 st. 2 tač. a", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "mjesec")) (.atom (.cmp 0 .le 18 "mjesec")))⟩], Outcome.jedan⟩
def g41_2_a : FRule Features Outcome := c41_2_a
/-- čl. 41 st. 2 tač. b, its own conditions: "učešće u odbrambeno-oslobodilačkom ratu 18-30 mjeseci – iznosi 2 dana" -/
def c41_2_b : FRule Features Outcome :=
  ⟨"čl. 41 st. 2 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 18 "mjesec")) (.atom (.cmp 0 .le 30 "mjesec")))⟩], Outcome.dva⟩
def g41_2_b : FRule Features Outcome := c41_2_b
/-- čl. 41 st. 2 tač. c, its own conditions: "učešće u odbrambeno-oslobodilačkom ratu više od 30 mjeseci – iznosi 3 dana" -/
def c41_2_c : FRule Features Outcome :=
  ⟨"čl. 41 st. 2 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "mjesec"))⟩], Outcome.tri⟩
def g41_2_c : FRule Features Outcome := c41_2_c
/-- čl. 41 st. 2 tač. d, its own conditions: "ratni vojni invalidi i dobitnici ratnih priznanja i odlikovanja imaju pravo na 3 dana godišnjeg odmora bez obzira na period" -/
def c41_2_d : FRule Features Outcome :=
  ⟨"čl. 41 st. 2 tač. d", [⟨fun f => decide (f.invalid = true), .always⟩], Outcome.tri⟩
def g41_2_d : FRule Features Outcome := c41_2_d

def rules : List (FRule Features Outcome) :=
  [g41_2_a, g41_2_b, g41_2_c, g41_2_d]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every employed veteran with at least 12 months of service, where the first band begins; a veteran with less is left out (items a to c give nothing below 12 months). -/
def domain : Condition := (.atom (.cmp 0 .ge 12 "mjesec"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([18], "čl. 41 st. 2 tač. a", "čl. 41 st. 2 tač. b"),
      ([18], "čl. 41 st. 2 tač. b", "čl. 41 st. 2 tač. a")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([12], "čl. 41 st. 2 tač. a", "čl. 41 st. 2 tač. d"),
      ([12], "čl. 41 st. 2 tač. d", "čl. 41 st. 2 tač. a"),
      ([19], "čl. 41 st. 2 tač. b", "čl. 41 st. 2 tač. d"),
      ([19], "čl. 41 st. 2 tač. d", "čl. 41 st. 2 tač. b"),
      ([18], "čl. 41 st. 2 tač. a", "čl. 41 st. 2 tač. b"),
      ([18], "čl. 41 st. 2 tač. a", "čl. 41 st. 2 tač. d"),
      ([18], "čl. 41 st. 2 tač. b", "čl. 41 st. 2 tač. a"),
      ([18], "čl. 41 st. 2 tač. b", "čl. 41 st. 2 tač. d"),
      ([18], "čl. 41 st. 2 tač. d", "čl. 41 st. 2 tač. a"),
      ([18], "čl. 41 st. 2 tač. d", "čl. 41 st. 2 tač. b")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c41_2_a : Text.g41_2_a.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_2_a.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_2_b : Text.g41_2_b.Holds a0 (Logic.vecFun [18]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_2_b.cond a0) = .found [[18]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_2_c : Text.g41_2_c.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_2_c.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_2_d : Text.g41_2_d.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_2_d.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An employed veteran, by the whole months of taking part in the war and by whether they are a disabled war veteran or hold a war honour. -/
structure VeteranLeave where
  /-- ratni vojni invalid ili dobitnik ratnog priznanja ili odlikovanja -/
  invalid : Bool
  /-- učešće u odbrambeno-oslobodilačkom ratu (mjeseci), in mjesec -/
  months : Nat
  deriving DecidableEq, Repr

/-- The measures of a `VeteranLeave`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading VeteranLeave where
  measures := Text.measures
  read s _ := s.months
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `VeteranLeave`. -/
def feat (s : VeteranLeave) : Features := ⟨s.invalid⟩

/-- čl. 41 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c41_2_a : Norm VeteranLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 41 st. 2 tač. a") Text.c41_2_a []

/-- čl. 41 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c41_2_b : Norm VeteranLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 41 st. 2 tač. b") Text.c41_2_b []

/-- čl. 41 st. 2 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c41_2_d : Norm VeteranLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 41 st. 2 tač. d") Text.c41_2_d []

theorem collide_c41_2_a_c41_2_b : Collide n_c41_2_a n_c41_2_b ⟨false, 18⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 41 st. 2 tač. a only, one under čl. 41 st. 2 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c41_2_a_c41_2_b : GenuineConflictAt n_c41_2_a n_c41_2_b ⟨false, 18⟩ :=
  ⟨collide_c41_2_a_c41_2_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, 19⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c41_2_a_c41_2_d : Collide n_c41_2_a n_c41_2_d ⟨true, 12⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 41 st. 2 tač. a only, one under čl. 41 st. 2 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c41_2_a_c41_2_d : GenuineConflictAt n_c41_2_a n_c41_2_d ⟨true, 12⟩ :=
  ⟨collide_c41_2_a_c41_2_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c41_2_b_c41_2_d : Collide n_c41_2_b n_c41_2_d ⟨true, 19⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 41 st. 2 tač. b only, one under čl. 41 st. 2 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c41_2_b_c41_2_d : GenuineConflictAt n_c41_2_b n_c41_2_d ⟨true, 19⟩ :=
  ⟨collide_c41_2_b_c41_2_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 18⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.UskDpb41
