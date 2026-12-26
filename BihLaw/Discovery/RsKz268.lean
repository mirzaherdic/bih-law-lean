import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKz268

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-268.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 268, 274, 275, 407 and 410: penalty bands by the value, gain, damage or tax.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: One offence of these articles, by the amount its paragraphs name.
* measures: iznos koristi, štete, vrijednosti ili obaveze (KM; čl. 268 st. 3: "imovinska korist ili prouzrokovana šteta u iznosu koji prelazi 100.000 KM").
* feature `offence` (`privatizacija` (u postupku privatizacije), `kredit` (za sebe ili drugog dobije kredit), `banka` (bavi bankarskom djelatnošću), `podaci` (kompjuterski podatak ili program), `obrada` (utiče na rezultat elektronske obrade i prenosa podataka)): krivično djelo (član) (čl. 268 st. 1: "u postupku privatizacije").
* the search runs once per feature assignment (5, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences; acts below the first amount fall under the basic paragraph..
* reading: The outcome is the penalty band as printed, without the fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount ('koji prelazi 50.000 KM') is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* not modelled (unsupported): čl. 275 st. 2, "ako taj iznos prelazi 200.000 KM": the second and third steps stand in clauses the splitter does not divide; read by hand: each higher step is narrower.
* not modelled (unsupported): čl. 277 st. 3, "prelazi 10.000 KM": one article, graded in steps by the amount; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKz268

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- krivično djelo (član) (čl. 268 st. 1: "u postupku privatizacije"). -/
inductive Kind where
  /-- u postupku privatizacije (čl. 268 st. 1) -/
  | privatizacija
  /-- za sebe ili drugog dobije kredit (čl. 274 st. 1) -/
  | kredit
  /-- bavi bankarskom djelatnošću (čl. 275 st. 1) -/
  | banka
  /-- kompjuterski podatak ili program (čl. 407 st. 1) -/
  | podaci
  /-- utiče na rezultat elektronske obrade i prenosa podataka (čl. 410 st. 1) -/
  | obrada
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo (član) (čl. 268 st. 1: "u postupku privatizacije") -/
  offence : Kind
  deriving DecidableEq, Repr

/-- offence = privatizacija -/
def a0 : Features := ⟨.privatizacija⟩
/-- offence = kredit -/
def a1 : Features := ⟨.kredit⟩
/-- offence = banka -/
def a2 : Features := ⟨.banka⟩
/-- offence = podaci -/
def a3 : Features := ⟨.podaci⟩
/-- offence = obrada -/
def a4 : Features := ⟨.obrada⟩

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
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  /-- kaznom zatvora od jedne do osam godina -/
  | y1to8
  /-- kaznom zatvora do tri godine -/
  | y0to3
  /-- kaznom zatvora od tri do dvadeset godina -/
  | y3to20
  /-- kaznom zatvora od dvije do dvanaest godina -/
  | y2to12
  /-- kaznom zatvora do jedne godine -/
  | y0to1
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos koristi, štete, vrijednosti ili obaveze", unit := "KM" }]

/-- čl. 268 st. 1, its own conditions: "Ko u postupku privatizacije u namjeri da sebi ili drugom licu pribavi korist, drugome nanese neku štetu ili teže povrijedi prava drugoga, smanji kupoprodajnu cijenu ili omogući kupovinu znatno ispod cijene pravnog lica u privatizaciji, dajući netačne podatke ili skrivajući podatke o imovini, prihodima, teretima, rashodima i drugim pravima ili činjenicama od uticaja na utvrđivanje stvarne cijene, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom." -/
def c268_1 : FRule Features Outcome :=
  ⟨"čl. 268 st. 1", [⟨fun f => decide (f.offence = .privatizacija), .always⟩], Outcome.y1to5⟩
def g268_1 : FRule Features Outcome := c268_1
/-- čl. 268 st. 3, its own conditions: "Ako je krivičnim djelom iz st. 1. i 2. ovog člana pribavljena imovinska korist ili prouzrokovana šteta u iznosu koji prelazi 100.000 KM, učinilac će se kazniti kaznom zatvora od dvije do dvanaest godina i novčanom kaznom." -/
def c268_3 : FRule Features Outcome :=
  ⟨"čl. 268 st. 3", [⟨fun f => decide (f.offence = .privatizacija), (.atom (.cmp 0 .gt 100000 "KM"))⟩], Outcome.y2to12⟩
def g268_3 : FRule Features Outcome := c268_3
/-- čl. 268 st. 4, its own conditions: "Ako je krivičnim djelom iz stava 1. ovoga člana pribavljena imovinska korist ili prouzrokovana šteta u iznosu koji prelazi 300.000 KM, učinilac će se kazniti kaznom zatvora od tri do dvadeset godina i novčanom kaznom." -/
def c268_4 : FRule Features Outcome :=
  ⟨"čl. 268 st. 4", [⟨fun f => decide (f.offence = .privatizacija), (.atom (.cmp 0 .gt 300000 "KM"))⟩], Outcome.y3to20⟩
def g268_4 : FRule Features Outcome := c268_4
/-- čl. 274 st. 1, its own conditions: "Ko u namjeri da za sebe ili drugog dobije kredit, investiciona sredstva, subvencije ili neku drugu pogodnost, davaocu kredita ili subjektu nadležnom za odobravanje pogodnosti, da neistinite ili nepotpune podatke o imovinskom stanju ili druge podatke značajne za dobijanje kredita ili druge pogodnosti, kazniće se kaznom zatvora do tri godine i novčanom kaznom." -/
def c274_1 : FRule Features Outcome :=
  ⟨"čl. 274 st. 1", [⟨fun f => decide (f.offence = .kredit), .always⟩], Outcome.y0to3⟩
def g274_1 : FRule Features Outcome := c274_1
/-- čl. 274 st. 3 clause 1, its own conditions: "Ko djelom iz stava 1. ovog člana dobije sredstva u iznosu koji prelazi 10.000 KM, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom" -/
def c274_3_k1 : FRule Features Outcome :=
  ⟨"čl. 274 st. 3 clause 1", [⟨fun f => decide (f.offence = .kredit), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to5⟩
def g274_3_k1 : FRule Features Outcome := c274_3_k1
/-- čl. 274 st. 3 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do deset godina i novčanom kaznom." -/
def c274_3_k2 : FRule Features Outcome :=
  ⟨"čl. 274 st. 3 clause 2", [⟨fun f => decide (f.offence = .kredit), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g274_3_k2 : FRule Features Outcome := c274_3_k2
/-- čl. 275 st. 1, its own conditions: "Ko se bez odobrenja ili suprotno uslovima pod kojima je ono dato bavi bankarskom djelatnošću, mikrokreditnom djelatnošću ili štednokreditnom djelatnošću, kazniće se kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom." -/
def c275_1 : FRule Features Outcome :=
  ⟨"čl. 275 st. 1", [⟨fun f => decide (f.offence = .banka), .always⟩], Outcome.m6to5⟩
def g275_1 : FRule Features Outcome := c275_1
/-- čl. 275 st. 2 clause 1, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina i novčanom kaznom, ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do deset godina i novčanom kaznom" -/
def c275_2_k1 : FRule Features Outcome :=
  ⟨"čl. 275 st. 2 clause 1", [⟨fun f => decide (f.offence = .banka), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g275_2_k1 : FRule Features Outcome := c275_2_k1
/-- čl. 407 st. 1, its own conditions: "Ko neovlašteno izbriše, izmijeni, ošteti, prikrije ili na drugi način učini neupotrebljivim kompjuterski podatak ili program, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine." -/
def c407_1 : FRule Features Outcome :=
  ⟨"čl. 407 st. 1", [⟨fun f => decide (f.offence = .podaci), .always⟩], Outcome.y0to1⟩
def g407_1 : FRule Features Outcome := c407_1
/-- čl. 407 st. 2, its own conditions: "Ako je djelom iz stava 1. ovog člana prouzrokovana šteta u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od šest mjeseci do tri godine." -/
def c407_2 : FRule Features Outcome :=
  ⟨"čl. 407 st. 2", [⟨fun f => decide (f.offence = .podaci), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.m6to3⟩
def g407_2 : FRule Features Outcome := c407_2
/-- čl. 407 st. 3, its own conditions: "Ako je djelom iz stava 1. ovog člana prouzrokovana šteta u iznosu koji prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora od jedne do pet godina." -/
def c407_3 : FRule Features Outcome :=
  ⟨"čl. 407 st. 3", [⟨fun f => decide (f.offence = .podaci), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to5⟩
def g407_3 : FRule Features Outcome := c407_3
/-- čl. 410 st. 1, its own conditions: "Ko unese netačan podatak, propusti unošenje tačnog podatka ili na drugi način prikrije ili lažno prikaže podatak i time utiče na rezultat elektronske obrade i prenosa podataka u namjeri da sebi ili drugom pribavi protivpravnu imovinsku korist i time drugom prouzrokuje imovinsku štetu, kazniće se novčanom kaznom ili kaznom zatvora do tri godine." -/
def c410_1 : FRule Features Outcome :=
  ⟨"čl. 410 st. 1", [⟨fun f => decide (f.offence = .obrada), .always⟩], Outcome.y0to3⟩
def g410_1 : FRule Features Outcome := c410_1
/-- čl. 410 st. 2, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina." -/
def c410_2 : FRule Features Outcome :=
  ⟨"čl. 410 st. 2", [⟨fun f => decide (f.offence = .obrada), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g410_2 : FRule Features Outcome := c410_2
/-- čl. 410 st. 3, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi iznos od 30.000 KM, učinilac će se kazniti kaznom zatvora od dvije do deset godina." -/
def c410_3 : FRule Features Outcome :=
  ⟨"čl. 410 st. 3", [⟨fun f => decide (f.offence = .obrada), (.atom (.cmp 0 .gt 30000 "KM"))⟩], Outcome.y2to10⟩
def g410_3 : FRule Features Outcome := c410_3

def rules : List (FRule Features Outcome) :=
  [g268_1, g268_3, g268_4, g274_1, g274_3_k1, g274_3_k2, g275_1, g275_2_k1, g407_1, g407_2, g407_3, g410_1, g410_2, g410_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([100001], "čl. 268 st. 1", "čl. 268 st. 3"),
      ([100001], "čl. 268 st. 3", "čl. 268 st. 1"),
      ([300001], "čl. 268 st. 1", "čl. 268 st. 3"),
      ([300001], "čl. 268 st. 1", "čl. 268 st. 4"),
      ([300001], "čl. 268 st. 3", "čl. 268 st. 1"),
      ([300001], "čl. 268 st. 3", "čl. 268 st. 4"),
      ([300001], "čl. 268 st. 4", "čl. 268 st. 1"),
      ([300001], "čl. 268 st. 4", "čl. 268 st. 3")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([10001], "čl. 274 st. 1", "čl. 274 st. 3 clause 1"),
      ([10001], "čl. 274 st. 3 clause 1", "čl. 274 st. 1"),
      ([50001], "čl. 274 st. 1", "čl. 274 st. 3 clause 1"),
      ([50001], "čl. 274 st. 1", "čl. 274 st. 3 clause 2"),
      ([50001], "čl. 274 st. 3 clause 1", "čl. 274 st. 1"),
      ([50001], "čl. 274 st. 3 clause 1", "čl. 274 st. 3 clause 2"),
      ([50001], "čl. 274 st. 3 clause 2", "čl. 274 st. 1"),
      ([50001], "čl. 274 st. 3 clause 2", "čl. 274 st. 3 clause 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 275 st. 1", "čl. 275 st. 2 clause 1"),
      ([10001], "čl. 275 st. 2 clause 1", "čl. 275 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 407 st. 1", "čl. 407 st. 2"),
      ([10001], "čl. 407 st. 2", "čl. 407 st. 1"),
      ([50001], "čl. 407 st. 1", "čl. 407 st. 2"),
      ([50001], "čl. 407 st. 1", "čl. 407 st. 3"),
      ([50001], "čl. 407 st. 2", "čl. 407 st. 1"),
      ([50001], "čl. 407 st. 2", "čl. 407 st. 3"),
      ([50001], "čl. 407 st. 3", "čl. 407 st. 1"),
      ([50001], "čl. 407 st. 3", "čl. 407 st. 2")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([10001], "čl. 410 st. 1", "čl. 410 st. 2"),
      ([10001], "čl. 410 st. 2", "čl. 410 st. 1"),
      ([30001], "čl. 410 st. 1", "čl. 410 st. 2"),
      ([30001], "čl. 410 st. 1", "čl. 410 st. 3"),
      ([30001], "čl. 410 st. 2", "čl. 410 st. 1"),
      ([30001], "čl. 410 st. 2", "čl. 410 st. 3"),
      ([30001], "čl. 410 st. 3", "čl. 410 st. 1"),
      ([30001], "čl. 410 st. 3", "čl. 410 st. 2")] := by decide

theorem text_reach_c268_1 : Text.g268_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g268_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c268_3 : Text.g268_3.Holds a0 (Logic.vecFun [100001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g268_3.cond a0) = .found [[100001]] by decide)
    (List.Mem.head _)

theorem text_reach_c268_4 : Text.g268_4.Holds a0 (Logic.vecFun [300001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g268_4.cond a0) = .found [[300001]] by decide)
    (List.Mem.head _)

theorem text_reach_c274_1 : Text.g274_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g274_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c274_3_k1 : Text.g274_3_k1.Holds a1 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g274_3_k1.cond a1) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c274_3_k2 : Text.g274_3_k2.Holds a1 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g274_3_k2.cond a1) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c275_1 : Text.g275_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g275_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c275_2_k1 : Text.g275_2_k1.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g275_2_k1.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c407_1 : Text.g407_1.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g407_1.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c407_2 : Text.g407_2.Holds a3 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g407_2.cond a3) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c407_3 : Text.g407_3.Holds a3 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g407_3.cond a3) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c410_1 : Text.g410_1.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g410_1.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c410_2 : Text.g410_2.Holds a4 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g410_2.cond a4) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c410_3 : Text.g410_3.Holds a4 (Logic.vecFun [30001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g410_3.cond a4) = .found [[30001]] by decide)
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
  build x := ⟨.privatizacija, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Offence`. -/
def feat (s : Offence) : Features := ⟨s.offence⟩

/-- čl. 268 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c268_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 268 st. 1") Text.c268_1 []

/-- čl. 268 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c268_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 268 st. 3") Text.c268_3 []

/-- čl. 268 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c268_4 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 268 st. 4") Text.c268_4 []

/-- čl. 274 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c274_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 274 st. 1") Text.c274_1 []

/-- čl. 274 st. 3 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c274_3_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 274 st. 3 clause 1") Text.c274_3_k1 []

/-- čl. 274 st. 3 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c274_3_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 274 st. 3 clause 2") Text.c274_3_k2 []

/-- čl. 275 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c275_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 275 st. 1") Text.c275_1 []

/-- čl. 275 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c275_2_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 275 st. 2 clause 1") Text.c275_2_k1 []

/-- čl. 407 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c407_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 407 st. 1") Text.c407_1 []

/-- čl. 407 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c407_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 407 st. 2") Text.c407_2 []

/-- čl. 407 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c407_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 407 st. 3") Text.c407_3 []

/-- čl. 410 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c410_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 410 st. 1") Text.c410_1 []

/-- čl. 410 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c410_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 410 st. 2") Text.c410_2 []

/-- čl. 410 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c410_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 410 st. 3") Text.c410_3 []

theorem collide_c268_1_c268_3 : Collide n_c268_1 n_c268_3 ⟨.privatizacija, 100001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 268 st. 3 is strictly narrower than čl. 268 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c268_1_c268_3 : Settled n_c268_3 n_c268_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.privatizacija, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c268_1_c268_3 : ¬ GenuineConflict n_c268_1 n_c268_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c268_1_c268_3)

theorem collide_c268_1_c268_4 : Collide n_c268_1 n_c268_4 ⟨.privatizacija, 300001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 268 st. 4 is strictly narrower than čl. 268 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c268_1_c268_4 : Settled n_c268_4 n_c268_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.privatizacija, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c268_1_c268_4 : ¬ GenuineConflict n_c268_1 n_c268_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c268_1_c268_4)

theorem collide_c268_3_c268_4 : Collide n_c268_3 n_c268_4 ⟨.privatizacija, 300001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 268 st. 4 is strictly narrower than čl. 268 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c268_3_c268_4 : Settled n_c268_4 n_c268_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.privatizacija, 100001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c268_3_c268_4 : ¬ GenuineConflict n_c268_3 n_c268_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c268_3_c268_4)

theorem collide_c274_1_c274_3_k1 : Collide n_c274_1 n_c274_3_k1 ⟨.kredit, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 274 st. 3 clause 1 is strictly narrower than čl. 274 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c274_1_c274_3_k1 : Settled n_c274_3_k1 n_c274_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kredit, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c274_1_c274_3_k1 : ¬ GenuineConflict n_c274_1 n_c274_3_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c274_1_c274_3_k1)

theorem collide_c274_1_c274_3_k2 : Collide n_c274_1 n_c274_3_k2 ⟨.kredit, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 274 st. 3 clause 2 is strictly narrower than čl. 274 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c274_1_c274_3_k2 : Settled n_c274_3_k2 n_c274_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kredit, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c274_1_c274_3_k2 : ¬ GenuineConflict n_c274_1 n_c274_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c274_1_c274_3_k2)

theorem collide_c274_3_k1_c274_3_k2 : Collide n_c274_3_k1 n_c274_3_k2 ⟨.kredit, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 274 st. 3 clause 2 is strictly narrower than čl. 274 st. 3 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c274_3_k1_c274_3_k2 : Settled n_c274_3_k2 n_c274_3_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kredit, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c274_3_k1_c274_3_k2 : ¬ GenuineConflict n_c274_3_k1 n_c274_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c274_3_k1_c274_3_k2)

theorem collide_c275_1_c275_2_k1 : Collide n_c275_1 n_c275_2_k1 ⟨.banka, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 275 st. 2 clause 1 is strictly narrower than čl. 275 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c275_1_c275_2_k1 : Settled n_c275_2_k1 n_c275_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c275_1_c275_2_k1 : ¬ GenuineConflict n_c275_1 n_c275_2_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c275_1_c275_2_k1)

theorem collide_c407_1_c407_2 : Collide n_c407_1 n_c407_2 ⟨.podaci, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 407 st. 2 is strictly narrower than čl. 407 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c407_1_c407_2 : Settled n_c407_2 n_c407_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.podaci, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c407_1_c407_2 : ¬ GenuineConflict n_c407_1 n_c407_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c407_1_c407_2)

theorem collide_c407_1_c407_3 : Collide n_c407_1 n_c407_3 ⟨.podaci, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 407 st. 3 is strictly narrower than čl. 407 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c407_1_c407_3 : Settled n_c407_3 n_c407_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.podaci, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c407_1_c407_3 : ¬ GenuineConflict n_c407_1 n_c407_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c407_1_c407_3)

theorem collide_c407_2_c407_3 : Collide n_c407_2 n_c407_3 ⟨.podaci, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 407 st. 3 is strictly narrower than čl. 407 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c407_2_c407_3 : Settled n_c407_3 n_c407_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.podaci, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c407_2_c407_3 : ¬ GenuineConflict n_c407_2 n_c407_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c407_2_c407_3)

theorem collide_c410_1_c410_2 : Collide n_c410_1 n_c410_2 ⟨.obrada, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 410 st. 2 is strictly narrower than čl. 410 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c410_1_c410_2 : Settled n_c410_2 n_c410_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.obrada, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c410_1_c410_2 : ¬ GenuineConflict n_c410_1 n_c410_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c410_1_c410_2)

theorem collide_c410_1_c410_3 : Collide n_c410_1 n_c410_3 ⟨.obrada, 30001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 410 st. 3 is strictly narrower than čl. 410 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c410_1_c410_3 : Settled n_c410_3 n_c410_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.obrada, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c410_1_c410_3 : ¬ GenuineConflict n_c410_1 n_c410_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c410_1_c410_3)

theorem collide_c410_2_c410_3 : Collide n_c410_2 n_c410_3 ⟨.obrada, 30001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 410 st. 3 is strictly narrower than čl. 410 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c410_2_c410_3 : Settled n_c410_3 n_c410_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.obrada, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c410_2_c410_3 : ¬ GenuineConflict n_c410_2 n_c410_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c410_2_c410_3)

end BihLaw.Discovery.RsKz268
