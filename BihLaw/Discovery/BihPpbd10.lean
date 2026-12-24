import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihPpbd10

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-ppbd-10.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o putnoj ispravi za lice bez državljanstva čl. 10: who collects the travel document, by the applicant's age.

* act: Pravilnik o putnoj ispravi za lice bez državljanstva, Službeni glasnik BiH 65/16; jurisdiction `state`, rank `bylaw`;
  version: 65/16, no amendment found.
* situation: A stateless person's travel document ready for collection at the Service for Foreigners' Affairs, by the completed years of age of the person it was issued to.
* measures: navršene godine života (godina; čl. 10 st. 2: "Za maloljetne osobe do navršenih 14 godina starosti putnu ispravu preuzima jedan od roditelja, staratelj ili drugi zakonski zastupnik.").
* gap domain: every applicant who collects at the authority (čl. 10 st. 1: "Putnu ispravu podnosilac zahtjeva preuzima lično u Službi.").
* reading: Ages are completed years. 'Do navršenih 14 godina' ends when the fourteenth year is completed, and the next paragraph starts there ('sa navršenih 14'); written with the endpoint of the word 'do', the two paragraphs meet at 14, an artefact of the endpoint and not claimed as a defect.
* reading: The first paragraph is the general rule; the two age groups are narrower, so their collisions with it are settled by lex specialis.
* reading: Collection by the applicant alone, by a parent, and by the applicant accompanied by a parent are taken as three different ways that exclude each other.
* not modelled (unsupported): čl. 10 st. 4, "Izuzetno, putna isprava može biti preuzeta putem punomoćnika, u slučaju kada je zahtjev za izdavanje putne isprave Služba zaprimila putem mobilne radne stanice.": a permission for an exceptional case, compared by reading with the Zakon o putnim ispravama čl. 18 st. 7, which is another act.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihPpbd10

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o putnoj ispravi za lice bez državljanstva (Službeni glasnik BiH 65/16). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za lice bez državljanstva",
    gazette := "Službeni glasnik BiH 65/16", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- who collects the travel document. -/
inductive Outcome where
  /-- preuzima lično -/
  | applicant
  /-- preuzima jedan od roditelja -/
  | parent
  /-- mora biti u pratnji jednog od roditelja -/
  | accompanied
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "navršene godine života", unit := "godina" }]

/-- čl. 10 st. 1, its own conditions: "Putnu ispravu podnosilac zahtjeva preuzima lično u Službi." -/
def c10_1 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1", [⟨fun _ => true, .always⟩], Outcome.applicant⟩
def g10_1 : FRule Features Outcome := c10_1
/-- čl. 10 st. 2, its own conditions: "Za maloljetne osobe do navršenih 14 godina starosti putnu ispravu preuzima jedan od roditelja, staratelj ili drugi zakonski zastupnik." -/
def c10_2 : FRule Features Outcome :=
  ⟨"čl. 10 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 14 "godina"))⟩], Outcome.parent⟩
def g10_2 : FRule Features Outcome := c10_2
/-- čl. 10 st. 3, its own conditions: "Maloljetna osoba sa navršenih 14 godina do navršenih 18 godina starosti, prilikom preuzimanja putne isprave mora biti u pratnji jednog od roditelja, staratelja ili drugog zakonskog zastupnika." -/
def c10_3 : FRule Features Outcome :=
  ⟨"čl. 10 st. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 14 "godina")) (.atom (.cmp 0 .le 18 "godina")))⟩], Outcome.accompanied⟩
def g10_3 : FRule Features Outcome := c10_3

def rules : List (FRule Features Outcome) :=
  [g10_1, g10_2, g10_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every applicant who collects at the authority. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 10 st. 1", "čl. 10 st. 2"),
      ([0], "čl. 10 st. 2", "čl. 10 st. 1"),
      ([15], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([15], "čl. 10 st. 3", "čl. 10 st. 1"),
      ([14], "čl. 10 st. 1", "čl. 10 st. 2"),
      ([14], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([14], "čl. 10 st. 2", "čl. 10 st. 1"),
      ([14], "čl. 10 st. 2", "čl. 10 st. 3"),
      ([14], "čl. 10 st. 3", "čl. 10 st. 1"),
      ([14], "čl. 10 st. 3", "čl. 10 st. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c10_1 : Text.g10_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_2 : Text.g10_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_3 : Text.g10_3.Holds a0 (Logic.vecFun [14]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_3.cond a0) = .found [[14]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A stateless person's travel document ready for collection at the Service for Foreigners' Affairs, by the completed years of age of the person it was issued to. -/
structure CollectionCase where
  /-- navršene godine života, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `CollectionCase`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading CollectionCase where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `CollectionCase`. -/
def feat (s : CollectionCase) : Features := ⟨⟩

/-- čl. 10 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c10_1 : Norm CollectionCase Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 1") Text.c10_1 []

/-- čl. 10 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c10_2 : Norm CollectionCase Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 2") Text.c10_2 []

/-- čl. 10 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c10_3 : Norm CollectionCase Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 3") Text.c10_3 []

theorem collide_c10_1_c10_2 : Collide n_c10_1 n_c10_2 ⟨0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 10 st. 2 is strictly narrower than čl. 10 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_1_c10_2 : Settled n_c10_2 n_c10_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_1_c10_2 : ¬ GenuineConflict n_c10_1 n_c10_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c10_1_c10_2)

theorem collide_c10_1_c10_3 : Collide n_c10_1 n_c10_3 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 10 st. 3 is strictly narrower than čl. 10 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_1_c10_3 : Settled n_c10_3 n_c10_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_1_c10_3 : ¬ GenuineConflict n_c10_1 n_c10_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c10_1_c10_3)

theorem collide_c10_2_c10_3 : Collide n_c10_2 n_c10_3 ⟨14⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 10 st. 2 only, one under čl. 10 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c10_2_c10_3 : GenuineConflictAt n_c10_2 n_c10_3 ⟨14⟩ :=
  ⟨collide_c10_2_c10_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BihPpbd10
