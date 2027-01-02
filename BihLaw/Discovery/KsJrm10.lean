import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsJrm10

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-jrm-10.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS public order law čl. 10 st. 2 and 3: a ban on the activity, by an earlier punishment within two years.

* act: Zakon o prekršajima protiv javnog reda i mira, Službene novine Kantona Sarajevo 18/07, 7/08, 34/20; jurisdiction `canton-sarajevo`, rank `law`;
  version: Službene novine Kantona Sarajevo 18/07, 7/08, 34/20, as read in corpus/.
* situation: A person running a business is punished for an offence that both paragraphs list, by whether they were finally punished for one of them in the last two years.
* measures: .
* feature `again` (yes/no): kažnjen u posljednje dvije godine (čl. 10 st. 3: "u toku posljednje dvije godine bilo kažnjeno pravosnažnom odlukom").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every such punishment of a person running a business (čl. 10 st. 2: "(2) Preduzeću ili drugom pravnom licu ili imaocu radnje koja se bavi ugostiteljskom djelatnošću, njihovom odgovornom licu ili licu kome je povjereno vođenje radnje, za prekršaje iz člana 8. stav (3) tačka h), stav (4) tač. a) i c), stav (5) tač. a), d), i) i m) i člana 9. stav (4) ovog zakona može se izreći zaštitna mjera zabrane vršenja ugostiteljske djelatnosti u periodu do šest mjeseci.").
* reading: The outcome is whether the ban may or must be imposed. A raw collision is the written rule for repeated offences beside the general one, both of one article.
* reading: St. 3 leaves out čl. 8 st. 5 tač. a and m, which st. 2 names: those offences are outside the situations, and for them the ban stays a choice.
* reading: The same ban against čl. 32 of the FBiH misdemeanour law is another legal order: no part of the schedule.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsJrm10

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima protiv javnog reda i mira (Službene novine Kantona Sarajevo 18/07, 7/08, 34/20). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira",
    gazette := "Službene novine Kantona Sarajevo 18/07, 7/08, 34/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kažnjen u posljednje dvije godine (čl. 10 st. 3: "u toku posljednje dvije godine bilo kažnjeno pravosnažnom odlukom") -/
  again : Bool
  deriving DecidableEq, Repr

/-- again = false -/
def a0 : Features := ⟨false⟩
/-- again = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the ban is left to the court or ordered. -/
inductive Outcome where
  /-- može se izreći -/
  | may
  /-- obavezno izreći -/
  | must
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 10 st. 2, its own conditions: "(2) Preduzeću ili drugom pravnom licu ili imaocu radnje koja se bavi ugostiteljskom djelatnošću, njihovom odgovornom licu ili licu kome je povjereno vođenje radnje, za prekršaje iz člana 8. stav (3) tačka h), stav (4) tač. a) i c), stav (5) tač. a), d), i) i m) i člana 9. stav (4) ovog zakona može se izreći zaštitna mjera zabrane vršenja ugostiteljske djelatnosti u periodu do šest mjeseci." -/
def c10_2 : FRule Features Outcome :=
  ⟨"čl. 10 st. 2", [⟨fun _ => true, .always⟩], Outcome.may⟩
def g10_2 : FRule Features Outcome := c10_2
/-- čl. 10 st. 3, its own conditions: "(3) Ako se prilikom izricanja kazni za prekršaje iz čl. 8. stav (3) tačka h), stav (4) tač. a) i c), stav (5) tačka d) i i) i člana 9. stav (4) ovog zakona utvrdi da je lice iz stava (2) ovog člana u toku posljednje dvije godine bilo kažnjeno pravosnažnom odlukom za neki od prekršaja predviđen u navedenim članovima, tom licu će se obavezno izreći zaštitna mjera iz stava (2) ovog člana." -/
def c10_3 : FRule Features Outcome :=
  ⟨"čl. 10 st. 3", [⟨fun f => decide (f.again = true), .always⟩], Outcome.must⟩
def g10_3 : FRule Features Outcome := c10_3

def rules : List (FRule Features Outcome) :=
  [g10_2, g10_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every such punishment of a person running a business. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 10 st. 2", "čl. 10 st. 3"),
      ([], "čl. 10 st. 3", "čl. 10 st. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c10_2 : Text.g10_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_3 : Text.g10_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A person running a business is punished for an offence that both paragraphs list, by whether they were finally punished for one of them in the last two years. -/
structure Ban where
  /-- kažnjen u posljednje dvije godine -/
  again : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Ban`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Ban where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Ban`. -/
def feat (s : Ban) : Features := ⟨s.again⟩

/-- čl. 10 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c10_2 : Norm Ban Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 2") Text.c10_2 []

/-- čl. 10 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c10_3 : Norm Ban Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 3") Text.c10_3 []

theorem collide_c10_2_c10_3 : Collide n_c10_2 n_c10_3 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 10 st. 3 is strictly narrower than čl. 10 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_2_c10_3 : Settled n_c10_3 n_c10_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_2_c10_3 : ¬ GenuineConflict n_c10_2 n_c10_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c10_2_c10_3)

end BihLaw.Discovery.KsJrm10
