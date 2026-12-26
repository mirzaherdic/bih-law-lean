import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKz225

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-225.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 225 and 232: penalty bands by the value, gain, damage or tax.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: One offence of these articles, by the amount its paragraphs name.
* measures: iznos koristi, štete, vrijednosti ili obaveze (KM; čl. 232 st. 2: "imovinska korist u iznosu koji prelazi 10.000 KM").
* feature `offence` (`struja` (mimo njih ili na neki drugi način neovlašteno koristi električnu ili toplotnu energiju ili prirodni gas), `iznuda` (silom ili prijetnjom prinudi drugog)): krivično djelo (član) (čl. 225 st. 1: "mimo njih ili na neki drugi način neovlašteno koristi električnu ili toplotnu energiju ili prirodni gas").
* feature `krajnjiKupac` (yes/no): učinilac je krajnji kupac (čl. 225 st. 2: "krajnji kupac").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences; acts below the first amount fall under the basic paragraph..
* reading: The outcome is the penalty band as printed, without the fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount ('koji prelazi 50.000 KM') is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* reading: Čl. 225 st. 2 depends on who the thief is and st. 4 on the value: their conditions cross (BIH-3482).
* not modelled (unsupported): čl. 232 st. 3, "prelazi 50.000 KM": the amount is one alternative beside injury, weapon and group; read by hand.
* not modelled (unsupported): čl. 226 st. 3, "prelazi iznos od 50.000 KM": the amount is one alternative beside cultural significance; read by hand.
* not modelled (unsupported): čl. 315 st. 2, "prelazi 10.000 KM": one article, graded in steps by the amount; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKz225

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- krivično djelo (član) (čl. 225 st. 1: "mimo njih ili na neki drugi način neovlašteno koristi električnu ili toplotnu energiju ili prirodni gas"). -/
inductive Kind where
  /-- mimo njih ili na neki drugi način neovlašteno koristi električnu ili toplotnu energiju ili prirodni gas (čl. 225 st. 1) -/
  | struja
  /-- silom ili prijetnjom prinudi drugog (čl. 232 st. 1) -/
  | iznuda
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo (član) (čl. 225 st. 1: "mimo njih ili na neki drugi način neovlašteno koristi električnu ili toplotnu energiju ili prirodni gas") -/
  offence : Kind
  /-- učinilac je krajnji kupac (čl. 225 st. 2: "krajnji kupac") -/
  krajnjiKupac : Bool
  deriving DecidableEq, Repr

/-- offence = struja, krajnjiKupac = false -/
def a0 : Features := ⟨.struja, false⟩
/-- offence = struja, krajnjiKupac = true -/
def a1 : Features := ⟨.struja, true⟩
/-- offence = iznuda, krajnjiKupac = false -/
def a2 : Features := ⟨.iznuda, false⟩
/-- offence = iznuda, krajnjiKupac = true -/
def a3 : Features := ⟨.iznuda, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora od šest mjeseci do tri godine -/
  | m6to3
  /-- kaznom zatvora od jedne do pet godina -/
  | y1to5
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- kaznom zatvora od dvije do osam godina -/
  | y2to8
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos koristi, štete, vrijednosti ili obaveze", unit := "KM" }]

/-- čl. 225 st. 1, its own conditions: "Ko suprotno važećim propisima priključi elektroenergetske objekte, uređaje ili instalacije na energetsku mrežu, troši električnu ili toplotnu energiju ili prirodni gas bez propisanih mjernih uređaja ili mimo njih ili na neki drugi način neovlašteno koristi električnu ili toplotnu energiju ili prirodni gas, kazniće se kaznom zatvora od šest mjeseci do tri godine i novčanom kaznom." -/
def c225_1 : FRule Features Outcome :=
  ⟨"čl. 225 st. 1", [⟨fun f => decide (f.offence = .struja), .always⟩], Outcome.m6to3⟩
def g225_1 : FRule Features Outcome := c225_1
/-- čl. 225 st. 2, its own conditions: "Ako je učinilac djela iz stava 1. ovog člana krajnji kupac, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom." -/
def c225_2 : FRule Features Outcome :=
  ⟨"čl. 225 st. 2", [⟨fun f => decide (f.offence = .struja) && decide (f.krajnjiKupac = true), .always⟩], Outcome.y1to5⟩
