import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKzDijete

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-dijete.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 165, 172, 173 and 193: imprisonment for sexual intercourse with a child, by age, force and relation.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: A completed sexual intercourse with a child as victim, by the age of the child, the use of force and the relation of the perpetrator.
* measures: dob djeteta (godina; čl. 172 st. 1: "sa djetetom mlađim od petnaest godina").
* feature `force` (yes/no): sila ili prijetnja (čl. 165 st. 1: "upotrebom sile ili prijetnje").
* feature `trusted` (yes/no): srodnik ili lice kojem je dijete povjereno (čl. 172 st. 2: "srodnik po krvi u pravoj liniji").
* feature `incest` (yes/no): krvni srodnik u pravoj liniji, brat ili sestra (čl. 193: "sa srodnikom po krvi u pravoj liniji ili sa bratom, odnosno sestrom").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: The chapter on sexual offences against children has other acts (čl. 173 st. 2–4, 174–178) outside the situation type..
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: The victim is a child; the grid value 15 is the 15th birthday and every later age sorts as above 15 ('starijem od petnaest godina').
* reading: 'Prijetnja' in čl. 172 st. 3 is wider than the threat to life or body of čl. 165 st. 1; the feature is the force both name.
* reading: Čl. 173 st. 3 (abuse of position, weakness) and the other circumstances of čl. 165 st. 2 and 172 st. 3 are read by hand.
* not modelled (unsupported): čl. 178 st. 1, "sa djetetom starijim od petnaest godina": another act (arranging a meeting), split at the age of fifteen; read by hand.
* not modelled (unsupported): čl. 178 st. 2, "prema djetetu mlađem od petnaest godina": another act (arranging a meeting), split at the age of fifteen; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKzDijete

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- sila ili prijetnja (čl. 165 st. 1: "upotrebom sile ili prijetnje") -/
  force : Bool
  /-- srodnik ili lice kojem je dijete povjereno (čl. 172 st. 2: "srodnik po krvi u pravoj liniji") -/
  trusted : Bool
  /-- krvni srodnik u pravoj liniji, brat ili sestra (čl. 193: "sa srodnikom po krvi u pravoj liniji ili sa bratom, odnosno sestrom") -/
  incest : Bool
  deriving DecidableEq, Repr

/-- force = false, trusted = false, incest = false -/
def a0 : Features := ⟨false, false, false⟩
/-- force = false, trusted = false, incest = true -/
def a1 : Features := ⟨false, false, true⟩
/-- force = false, trusted = true, incest = false -/
def a2 : Features := ⟨false, true, false⟩
/-- force = false, trusted = true, incest = true -/
def a3 : Features := ⟨false, true, true⟩
/-- force = true, trusted = false, incest = false -/
def a4 : Features := ⟨true, false, false⟩
/-- force = true, trusted = false, incest = true -/
def a5 : Features := ⟨true, false, true⟩
/-- force = true, trusted = true, incest = false -/
def a6 : Features := ⟨true, true, false⟩
/-- force = true, trusted = true, incest = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- the range of imprisonment laid down. -/
inductive Outcome where
  /-- kaznom zatvora od tri do deset godina -/
  | y3to10
  /-- kaznom zatvora od pet do petnaest godina -/
  | y5to15
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  /-- kaznom zatvorom najmanje osam godina -/
  | min8
  /-- kaznom zatvora od dvije do osam godina -/
  | y2to8
  /-- kaznom zatvora od jedne do pet godina -/
  | y1to5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dob djeteta", unit := "godina" }]

/-- čl. 165 st. 1, its own conditions: "Ko drugog prinudi na obljubu ili s njom izjednačenu polnu radnju upotrebom sile ili prijetnje da će neposredno napasti na život ili tijelo tog ili njemu bliskog lica, kazniće se kaznom zatvora od tri do deset godina." -/
def c165_1 : FRule Features Outcome :=
  ⟨"čl. 165 st. 1", [⟨fun f => decide (f.force = true), .always⟩], Outcome.y3to10⟩
def g165_1 : FRule Features Outcome := c165_1
/-- čl. 165 st. 2, its own conditions: "Ako je djelo iz stava 1. ovog člana izvršeno prema djetetu starijem od petnaest godina, ili na naročito svirep ili naročito ponižavajući način, ili od strane više lica, ili iz mržnje, ili je usljed djela nastupila teška tjelesna povreda, teško narušenje zdravlja ili trudnoća silovanog ženskog lica, učinilac će se kazniti kaznom zatvora od pet do petnaest godina." -/
def c165_2 : FRule Features Outcome :=
  ⟨"čl. 165 st. 2", [⟨fun f => decide (f.force = true), (.atom (.cmp 0 .gt 15 "godina"))⟩], Outcome.y5to15⟩
