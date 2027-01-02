import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKzIsprave

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-isprave.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 353, 354, 355 and 395: penalty bands of forgery and dangerous building, by the amount.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: One offence of these articles, by the amount its paragraphs name.
* measures: iznos koristi, štete, vrijednosti ili obaveze (KM; čl. 395 st. 5: "imovinska korist ili je prouzrokovana šteta koja prelazi iznos od 10.000 KM").
* feature `offence` (`hartije` (lažne hartije od vrijednosti), `kartica` (lažnu kreditnu ili karticu), `znakovi` (lažne znakove za vrijednost), `gradnja` (izvođenju građevinskih radova)): krivično djelo (član) (čl. 353 st. 1: "lažne hartije od vrijednosti").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences, each article only with itself; acts below the first amount fall under the basic paragraph or under no offence of the article..
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* not modelled (unsupported): čl. 353 st. 2, "prelaze 10.000 KM": the plural 'prelaze' before the amount is no endpoint word of the tool; read by hand: wider than the step above 50.000 KM, narrower than st. 1.
* not modelled (unsupported): čl. 354 st. 2, "pribavio imovinsku korist": any gain, no amount; read by hand: wider than st. 3.
* not modelled (unsupported): čl. 395 st. 3, "nastupila teška tjelesna povreda": a consequence, no amount; read by hand beside st. 5.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKzIsprave

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- krivično djelo (član) (čl. 353 st. 1: "lažne hartije od vrijednosti"). -/
inductive Kind where
  /-- lažne hartije od vrijednosti (čl. 353 st. 1) -/
  | hartije
  /-- lažnu kreditnu ili karticu (čl. 354 st. 1) -/
  | kartica
  /-- lažne znakove za vrijednost (čl. 355 st. 1) -/
  | znakovi
  /-- izvođenju građevinskih radova (čl. 395 st. 1) -/
  | gradnja
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo (član) (čl. 353 st. 1: "lažne hartije od vrijednosti") -/
  offence : Kind
  deriving DecidableEq, Repr

/-- offence = hartije -/
def a0 : Features := ⟨.hartije⟩
/-- offence = kartica -/
def a1 : Features := ⟨.kartica⟩
/-- offence = znakovi -/
def a2 : Features := ⟨.znakovi⟩
/-- offence = gradnja -/
def a3 : Features := ⟨.gradnja⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora do dvije godine -/
  | upto2
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  /-- kaznom zatvora do jedne godine -/
  | upto1
  /-- kaznom zatvora od jedne do osam godina -/
  | y1to8
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- kaznom zatvora od tri do petnaest godina -/
  | y3to15
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos koristi, štete, vrijednosti ili obaveze", unit := "KM" }]

/-- čl. 353 st. 1, its own conditions: "Ko napravi lažne hartije od vrijednosti ili preinači prave hartije od vrijednosti u namjeri da ih upotrijebi kao prave ili da ih drugom da na upotrebu, ili ko takve lažne hartije upotrijebi kao prave ili ih u toj namjeri pribavi, kazniće se novčanom kaznom i kaznom zatvora do dvije godine." -/
def c353_1 : FRule Features Outcome :=
  ⟨"čl. 353 st. 1", [⟨fun f => decide (f.offence = .hartije), .always⟩], Outcome.upto2⟩