def g225_2 : FRule Features Outcome := c225_2
/-- čl. 225 st. 4 clause 1, its own conditions: "Ako vrijednost ukradene električne energije, toplotne energije ili prirodnog gasa prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom" -/
def c225_4_k1 : FRule Features Outcome :=
  ⟨"čl. 225 st. 4 clause 1", [⟨fun f => decide (f.offence = .struja), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.m6to5⟩
def g225_4_k1 : FRule Features Outcome := c225_4_k1
/-- čl. 225 st. 4 clause 2, its own conditions: "ako prelazi 50.000 KM, kaznom zatvora od dvije do osam godina i novčanom kaznom." -/
def c225_4_k2 : FRule Features Outcome :=
  ⟨"čl. 225 st. 4 clause 2", [⟨fun f => decide (f.offence = .struja), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to8⟩
def g225_4_k2 : FRule Features Outcome := c225_4_k2
/-- čl. 232 st. 1, its own conditions: "Ko u namjeri da sebi ili drugom pribavi protivpravnu imovinsku korist, silom ili prijetnjom prinudi drugog da nešto učini ili ne učini na štetu svoje ili tuđe imovine, kazniće se kaznom zatvora od jedne do pet godina." -/
def c232_1 : FRule Features Outcome :=
  ⟨"čl. 232 st. 1", [⟨fun f => decide (f.offence = .iznuda), .always⟩], Outcome.y1to5⟩
def g232_1 : FRule Features Outcome := c232_1
/-- čl. 232 st. 2, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od dvije do deset godina." -/
def c232_2 : FRule Features Outcome :=
  ⟨"čl. 232 st. 2", [⟨fun f => decide (f.offence = .iznuda), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y2to10⟩
def g232_2 : FRule Features Outcome := c232_2

def rules : List (FRule Features Outcome) :=
  [g225_1, g225_2, g225_4_k1, g225_4_k2, g232_1, g232_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10001], "čl. 225 st. 1", "čl. 225 st. 4 clause 1"),
      ([10001], "čl. 225 st. 4 clause 1", "čl. 225 st. 1"),
      ([50001], "čl. 225 st. 1", "čl. 225 st. 4 clause 1"),
      ([50001], "čl. 225 st. 1", "čl. 225 st. 4 clause 2"),
      ([50001], "čl. 225 st. 4 clause 1", "čl. 225 st. 1"),
      ([50001], "čl. 225 st. 4 clause 1", "čl. 225 st. 4 clause 2"),
      ([50001], "čl. 225 st. 4 clause 2", "čl. 225 st. 1"),
      ([50001], "čl. 225 st. 4 clause 2", "čl. 225 st. 4 clause 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 225 st. 1", "čl. 225 st. 2"),
      ([0], "čl. 225 st. 2", "čl. 225 st. 1"),
      ([10001], "čl. 225 st. 1", "čl. 225 st. 2"),
      ([10001], "čl. 225 st. 1", "čl. 225 st. 4 clause 1"),
      ([10001], "čl. 225 st. 2", "čl. 225 st. 1"),
      ([10001], "čl. 225 st. 2", "čl. 225 st. 4 clause 1"),
      ([10001], "čl. 225 st. 4 clause 1", "čl. 225 st. 1"),
      ([10001], "čl. 225 st. 4 clause 1", "čl. 225 st. 2"),
      ([50001], "čl. 225 st. 1", "čl. 225 st. 2"),
      ([50001], "čl. 225 st. 1", "čl. 225 st. 4 clause 1"),
      ([50001], "čl. 225 st. 1", "čl. 225 st. 4 clause 2"),
      ([50001], "čl. 225 st. 2", "čl. 225 st. 1"),
      ([50001], "čl. 225 st. 2", "čl. 225 st. 4 clause 1"),
      ([50001], "čl. 225 st. 2", "čl. 225 st. 4 clause 2"),
      ([50001], "čl. 225 st. 4 clause 1", "čl. 225 st. 1"),
      ([50001], "čl. 225 st. 4 clause 1", "čl. 225 st. 2"),
      ([50001], "čl. 225 st. 4 clause 1", "čl. 225 st. 4 clause 2"),
      ([50001], "čl. 225 st. 4 clause 2", "čl. 225 st. 1"),
      ([50001], "čl. 225 st. 4 clause 2", "čl. 225 st. 2"),
      ([50001], "čl. 225 st. 4 clause 2", "čl. 225 st. 4 clause 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 232 st. 1", "čl. 232 st. 2"),
      ([10001], "čl. 232 st. 2", "čl. 232 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 232 st. 1", "čl. 232 st. 2"),
      ([10001], "čl. 232 st. 2", "čl. 232 st. 1")] := by decide

theorem text_reach_c225_1 : Text.g225_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g225_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c225_2 : Text.g225_2.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g225_2.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c225_4_k1 : Text.g225_4_k1.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g225_4_k1.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c225_4_k2 : Text.g225_4_k2.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g225_4_k2.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c232_1 : Text.g232_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g232_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c232_2 : Text.g232_2.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g232_2.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One offence of these articles, by the amount its paragraphs name. -/
structure Offence where
  /-- krivično djelo (član) -/
  offence : Kind
  /-- učinilac je krajnji kupac -/
  krajnjiKupac : Bool
  /-- iznos koristi, štete, vrijednosti ili obaveze, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Offence`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Offence where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨.struja, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Offence`. -/
def feat (s : Offence) : Features := ⟨s.offence, s.krajnjiKupac⟩

/-- čl. 225 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c225_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 225 st. 1") Text.c225_1 []

/-- čl. 225 st. 4 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c225_4_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 225 st. 4 clause 1") Text.c225_4_k1 []

/-- čl. 225 st. 4 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c225_4_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 225 st. 4 clause 2") Text.c225_4_k2 []

/-- čl. 225 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c225_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 225 st. 2") Text.c225_2 []

/-- čl. 232 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c232_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 232 st. 1") Text.c232_1 []

/-- čl. 232 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c232_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 232 st. 2") Text.c232_2 []

theorem collide_c225_1_c225_4_k1 : Collide n_c225_1 n_c225_4_k1 ⟨.struja, false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 225 st. 4 clause 1 is strictly narrower than čl. 225 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c225_1_c225_4_k1 : Settled n_c225_4_k1 n_c225_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.struja, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c225_1_c225_4_k1 : ¬ GenuineConflict n_c225_1 n_c225_4_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c225_1_c225_4_k1)

