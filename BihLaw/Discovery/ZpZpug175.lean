import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpZpug175

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-zpug-175.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Posavski Zakon o prostornom uređenju i građenju čl. 175 st. 4 (second rule) and st. 5 and čl. 157 st. 3: where an appeal against an urban planning and building inspector's decision goes, by whether a cantonal or a city/municipal inspector made it and whether it is a decision on removing a building for dilapidation or damage (čl. 157 st. 1).

* act: Zakon o prostornom uređenju i građenju Županije Posavske, Narodne novine Županije Posavske 6/16, 10/19, 9/24; jurisdiction `canton-posavski`, rank `law`;
  version: the corpus text of 6/16 with 10/19 and 9/24 applied (not an official consolidated text; čl. 157 and čl. 175 are 6/16 text with the words 9/24 čl. 3 st. 1 inserted).
* situation: A decision (rješenje) of an urban planning and building inspector, cantonal or city/municipal (čl. 175 st. 2), by two yes/no features: whether the cantonal inspector made it, and whether it orders the removal of a building or part of one for dilapidation, natural disaster, war damage or major damage (čl. 157 st. 1).
* measures: .
* feature `zupanijski` (yes/no): rješenje je donio županijski inspektor (false: gradski/općinski inspektor) (čl. 175 st. 2: "Na rješenje županijskog ili gradskog/općinskog inspektora može se izjaviti žalba").
* feature `uklanjanje` (yes/no): rješenje o uklanjanju građevine zbog fizičke dotrajalosti, elementarnih nepogoda ili ratnih dejstava i većih oštećenja (čl. 157 st. 1) (čl. 157 st. 1: "rješenjem određuje uklanjanje građevine ili dijela građevine za koje se utvrdi da zbog fizičke dotrajalosti, elementarnih nepogoda ili ratnih dejstava i većih oštećenja ne može dalje služiti svojoj namjeni").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: čl. 175 st. 2 allows an appeal against every decision of a cantonal or city/municipal inspector, and čl. 175 st. 4 names a body for each of the two; the act names no further domain of decisions whose appeal body it undertakes to fix, so a gap search would only repeat st. 4.
* reading: The situation is a first decision of an inspector, the decision čl. 175 st. 2 allows an appeal against ('Na rješenje županijskog ili gradskog/općinskog inspektora može se izjaviti žalba'); the Ministry's own decisions, which st. 5 also names, are not in the situation type (outside).
* reading: čl. 175 st. 4 is one sentence with two rules joined by ' a ' without a comma, so it is cited once, for its second rule (the cantonal inspector's decisions go to the Ministry, norm #cl-175-4.2); the first rule (a city/municipal inspector's decisions go to the cantonal inspector) is in `outside` and read by hand.
* reading: čl. 175 st. 5 is read as written: 'Na rješenje koje je donio županijski inspektor' names every decision of the cantonal inspector, with no 'u drugom stupnju' (the USK twin, USK čl. 162 st. 6, has 'doneseno u drugom stepenu'). The other reading, that st. 5 means the cantonal inspector's decisions on appeal from a city/municipal inspector (st. 4 first clause), is not written into the schedule: it would add words the paragraph lacks. The collision it would remove is recorded as a candidate with both readings.
* reading: čl. 157 st. 3's 'rješenja iz prethodnog stavka' is read as the removal decision of st. 1 (st. 2 holds no decision, only the procedure; the reference is printed as in the gazette). 'Nadležni urbanističko-građevinski inspektor' (st. 1) is cantonal or city/municipal, so the rule tests only whether the decision is one of removal.
* reading: The outcomes exclude each other for one decision (Outcomes.exact): an appeal to one body, to another, or none.
* reading: Priority: the grid compares the rules' conditions. Where čl. 157 st. 3 meets čl. 175 st. 5 (a removal decision of the cantonal inspector) neither condition is inside the other, so the verdict is 'genuine'; the record rereads it with the st. 4 / st. 5 candidate. The first rule of st. 4 (outside) against čl. 157 st. 3 is read by hand: čl. 175 gives the general appeal route for every decision taken 'u postupku inspekcijskog nadzora' (st. 1) and čl. 157 a route of its own for one kind of decision in an urgent procedure ('Ovaj postupak ima karakter hitnosti', st. 2), lex specialis at the level of the decisions they govern.
* not modelled (unsupported): čl. 175 st. 4, "Žalba se podnosi županijskom inspektoru, ako je rješenje donio općinski odnosno gradski inspektor": the first of the two rules of st. 4's one sentence (joined by ' a ' without a comma, so it cannot be cited as a clause, and a schedule takes one rule per citation); the second, for the cantonal inspector's decisions, is the rule cited. Read by hand: for a removal decision of a city/municipal inspector it names the cantonal inspector where čl. 157 st. 3 names the Ministry, a pair the record rereads (čl. 157 st. 3 is the special route for removal decisions)..
* not modelled (unsupported): čl. 175 st. 5, "Na rješenje koje je donio županijski inspektor, odnosno Ministarstvo, ne može se uložiti žalba": the second subject, decisions of the Ministry (on appeal), is not an inspector's first decision; only the cantonal inspector's part is a rule of this schedule.
* not modelled (unsupported): čl. 175 st. 2, "Na rješenje županijskog ili gradskog/općinskog inspektora može se izjaviti žalba u roku od 15 dana od prijema rješenja.": allows an appeal against every decision of either inspector without naming the body; it is the source of the situation type (the cantonal inspector's part of it is weighed against st. 5 in the candidate), not a value of the outcome.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpZpug175

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- rješenje je donio županijski inspektor (false: gradski/općinski inspektor) (čl. 175 st. 2: "Na rješenje županijskog ili gradskog/općinskog inspektora može se izjaviti žalba") -/
  zupanijski : Bool
  /-- rješenje o uklanjanju građevine zbog fizičke dotrajalosti, elementarnih nepogoda ili ratnih dejstava i većih oštećenja (čl. 157 st. 1) (čl. 157 st. 1: "rješenjem određuje uklanjanje građevine ili dijela građevine za koje se utvrdi da zbog fizičke dotrajalosti, elementarnih nepogoda ili ratnih dejstava i većih oštećenja ne može dalje služiti svojoj namjeni") -/
  uklanjanje : Bool
  deriving DecidableEq, Repr

/-- zupanijski = false, uklanjanje = false -/
def a0 : Features := ⟨false, false⟩
/-- zupanijski = false, uklanjanje = true -/
def a1 : Features := ⟨false, true⟩
/-- zupanijski = true, uklanjanje = false -/
def a2 : Features := ⟨true, false⟩
/-- zupanijski = true, uklanjanje = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- where the appeal against the decision lies: to the Ministry, or no appeal (only an administrative dispute); the cantonal inspector as appeal body (st. 4 first rule) is outside. -/
inductive Outcome where
  /-- Ministarstvu -/
  | ministarstvo
  /-- ne može se uložiti žalba -/
  | bezZalbe
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 175 st. 4, its own conditions: "a ako je rješenje donio županijski inspektor, žalba se podnosi nadležnom Ministarstvu" -/
def c175_4 : FRule Features Outcome :=
  ⟨"čl. 175 st. 4", [⟨fun f => decide (f.zupanijski = true), .always⟩], Outcome.ministarstvo⟩
def g175_4 : FRule Features Outcome := c175_4
/-- čl. 175 st. 5, its own conditions: "Na rješenje koje je donio županijski inspektor, odnosno Ministarstvo, ne može se uložiti žalba" -/
def c175_5 : FRule Features Outcome :=
  ⟨"čl. 175 st. 5", [⟨fun f => decide (f.zupanijski = true), .always⟩], Outcome.bezZalbe⟩
def g175_5 : FRule Features Outcome := c175_5
/-- čl. 157 st. 3, its own conditions: "Žalba protiv rješenja iz prethodnog stavka ne odlaže izvršenje rješenja. Žalbu Ministarstvu podnosi vlasnik ili drugi zakoniti korisnik građevine." -/
def c157_3 : FRule Features Outcome :=
  ⟨"čl. 157 st. 3", [⟨fun f => decide (f.uklanjanje = true), .always⟩], Outcome.ministarstvo⟩
def g157_3 : FRule Features Outcome := c157_3

def rules : List (FRule Features Outcome) :=
  [g175_4, g175_5, g157_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 175 st. 4", "čl. 175 st. 5"),
      ([], "čl. 175 st. 5", "čl. 175 st. 4")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 175 st. 4", "čl. 175 st. 5"),
      ([], "čl. 175 st. 5", "čl. 175 st. 4"),
      ([], "čl. 175 st. 5", "čl. 157 st. 3"),
      ([], "čl. 157 st. 3", "čl. 175 st. 5")] := by decide

theorem text_reach_c175_4 : Text.g175_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g175_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c175_5 : Text.g175_5.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g175_5.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c157_3 : Text.g157_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g157_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A decision (rješenje) of an urban planning and building inspector, cantonal or city/municipal (čl. 175 st. 2), by two yes/no features: whether the cantonal inspector made it, and whether it orders the removal of a building or part of one for dilapidation, natural disaster, war damage or major damage (čl. 157 st. 1). -/
structure InspectorDecision where
  /-- rješenje je donio županijski inspektor (false: gradski/općinski inspektor) -/
  zupanijski : Bool
  /-- rješenje o uklanjanju građevine zbog fizičke dotrajalosti, elementarnih nepogoda ili ratnih dejstava i većih oštećenja (čl. 157 st. 1) -/
  uklanjanje : Bool
  deriving DecidableEq, Repr

/-- The measures of a `InspectorDecision`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading InspectorDecision where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `InspectorDecision`. -/
def feat (s : InspectorDecision) : Features := ⟨s.zupanijski, s.uklanjanje⟩

/-- čl. 175 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c175_4 : Norm InspectorDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 175 st. 4") Text.c175_4 []

/-- čl. 175 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c175_5 : Norm InspectorDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 175 st. 5") Text.c175_5 []

/-- čl. 157 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c157_3 : Norm InspectorDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 157 st. 3") Text.c157_3 []

theorem collide_c175_4_c175_5 : Collide n_c175_4 n_c175_5 ⟨true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

theorem collide_c175_5_c157_3 : Collide n_c175_5 n_c157_3 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 175 st. 5 only, one under čl. 157 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c175_5_c157_3 : GenuineConflictAt n_c175_5 n_c157_3 ⟨true, true⟩ :=
  ⟨collide_c175_5_c157_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZpZpug175