def g165_2 : FRule Features Outcome := c165_2
/-- čl. 172 st. 1, its own conditions: "Ko izvrši obljubu ili s njom izjednačenu polnu radnju sa djetetom mlađim od petnaest godina, kazniće se kaznom zatvora od dvije do deset godina." -/
def c172_1 : FRule Features Outcome :=
  ⟨"čl. 172 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.y2to10⟩
def g172_1 : FRule Features Outcome := c172_1
/-- čl. 172 st. 2, its own conditions: "Ako djelo iz stava 1. ovog člana izvrši srodnik po krvi u pravoj liniji do bilo kojeg stepena, a u pobočnoj liniji zaključno sa četvrtim stepenom, očuh, maćeha, usvojilac, staralac, nastavnik, vaspitač, ljekar, vjerski službenik ili drugo lice kojem je dijete povjereno radi učenja, vaspitanja, čuvanja, staranja ili njege, učinilac će se kazniti kaznom zatvora od pet do petnaest godina." -/
def c172_2 : FRule Features Outcome :=
  ⟨"čl. 172 st. 2", [⟨fun f => decide (f.trusted = true), (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.y5to15⟩
def g172_2 : FRule Features Outcome := c172_2
/-- čl. 172 st. 3, its own conditions: "Ako je djelo iz stava 1. ovog člana izvršeno upotrebom sile ili prijetnje, ili iskorištavanjem duševne poremećenosti ili nemoćnog stanja djeteta, ili na naročito svirep ili ponižavajući način, ili od strane više lica, ili postoji velika nesrazmjera u zrelosti i uzrastu između učinioca i žrtve, ili je usljed djela nastupila teška tjelesna povreda, teško narušavanje zdravlja ili trudnoća lica prema kojem je djelo izvršeno, učinilac će se kazniti kaznom zatvorom najmanje osam godina." -/
def c172_3 : FRule Features Outcome :=
  ⟨"čl. 172 st. 3", [⟨fun f => decide (f.force = true), (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.min8⟩
def g172_3 : FRule Features Outcome := c172_3
/-- čl. 173 st. 1, its own conditions: "Srodnik po krvi u pravoj liniji do bilo kojeg stepena, a u pobočnoj liniji zaključno sa četvrtim stepenom, očuh, maćeha, usvojilac, staralac, nastavnik, vaspitač, ljekar, vjerski službenik ili drugo lice koje izvrši obljubu ili sa njom izjednačenu polnu radnju sa djetetom koje je navršilo petnaest godina koje mu je povjereno radi učenja, vaspitanja, čuvanja, staranja ili njege, kazniće se kaznom zatvora od dvije do osam godina." -/
def c173_1 : FRule Features Outcome :=
  ⟨"čl. 173 st. 1", [⟨fun f => decide (f.trusted = true), (.atom (.cmp 0 .ge 15 "godina"))⟩], Outcome.y2to8⟩
def g173_1 : FRule Features Outcome := c173_1
/-- čl. 193, its own conditions: "Ko izvrši obljubu sa srodnikom po krvi u pravoj liniji ili sa bratom, odnosno sestrom, kazniće se kaznom zatvora od jedne do pet godina." -/
def c193 : FRule Features Outcome :=
  ⟨"čl. 193", [⟨fun f => decide (f.incest = true), .always⟩], Outcome.y1to5⟩
def g193 : FRule Features Outcome := c193

def rules : List (FRule Features Outcome) :=
  [g165_1, g165_2, g172_1, g172_2, g172_3, g173_1, g193]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 172 st. 1", "čl. 193"),
      ([0], "čl. 193", "čl. 172 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([0], "čl. 172 st. 1", "čl. 172 st. 2"),
      ([0], "čl. 172 st. 2", "čl. 172 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0], "čl. 172 st. 1", "čl. 172 st. 2"),
      ([0], "čl. 172 st. 1", "čl. 193"),
      ([0], "čl. 172 st. 2", "čl. 172 st. 1"),
      ([0], "čl. 172 st. 2", "čl. 193"),
      ([0], "čl. 193", "čl. 172 st. 1"),
      ([0], "čl. 193", "čl. 172 st. 2"),
      ([15], "čl. 173 st. 1", "čl. 193"),
      ([15], "čl. 193", "čl. 173 st. 1")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([0], "čl. 165 st. 1", "čl. 172 st. 1"),
      ([0], "čl. 165 st. 1", "čl. 172 st. 3"),
      ([0], "čl. 172 st. 1", "čl. 165 st. 1"),
      ([0], "čl. 172 st. 1", "čl. 172 st. 3"),
      ([0], "čl. 172 st. 3", "čl. 165 st. 1"),
      ([0], "čl. 172 st. 3", "čl. 172 st. 1"),
      ([16], "čl. 165 st. 1", "čl. 165 st. 2"),
      ([16], "čl. 165 st. 2", "čl. 165 st. 1")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([0], "čl. 165 st. 1", "čl. 172 st. 1"),
      ([0], "čl. 165 st. 1", "čl. 172 st. 3"),
      ([0], "čl. 165 st. 1", "čl. 193"),
      ([0], "čl. 172 st. 1", "čl. 165 st. 1"),
      ([0], "čl. 172 st. 1", "čl. 172 st. 3"),
      ([0], "čl. 172 st. 1", "čl. 193"),
      ([0], "čl. 172 st. 3", "čl. 165 st. 1"),
      ([0], "čl. 172 st. 3", "čl. 172 st. 1"),
      ([0], "čl. 172 st. 3", "čl. 193"),
      ([0], "čl. 193", "čl. 165 st. 1"),
      ([0], "čl. 193", "čl. 172 st. 1"),
      ([0], "čl. 193", "čl. 172 st. 3"),
      ([16], "čl. 165 st. 1", "čl. 165 st. 2"),
      ([16], "čl. 165 st. 1", "čl. 193"),
      ([16], "čl. 165 st. 2", "čl. 165 st. 1"),
      ([16], "čl. 165 st. 2", "čl. 193"),
      ([16], "čl. 193", "čl. 165 st. 1"),
      ([16], "čl. 193", "čl. 165 st. 2"),
      ([15], "čl. 165 st. 1", "čl. 193"),
      ([15], "čl. 193", "čl. 165 st. 1")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([0], "čl. 165 st. 1", "čl. 172 st. 1"),
      ([0], "čl. 165 st. 1", "čl. 172 st. 2"),
      ([0], "čl. 165 st. 1", "čl. 172 st. 3"),
      ([0], "čl. 172 st. 1", "čl. 165 st. 1"),
      ([0], "čl. 172 st. 1", "čl. 172 st. 2"),
      ([0], "čl. 172 st. 1", "čl. 172 st. 3"),
      ([0], "čl. 172 st. 2", "čl. 165 st. 1"),
      ([0], "čl. 172 st. 2", "čl. 172 st. 1"),
      ([0], "čl. 172 st. 2", "čl. 172 st. 3"),
      ([0], "čl. 172 st. 3", "čl. 165 st. 1"),
      ([0], "čl. 172 st. 3", "čl. 172 st. 1"),
      ([0], "čl. 172 st. 3", "čl. 172 st. 2"),
      ([16], "čl. 165 st. 1", "čl. 165 st. 2"),
      ([16], "čl. 165 st. 1", "čl. 173 st. 1"),
      ([16], "čl. 165 st. 2", "čl. 165 st. 1"),
      ([16], "čl. 165 st. 2", "čl. 173 st. 1"),
      ([16], "čl. 173 st. 1", "čl. 165 st. 1"),
      ([16], "čl. 173 st. 1", "čl. 165 st. 2"),
      ([15], "čl. 165 st. 1", "čl. 173 st. 1"),
      ([15], "čl. 173 st. 1", "čl. 165 st. 1")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([0], "čl. 165 st. 1", "čl. 172 st. 1"),
      ([0], "čl. 165 st. 1", "čl. 172 st. 2"),
      ([0], "čl. 165 st. 1", "čl. 172 st. 3"),
      ([0], "čl. 165 st. 1", "čl. 193"),
      ([0], "čl. 172 st. 1", "čl. 165 st. 1"),
      ([0], "čl. 172 st. 1", "čl. 172 st. 2"),
      ([0], "čl. 172 st. 1", "čl. 172 st. 3"),
      ([0], "čl. 172 st. 1", "čl. 193"),
      ([0], "čl. 172 st. 2", "čl. 165 st. 1"),
      ([0], "čl. 172 st. 2", "čl. 172 st. 1"),
      ([0], "čl. 172 st. 2", "čl. 172 st. 3"),
      ([0], "čl. 172 st. 2", "čl. 193"),
      ([0], "čl. 172 st. 3", "čl. 165 st. 1"),
      ([0], "čl. 172 st. 3", "čl. 172 st. 1"),
      ([0], "čl. 172 st. 3", "čl. 172 st. 2"),
      ([0], "čl. 172 st. 3", "čl. 193"),
      ([0], "čl. 193", "čl. 165 st. 1"),
      ([0], "čl. 193", "čl. 172 st. 1"),
      ([0], "čl. 193", "čl. 172 st. 2"),
      ([0], "čl. 193", "čl. 172 st. 3"),
      ([16], "čl. 165 st. 1", "čl. 165 st. 2"),
      ([16], "čl. 165 st. 1", "čl. 173 st. 1"),
      ([16], "čl. 165 st. 1", "čl. 193"),
      ([16], "čl. 165 st. 2", "čl. 165 st. 1"),
      ([16], "čl. 165 st. 2", "čl. 173 st. 1"),
      ([16], "čl. 165 st. 2", "čl. 193"),
      ([16], "čl. 173 st. 1", "čl. 165 st. 1"),
      ([16], "čl. 173 st. 1", "čl. 165 st. 2"),
      ([16], "čl. 173 st. 1", "čl. 193"),
      ([16], "čl. 193", "čl. 165 st. 1"),
      ([16], "čl. 193", "čl. 165 st. 2"),
      ([16], "čl. 193", "čl. 173 st. 1"),
      ([15], "čl. 165 st. 1", "čl. 173 st. 1"),
      ([15], "čl. 165 st. 1", "čl. 193"),
      ([15], "čl. 173 st. 1", "čl. 165 st. 1"),
      ([15], "čl. 173 st. 1", "čl. 193"),
      ([15], "čl. 193", "čl. 165 st. 1"),
      ([15], "čl. 193", "čl. 173 st. 1")] := by decide

theorem text_reach_c165_1 : Text.g165_1.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g165_1.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c165_2 : Text.g165_2.Holds a4 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g165_2.cond a4) = .found [[16]] by decide)
    (List.Mem.head _)

theorem text_reach_c172_1 : Text.g172_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g172_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c172_2 : Text.g172_2.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g172_2.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c172_3 : Text.g172_3.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g172_3.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c173_1 : Text.g173_1.Holds a2 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g173_1.cond a2) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c193 : Text.g193.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g193.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A completed sexual intercourse with a child as victim, by the age of the child, the use of force and the relation of the perpetrator. -/
structure ChildVictim where
  /-- sila ili prijetnja -/
  force : Bool
  /-- srodnik ili lice kojem je dijete povjereno -/
  trusted : Bool
  /-- krvni srodnik u pravoj liniji, brat ili sestra -/
  incest : Bool
  /-- dob djeteta, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `ChildVictim`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ChildVictim where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨false, false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `ChildVictim`. -/
def feat (s : ChildVictim) : Features := ⟨s.force, s.trusted, s.incest⟩

/-- čl. 172 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c172_1 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 172 st. 1") Text.c172_1 []

/-- čl. 193, a duty with no exception written elsewhere. -/
abbrev n_c193 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 193") Text.c193 []

/-- čl. 172 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c172_2 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 172 st. 2") Text.c172_2 []

/-- čl. 173 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c173_1 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 173 st. 1") Text.c173_1 []

/-- čl. 165 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c165_1 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 165 st. 1") Text.c165_1 []

/-- čl. 172 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c172_3 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 172 st. 3") Text.c172_3 []

/-- čl. 165 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c165_2 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 165 st. 2") Text.c165_2 []

theorem collide_c172_1_c193 : Collide n_c172_1 n_c193 ⟨false, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 172 st. 1 only, one under čl. 193 only): no
priority rule settles the collision. -/
theorem genuine_c172_1_c193 : GenuineConflictAt n_c172_1 n_c193 ⟨false, false, true, 0⟩ :=
  ⟨collide_c172_1_c193, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c172_1_c172_2 : Collide n_c172_1 n_c172_2 ⟨false, true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 172 st. 2 is strictly narrower than čl. 172 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c172_1_c172_2 : Settled n_c172_2 n_c172_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c172_1_c172_2 : ¬ GenuineConflict n_c172_1 n_c172_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c172_1_c172_2)