theorem collide_c225_1_c225_4_k2 : Collide n_c225_1 n_c225_4_k2 ⟨.struja, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 225 st. 4 clause 2 is strictly narrower than čl. 225 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c225_1_c225_4_k2 : Settled n_c225_4_k2 n_c225_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.struja, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c225_1_c225_4_k2 : ¬ GenuineConflict n_c225_1 n_c225_4_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c225_1_c225_4_k2)

theorem collide_c225_4_k1_c225_4_k2 : Collide n_c225_4_k1 n_c225_4_k2 ⟨.struja, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 225 st. 4 clause 2 is strictly narrower than čl. 225 st. 4 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c225_4_k1_c225_4_k2 : Settled n_c225_4_k2 n_c225_4_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.struja, false, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c225_4_k1_c225_4_k2 : ¬ GenuineConflict n_c225_4_k1 n_c225_4_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c225_4_k1_c225_4_k2)

theorem collide_c225_1_c225_2 : Collide n_c225_1 n_c225_2 ⟨.struja, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 225 st. 2 is strictly narrower than čl. 225 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c225_1_c225_2 : Settled n_c225_2 n_c225_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.struja, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c225_1_c225_2 : ¬ GenuineConflict n_c225_1 n_c225_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c225_1_c225_2)

theorem collide_c225_2_c225_4_k1 : Collide n_c225_2 n_c225_4_k1 ⟨.struja, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 225 st. 2 only, one under čl. 225 st. 4 clause 1 only): no
priority rule settles the collision. -/
theorem genuine_c225_2_c225_4_k1 : GenuineConflictAt n_c225_2 n_c225_4_k1 ⟨.struja, true, 10001⟩ :=
  ⟨collide_c225_2_c225_4_k1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.struja, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.struja, false, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c225_2_c225_4_k2 : Collide n_c225_2 n_c225_4_k2 ⟨.struja, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 225 st. 2 only, one under čl. 225 st. 4 clause 2 only): no
priority rule settles the collision. -/
theorem genuine_c225_2_c225_4_k2 : GenuineConflictAt n_c225_2 n_c225_4_k2 ⟨.struja, true, 50001⟩ :=
  ⟨collide_c225_2_c225_4_k2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.struja, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.struja, false, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c232_1_c232_2 : Collide n_c232_1 n_c232_2 ⟨.iznuda, false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 232 st. 2 is strictly narrower than čl. 232 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c232_1_c232_2 : Settled n_c232_2 n_c232_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.iznuda, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c232_1_c232_2 : ¬ GenuineConflict n_c232_1 n_c232_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c232_1_c232_2)

end BihLaw.Discovery.RsKz225
