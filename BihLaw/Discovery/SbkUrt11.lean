import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkUrt11

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-urt-11.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK decree on working bodies čl. 11 st. 1: from whose funds the fee of a member is paid, by the kind of body and the act that set it up.

* act: Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca kantonalnih organa državne službe, Službene novine Srednjobosanskog kantona 4/26; jurisdiction `canton-srednjobosanski`, rank `bylaw`;
  version: 4/26 as published (corpus/, MH-2073).
* situation: A member of a working body, by whose body it is, the act that set it up, and whether it is a coordination body in a project implementation team.
* measures: .
* feature `cije` (`vladaPoslovnik` (osnovana Poslovnikom o radu Vlade Srednjobosanskog kantona), `vladaOdluka` (osnovana odlukom Vlade Srednjobosanskog kantona), `organ` (radnih tijela kantonalnih organa i službi)): čije je radno tijelo i kojim je aktom osnovano (čl. 11 st. 1 tač. a: "radnih tijela Vlade Srednjobosanskog kantona").
* feature `koordinacija` (yes/no): koordinaciono tijelo na nivou kantona u implementacionom timu projekta (čl. 11 st. 1 tač. c: "koordinacionih tijela na nivou Srednjobosanskog kantona kao članove implementacionih timova projekata").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* gap domain: every member of a working body: st. 1 says from which funds the fees of čl. 10 are paid (čl. 11 st. 1: "Naknade za rad iz člana 10. ove Uredbe isplaćuju se:").
* reading: A fee is paid once, from one body's funds; two payers clash (Outcomes.exact).
* reading: Item b) covers the bodies set up by a Government decision whoever proposed the decision: it names the prime minister and the heads of bodies.
* reading: Item c) is about coordination bodies whatever act set them up.
* not modelled (unsupported): čl. 11 st. 2, "iz sredstava Stručne službe Vlade Srednjobosanskog kantona": the fee of the secretary, another person; read: its two paragraphs divide the bodies as items a) and b).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkUrt11

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca kantonalnih organa državne službe (Službene novine Srednjobosanskog kantona 4/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca kantonalnih organa državne službe",
    gazette := "Službene novine Srednjobosanskog kantona 4/26", article }

/-- čije je radno tijelo i kojim je aktom osnovano (čl. 11 st. 1 tač. a: "radnih tijela Vlade Srednjobosanskog kantona"). -/
inductive Body where
  /-- osnovana Poslovnikom o radu Vlade Srednjobosanskog kantona (čl. 11 st. 1 tač. a) -/
  | vladaPoslovnik
  /-- osnovana odlukom Vlade Srednjobosanskog kantona (čl. 11 st. 1 tač. b) -/
  | vladaOdluka
  /-- radnih tijela kantonalnih organa i službi (čl. 11 st. 1 tač. d) -/
  | organ
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- čije je radno tijelo i kojim je aktom osnovano (čl. 11 st. 1 tač. a: "radnih tijela Vlade Srednjobosanskog kantona") -/
  cije : Body
  /-- koordinaciono tijelo na nivou kantona u implementacionom timu projekta (čl. 11 st. 1 tač. c: "koordinacionih tijela na nivou Srednjobosanskog kantona kao članove implementacionih timova projekata") -/
  koordinacija : Bool
  deriving DecidableEq, Repr

/-- cije = vladaPoslovnik, koordinacija = false -/
def a0 : Features := ⟨.vladaPoslovnik, false⟩
/-- cije = vladaPoslovnik, koordinacija = true -/
def a1 : Features := ⟨.vladaPoslovnik, true⟩
/-- cije = vladaOdluka, koordinacija = false -/
def a2 : Features := ⟨.vladaOdluka, false⟩
/-- cije = vladaOdluka, koordinacija = true -/
def a3 : Features := ⟨.vladaOdluka, true⟩
/-- cije = organ, koordinacija = false -/
def a4 : Features := ⟨.organ, false⟩
/-- cije = organ, koordinacija = true -/
def a5 : Features := ⟨.organ, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whose funds pay the fee. -/
inductive Outcome where
  /-- iz sredstava Stručne službe Vlade Srednjobosanskog kantona -/
  | strucnaSluzba
  /-- na čiji je prijedlog lice imenovano za člana radnog tijela -/
  | predlagac
  /-- iz sredstava tijela državne službe ili službe -/
  | svojOrgan
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 11 st. 1 tač. a, its own conditions: "za članove stalnih i povremenih radnih tijela Vlade Srednjobosanskog kantona osnovana Poslovnikom o radu Vlade Srednjobosanskog kantona - iz sredstava Stručne službe Vlade Srednjobosanskog kantona" -/
def c11_1_a : FRule Features Outcome :=
  ⟨"čl. 11 st. 1 tač. a", [⟨fun f => decide (f.cije = .vladaPoslovnik), .always⟩], Outcome.strucnaSluzba⟩
