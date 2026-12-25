import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZdb31

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zdb-31.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o pravima demobiliziranih branilaca čl. 31 st. 2: extra annual leave by months of war service.

* act: Zakon o pravima demobiliziranih branilaca i članova njihovih porodica, Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26; jurisdiction `fbih`, rank `law`;
  version: the corpus text of 54/19 with every change to 59/26 applied (not an official consolidated text; čl. 31 st. 2 as 54/19 published it).
* situation: An employed demobilised veteran, by the whole months of taking part in the war.
* measures: učešće u odbrambeno-oslobodilačkom/domovinskom ratu (mjeseci) (mjesec; čl. 31 st. 2 tač. c: "učešće u odbrambeno-oslobodilačkom/domovinskom ratu više od 30 mjeseci").
* gap domain: every employed veteran with at least 12 months of service, where the first band begins; a veteran has at least a year (čl. 2 st. 1), and the minor volunteer of čl. 2 st. 2 with less is left out (čl. 31 st. 2 tač. a: "učešće u odbrambeno-oslobodilačkom/domovinskom ratu 12-18 mjeseci").
* reading: A band with a dash ('12-18 mjeseci') holds both its ends. Item c begins above 30 ('više od 30'), so the drafter counts 30 in item b: the upper end belongs to the band, and by the same reading 18 belongs to item a; 18 is also the first number of item b.
* reading: The grid counts whole months. A service of 18 months and some days lies above 18 and falls in item b only.
* reading: 'Iznosi' fixes the increase: each item is read as a duty of the employer to grant that number of days, within the maximum of st. 4.
* not modelled (unsupported): čl. 31 st. 4, "Propisano uvećanje godišnjeg odmora ne može prelaziti propisani maksimum trajanja godišnjeg odmora.": a ceiling on the whole leave, set by another act; it limits every item alike.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZdb31

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pravima demobiliziranih branilaca i članova njihovih porodica (Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica",
    gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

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

def measures : List Measure := [{ name := "učešće u odbrambeno-oslobodilačkom/domovinskom ratu (mjeseci)", unit := "mjesec" }]

/-- čl. 31 st. 2 tač. a, its own conditions: "učešće u odbrambeno-oslobodilačkom/domovinskom ratu 12-18 mjeseci – iznosi 1 dan" -/
def c31_2_a : FRule Features Outcome :=
  ⟨"čl. 31 st. 2 tač. a", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "mjesec")) (.atom (.cmp 0 .le 18 "mjesec")))⟩], Outcome.jedan⟩
def g31_2_a : FRule Features Outcome := c31_2_a
/-- čl. 31 st. 2 tač. b, its own conditions: "učešće u odbrambeno-oslobodilačkom/domovinskom ratu 18-30 mjeseci – iznosi 2 dana" -/
def c31_2_b : FRule Features Outcome :=
  ⟨"čl. 31 st. 2 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 18 "mjesec")) (.atom (.cmp 0 .le 30 "mjesec")))⟩], Outcome.dva⟩
def g31_2_b : FRule Features Outcome := c31_2_b
/-- čl. 31 st. 2 tač. c, its own conditions: "učešće u odbrambeno-oslobodilačkom/domovinskom ratu više od 30 mjeseci – iznosi 3 dana" -/
def c31_2_c : FRule Features Outcome :=
  ⟨"čl. 31 st. 2 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "mjesec"))⟩], Outcome.tri⟩
def g31_2_c : FRule Features Outcome := c31_2_c

def rules : List (FRule Features Outcome) :=
  [g31_2_a, g31_2_b, g31_2_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every employed veteran with at least 12 months of service, where the first band begins; a veteran has at least a year (čl. 2 st. 1), and the minor volunteer of čl. 2 st. 2 with less is left out. -/
def domain : Condition := (.atom (.cmp 0 .ge 12 "mjesec"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([18], "čl. 31 st. 2 tač. a", "čl. 31 st. 2 tač. b"),
      ([18], "čl. 31 st. 2 tač. b", "čl. 31 st. 2 tač. a")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c31_2_a : Text.g31_2_a.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g31_2_a.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c31_2_b : Text.g31_2_b.Holds a0 (Logic.vecFun [18]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g31_2_b.cond a0) = .found [[18]] by decide)
    (List.Mem.head _)

theorem text_reach_c31_2_c : Text.g31_2_c.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g31_2_c.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An employed demobilised veteran, by the whole months of taking part in the war. -/
structure VeteranLeave where
  /-- učešće u odbrambeno-oslobodilačkom/domovinskom ratu (mjeseci), in mjesec -/
  months : Nat
  deriving DecidableEq, Repr

/-- The measures of a `VeteranLeave`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading VeteranLeave where
  measures := Text.measures
  read s _ := s.months
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `VeteranLeave`. -/
def feat (s : VeteranLeave) : Features := ⟨⟩

/-- čl. 31 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c31_2_a : Norm VeteranLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 31 st. 2 tač. a") Text.c31_2_a []

/-- čl. 31 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c31_2_b : Norm VeteranLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 31 st. 2 tač. b") Text.c31_2_b []

theorem collide_c31_2_a_c31_2_b : Collide n_c31_2_a n_c31_2_b ⟨18⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 31 st. 2 tač. a only, one under čl. 31 st. 2 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c31_2_a_c31_2_b : GenuineConflictAt n_c31_2_a n_c31_2_b ⟨18⟩ :=
  ⟨collide_c31_2_a_c31_2_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨19⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZdb31