def g353_1 : FRule Features Outcome := c353_1
/-- čl. 353 st. 2 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do deset godina." -/
def c353_2_k2 : FRule Features Outcome :=
  ⟨"čl. 353 st. 2 clause 2", [⟨fun f => decide (f.offence = .hartije), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g353_2_k2 : FRule Features Outcome := c353_2_k2
/-- čl. 354 st. 1, its own conditions: "Ko napravi lažnu kreditnu ili karticu za bezgotovinsko plaćanje ili ko preinači takvu pravu karticu u namjeri da je upotrijebi kao pravu ili ko takvu lažnu karticu upotrijebi kao pravu, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine." -/
def c354_1 : FRule Features Outcome :=
  ⟨"čl. 354 st. 1", [⟨fun f => decide (f.offence = .kartica), .always⟩], Outcome.upto1⟩
def g354_1 : FRule Features Outcome := c354_1
/-- čl. 354 st. 3 clause 1, its own conditions: "Ako je učinilac djela iz stava 1. ovog člana pribavio imovinsku korist u iznosu koji prelazi 10.000 KM, kazniće se kaznom zatvora od jedne do osam godina" -/
def c354_3_k1 : FRule Features Outcome :=
  ⟨"čl. 354 st. 3 clause 1", [⟨fun f => decide (f.offence = .kartica), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g354_3_k1 : FRule Features Outcome := c354_3_k1
/-- čl. 354 st. 3 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do deset godina." -/
def c354_3_k2 : FRule Features Outcome :=
  ⟨"čl. 354 st. 3 clause 2", [⟨fun f => decide (f.offence = .kartica), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g354_3_k2 : FRule Features Outcome := c354_3_k2
/-- čl. 355 st. 1, its own conditions: "Ko napravi lažne znakove za vrijednost ili ko preinači neki od pravih znakova u namjeri da ih upotrijebi kao prave ili da ih drugome da na upotrebu ili ko takve lažne znakove upotrijebi kao prave, ili ih u toj namjeri pribavi, kazniće se novčanom kaznom ili kaznom zatvora do dvije godine." -/
def c355_1 : FRule Features Outcome :=
  ⟨"čl. 355 st. 1", [⟨fun f => decide (f.offence = .znakovi), .always⟩], Outcome.upto2⟩
def g355_1 : FRule Features Outcome := c355_1
/-- čl. 355 st. 2 clause 1, its own conditions: "Ako ukupna vrijednost znakova iz stava 1. ovog člana prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od šest mjeseci do pet godina" -/
def c355_2_k1 : FRule Features Outcome :=
  ⟨"čl. 355 st. 2 clause 1", [⟨fun f => decide (f.offence = .znakovi), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.m6to5⟩
def g355_2_k1 : FRule Features Outcome := c355_2_k1
/-- čl. 355 st. 2 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od jedne do osam godina." -/
def c355_2_k2 : FRule Features Outcome :=
  ⟨"čl. 355 st. 2 clause 2", [⟨fun f => decide (f.offence = .znakovi), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to8⟩
def g355_2_k2 : FRule Features Outcome := c355_2_k2
/-- čl. 395 st. 1, its own conditions: "Odgovorno lice koje pri projektovanju, rukovođenju, nadzoru ili izvođenju građevinskih radova, gradnji mostova ili puteva ili kakvoj drugoj gradnji, postupi suprotno propisima ili opštepriznatim tehničkim pravilima i time izazove opasnost za život ili tijelo ljudi ili za imovinu većeg obima, kazniće se kaznom zatvora od šest mjeseci do pet godina." -/
def c395_1 : FRule Features Outcome :=
  ⟨"čl. 395 st. 1", [⟨fun f => decide (f.offence = .gradnja), .always⟩], Outcome.m6to5⟩
def g395_1 : FRule Features Outcome := c395_1
/-- čl. 395 st. 5 clause 1, its own conditions: "Ako je izvršenjem djela iz stava 1. ovog člana pribavljena protivpravna imovinska korist ili je prouzrokovana šteta koja prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina" -/
def c395_5_k1 : FRule Features Outcome :=
  ⟨"čl. 395 st. 5 clause 1", [⟨fun f => decide (f.offence = .gradnja), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g395_5_k1 : FRule Features Outcome := c395_5_k1
/-- čl. 395 st. 5 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od tri do petnaest godina." -/
def c395_5_k2 : FRule Features Outcome :=
  ⟨"čl. 395 st. 5 clause 2", [⟨fun f => decide (f.offence = .gradnja), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y3to15⟩
def g395_5_k2 : FRule Features Outcome := c395_5_k2

def rules : List (FRule Features Outcome) :=
  [g353_1, g353_2_k2, g354_1, g354_3_k1, g354_3_k2, g355_1, g355_2_k1, g355_2_k2, g395_1, g395_5_k1, g395_5_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([50001], "čl. 353 st. 1", "čl. 353 st. 2 clause 2"),
      ([50001], "čl. 353 st. 2 clause 2", "čl. 353 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([10001], "čl. 354 st. 1", "čl. 354 st. 3 clause 1"),
      ([10001], "čl. 354 st. 3 clause 1", "čl. 354 st. 1"),
      ([50001], "čl. 354 st. 1", "čl. 354 st. 3 clause 1"),
      ([50001], "čl. 354 st. 1", "čl. 354 st. 3 clause 2"),
      ([50001], "čl. 354 st. 3 clause 1", "čl. 354 st. 1"),
      ([50001], "čl. 354 st. 3 clause 1", "čl. 354 st. 3 clause 2"),
      ([50001], "čl. 354 st. 3 clause 2", "čl. 354 st. 1"),
      ([50001], "čl. 354 st. 3 clause 2", "čl. 354 st. 3 clause 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 355 st. 1", "čl. 355 st. 2 clause 1"),
      ([10001], "čl. 355 st. 2 clause 1", "čl. 355 st. 1"),
      ([50001], "čl. 355 st. 1", "čl. 355 st. 2 clause 1"),
      ([50001], "čl. 355 st. 1", "čl. 355 st. 2 clause 2"),
      ([50001], "čl. 355 st. 2 clause 1", "čl. 355 st. 1"),
      ([50001], "čl. 355 st. 2 clause 1", "čl. 355 st. 2 clause 2"),
      ([50001], "čl. 355 st. 2 clause 2", "čl. 355 st. 1"),
      ([50001], "čl. 355 st. 2 clause 2", "čl. 355 st. 2 clause 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 395 st. 1", "čl. 395 st. 5 clause 1"),
      ([10001], "čl. 395 st. 5 clause 1", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 1", "čl. 395 st. 5 clause 1"),
      ([50001], "čl. 395 st. 1", "čl. 395 st. 5 clause 2"),
      ([50001], "čl. 395 st. 5 clause 1", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 5 clause 1", "čl. 395 st. 5 clause 2"),
      ([50001], "čl. 395 st. 5 clause 2", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 5 clause 2", "čl. 395 st. 5 clause 1")] := by decide

theorem text_reach_c353_1 : Text.g353_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g353_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c353_2_k2 : Text.g353_2_k2.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g353_2_k2.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c354_1 : Text.g354_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g354_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c354_3_k1 : Text.g354_3_k1.Holds a1 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g354_3_k1.cond a1) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c354_3_k2 : Text.g354_3_k2.Holds a1 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g354_3_k2.cond a1) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c355_1 : Text.g355_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g355_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c355_2_k1 : Text.g355_2_k1.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g355_2_k1.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c355_2_k2 : Text.g355_2_k2.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g355_2_k2.cond a2) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c395_1 : Text.g395_1.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g395_1.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c395_5_k1 : Text.g395_5_k1.Holds a3 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g395_5_k1.cond a3) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c395_5_k2 : Text.g395_5_k2.Holds a3 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g395_5_k2.cond a3) = .found [[50001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One offence of these articles, by the amount its paragraphs name. -/
structure Offence where
  /-- krivično djelo (član) -/
  offence : Kind
  /-- iznos koristi, štete, vrijednosti ili obaveze, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Offence`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Offence where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨.hartije, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Offence`. -/
def feat (s : Offence) : Features := ⟨s.offence⟩

/-- čl. 353 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c353_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 353 st. 1") Text.c353_1 []

/-- čl. 353 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c353_2_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 353 st. 2 clause 2") Text.c353_2_k2 []

/-- čl. 354 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c354_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 354 st. 1") Text.c354_1 []

/-- čl. 354 st. 3 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c354_3_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 354 st. 3 clause 1") Text.c354_3_k1 []

/-- čl. 354 st. 3 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c354_3_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 354 st. 3 clause 2") Text.c354_3_k2 []

/-- čl. 355 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c355_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 355 st. 1") Text.c355_1 []

/-- čl. 355 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c355_2_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 355 st. 2 clause 1") Text.c355_2_k1 []

/-- čl. 355 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c355_2_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 355 st. 2 clause 2") Text.c355_2_k2 []

/-- čl. 395 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c395_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 395 st. 1") Text.c395_1 []

/-- čl. 395 st. 5 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c395_5_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 395 st. 5 clause 1") Text.c395_5_k1 []

/-- čl. 395 st. 5 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c395_5_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 395 st. 5 clause 2") Text.c395_5_k2 []

theorem collide_c353_1_c353_2_k2 : Collide n_c353_1 n_c353_2_k2 ⟨.hartije, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 353 st. 2 clause 2 is strictly narrower than čl. 353 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c353_1_c353_2_k2 : Settled n_c353_2_k2 n_c353_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.hartije, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c353_1_c353_2_k2 : ¬ GenuineConflict n_c353_1 n_c353_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c353_1_c353_2_k2)

theorem collide_c354_1_c354_3_k1 : Collide n_c354_1 n_c354_3_k1 ⟨.kartica, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 354 st. 3 clause 1 is strictly narrower than čl. 354 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c354_1_c354_3_k1 : Settled n_c354_3_k1 n_c354_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kartica, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c354_1_c354_3_k1 : ¬ GenuineConflict n_c354_1 n_c354_3_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c354_1_c354_3_k1)

theorem collide_c354_1_c354_3_k2 : Collide n_c354_1 n_c354_3_k2 ⟨.kartica, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 354 st. 3 clause 2 is strictly narrower than čl. 354 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c354_1_c354_3_k2 : Settled n_c354_3_k2 n_c354_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kartica, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c354_1_c354_3_k2 : ¬ GenuineConflict n_c354_1 n_c354_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c354_1_c354_3_k2)

theorem collide_c354_3_k1_c354_3_k2 : Collide n_c354_3_k1 n_c354_3_k2 ⟨.kartica, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 354 st. 3 clause 2 is strictly narrower than čl. 354 st. 3 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c354_3_k1_c354_3_k2 : Settled n_c354_3_k2 n_c354_3_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kartica, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c354_3_k1_c354_3_k2 : ¬ GenuineConflict n_c354_3_k1 n_c354_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c354_3_k1_c354_3_k2)

theorem collide_c355_1_c355_2_k1 : Collide n_c355_1 n_c355_2_k1 ⟨.znakovi, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 355 st. 2 clause 1 is strictly narrower than čl. 355 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c355_1_c355_2_k1 : Settled n_c355_2_k1 n_c355_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.znakovi, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c355_1_c355_2_k1 : ¬ GenuineConflict n_c355_1 n_c355_2_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c355_1_c355_2_k1)

theorem collide_c355_1_c355_2_k2 : Collide n_c355_1 n_c355_2_k2 ⟨.znakovi, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 355 st. 2 clause 2 is strictly narrower than čl. 355 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c355_1_c355_2_k2 : Settled n_c355_2_k2 n_c355_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.znakovi, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c355_1_c355_2_k2 : ¬ GenuineConflict n_c355_1 n_c355_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c355_1_c355_2_k2)

theorem collide_c355_2_k1_c355_2_k2 : Collide n_c355_2_k1 n_c355_2_k2 ⟨.znakovi, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 355 st. 2 clause 2 is strictly narrower than čl. 355 st. 2 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c355_2_k1_c355_2_k2 : Settled n_c355_2_k2 n_c355_2_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.znakovi, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c355_2_k1_c355_2_k2 : ¬ GenuineConflict n_c355_2_k1 n_c355_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c355_2_k1_c355_2_k2)

theorem collide_c395_1_c395_5_k1 : Collide n_c395_1 n_c395_5_k1 ⟨.gradnja, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 395 st. 5 clause 1 is strictly narrower than čl. 395 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c395_1_c395_5_k1 : Settled n_c395_5_k1 n_c395_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.gradnja, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c395_1_c395_5_k1 : ¬ GenuineConflict n_c395_1 n_c395_5_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c395_1_c395_5_k1)

theorem collide_c395_1_c395_5_k2 : Collide n_c395_1 n_c395_5_k2 ⟨.gradnja, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 395 st. 5 clause 2 is strictly narrower than čl. 395 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c395_1_c395_5_k2 : Settled n_c395_5_k2 n_c395_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.gradnja, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c395_1_c395_5_k2 : ¬ GenuineConflict n_c395_1 n_c395_5_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c395_1_c395_5_k2)

theorem collide_c395_5_k1_c395_5_k2 : Collide n_c395_5_k1 n_c395_5_k2 ⟨.gradnja, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 395 st. 5 clause 2 is strictly narrower than čl. 395 st. 5 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c395_5_k1_c395_5_k2 : Settled n_c395_5_k2 n_c395_5_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.gradnja, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c395_5_k1_c395_5_k2 : ¬ GenuineConflict n_c395_5_k1 n_c395_5_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c395_5_k1_c395_5_k2)

end BihLaw.Discovery.RsKzIsprave