theorem collide_c172_2_c193 : Collide n_c172_2 n_c193 ⟨false, true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 172 st. 2 only, one under čl. 193 only): no
priority rule settles the collision. -/
theorem genuine_c172_2_c193 : GenuineConflictAt n_c172_2 n_c193 ⟨false, true, true, 0⟩ :=
  ⟨collide_c172_2_c193, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c173_1_c193 : Collide n_c173_1 n_c193 ⟨false, true, true, 15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 173 st. 1 only, one under čl. 193 only): no
priority rule settles the collision. -/
theorem genuine_c173_1_c193 : GenuineConflictAt n_c173_1 n_c193 ⟨false, true, true, 15⟩ :=
  ⟨collide_c173_1_c193, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c165_1_c172_1 : Collide n_c165_1 n_c172_1 ⟨true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 165 st. 1 only, one under čl. 172 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c165_1_c172_1 : GenuineConflictAt n_c165_1 n_c172_1 ⟨true, false, false, 0⟩ :=
  ⟨collide_c165_1_c172_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c165_1_c172_3 : Collide n_c165_1 n_c172_3 ⟨true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 172 st. 3 is strictly narrower than čl. 165 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c165_1_c172_3 : Settled n_c172_3 n_c165_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c165_1_c172_3 : ¬ GenuineConflict n_c165_1 n_c172_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c165_1_c172_3)

