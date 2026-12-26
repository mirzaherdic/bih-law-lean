import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKz230

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-230.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 230, 233, 234, 235 and 265: penalty bands by the value, gain, damage or tax.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: One offence of these articles, by the amount its paragraphs name.
* measures: iznos koristi, štete, vrijednosti ili obaveze (KM; čl. 230 st. 3: "imovinska korist ili je prouzrokovana imovinska šteta u iznosu koji prelazi 10.000 KM").
* feature `offence` (`prevara` (lažnim prikazivanjem ili prikrivanjem činjenica), `ucjena` (zaprijeti drugom da će protiv njega ili njemu bliskih lica otkriti nešto), `povjerenje` (zastupajući imovinske interese nekog lica), `zelenastvo` (nesrazmjernu imovinsku korist), `odbitak` (ne uplati iznos koji je obračunat na ime poreza po odbitku)): krivično djelo (član) (čl. 230 st. 1: "lažnim prikazivanjem ili prikrivanjem činjenica").
* the search runs once per feature assignment (5, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences; acts below the first amount fall under the basic paragraph..
* reading: The outcome is the penalty band as printed, without the fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount ('koji prelazi 50.000 KM') is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* reading: Čl. 233 st. 1 is left out: it prints 'kaznom zatvora zatvorom od šest mjeseci do pet godina', a doubled word.
* not modelled (unsupported): čl. 235 st. 4, "prelazi 50.000 KM": the amount is one alternative beside an organised group; read by hand: BIH-3485.
* not modelled (unsupported): čl. 234 st. 3, "kada je iznos preko 20.000 KM": a guardian or advocate between 10.000 and 20.000 KM keeps st. 2, so no gap; read by hand.
* not modelled (unsupported): čl. 230 st. 2, "imovinska korist do 300 KM": the small case also needs an intent; a graver paragraph for st. 1 leaves it alone.
* not modelled (unsupported): čl. 346 st. 3, "prelazi 10.000 KM": one article, graded in steps by the amount; read by hand.
* not modelled (unsupported): čl. 263 st. 3, "prelazi iznos od 200.000 KM": one article, graded once by the amount; read by hand.
* not modelled (unsupported): čl. 353 st. 2, "prelaze 10.000 KM": one article, graded in steps by the amount; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKz230

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- krivično djelo (član) (čl. 230 st. 1: "lažnim prikazivanjem ili prikrivanjem činjenica"). -/
inductive Kind where
  /-- lažnim prikazivanjem ili prikrivanjem činjenica (čl. 230 st. 1) -/
  | prevara
  /-- zaprijeti drugom da će protiv njega ili njemu bliskih lica otkriti nešto (čl. 233 st. 1) -/
  | ucjena
  /-- zastupajući imovinske interese nekog lica (čl. 234 st. 1) -/
  | povjerenje
  /-- nesrazmjernu imovinsku korist (čl. 235 st. 1) -/
  | zelenastvo
  /-- ne uplati iznos koji je obračunat na ime poreza po odbitku (čl. 265 st. 1) -/
  | odbitak
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo (član) (čl. 230 st. 1: "lažnim prikazivanjem ili prikrivanjem činjenica") -/
  offence : Kind
  deriving DecidableEq, Repr

/-- offence = prevara -/
def a0 : Features := ⟨.prevara⟩
/-- offence = ucjena -/
def a1 : Features := ⟨.ucjena⟩
/-- offence = povjerenje -/
def a2 : Features := ⟨.povjerenje⟩
/-- offence = zelenastvo -/
def a3 : Features := ⟨.zelenastvo⟩
/-- offence = odbitak -/
def a4 : Features := ⟨.odbitak⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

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
  /-- kaznom zatvora od jedne do osam godina -/
  | y1to8
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  /-- kaznom zatvora do tri godine -/
  | y0to3
  /-- kaznom zatvora od tri do dvadeset godina -/
  | y3to20
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos koristi, štete, vrijednosti ili obaveze", unit := "KM" }]

/-- čl. 230 st. 1, its own conditions: "Ko u namjeri da sebi ili drugome pribavi protivpravnu imovinsku korist dovede neko lice lažnim prikazivanjem ili prikrivanjem činjenica u zabludu ili ga održava u zabludi i time navede da to lice na štetu svoje ili tuđe imovine nešto učini ili ne učini, kazniće se kaznom zatvora od šest mjeseci do tri godine." -/
def c230_1 : FRule Features Outcome :=
  ⟨"čl. 230 st. 1", [⟨fun f => decide (f.offence = .prevara), .always⟩], Outcome.m6to3⟩
def g230_1 : FRule Features Outcome := c230_1
/-- čl. 230 st. 3 clause 1, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist ili je prouzrokovana imovinska šteta u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do pet godina" -/
def c230_3_k1 : FRule Features Outcome :=
  ⟨"čl. 230 st. 3 clause 1", [⟨fun f => decide (f.offence = .prevara), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to5⟩
def g230_3_k1 : FRule Features Outcome := c230_3_k1
/-- čl. 230 st. 3 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do deset godina." -/
def c230_3_k2 : FRule Features Outcome :=
  ⟨"čl. 230 st. 3 clause 2", [⟨fun f => decide (f.offence = .prevara), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g230_3_k2 : FRule Features Outcome := c230_3_k2
/-- čl. 233 st. 2 clause 1, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina" -/
def c233_2_k1 : FRule Features Outcome :=
  ⟨"čl. 233 st. 2 clause 1", [⟨fun f => decide (f.offence = .ucjena), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g233_2_k1 : FRule Features Outcome := c233_2_k1
/-- čl. 233 st. 2 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od jedne do deset godina." -/
def c233_2_k2 : FRule Features Outcome :=
  ⟨"čl. 233 st. 2 clause 2", [⟨fun f => decide (f.offence = .ucjena), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to10⟩
def g233_2_k2 : FRule Features Outcome := c233_2_k2
/-- čl. 234 st. 1, its own conditions: "Ko zastupajući imovinske interese nekog lica ili starajući se o njegovoj imovini ne ispuni svoju dužnost ili zloupotrijebi data mu ovlaštenja u namjeri da time pribavi sebi ili drugom imovinsku korist ili da ošteti lice čije imovinske interese zastupa ili o čijoj se imovini stara, kazniće se kaznom zatvora do tri godine ili novčanom kaznom." -/
def c234_1 : FRule Features Outcome :=
  ⟨"čl. 234 st. 1", [⟨fun f => decide (f.offence = .povjerenje), .always⟩], Outcome.y0to3⟩
def g234_1 : FRule Features Outcome := c234_1
/-- čl. 234 st. 2 clause 1, its own conditions: "Ako je ovim djelom pribavljena imovinska korist ili prouzrokovana šteta u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do pet godina" -/
def c234_2_k1 : FRule Features Outcome :=
  ⟨"čl. 234 st. 2 clause 1", [⟨fun f => decide (f.offence = .povjerenje), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to5⟩
def g234_2_k1 : FRule Features Outcome := c234_2_k1
/-- čl. 234 st. 2 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do osam godina." -/
def c234_2_k2 : FRule Features Outcome :=
  ⟨"čl. 234 st. 2 clause 2", [⟨fun f => decide (f.offence = .povjerenje), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to8⟩
def g234_2_k2 : FRule Features Outcome := c234_2_k2
/-- čl. 235 st. 1, its own conditions: "Ko za davanje novca ili drugih potrošnih stvari na zajam ili za vršenje usluge koju učini nekom licu, primi ili ugovori za sebe ili drugog nesrazmjernu imovinsku korist iskorištavajući njegovo teško imovinsko stanje, teške prilike, nuždu, nedovoljno iskustvo, lakomislenost ili nedovoljnu sposobnost za rasuđivanje oštećenog, kazniće se kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom." -/
def c235_1 : FRule Features Outcome :=
  ⟨"čl. 235 st. 1", [⟨fun f => decide (f.offence = .zelenastvo), .always⟩], Outcome.m6to5⟩
def g235_1 : FRule Features Outcome := c235_1
/-- čl. 235 st. 2, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinsku korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina i novčanom kaznom." -/
def c235_2 : FRule Features Outcome :=
  ⟨"čl. 235 st. 2", [⟨fun f => decide (f.offence = .zelenastvo), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g235_2 : FRule Features Outcome := c235_2
/-- čl. 265 st. 2, its own conditions: "Ako iznos obračunatog, a neuplaćenog poreza, odnosno doprinosa iz stava 1. ovog člana prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora od dvije do deset godina i novčanom kaznom." -/
def c265_2 : FRule Features Outcome :=
  ⟨"čl. 265 st. 2", [⟨fun f => decide (f.offence = .odbitak), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g265_2 : FRule Features Outcome := c265_2
/-- čl. 265 st. 3, its own conditions: "Ako iznos obračunatog, a neuplaćenog poreza, odnosno doprinosa iz stava 1. ovog člana prelazi 200.000 KM, učinilac će se kazniti kaznom zatvora od tri do dvadeset godina i novčanom kaznom." -/
def c265_3 : FRule Features Outcome :=
  ⟨"čl. 265 st. 3", [⟨fun f => decide (f.offence = .odbitak), (.atom (.cmp 0 .gt 200000 "KM"))⟩], Outcome.y3to20⟩
def g265_3 : FRule Features Outcome := c265_3

def rules : List (FRule Features Outcome) :=
  [g230_1, g230_3_k1, g230_3_k2, g233_2_k1, g233_2_k2, g234_1, g234_2_k1, g234_2_k2, g235_1, g235_2, g265_2, g265_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10001], "čl. 230 st. 1", "čl. 230 st. 3 clause 1"),
      ([10001], "čl. 230 st. 3 clause 1", "čl. 230 st. 1"),
      ([50001], "čl. 230 st. 1", "čl. 230 st. 3 clause 1"),
      ([50001], "čl. 230 st. 1", "čl. 230 st. 3 clause 2"),
      ([50001], "čl. 230 st. 3 clause 1", "čl. 230 st. 1"),
      ([50001], "čl. 230 st. 3 clause 1", "čl. 230 st. 3 clause 2"),
      ([50001], "čl. 230 st. 3 clause 2", "čl. 230 st. 1"),
      ([50001], "čl. 230 st. 3 clause 2", "čl. 230 st. 3 clause 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([50001], "čl. 233 st. 2 clause 1", "čl. 233 st. 2 clause 2"),
      ([50001], "čl. 233 st. 2 clause 2", "čl. 233 st. 2 clause 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 234 st. 1", "čl. 234 st. 2 clause 1"),
      ([10001], "čl. 234 st. 2 clause 1", "čl. 234 st. 1"),
      ([50001], "čl. 234 st. 1", "čl. 234 st. 2 clause 1"),
      ([50001], "čl. 234 st. 1", "čl. 234 st. 2 clause 2"),
      ([50001], "čl. 234 st. 2 clause 1", "čl. 234 st. 1"),
      ([50001], "čl. 234 st. 2 clause 1", "čl. 234 st. 2 clause 2"),
      ([50001], "čl. 234 st. 2 clause 2", "čl. 234 st. 1"),
      ([50001], "čl. 234 st. 2 clause 2", "čl. 234 st. 2 clause 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 235 st. 1", "čl. 235 st. 2"),
      ([10001], "čl. 235 st. 2", "čl. 235 st. 1")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([200001], "čl. 265 st. 2", "čl. 265 st. 3"),
      ([200001], "čl. 265 st. 3", "čl. 265 st. 2")] := by decide

theorem text_reach_c230_1 : Text.g230_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g230_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c230_3_k1 : Text.g230_3_k1.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g230_3_k1.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c230_3_k2 : Text.g230_3_k2.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g230_3_k2.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c233_2_k1 : Text.g233_2_k1.Holds a1 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g233_2_k1.cond a1) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c233_2_k2 : Text.g233_2_k2.Holds a1 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g233_2_k2.cond a1) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c234_1 : Text.g234_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g234_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c234_2_k1 : Text.g234_2_k1.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g234_2_k1.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c234_2_k2 : Text.g234_2_k2.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g234_2_k2.cond a2) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c235_1 : Text.g235_1.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g235_1.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c235_2 : Text.g235_2.Holds a3 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g235_2.cond a3) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c265_2 : Text.g265_2.Holds a4 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g265_2.cond a4) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c265_3 : Text.g265_3.Holds a4 (Logic.vecFun [200001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g265_3.cond a4) = .found [[200001]] by decide)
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
  build x := ⟨.prevara, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Offence`. -/
def feat (s : Offence) : Features := ⟨s.offence⟩

/-- čl. 230 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c230_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 230 st. 1") Text.c230_1 []

/-- čl. 230 st. 3 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c230_3_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 230 st. 3 clause 1") Text.c230_3_k1 []

/-- čl. 230 st. 3 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c230_3_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 230 st. 3 clause 2") Text.c230_3_k2 []

/-- čl. 233 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c233_2_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 233 st. 2 clause 1") Text.c233_2_k1 []

/-- čl. 233 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c233_2_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 233 st. 2 clause 2") Text.c233_2_k2 []

/-- čl. 234 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c234_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 234 st. 1") Text.c234_1 []

/-- čl. 234 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c234_2_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 234 st. 2 clause 1") Text.c234_2_k1 []

/-- čl. 234 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c234_2_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 234 st. 2 clause 2") Text.c234_2_k2 []

/-- čl. 235 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c235_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 235 st. 1") Text.c235_1 []

/-- čl. 235 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c235_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 235 st. 2") Text.c235_2 []

/-- čl. 265 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c265_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 265 st. 2") Text.c265_2 []

/-- čl. 265 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c265_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 265 st. 3") Text.c265_3 []

theorem collide_c230_1_c230_3_k1 : Collide n_c230_1 n_c230_3_k1 ⟨.prevara, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 230 st. 3 clause 1 is strictly narrower than čl. 230 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c230_1_c230_3_k1 : Settled n_c230_3_k1 n_c230_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.prevara, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c230_1_c230_3_k1 : ¬ GenuineConflict n_c230_1 n_c230_3_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c230_1_c230_3_k1)

theorem collide_c230_1_c230_3_k2 : Collide n_c230_1 n_c230_3_k2 ⟨.prevara, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 230 st. 3 clause 2 is strictly narrower than čl. 230 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c230_1_c230_3_k2 : Settled n_c230_3_k2 n_c230_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.prevara, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c230_1_c230_3_k2 : ¬ GenuineConflict n_c230_1 n_c230_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c230_1_c230_3_k2)

theorem collide_c230_3_k1_c230_3_k2 : Collide n_c230_3_k1 n_c230_3_k2 ⟨.prevara, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 230 st. 3 clause 2 is strictly narrower than čl. 230 st. 3 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c230_3_k1_c230_3_k2 : Settled n_c230_3_k2 n_c230_3_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.prevara, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c230_3_k1_c230_3_k2 : ¬ GenuineConflict n_c230_3_k1 n_c230_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c230_3_k1_c230_3_k2)

theorem collide_c233_2_k1_c233_2_k2 : Collide n_c233_2_k1 n_c233_2_k2 ⟨.ucjena, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 233 st. 2 clause 2 is strictly narrower than čl. 233 st. 2 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c233_2_k1_c233_2_k2 : Settled n_c233_2_k2 n_c233_2_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.ucjena, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c233_2_k1_c233_2_k2 : ¬ GenuineConflict n_c233_2_k1 n_c233_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c233_2_k1_c233_2_k2)

theorem collide_c234_1_c234_2_k1 : Collide n_c234_1 n_c234_2_k1 ⟨.povjerenje, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 234 st. 2 clause 1 is strictly narrower than čl. 234 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c234_1_c234_2_k1 : Settled n_c234_2_k1 n_c234_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.povjerenje, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c234_1_c234_2_k1 : ¬ GenuineConflict n_c234_1 n_c234_2_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c234_1_c234_2_k1)

theorem collide_c234_1_c234_2_k2 : Collide n_c234_1 n_c234_2_k2 ⟨.povjerenje, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 234 st. 2 clause 2 is strictly narrower than čl. 234 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c234_1_c234_2_k2 : Settled n_c234_2_k2 n_c234_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.povjerenje, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c234_1_c234_2_k2 : ¬ GenuineConflict n_c234_1 n_c234_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c234_1_c234_2_k2)

theorem collide_c234_2_k1_c234_2_k2 : Collide n_c234_2_k1 n_c234_2_k2 ⟨.povjerenje, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 234 st. 2 clause 2 is strictly narrower than čl. 234 st. 2 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c234_2_k1_c234_2_k2 : Settled n_c234_2_k2 n_c234_2_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.povjerenje, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c234_2_k1_c234_2_k2 : ¬ GenuineConflict n_c234_2_k1 n_c234_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c234_2_k1_c234_2_k2)

theorem collide_c235_1_c235_2 : Collide n_c235_1 n_c235_2 ⟨.zelenastvo, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 235 st. 2 is strictly narrower than čl. 235 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c235_1_c235_2 : Settled n_c235_2 n_c235_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.zelenastvo, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c235_1_c235_2 : ¬ GenuineConflict n_c235_1 n_c235_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c235_1_c235_2)

theorem collide_c265_2_c265_3 : Collide n_c265_2 n_c265_3 ⟨.odbitak, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 265 st. 3 is strictly narrower than čl. 265 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c265_2_c265_3 : Settled n_c265_3 n_c265_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.odbitak, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c265_2_c265_3 : ¬ GenuineConflict n_c265_2 n_c265_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c265_2_c265_3)

end BihLaw.Discovery.RsKz230
