import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhObitelj39Promjena

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-obitelj-39-promjena.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽZH families law čl. 20 st. 2, 26 st. 2, 39 st. 2: from when a change that ends a right counts.

* act: Zakon o zaštiti obitelji s djecom, Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25, as read in corpus/.
* situation: A change that ends a right under the law, by the right it ends.
* measures: .
* feature `pravo` (`naknada` (prava na naknadu plaće), `dodatak` (prava na dodatak za treće i svako sljedeće dijete u obitelji), `drugo` (prava po ovom Zakonu)): pravo (čl. 39 st. 2: "Sve promjene koje su od utjecaja na ostvarivanje prava po ovom Zakonu").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every change that affects a right under the law (čl. 39 st. 2: "Sve promjene koje su od utjecaja na ostvarivanje prava po ovom Zakonu").
* reading: Čl. 20 st. 2 and 26 st. 2 each govern one right, čl. 39 st. 2 every right: both pairs are settled by specialis. The end of the last day of a month and the first day of the next are in fact the same moment.
* reading: One right at a time: 'naknada plaće' and 'dodatak' are two rights (čl. 9 tač. b, c), and a person who loses both has each ended by its own rule. 'drugo' is any other right under the law.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhObitelj39Promjena

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o zaštiti obitelji s djecom (Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25", article }

/-- pravo (čl. 39 st. 2: "Sve promjene koje su od utjecaja na ostvarivanje prava po ovom Zakonu"). -/
inductive Right where
  /-- prava na naknadu plaće (čl. 26 st. 2) -/
  | naknada
  /-- prava na dodatak za treće i svako sljedeće dijete u obitelji (čl. 20 st. 2) -/
  | dodatak
  /-- prava po ovom Zakonu (čl. 39 st. 2) -/
  | drugo
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- pravo (čl. 39 st. 2: "Sve promjene koje su od utjecaja na ostvarivanje prava po ovom Zakonu") -/
  pravo : Right
  deriving DecidableEq, Repr

/-- pravo = naknada -/
def a0 : Features := ⟨.naknada⟩
/-- pravo = dodatak -/
def a1 : Features := ⟨.dodatak⟩
/-- pravo = drugo -/
def a2 : Features := ⟨.drugo⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the day from which the change counts. -/
inductive Outcome where
  /-- s danom nastupanja novih okolnosti -/
  | dan
  /-- zadnji dan mjeseca -/
  | zadnji
  /-- od prvog dana narednog mjeseca -/
  | naredni
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 39 st. 2, its own conditions: "Sve promjene koje su od utjecaja na ostvarivanje prava po ovom Zakonu uzimaju se u obzir od prvog dana narednog mjeseca po njihovom nastupanju." -/
def c39_2 : FRule Features Outcome :=
  ⟨"čl. 39 st. 2", [⟨fun _ => true, .always⟩], Outcome.naredni⟩
def g39_2 : FRule Features Outcome := c39_2
/-- čl. 26 st. 2, its own conditions: "nadležno tijelo donosi rješenje o prestanku prava na naknadu plaće s danom nastupanja novih okolnosti" -/
def c26_2 : FRule Features Outcome :=
  ⟨"čl. 26 st. 2", [⟨fun f => decide (f.pravo = .naknada), .always⟩], Outcome.dan⟩
def g26_2 : FRule Features Outcome := c26_2
/-- čl. 20 st. 2, its own conditions: "Korisniku prava na dodatak za treće i svako sljedeće dijete u obitelji pravo prestaje na zadnji dan mjeseca u kojem je nastupila okolnost" -/
def c20_2 : FRule Features Outcome :=
  ⟨"čl. 20 st. 2", [⟨fun f => decide (f.pravo = .dodatak), .always⟩], Outcome.zadnji⟩
def g20_2 : FRule Features Outcome := c20_2

def rules : List (FRule Features Outcome) :=
  [g39_2, g26_2, g20_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every change that affects a right under the law. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 39 st. 2", "čl. 26 st. 2"),
      ([], "čl. 26 st. 2", "čl. 39 st. 2")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 39 st. 2", "čl. 20 st. 2"),
      ([], "čl. 20 st. 2", "čl. 39 st. 2")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c39_2 : Text.g39_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g39_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_2 : Text.g26_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_2 : Text.g20_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A change that ends a right under the law, by the right it ends. -/
structure Case where
  /-- pravo -/
  pravo : Right
  deriving DecidableEq, Repr

/-- The measures of a `Case`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Case where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.naknada⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Case`. -/
def feat (s : Case) : Features := ⟨s.pravo⟩

/-- čl. 39 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c39_2 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 39 st. 2") Text.c39_2 []

/-- čl. 26 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c26_2 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 2") Text.c26_2 []

/-- čl. 20 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c20_2 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 20 st. 2") Text.c20_2 []

theorem collide_c39_2_c26_2 : Collide n_c39_2 n_c26_2 ⟨.naknada⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 26 st. 2 is strictly narrower than čl. 39 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c39_2_c26_2 : Settled n_c26_2 n_c39_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.dodatak⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c39_2_c26_2 : ¬ GenuineConflict n_c39_2 n_c26_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c39_2_c26_2)

theorem collide_c39_2_c20_2 : Collide n_c39_2 n_c20_2 ⟨.dodatak⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 20 st. 2 is strictly narrower than čl. 39 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c39_2_c20_2 : Settled n_c20_2 n_c39_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.naknada⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c39_2_c20_2 : ¬ GenuineConflict n_c39_2 n_c20_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c39_2_c20_2)

end BihLaw.Discovery.ZzhObitelj39Promjena