theorem collide_c172_1_c172_3 : Collide n_c172_1 n_c172_3 ⟨true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 172 st. 3 is strictly narrower than čl. 172 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c172_1_c172_3 : Settled n_c172_3 n_c172_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c172_1_c172_3 : ¬ GenuineConflict n_c172_1 n_c172_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c172_1_c172_3)

theorem collide_c165_1_c165_2 : Collide n_c165_1 n_c165_2 ⟨true, false, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 165 st. 2 is strictly narrower than čl. 165 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c165_1_c165_2 : Settled n_c165_2 n_c165_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c165_1_c165_2 : ¬ GenuineConflict n_c165_1 n_c165_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c165_1_c165_2)

theorem collide_c165_1_c193 : Collide n_c165_1 n_c193 ⟨true, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 165 st. 1 only, one under čl. 193 only): no
priority rule settles the collision. -/
theorem genuine_c165_1_c193 : GenuineConflictAt n_c165_1 n_c193 ⟨true, false, true, 0⟩ :=
  ⟨collide_c165_1_c193, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c172_3_c193 : Collide n_c172_3 n_c193 ⟨true, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 172 st. 3 only, one under čl. 193 only): no
priority rule settles the collision. -/
theorem genuine_c172_3_c193 : GenuineConflictAt n_c172_3 n_c193 ⟨true, false, true, 0⟩ :=
  ⟨collide_c172_3_c193, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c165_2_c193 : Collide n_c165_2 n_c193 ⟨true, false, true, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 165 st. 2 only, one under čl. 193 only): no
