import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihIgreOdobrenje

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-igre-odobrenje.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o igrama na sreću čl. 8, 9, 10, 14, 19 and 48: the approval under which a game of chance is organised, by organiser (Lutrija BiH or another legal person) and kind of game (classic, tombola-bingo in closed premises, special).

* act: Zakon o igrama na sreću, Službene novine Federacije BiH 48/15, 60/15; jurisdiction `fbih`, rank `law`;
  version: 48/15 with the correction 60/15 applied by amend.py (corpus/).
* situation: A legal person organising one kind of game of chance in the Federation.
* measures: .
* feature `organiser` (`lutrija` (Lutrije BiH), `other` (pravnih lica registrovanih za priređivanje igara na sreću)): who organises: Lutrija BiH or another legal person registered for games of chance (čl. 1 st. 2: "Priređivanje igara na sreću na teritoriji Federacije realizuje se putem Lutrije BiH i pravnih lica registrovanih za priređivanje igara na sreću.").
* feature `game` (`classic` (Klasične igre na sreću), `tombola` (tombola - Bingo u zatvorenom prostoru), `special` (Posebne igre na sreću)): kind of game of chance as čl. 4 divides them (čl. 4 st. 1: "Igre na sreću dijele se na: klasične (lutrijske) i posebne igre na sreću.").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* gap domain: every organising of a game of chance in the Federation: čl. 1 st. 2 names the two kinds of organiser, čl. 4 st. 1 the two kinds of game (the classic ones split into tombola-bingo in closed premises, which čl. 14 treats apart, and the others) (čl. 1 st. 2: "Priređivanje igara na sreću na teritoriji Federacije realizuje se putem Lutrije BiH i pravnih lica registrovanih za priređivanje igara na sreću.").
* reading: One game organised by one organiser is organised under one approval regime: two different regimes for one case clash (Outcomes.exact). Whether a duty to hold the Ministry's approval and a duty to hold the tax authority's could both be met by holding both is not asked: the act names one approving body per game, and the question here is which provision names it.
* reading: čl. 8 st. 2 and čl. 19 st. 3 speak of Lutrija BiH alone and of every game of čl. 4 (čl. 19 st. 3: 'svih vrsta igara na sreću'), so they take no game value.
* reading: čl. 9 names no organiser and every game of čl. 4, so it takes no feature value. Read against the special rules for Lutrija BiH (čl. 8 st. 2, 19 st. 3), for classic games (čl. 14) and for tombola-bingo (čl. 14, 48 st. 1), its collisions are each answered by the narrower rule (lex specialis); čl. 14 says so in words ('isključivo', 'izuzev').
* reading: Sports clubs and associations (čl. 14, 48) are among the other legal persons registered for games of chance (čl. 1 st. 2, čl. 48 st. 2 tač. 1 'registrovan za priređivanje ove vrste igre na sreću'); other legal persons who are not sports clubs and organise tombola-bingo are left to čl. 14's first words ('isključivo putem Lutrije BiH'), which the grid does not split further.
* reading: čl. 3 tač. 2 defines the organiser as a legal person holding the Ministry's approval; Lutrija BiH needs none (čl. 8 st. 2, 19 st. 3) and the act still calls it 'isključivog ovlaštenog priređivača' (čl. 30 st. 1) and 'isključivi priređivač' (čl. 95 st. 2). The definition is not a rule on who needs which approval and is not on the grid.
* reading: čl. 14's closing words ('izuzev igre na sreću tombola bingo u zatvorenom prostoru koju mogu priređivati sportska društva i sportski savezi na osnovu odobrenja Porezne uprave') give the same outcome as čl. 48 st. 1 for the same case; one rule per citation, so the case is entered once, from čl. 48 st. 1.
* not modelled (unsupported): čl. 10 st. 1 tač. 1, "Lutrija BiH u skladu sa članom 8. stav 2. ovog zakona": restates čl. 8 st. 2 for special games by reference; the outcome is not in its words.
* not modelled (unsupported): čl. 109 st. 2, "na osnovu posebnog odobrenja Ministarstva imaju privredna društva koja posjeduju odobrenje za priređivanje igara na sreću klađenja": a second, separate approval for internet betting on top of the betting approval: another conduct (internet games), not a kind of game of čl. 4.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihIgreOdobrenje

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o igrama na sreću (Službene novine Federacije BiH 48/15, 60/15). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o igrama na sreću",
    gazette := "Službene novine Federacije BiH 48/15, 60/15", article }

/-- who organises: Lutrija BiH or another legal person registered for games of chance (čl. 1 st. 2: "Priređivanje igara na sreću na teritoriji Federacije realizuje se putem Lutrije BiH i pravnih lica registrovanih za priređivanje igara na sreću."). -/
inductive Organiser where
  /-- Lutrije BiH (čl. 1 st. 2) -/
  | lutrija
  /-- pravnih lica registrovanih za priređivanje igara na sreću (čl. 1 st. 2) -/
  | other
  deriving DecidableEq, Repr

