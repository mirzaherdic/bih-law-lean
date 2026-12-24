import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihPnpi2

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-pnpi-2.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o načinu preuzimanja putnih isprava čl. 2: who collects a travel document, by the applicant's age.

* act: Pravilnik o načinu preuzimanja putnih isprava, Službeni glasnik BiH 55/09; jurisdiction `state`, rank `bylaw`;
  version: 55/09, IDDEEA's copy, not a gazette page; no amendment found.
* situation: A travel document ready for collection at the authority where it was applied for, by the completed years of age of the person it was issued to.
* measures: navršene godine života (godina; čl. 2 st. 3: "Za maloljetne osobe do navršenih 14 (četrnaest) godina starosti putnu ispravu preuzima jedan od roditelja, staratelj ili drugi zakonski zastupnik.").
* gap domain: every applicant who collects at the authority (čl. 2 st. 1: "Putnu ispravu podnosilac zahtjeva za izdavanje putne isprave, preuzima lično kod organa nadležnog za izdavanje putne isprave").
* reading: Ages are completed years. 'Do navršenih 14 godina' ends when the fourteenth year is completed, and the next paragraph starts there ('od navršenih 14'); written with the endpoint of the word 'do', the two paragraphs meet at 14, an artefact of the endpoint and not claimed as a defect. The same holds at 18.
* reading: The first paragraph is the general rule; the two age groups are narrower, so their collisions with it are settled by lex specialis.
* reading: Collection by the applicant alone, by a parent, and by the applicant accompanied by a parent are taken as three different ways that exclude each other.
* not modelled (unsupported): čl. 3 st. 1, "Izuzetno, putna isprava može se preuzeti putem punomoćnika, u slučaju kada je zahtjev za izdavanje putne isprave organ nadležan za izdavanje putne isprave zaprimio putem mobilne radne stanice.": a permission for an exceptional case, compared by reading with the law čl. 18 st. 7 and the instruction of 79/13, which are other acts.
* not modelled (unsupported): čl. 2 st. 2, "Diplomatsko-konzularno predstavništvo Bosne i Hercegovine, izuzetno, može izvršiti uručivanje putne isprave putem sigurne pošte.": a power of the consular office ('izuzetno') without a condition the grid could test.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihPnpi2

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu preuzimanja putnih isprava (Službeni glasnik BiH 55/09). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o načinu preuzimanja putnih isprava",
    gazette := "Službeni glasnik BiH 55/09", article }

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

/-- čl. 2 st. 1, its own conditions: "Putnu ispravu podnosilac zahtjeva za izdavanje putne isprave, preuzima lično kod organa nadležnog za izdavanje putne isprave" -/
def c2_1 : FRule Features Outcome :=
  ⟨"čl. 2 st. 1", [⟨fun _ => true, .always⟩], Outcome.applicant⟩
def g2_1 : FRule Features Outcome := c2_1
/-- čl. 2 st. 3, its own conditions: "Za maloljetne osobe do navršenih 14 (četrnaest) godina starosti putnu ispravu preuzima jedan od roditelja, staratelj ili drugi zakonski zastupnik." -/
def c2_3 : FRule Features Outcome :=
  ⟨"čl. 2 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .le 14 "godina"))⟩], Outcome.parent⟩
def g2_3 : FRule Features Outcome := c2_3
/-- čl. 2 st. 4, its own conditions: "Maloljetna osoba od navršenih 14 (četrnaest) godina do navršenih 18 (osamnaest) godina starosti, prilikom preuzimanja putne isprave mora biti u pratnji jednog od roditelja, staratelja ili drugog zakonskog zastupnika." -/
def c2_4 : FRule Features Outcome :=
  ⟨"čl. 2 st. 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 14 "godina")) (.atom (.cmp 0 .le 18 "godina")))⟩], Outcome.accompanied⟩
def g2_4 : FRule Features Outcome := c2_4

def rules : List (FRule Features Outcome) :=
  [g2_1, g2_3, g2_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every applicant who collects at the authority. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 2 st. 1", "čl. 2 st. 3"),
      ([0], "čl. 2 st. 3", "čl. 2 st. 1"),
      ([15], "čl. 2 st. 1", "čl. 2 st. 4"),
      ([15], "čl. 2 st. 4", "čl. 2 st. 1"),
      ([14], "čl. 2 st. 1", "čl. 2 st. 3"),
      ([14], "čl. 2 st. 1", "čl. 2 st. 4"),
      ([14], "čl. 2 st. 3", "čl. 2 st. 1"),
      ([14], "čl. 2 st. 3", "čl. 2 st. 4"),
      ([14], "čl. 2 st. 4", "čl. 2 st. 1"),
      ([14], "čl. 2 st. 4", "čl. 2 st. 3")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c2_1 : Text.g2_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g2_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c2_3 : Text.g2_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g2_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c2_4 : Text.g2_4.Holds a0 (Logic.vecFun [14]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g2_4.cond a0) = .found [[14]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A travel document ready for collection at the authority where it was applied for, by the completed years of age of the person it was issued to. -/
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

/-- čl. 2 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c2_1 : Norm CollectionCase Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 2 st. 1") Text.c2_1 []

/-- čl. 2 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c2_3 : Norm CollectionCase Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 2 st. 3") Text.c2_3 []

/-- čl. 2 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c2_4 : Norm CollectionCase Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 2 st. 4") Text.c2_4 []

theorem collide_c2_1_c2_3 : Collide n_c2_1 n_c2_3 ⟨0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 2 st. 3 is strictly narrower than čl. 2 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c2_1_c2_3 : Settled n_c2_3 n_c2_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c2_1_c2_3 : ¬ GenuineConflict n_c2_1 n_c2_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c2_1_c2_3)

theorem collide_c2_1_c2_4 : Collide n_c2_1 n_c2_4 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 2 st. 4 is strictly narrower than čl. 2 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c2_1_c2_4 : Settled n_c2_4 n_c2_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c2_1_c2_4 : ¬ GenuineConflict n_c2_1 n_c2_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c2_1_c2_4)

theorem collide_c2_3_c2_4 : Collide n_c2_3 n_c2_4 ⟨14⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 2 st. 3 only, one under čl. 2 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c2_3_c2_4 : GenuineConflictAt n_c2_3 n_c2_4 ⟨14⟩ :=
  ⟨collide_c2_3_c2_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BihPnpi2