priority rule settles the collision. -/
theorem genuine_c165_2_c193 : GenuineConflictAt n_c165_2 n_c193 ⟨true, false, true, 16⟩ :=
  ⟨collide_c165_2_c193, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 16⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c165_1_c172_2 : Collide n_c165_1 n_c172_2 ⟨true, true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 165 st. 1 only, one under čl. 172 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c165_1_c172_2 : GenuineConflictAt n_c165_1 n_c172_2 ⟨true, true, false, 0⟩ :=
  ⟨collide_c165_1_c172_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c172_2_c172_3 : Collide n_c172_2 n_c172_3 ⟨true, true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 172 st. 2 only, one under čl. 172 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c172_2_c172_3 : GenuineConflictAt n_c172_2 n_c172_3 ⟨true, true, false, 0⟩ :=
  ⟨collide_c172_2_c172_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c165_1_c173_1 : Collide n_c165_1 n_c173_1 ⟨true, true, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 165 st. 1 only, one under čl. 173 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c165_1_c173_1 : GenuineConflictAt n_c165_1 n_c173_1 ⟨true, true, false, 16⟩ :=
  ⟨collide_c165_1_c173_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c165_2_c173_1 : Collide n_c165_2 n_c173_1 ⟨true, true, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 165 st. 2 only, one under čl. 173 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c165_2_c173_1 : GenuineConflictAt n_c165_2 n_c173_1 ⟨true, true, false, 16⟩ :=
  ⟨collide_c165_2_c173_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 16⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsKzDijete
