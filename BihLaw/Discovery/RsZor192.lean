import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZor192

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zor-192.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o radu čl. 192 st. 2 and čl. 178 st. 3: the shortest notice of a worker who resigns, in calendar days, and whether the resignation is for the employer's breach of its obligations.

* act: Zakon o radu, Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26; jurisdiction `rs`, rank `law`;
  version: the corpus text of 1/16 with the later amendments and decisions applied (not an official consolidated text; čl. 178 and čl. 192 as the corpus records them).
* situation: A worker's resignation (otkaz ugovora o radu koji daje radnik, čl. 178 st. 1), by the whole calendar days between its delivery and the leaving day the worker names (the notice), and by whether the worker resigns for the employer's breach of obligations under the law, other regulations, general acts or the contract (čl. 178 st. 3).
* measures: otkazni rok (dani od dostavljanja otkaza do dana koji je radnik naveo kao dan prestanka radnog odnosa) (dan; čl. 192 st. 2: "Otkazni rok ne može biti kraći od 15 kalendarskih dana ako otkaz ugovora o radu daje radnik").
* feature `breach` (yes/no): radnik otkazuje ugovor o radu zbog povrede obaveza od strane poslodavca (čl. 178 st. 3: "U slučaju da radnik otkazuje ugovor o radu zbog povrede obaveza od strane poslodavca").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: the two provisions name only the shortest notice: neither says that every notice must be judged by them (čl. 178 st. 2 'najmanje 15 dana' gives the same floor as čl. 192 st. 2), so no gap domain is searched.
* reading: One measure, the notice in whole calendar days: čl. 192 st. 2 writes 'kalendarskih dana'; čl. 178 st. 3 counts 'najmanje jedan dan prije dana koji je radnik naveo kao dan prestanka radnog odnosa', the same interval for the same act (no working days are named).
* reading: Outcomes: a notice shorter than 15 days 'ne može' (čl. 192 st. 2, a prohibition) and a notice of at least one day 'može' (čl. 178 st. 3, a permission) for a resignation for the employer's breach; two different outcomes for one notice is a clash (Outcomes.exact).
* reading: čl. 192 st. 2's own exception, 'osim u slučaju iz člana 171. stav 3.', names the worker deemed to have refused an annex (čl. 171 st. 3: 'Smatra se da je radnik odbio ponudu za zaključivanje aneksa ugovora'), not a resignation for the employer's breach; it is not read as an exception for the breach case (that would be a correction of the text). So no `unless`: the grid shows the collision as written, and the priority verdict decides it.
* reading: The situation is restricted to resignations by the worker: the second clause of čl. 192 st. 2 ('niti kraći od 30 kalendarskih dana ako otkaz ugovora o radu daje poslodavac') bounds the employer's notice and is in `outside`.
* reading: Priority: the grid compares the rules' conditions, and the notice, the conduct both rules judge, is part of them: čl. 178 st. 3 (breach, at least one day) is then not inside čl. 192 st. 2 (fewer than 15 days), so the verdict is 'genuine'. Read as norms, čl. 192 st. 2 governs every resignation and čl. 178 st. 3 only those for the employer's breach, a strictly narrower situation that lowers the floor of the notice: lex specialis decides it, as BIH-0061's rejection says. A floor on the notice as the outcome (not supported: bound outcomes take ceilings in KM) would let the grid see that.
* not modelled (unsupported): čl. 192 st. 2, "niti kraći od 30 kalendarskih dana ako otkaz ugovora o radu daje poslodavac": the employer's notice: another situation than a resignation.
* not modelled (unsupported): čl. 178 st. 2, "Otkaz ugovora o radu radnik dostavlja poslodavcu u pisanom obliku, najmanje 15 dana prije dana koji je radnik naveo kao dan prestanka radnog odnosa.": a duty on delivery with the same floor of 15 days as čl. 192 st. 2 and no outcome of its own for shorter notices (the form, 'u pisanom obliku', is another conduct).
* not modelled (unsupported): čl. 178 st. 4, "radnik može dati najdalje u roku od 15 dana od dana kada je saznao": a time limit counted from the day the worker learnt of the breach: a period from an event, another measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZor192

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o radu (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- radnik otkazuje ugovor o radu zbog povrede obaveza od strane poslodavca (čl. 178 st. 3: "U slučaju da radnik otkazuje ugovor o radu zbog povrede obaveza od strane poslodavca") -/
  breach : Bool
  deriving DecidableEq, Repr

/-- breach = false -/
def a0 : Features := ⟨false⟩
/-- breach = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether a notice of that length is lawful. -/
inductive Outcome where
  /-- ne može biti kraći od -/
  | nemoze
  /-- može dostaviti -/
  | moze
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "otkazni rok (dani od dostavljanja otkaza do dana koji je radnik naveo kao dan prestanka radnog odnosa)", unit := "dan" }]

/-- čl. 192 st. 2, its own conditions: "Otkazni rok ne može biti kraći od 15 kalendarskih dana ako otkaz ugovora o radu daje radnik" -/
def c192_2 : FRule Features Outcome :=
  ⟨"čl. 192 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .lt 15 "dan"))⟩], Outcome.nemoze⟩
def g192_2 : FRule Features Outcome := c192_2
/-- čl. 178 st. 3, its own conditions: "U slučaju da radnik otkazuje ugovor o radu zbog povrede obaveza od strane poslodavca koje proizilaze iz ovog zakona, drugih propisa, opštih akata i ugovora o radu, otkaz se poslodavcu može dostaviti najmanje jedan dan prije dana koji je radnik naveo kao dan prestanka radnog odnosa" -/
def c178_3 : FRule Features Outcome :=
  ⟨"čl. 178 st. 3", [⟨fun f => decide (f.breach = true), (.atom (.cmp 0 .ge 1 "dan"))⟩], Outcome.moze⟩
def g178_3 : FRule Features Outcome := c178_3

def rules : List (FRule Features Outcome) :=
  [g192_2, g178_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([1], "čl. 192 st. 2", "čl. 178 st. 3"),
      ([1], "čl. 178 st. 3", "čl. 192 st. 2")] := by decide

theorem text_reach_c192_2 : Text.g192_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g192_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c178_3 : Text.g178_3.Holds a1 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g178_3.cond a1) = .found [[1]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A worker's resignation (otkaz ugovora o radu koji daje radnik, čl. 178 st. 1), by the whole calendar days between its delivery and the leaving day the worker names (the notice), and by whether the worker resigns for the employer's breach of obligations under the law, other regulations, general acts or the contract (čl. 178 st. 3). -/
structure Resignation where
  /-- radnik otkazuje ugovor o radu zbog povrede obaveza od strane poslodavca -/
  breach : Bool
  /-- otkazni rok (dani od dostavljanja otkaza do dana koji je radnik naveo kao dan prestanka radnog odnosa), in dan -/
  notice : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Resignation`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Resignation where
  measures := Text.measures
  read s _ := s.notice
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Resignation`. -/
def feat (s : Resignation) : Features := ⟨s.breach⟩

/-- čl. 192 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c192_2 : Norm Resignation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 192 st. 2") Text.c192_2 []

/-- čl. 178 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c178_3 : Norm Resignation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 178 st. 3") Text.c178_3 []

theorem collide_c192_2_c178_3 : Collide n_c192_2 n_c178_3 ⟨true, 1⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 192 st. 2 only, one under čl. 178 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c192_2_c178_3 : GenuineConflictAt n_c192_2 n_c178_3 ⟨true, 1⟩ :=
  ⟨collide_c192_2_c178_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsZor192