/-- kind of game of chance as čl. 4 divides them (čl. 4 st. 1: "Igre na sreću dijele se na: klasične (lutrijske) i posebne igre na sreću."). -/
inductive Game where
  /-- Klasične igre na sreću (čl. 4 st. 2) -/
  | classic
  /-- tombola - Bingo u zatvorenom prostoru (čl. 4 st. 2 tač. 5) -/
  | tombola
  /-- Posebne igre na sreću (čl. 4 st. 3) -/
  | special
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- who organises: Lutrija BiH or another legal person registered for games of chance (čl. 1 st. 2: "Priređivanje igara na sreću na teritoriji Federacije realizuje se putem Lutrije BiH i pravnih lica registrovanih za priređivanje igara na sreću.") -/
  organiser : Organiser
  /-- kind of game of chance as čl. 4 divides them (čl. 4 st. 1: "Igre na sreću dijele se na: klasične (lutrijske) i posebne igre na sreću.") -/
  game : Game
  deriving DecidableEq, Repr

/-- organiser = lutrija, game = classic -/
def a0 : Features := ⟨.lutrija, .classic⟩
/-- organiser = lutrija, game = tombola -/
def a1 : Features := ⟨.lutrija, .tombola⟩
/-- organiser = lutrija, game = special -/
def a2 : Features := ⟨.lutrija, .special⟩
/-- organiser = other, game = classic -/
def a3 : Features := ⟨.other, .classic⟩
/-- organiser = other, game = tombola -/
def a4 : Features := ⟨.other, .tombola⟩
/-- organiser = other, game = special -/
def a5 : Features := ⟨.other, .special⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the approval under which the game is organised: none needed, the Ministry's, the tax authority's, or none possible (the game is reserved to Lutrija BiH). -/
inductive Outcome where
  /-- nije potrebno -/
  | noApproval
  /-- odobrenja Ministarstva -/
  | ministry
  /-- odobrenja Porezne uprave -/
  | taxAuthority
  /-- isključivo putem Lutrije BiH -/
  | reserved
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 8 st. 2, its own conditions: "Pravo priređivanja igara na sreću iz člana 4. ovog zakona Federacija prenosi na Lutriju BiH, kojoj za priređivanje nije potrebno posebno odobrenje Ministarstva." -/
def c8_2 : FRule Features Outcome :=
  ⟨"čl. 8 st. 2", [⟨fun f => decide (f.organiser = .lutrija), .always⟩], Outcome.noApproval⟩
def g8_2 : FRule Features Outcome := c8_2
/-- čl. 19 st. 3, its own conditions: "Djelatnost Lutrije BiH je priređivanje svih vrsta igara na sreću i igara za zabavu u skladu sa ovim zakonom i za priređivanje istih Lutriji BiH nije potrebno odobrenje Ministarstva." -/
def c19_3 : FRule Features Outcome :=
  ⟨"čl. 19 st. 3", [⟨fun f => decide (f.organiser = .lutrija), .always⟩], Outcome.noApproval⟩
def g19_3 : FRule Features Outcome := c19_3
/-- čl. 9, its own conditions: "Igre na sreću iz člana 4. ovog zakona priređuju se na osnovu ovog zakona i odobrenja Ministarstva." -/
def c9 : FRule Features Outcome :=
  ⟨"čl. 9", [⟨fun _ => true, .always⟩], Outcome.ministry⟩
def g9 : FRule Features Outcome := c9
/-- čl. 8 st. 3, its own conditions: "Druga pravna lica, registrovana za priređivanje igara na sreću na teritoriji Federacije, mogu pod uslovima predviđenim ovim zakonom, na osnovu odobrenja Ministarstva, priređivati igre iz člana 4. stav 3. ovog zakona." -/
def c8_3 : FRule Features Outcome :=
  ⟨"čl. 8 st. 3", [⟨fun f => decide (f.organiser = .other) && decide (f.game = .special), .always⟩], Outcome.ministry⟩
def g8_3 : FRule Features Outcome := c8_3
/-- čl. 10 st. 1 tač. 2, its own conditions: "privredna društva sa sjedištem u Federaciji koja su registrovana za priređivanje posebnih igara na sreću predviđenih ovim zakonom, na osnovu odobrenja Ministarstva." -/
def c10_1_2 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1 tač. 2", [⟨fun f => decide (f.organiser = .other) && decide (f.game = .special), .always⟩], Outcome.ministry⟩
def g10_1_2 : FRule Features Outcome := c10_1_2
/-- čl. 14, its own conditions: "Klasične (lutrijske) igre priređuju se isključivo putem Lutrije BiH pod uslovima predviđenim ovim zakonom" -/
def c14 : FRule Features Outcome :=
  ⟨"čl. 14", [⟨fun f => decide (f.organiser = .other) && decide (f.game = .classic), .always⟩], Outcome.reserved⟩
def g14 : FRule Features Outcome := c14
/-- čl. 48 st. 1, its own conditions: "Tombola - Bingo u zatvorenom prostoru je igra na sreću koju priređuju sportska društva i sportski savezi na osnovu odobrenja Porezne uprave." -/
def c48_1 : FRule Features Outcome :=
  ⟨"čl. 48 st. 1", [⟨fun f => decide (f.organiser = .other) && decide (f.game = .tombola), .always⟩], Outcome.taxAuthority⟩
def g48_1 : FRule Features Outcome := c48_1

def rules : List (FRule Features Outcome) :=
  [g8_2, g19_3, g9, g8_3, g10_1_2, g14, g48_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every organising of a game of chance in the Federation: čl. 1 st. 2 names the two kinds of organiser, čl. 4 st. 1 the two kinds of game (the classic ones split into tombola-bingo in closed premises, which čl. 14 treats apart, and the others). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 8 st. 2", "čl. 9"),
      ([], "čl. 19 st. 3", "čl. 9"),
      ([], "čl. 9", "čl. 8 st. 2"),
      ([], "čl. 9", "čl. 19 st. 3")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 8 st. 2", "čl. 9"),
      ([], "čl. 19 st. 3", "čl. 9"),
      ([], "čl. 9", "čl. 8 st. 2"),
      ([], "čl. 9", "čl. 19 st. 3")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 8 st. 2", "čl. 9"),
      ([], "čl. 19 st. 3", "čl. 9"),
      ([], "čl. 9", "čl. 8 st. 2"),
      ([], "čl. 9", "čl. 19 st. 3")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 9", "čl. 14"),
      ([], "čl. 14", "čl. 9")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([], "čl. 9", "čl. 48 st. 1"),
      ([], "čl. 48 st. 1", "čl. 9")] := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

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

theorem text_reach_c8_2 : Text.g8_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_3 : Text.g19_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c9 : Text.g9.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_3 : Text.g8_3.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_3.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_1_2 : Text.g10_1_2.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1_2.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c14 : Text.g14.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c48_1 : Text.g48_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A legal person organising one kind of game of chance in the Federation. -/
structure Organising where
  /-- who organises: Lutrija BiH or another legal person registered for games of chance -/
  organiser : Organiser
  /-- kind of game of chance as čl. 4 divides them -/
  game : Game
  deriving DecidableEq, Repr

/-- The measures of a `Organising`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Organising where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.lutrija, .classic⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Organising`. -/
def feat (s : Organising) : Features := ⟨s.organiser, s.game⟩

/-- čl. 8 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c8_2 : Norm Organising Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 2") Text.c8_2 []

/-- čl. 9, a duty with no exception written elsewhere. -/
abbrev n_c9 : Norm Organising Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9") Text.c9 []

/-- čl. 19 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c19_3 : Norm Organising Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 3") Text.c19_3 []

/-- čl. 14, a duty with no exception written elsewhere. -/
abbrev n_c14 : Norm Organising Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14") Text.c14 []

/-- čl. 48 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c48_1 : Norm Organising Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 48 st. 1") Text.c48_1 []

theorem collide_c8_2_c9 : Collide n_c8_2 n_c9 ⟨.lutrija, .classic⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 8 st. 2 is strictly narrower than čl. 9 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c8_2_c9 : Settled n_c8_2 n_c9 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.other, .classic⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c8_2_c9 : ¬ GenuineConflict n_c8_2 n_c9 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c8_2_c9)

theorem collide_c19_3_c9 : Collide n_c19_3 n_c9 ⟨.lutrija, .classic⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 19 st. 3 is strictly narrower than čl. 9 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c19_3_c9 : Settled n_c19_3 n_c9 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.other, .classic⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c19_3_c9 : ¬ GenuineConflict n_c19_3 n_c9 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c19_3_c9)

theorem collide_c9_c14 : Collide n_c9 n_c14 ⟨.other, .classic⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 14 is strictly narrower than čl. 9 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c9_c14 : Settled n_c14 n_c9 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.lutrija, .classic⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c9_c14 : ¬ GenuineConflict n_c9 n_c14 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c9_c14)

theorem collide_c9_c48_1 : Collide n_c9 n_c48_1 ⟨.other, .tombola⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 48 st. 1 is strictly narrower than čl. 9 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c9_c48_1 : Settled n_c48_1 n_c9 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.lutrija, .classic⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c9_c48_1 : ¬ GenuineConflict n_c9 n_c48_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c9_c48_1)

end BihLaw.Discovery.FbihIgreOdobrenje