def g11_1_a : FRule Features Outcome := c11_1_a
/-- čl. 11 st. 1 tač. b, its own conditions: "za članove stalnih i povremenih radnih tijela Vlade Srednjobosanskog kantona osnovana odlukom Vlade Srednjobosanskog kantona, na prijedlog premijera Srednjobosanskog kantona ili na prijedlog rukovodioca resornog kantonalnog organa državne službe ili službe - iz sredstava organa državne službe ili službe na čiji je prijedlog lice imenovano za člana radnog tijela" -/
def c11_1_b : FRule Features Outcome :=
  ⟨"čl. 11 st. 1 tač. b", [⟨fun f => decide (f.cije = .vladaOdluka), .always⟩], Outcome.predlagac⟩
def g11_1_b : FRule Features Outcome := c11_1_b
/-- čl. 11 st. 1 tač. c, its own conditions: "za članove koordinacionih tijela na nivou Srednjobosanskog kantona kao članove implementacionih timova projekata koji se provode na nivou Srednjobosanskog kantona - iz sredstava tijela državne službe ili službe, na čiji je prijedlog lice imenovano za člana radnog tijela" -/
def c11_1_c : FRule Features Outcome :=
  ⟨"čl. 11 st. 1 tač. c", [⟨fun f => decide (f.koordinacija = true), .always⟩], Outcome.predlagac⟩
def g11_1_c : FRule Features Outcome := c11_1_c
/-- čl. 11 st. 1 tač. d, its own conditions: "za članove radnih tijela kantonalnih organa i službi - iz sredstava tijela državne službe ili službe." -/
def c11_1_d : FRule Features Outcome :=
  ⟨"čl. 11 st. 1 tač. d", [⟨fun f => decide (f.cije = .organ), .always⟩], Outcome.svojOrgan⟩
def g11_1_d : FRule Features Outcome := c11_1_d

def rules : List (FRule Features Outcome) :=
  [g11_1_a, g11_1_b, g11_1_c, g11_1_d]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every member of a working body: st. 1 says from which funds the fees of čl. 10 are paid. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 11 st. 1 tač. a", "čl. 11 st. 1 tač. c"),
      ([], "čl. 11 st. 1 tač. c", "čl. 11 st. 1 tač. a")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 11 st. 1 tač. c", "čl. 11 st. 1 tač. d"),
      ([], "čl. 11 st. 1 tač. d", "čl. 11 st. 1 tač. c")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c11_1_a : Text.g11_1_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_1_b : Text.g11_1_b.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1_b.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_1_c : Text.g11_1_c.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1_c.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_1_d : Text.g11_1_d.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1_d.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A member of a working body, by whose body it is, the act that set it up, and whether it is a coordination body in a project implementation team. -/
structure BodyMember where
  /-- čije je radno tijelo i kojim je aktom osnovano -/
  cije : Body
  /-- koordinaciono tijelo na nivou kantona u implementacionom timu projekta -/
  koordinacija : Bool
  deriving DecidableEq, Repr

/-- The measures of a `BodyMember`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading BodyMember where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.vladaPoslovnik, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `BodyMember`. -/
def feat (s : BodyMember) : Features := ⟨s.cije, s.koordinacija⟩

/-- čl. 11 st. 1 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c11_1_a : Norm BodyMember Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 1 tač. a") Text.c11_1_a []

/-- čl. 11 st. 1 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c11_1_c : Norm BodyMember Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 1 tač. c") Text.c11_1_c []

/-- čl. 11 st. 1 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c11_1_d : Norm BodyMember Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 1 tač. d") Text.c11_1_d []

theorem collide_c11_1_a_c11_1_c : Collide n_c11_1_a n_c11_1_c ⟨.vladaPoslovnik, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 11 st. 1 tač. a only, one under čl. 11 st. 1 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c11_1_a_c11_1_c : GenuineConflictAt n_c11_1_a n_c11_1_c ⟨.vladaPoslovnik, true⟩ :=
  ⟨collide_c11_1_a_c11_1_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.vladaPoslovnik, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.vladaOdluka, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c11_1_c_c11_1_d : Collide n_c11_1_c n_c11_1_d ⟨.organ, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 11 st. 1 tač. c only, one under čl. 11 st. 1 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c11_1_c_c11_1_d : GenuineConflictAt n_c11_1_c n_c11_1_d ⟨.organ, true⟩ :=
  ⟨collide_c11_1_c_c11_1_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.vladaPoslovnik, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.organ, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.SbkUrt11
