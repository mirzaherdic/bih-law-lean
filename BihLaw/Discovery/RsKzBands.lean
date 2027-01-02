import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKzBands

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-bands.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 239, 249, 250, 263, 264, 266, 273 and 277: penalty bands by the gain, value, damage or tax.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: One offence of these articles, by the amount its paragraphs name.
* measures: iznos koristi, štete, vrijednosti ili obaveze (KM; čl. 266 st. 2: "imovinska korist ili prouzrokovana šteta koja prelazi 10.000 KM").
* feature `offence` (`takmicenje` (dogovori ishod sportskog ili drugog takmičenja), `odgovorno` (iskorištavanjem svog položaja ili ovlaštenja), `nabavka` (u postupku javne nabavke), `novac` (primi, zamijeni, drži), `porez` (izbjegne plaćanje poreza), `procjena` (prilikom procjene imovine), `osiguranje` (naplati osiguranu sumu), `cek` (stavi u promet ček)): krivično djelo (član) (čl. 239 st. 1: "dogovori ishod sportskog ili drugog takmičenja").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences, each article only with itself; acts below the first amount fall under the basic paragraph or under no offence of the article..
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* not modelled (unsupported): čl. 264 st. 2, "poresku olakšicu u iznosu većem od 10.000 KM": the penalty of st. 1 by reference, for a tax relief; read by hand.
* not modelled (unsupported): čl. 277 st. 2, "u iznosu koji prelazi 1.000 KM": the penalty of st. 1 by reference, for other means of payment; read by hand.
* not modelled (unsupported): čl. 263 st. 2, "istovremeno i izvršilac ili saučesnik": another perpetrator, no amount; st. 3 covers it above 200.000 KM; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKzBands

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- krivično djelo (član) (čl. 239 st. 1: "dogovori ishod sportskog ili drugog takmičenja"). -/
inductive Kind where
  /-- dogovori ishod sportskog ili drugog takmičenja (čl. 239 st. 1) -/
  | takmicenje
  /-- iskorištavanjem svog položaja ili ovlaštenja (čl. 249 st. 1) -/
  | odgovorno
  /-- u postupku javne nabavke (čl. 250 st. 1) -/
  | nabavka
  /-- primi, zamijeni, drži (čl. 263 st. 1) -/
  | novac
  /-- izbjegne plaćanje poreza (čl. 264 st. 1) -/
  | porez
  /-- prilikom procjene imovine (čl. 266 st. 1) -/
  | procjena
  /-- naplati osiguranu sumu (čl. 273 st. 1) -/
  | osiguranje
  /-- stavi u promet ček (čl. 277 st. 1) -/
  | cek
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo (član) (čl. 239 st. 1: "dogovori ishod sportskog ili drugog takmičenja") -/
  offence : Kind
  deriving DecidableEq, Repr

/-- offence = takmicenje -/
def a0 : Features := ⟨.takmicenje⟩
/-- offence = odgovorno -/
def a1 : Features := ⟨.odgovorno⟩
/-- offence = nabavka -/
def a2 : Features := ⟨.nabavka⟩
/-- offence = novac -/
def a3 : Features := ⟨.novac⟩
/-- offence = porez -/
def a4 : Features := ⟨.porez⟩
/-- offence = procjena -/
def a5 : Features := ⟨.procjena⟩
/-- offence = osiguranje -/
def a6 : Features := ⟨.osiguranje⟩
/-- offence = cek -/
def a7 : Features := ⟨.cek⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora od šest mjeseci do tri godine -/
  | m6to3
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  /-- kaznom zatvora od jedne do pet godina -/
  | y1to5
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  /-- kaznom zatvora od tri do dvadeset godina -/
  | y3to20
  /-- kaznom zatvora od tri do dvanaest godina -/
  | y3to12
  /-- kaznom zatvora do tri godine -/
  | upto3
  /-- kaznom zatvora od jedne do osam godina -/
  | y1to8
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos koristi, štete, vrijednosti ili obaveze", unit := "KM" }]

/-- čl. 239 st. 1, its own conditions: "Ko dogovori ishod sportskog ili drugog takmičenja u namjeri da sebi ili drugom pribavi protivpravnu imovinsku korist, kazniće se kaznom zatvora od šest mjeseci do tri godine i novčanom kaznom." -/
def c239_1 : FRule Features Outcome :=
  ⟨"čl. 239 st. 1", [⟨fun f => decide (f.offence = .takmicenje), .always⟩], Outcome.m6to3⟩
def g239_1 : FRule Features Outcome := c239_1
/-- čl. 239 st. 2 clause 1, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom" -/
def c239_2_k1 : FRule Features Outcome :=
  ⟨"čl. 239 st. 2 clause 1", [⟨fun f => decide (f.offence = .takmicenje), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.m6to5⟩
def g239_2_k1 : FRule Features Outcome := c239_2_k1
/-- čl. 239 st. 2 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od jedne do deset godina i novčanom kaznom." -/
def c239_2_k2 : FRule Features Outcome :=
  ⟨"čl. 239 st. 2 clause 2", [⟨fun f => decide (f.offence = .takmicenje), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to10⟩
def g239_2_k2 : FRule Features Outcome := c239_2_k2
/-- čl. 249 st. 1, its own conditions: "Odgovorno lice koje iskorištavanjem svog položaja ili ovlaštenja, prekoračenjem granica svog ovlaštenja ili nevršenjem svoje dužnosti pribavi sebi ili drugom fizičkom ili pravnom licu protivpravnu imovinsku korist ili drugom nanese imovinsku štetu, ukoliko time nisu ostvarena obilježja nekog drugog krivičnog djela, kazniće se kaznom zatvora od šest mjeseci do tri godine i novčanom kaznom." -/
def c249_1 : FRule Features Outcome :=
  ⟨"čl. 249 st. 1", [⟨fun f => decide (f.offence = .odgovorno), .always⟩], Outcome.m6to3⟩
def g249_1 : FRule Features Outcome := c249_1
/-- čl. 249 st. 2 clause 1, its own conditions: "Ako je izvršenjem djela iz stava 1. ovog člana pribavljena imovinska korist koja prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do pet godina i novčanom kaznom" -/
def c249_2_k1 : FRule Features Outcome :=
  ⟨"čl. 249 st. 2 clause 1", [⟨fun f => decide (f.offence = .odgovorno), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to5⟩
def g249_2_k1 : FRule Features Outcome := c249_2_k1
/-- čl. 249 st. 2 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kaznom zatvora od dvije do deset godina i novčanom kaznom." -/
def c249_2_k2 : FRule Features Outcome :=
  ⟨"čl. 249 st. 2 clause 2", [⟨fun f => decide (f.offence = .odgovorno), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g249_2_k2 : FRule Features Outcome := c249_2_k2
/-- čl. 250 st. 1, its own conditions: "Odgovorno lice u privrednom društvu ili drugom subjektu privrednog poslovanja koje ima svojstvo pravnog lica ili preduzetnik koji u postupku javne nabavke podnese ponudu zasnovanu na lažnim podacima, ili se na nedozvoljen način dogovara sa ostalim ponuđačima, ili preduzme druge protivpravne radnje u namjeri da time utiče na donošenje odluka naručioca u bilo kojoj fazi postupka javne nabavke, kazniće se kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom." -/
def c250_1 : FRule Features Outcome :=
  ⟨"čl. 250 st. 1", [⟨fun f => decide (f.offence = .nabavka), .always⟩], Outcome.m6to5⟩
def g250_1 : FRule Features Outcome := c250_1
/-- čl. 250 st. 2, its own conditions: "Ukoliko je djelo iz stava 1. ovog člana učinjeno u postupku javne nabavke čija je vrijednost veća od 1.000.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina i novčanom kaznom." -/
def c250_2 : FRule Features Outcome :=
  ⟨"čl. 250 st. 2", [⟨fun f => decide (f.offence = .nabavka), (.atom (.cmp 0 .gt 1000000 "KM"))⟩], Outcome.y1to10⟩
def g250_2 : FRule Features Outcome := c250_2
/-- čl. 263 st. 1, its own conditions: "Ko novac ili drugu imovinu za koje zna da su pribavljeni izvršenjem krivičnog djela propisanog zakonima Republike Srpske primi, zamijeni, drži, raspolaže njima, koristi u privrednom ili drugom poslovanju, vrši konverziju ili njihov prijenos ili na drugi način prikrije ili pokuša prikriti njihovu prirodu, izvor, lokaciju, raspolaganje, kretanje, vlasništvo ili drugo pravo, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom." -/
def c263_1 : FRule Features Outcome :=
  ⟨"čl. 263 st. 1", [⟨fun f => decide (f.offence = .novac), .always⟩], Outcome.y1to5⟩
def g263_1 : FRule Features Outcome := c263_1
/-- čl. 263 st. 3, its own conditions: "Ako vrijednost novca ili imovinske koristi iz st. 1. i 2. ovoga člana prelazi iznos od 200.000 KM, učinilac će se kazniti kaznom zatvora od dvije do deset godina i novčanom kaznom." -/
def c263_3 : FRule Features Outcome :=
  ⟨"čl. 263 st. 3", [⟨fun f => decide (f.offence = .novac), (.atom (.cmp 0 .gt 200000 "KM"))⟩], Outcome.y2to10⟩
def g263_3 : FRule Features Outcome := c263_3
/-- čl. 264 st. 1, its own conditions: "Ko u namjeri da on ili neko drugo lice potpuno ili djelimično izbjegne plaćanje poreza propisanih aktima kojima se uređuje oblast poreza Republike Srpske, ili doprinosa zdravstvenog ili penzijskog osiguranja, daje netačne ili nepotpune podatke o dohotku, predmetima ili drugim činjenicama koje su od uticaja na utvrđivanje iznosa poreske obaveze ili doprinosa zdravstvenog ili penzijskog osiguranja ili ko u slučaju obavezne prijave ne prijavi prihod, predmet ili druge činjenice koje su od uticaja na utvrđivanje poreske obaveze ili doprinosa zdravstvenog ili penzijskog osiguranja, pa zbog toga dođe do smanjenja ili neutvrđivanja poreske obaveze ili doprinosa zdravstvenog ili penzijskog osiguranja u iznosu koji prelazi 10.000 KM, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom." -/
def c264_1 : FRule Features Outcome :=
  ⟨"čl. 264 st. 1", [⟨fun f => decide (f.offence = .porez), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to5⟩
def g264_1 : FRule Features Outcome := c264_1
/-- čl. 264 st. 3 clause 2, its own conditions: "iznos obaveze čije se plaćanje izbjegava prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do deset godina i novčanom kaznom" -/
def c264_3_k2 : FRule Features Outcome :=
  ⟨"čl. 264 st. 3 clause 2", [⟨fun f => decide (f.offence = .porez), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g264_3_k2 : FRule Features Outcome := c264_3_k2
/-- čl. 264 st. 3 clause 3, its own conditions: "ako taj iznos prelazi 200.000 KM, kazniće se kaznom zatvora od tri do dvadeset godina i novčanom kaznom." -/
def c264_3_k3 : FRule Features Outcome :=
  ⟨"čl. 264 st. 3 clause 3", [⟨fun f => decide (f.offence = .porez), (.atom (.cmp 0 .gt 200000 "KM"))⟩], Outcome.y3to20⟩
def g264_3_k3 : FRule Features Outcome := c264_3_k3
/-- čl. 266 st. 1, its own conditions: "Ovlašteni procjenitelj koji prilikom procjene imovine zloupotrijebi svoje ovlaštenje, pa time sebi ili drugome pribavi korist ili drugome nanese neku štetu, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom." -/
def c266_1 : FRule Features Outcome :=
  ⟨"čl. 266 st. 1", [⟨fun f => decide (f.offence = .procjena), .always⟩], Outcome.y1to5⟩
def g266_1 : FRule Features Outcome := c266_1
/-- čl. 266 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovoga člana pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od dvije do deset godina i novčanom kaznom." -/
def c266_2 : FRule Features Outcome :=
  ⟨"čl. 266 st. 2", [⟨fun f => decide (f.offence = .procjena), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y2to10⟩
def g266_2 : FRule Features Outcome := c266_2
/-- čl. 266 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovoga člana pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora od tri do dvanaest godina i novčanom kaznom." -/
def c266_3 : FRule Features Outcome :=
  ⟨"čl. 266 st. 3", [⟨fun f => decide (f.offence = .procjena), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y3to12⟩
def g266_3 : FRule Features Outcome := c266_3
/-- čl. 273 st. 1, its own conditions: "Ko u namjeri da od osiguravajućeg društva naplati osiguranu sumu, ošteti ili sakrije stvar koja je osigurana od navedenih rizika, pa zatim prijavi štetu, kazniće se novčanom kaznom ili kaznom zatvora do tri godine." -/
def c273_1 : FRule Features Outcome :=
  ⟨"čl. 273 st. 1", [⟨fun f => decide (f.offence = .osiguranje), .always⟩], Outcome.upto3⟩
def g273_1 : FRule Features Outcome := c273_1
/-- čl. 273 st. 3 clause 1, its own conditions: "Ako je djelima iz st. 1. i 2. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od šest mjeseci do pet godina" -/
def c273_3_k1 : FRule Features Outcome :=
  ⟨"čl. 273 st. 3 clause 1", [⟨fun f => decide (f.offence = .osiguranje), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.m6to5⟩
def g273_3_k1 : FRule Features Outcome := c273_3_k1
/-- čl. 273 st. 3 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od jedne do deset godina." -/
def c273_3_k2 : FRule Features Outcome :=
  ⟨"čl. 273 st. 3 clause 2", [⟨fun f => decide (f.offence = .osiguranje), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to10⟩
def g273_3_k2 : FRule Features Outcome := c273_3_k2
/-- čl. 277 st. 1, its own conditions: "Ko u namjeri da sebi ili drugom pribavi protivpravnu imovinsku korist izda ili stavi u promet ček za koji zna da nema pokriće, pa time pribavi imovinsku korist u iznosu koji prelazi 1.000 KM, kazniće se novčanom kaznom i kaznom zatvora do tri godine." -/
def c277_1 : FRule Features Outcome :=
  ⟨"čl. 277 st. 1", [⟨fun f => decide (f.offence = .cek), (.atom (.cmp 0 .gt 1000 "KM"))⟩], Outcome.upto3⟩
def g277_1 : FRule Features Outcome := c277_1
/-- čl. 277 st. 3 clause 1, its own conditions: "Ako je djelima iz st. 1. i 2. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina" -/
def c277_3_k1 : FRule Features Outcome :=
  ⟨"čl. 277 st. 3 clause 1", [⟨fun f => decide (f.offence = .cek), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g277_3_k1 : FRule Features Outcome := c277_3_k1
/-- čl. 277 st. 3 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do deset godina." -/
def c277_3_k2 : FRule Features Outcome :=
  ⟨"čl. 277 st. 3 clause 2", [⟨fun f => decide (f.offence = .cek), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g277_3_k2 : FRule Features Outcome := c277_3_k2

def rules : List (FRule Features Outcome) :=
  [g239_1, g239_2_k1, g239_2_k2, g249_1, g249_2_k1, g249_2_k2, g250_1, g250_2, g263_1, g263_3, g264_1, g264_3_k2, g264_3_k3, g266_1, g266_2, g266_3, g273_1, g273_3_k1, g273_3_k2, g277_1, g277_3_k1, g277_3_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10001], "čl. 239 st. 1", "čl. 239 st. 2 clause 1"),
      ([10001], "čl. 239 st. 2 clause 1", "čl. 239 st. 1"),
      ([50001], "čl. 239 st. 1", "čl. 239 st. 2 clause 1"),
      ([50001], "čl. 239 st. 1", "čl. 239 st. 2 clause 2"),
      ([50001], "čl. 239 st. 2 clause 1", "čl. 239 st. 1"),
      ([50001], "čl. 239 st. 2 clause 1", "čl. 239 st. 2 clause 2"),
      ([50001], "čl. 239 st. 2 clause 2", "čl. 239 st. 1"),
      ([50001], "čl. 239 st. 2 clause 2", "čl. 239 st. 2 clause 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([10001], "čl. 249 st. 1", "čl. 249 st. 2 clause 1"),
      ([10001], "čl. 249 st. 2 clause 1", "čl. 249 st. 1"),
      ([50001], "čl. 249 st. 1", "čl. 249 st. 2 clause 1"),
      ([50001], "čl. 249 st. 1", "čl. 249 st. 2 clause 2"),
      ([50001], "čl. 249 st. 2 clause 1", "čl. 249 st. 1"),
      ([50001], "čl. 249 st. 2 clause 1", "čl. 249 st. 2 clause 2"),
      ([50001], "čl. 249 st. 2 clause 2", "čl. 249 st. 1"),
      ([50001], "čl. 249 st. 2 clause 2", "čl. 249 st. 2 clause 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([1000001], "čl. 250 st. 1", "čl. 250 st. 2"),
      ([1000001], "čl. 250 st. 2", "čl. 250 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([200001], "čl. 263 st. 1", "čl. 263 st. 3"),
      ([200001], "čl. 263 st. 3", "čl. 263 st. 1")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([50001], "čl. 264 st. 1", "čl. 264 st. 3 clause 2"),
      ([50001], "čl. 264 st. 3 clause 2", "čl. 264 st. 1"),
      ([200001], "čl. 264 st. 1", "čl. 264 st. 3 clause 2"),
      ([200001], "čl. 264 st. 1", "čl. 264 st. 3 clause 3"),
      ([200001], "čl. 264 st. 3 clause 2", "čl. 264 st. 1"),
      ([200001], "čl. 264 st. 3 clause 2", "čl. 264 st. 3 clause 3"),
      ([200001], "čl. 264 st. 3 clause 3", "čl. 264 st. 1"),
      ([200001], "čl. 264 st. 3 clause 3", "čl. 264 st. 3 clause 2")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([10001], "čl. 266 st. 1", "čl. 266 st. 2"),
      ([10001], "čl. 266 st. 2", "čl. 266 st. 1"),
      ([50001], "čl. 266 st. 1", "čl. 266 st. 2"),
      ([50001], "čl. 266 st. 1", "čl. 266 st. 3"),
      ([50001], "čl. 266 st. 2", "čl. 266 st. 1"),
      ([50001], "čl. 266 st. 2", "čl. 266 st. 3"),
      ([50001], "čl. 266 st. 3", "čl. 266 st. 1"),
      ([50001], "čl. 266 st. 3", "čl. 266 st. 2")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([10001], "čl. 273 st. 1", "čl. 273 st. 3 clause 1"),
      ([10001], "čl. 273 st. 3 clause 1", "čl. 273 st. 1"),
      ([50001], "čl. 273 st. 1", "čl. 273 st. 3 clause 1"),
      ([50001], "čl. 273 st. 1", "čl. 273 st. 3 clause 2"),
      ([50001], "čl. 273 st. 3 clause 1", "čl. 273 st. 1"),
      ([50001], "čl. 273 st. 3 clause 1", "čl. 273 st. 3 clause 2"),
      ([50001], "čl. 273 st. 3 clause 2", "čl. 273 st. 1"),
      ([50001], "čl. 273 st. 3 clause 2", "čl. 273 st. 3 clause 1")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([10001], "čl. 277 st. 1", "čl. 277 st. 3 clause 1"),
      ([10001], "čl. 277 st. 3 clause 1", "čl. 277 st. 1"),
      ([50001], "čl. 277 st. 1", "čl. 277 st. 3 clause 1"),
      ([50001], "čl. 277 st. 1", "čl. 277 st. 3 clause 2"),
      ([50001], "čl. 277 st. 3 clause 1", "čl. 277 st. 1"),
      ([50001], "čl. 277 st. 3 clause 1", "čl. 277 st. 3 clause 2"),
      ([50001], "čl. 277 st. 3 clause 2", "čl. 277 st. 1"),
      ([50001], "čl. 277 st. 3 clause 2", "čl. 277 st. 3 clause 1")] := by decide

theorem text_reach_c239_1 : Text.g239_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g239_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c239_2_k1 : Text.g239_2_k1.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g239_2_k1.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c239_2_k2 : Text.g239_2_k2.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g239_2_k2.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c249_1 : Text.g249_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g249_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c249_2_k1 : Text.g249_2_k1.Holds a1 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g249_2_k1.cond a1) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c249_2_k2 : Text.g249_2_k2.Holds a1 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g249_2_k2.cond a1) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c250_1 : Text.g250_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g250_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c250_2 : Text.g250_2.Holds a2 (Logic.vecFun [1000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g250_2.cond a2) = .found [[1000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c263_1 : Text.g263_1.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g263_1.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c263_3 : Text.g263_3.Holds a3 (Logic.vecFun [200001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g263_3.cond a3) = .found [[200001]] by decide)
    (List.Mem.head _)

theorem text_reach_c264_1 : Text.g264_1.Holds a4 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g264_1.cond a4) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c264_3_k2 : Text.g264_3_k2.Holds a4 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g264_3_k2.cond a4) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c264_3_k3 : Text.g264_3_k3.Holds a4 (Logic.vecFun [200001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g264_3_k3.cond a4) = .found [[200001]] by decide)
    (List.Mem.head _)

theorem text_reach_c266_1 : Text.g266_1.Holds a5 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g266_1.cond a5) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c266_2 : Text.g266_2.Holds a5 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g266_2.cond a5) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c266_3 : Text.g266_3.Holds a5 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g266_3.cond a5) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c273_1 : Text.g273_1.Holds a6 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g273_1.cond a6) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c273_3_k1 : Text.g273_3_k1.Holds a6 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g273_3_k1.cond a6) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c273_3_k2 : Text.g273_3_k2.Holds a6 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g273_3_k2.cond a6) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c277_1 : Text.g277_1.Holds a7 (Logic.vecFun [1001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g277_1.cond a7) = .found [[1001]] by decide)
    (List.Mem.head _)

theorem text_reach_c277_3_k1 : Text.g277_3_k1.Holds a7 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g277_3_k1.cond a7) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c277_3_k2 : Text.g277_3_k2.Holds a7 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g277_3_k2.cond a7) = .found [[50001]] by decide)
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
  build x := ⟨.takmicenje, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Offence`. -/
def feat (s : Offence) : Features := ⟨s.offence⟩

/-- čl. 239 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c239_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 239 st. 1") Text.c239_1 []

/-- čl. 239 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c239_2_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 239 st. 2 clause 1") Text.c239_2_k1 []

/-- čl. 239 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c239_2_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 239 st. 2 clause 2") Text.c239_2_k2 []

/-- čl. 249 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c249_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 249 st. 1") Text.c249_1 []

/-- čl. 249 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c249_2_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 249 st. 2 clause 1") Text.c249_2_k1 []

/-- čl. 249 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c249_2_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 249 st. 2 clause 2") Text.c249_2_k2 []

/-- čl. 250 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c250_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 250 st. 1") Text.c250_1 []

/-- čl. 250 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c250_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 250 st. 2") Text.c250_2 []

/-- čl. 263 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c263_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 263 st. 1") Text.c263_1 []

/-- čl. 263 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c263_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 263 st. 3") Text.c263_3 []

/-- čl. 264 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c264_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 264 st. 1") Text.c264_1 []

/-- čl. 264 st. 3 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c264_3_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 264 st. 3 clause 2") Text.c264_3_k2 []

/-- čl. 264 st. 3 clause 3, a duty with no exception written elsewhere. -/
abbrev n_c264_3_k3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 264 st. 3 clause 3") Text.c264_3_k3 []

/-- čl. 266 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c266_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 266 st. 1") Text.c266_1 []

/-- čl. 266 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c266_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 266 st. 2") Text.c266_2 []

/-- čl. 266 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c266_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 266 st. 3") Text.c266_3 []

/-- čl. 273 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c273_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 273 st. 1") Text.c273_1 []

/-- čl. 273 st. 3 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c273_3_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 273 st. 3 clause 1") Text.c273_3_k1 []

/-- čl. 273 st. 3 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c273_3_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 273 st. 3 clause 2") Text.c273_3_k2 []

/-- čl. 277 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c277_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 277 st. 1") Text.c277_1 []

/-- čl. 277 st. 3 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c277_3_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 277 st. 3 clause 1") Text.c277_3_k1 []

/-- čl. 277 st. 3 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c277_3_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 277 st. 3 clause 2") Text.c277_3_k2 []

theorem collide_c239_1_c239_2_k1 : Collide n_c239_1 n_c239_2_k1 ⟨.takmicenje, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 239 st. 2 clause 1 is strictly narrower than čl. 239 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c239_1_c239_2_k1 : Settled n_c239_2_k1 n_c239_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.takmicenje, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c239_1_c239_2_k1 : ¬ GenuineConflict n_c239_1 n_c239_2_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c239_1_c239_2_k1)

theorem collide_c239_1_c239_2_k2 : Collide n_c239_1 n_c239_2_k2 ⟨.takmicenje, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 239 st. 2 clause 2 is strictly narrower than čl. 239 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c239_1_c239_2_k2 : Settled n_c239_2_k2 n_c239_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.takmicenje, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c239_1_c239_2_k2 : ¬ GenuineConflict n_c239_1 n_c239_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c239_1_c239_2_k2)

theorem collide_c239_2_k1_c239_2_k2 : Collide n_c239_2_k1 n_c239_2_k2 ⟨.takmicenje, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 239 st. 2 clause 2 is strictly narrower than čl. 239 st. 2 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c239_2_k1_c239_2_k2 : Settled n_c239_2_k2 n_c239_2_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.takmicenje, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c239_2_k1_c239_2_k2 : ¬ GenuineConflict n_c239_2_k1 n_c239_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c239_2_k1_c239_2_k2)

theorem collide_c249_1_c249_2_k1 : Collide n_c249_1 n_c249_2_k1 ⟨.odgovorno, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 249 st. 2 clause 1 is strictly narrower than čl. 249 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c249_1_c249_2_k1 : Settled n_c249_2_k1 n_c249_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.odgovorno, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c249_1_c249_2_k1 : ¬ GenuineConflict n_c249_1 n_c249_2_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c249_1_c249_2_k1)

theorem collide_c249_1_c249_2_k2 : Collide n_c249_1 n_c249_2_k2 ⟨.odgovorno, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 249 st. 2 clause 2 is strictly narrower than čl. 249 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c249_1_c249_2_k2 : Settled n_c249_2_k2 n_c249_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.odgovorno, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c249_1_c249_2_k2 : ¬ GenuineConflict n_c249_1 n_c249_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c249_1_c249_2_k2)

theorem collide_c249_2_k1_c249_2_k2 : Collide n_c249_2_k1 n_c249_2_k2 ⟨.odgovorno, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 249 st. 2 clause 2 is strictly narrower than čl. 249 st. 2 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c249_2_k1_c249_2_k2 : Settled n_c249_2_k2 n_c249_2_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.odgovorno, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c249_2_k1_c249_2_k2 : ¬ GenuineConflict n_c249_2_k1 n_c249_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c249_2_k1_c249_2_k2)

theorem collide_c250_1_c250_2 : Collide n_c250_1 n_c250_2 ⟨.nabavka, 1000001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 250 st. 2 is strictly narrower than čl. 250 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c250_1_c250_2 : Settled n_c250_2 n_c250_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.nabavka, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c250_1_c250_2 : ¬ GenuineConflict n_c250_1 n_c250_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c250_1_c250_2)

theorem collide_c263_1_c263_3 : Collide n_c263_1 n_c263_3 ⟨.novac, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 263 st. 3 is strictly narrower than čl. 263 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c263_1_c263_3 : Settled n_c263_3 n_c263_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.novac, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c263_1_c263_3 : ¬ GenuineConflict n_c263_1 n_c263_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c263_1_c263_3)

theorem collide_c264_1_c264_3_k2 : Collide n_c264_1 n_c264_3_k2 ⟨.porez, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 264 st. 3 clause 2 is strictly narrower than čl. 264 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c264_1_c264_3_k2 : Settled n_c264_3_k2 n_c264_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.porez, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c264_1_c264_3_k2 : ¬ GenuineConflict n_c264_1 n_c264_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c264_1_c264_3_k2)

theorem collide_c264_1_c264_3_k3 : Collide n_c264_1 n_c264_3_k3 ⟨.porez, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 264 st. 3 clause 3 is strictly narrower than čl. 264 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c264_1_c264_3_k3 : Settled n_c264_3_k3 n_c264_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.porez, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c264_1_c264_3_k3 : ¬ GenuineConflict n_c264_1 n_c264_3_k3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c264_1_c264_3_k3)

theorem collide_c264_3_k2_c264_3_k3 : Collide n_c264_3_k2 n_c264_3_k3 ⟨.porez, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 264 st. 3 clause 3 is strictly narrower than čl. 264 st. 3 clause 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c264_3_k2_c264_3_k3 : Settled n_c264_3_k3 n_c264_3_k2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.porez, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c264_3_k2_c264_3_k3 : ¬ GenuineConflict n_c264_3_k2 n_c264_3_k3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c264_3_k2_c264_3_k3)

theorem collide_c266_1_c266_2 : Collide n_c266_1 n_c266_2 ⟨.procjena, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 266 st. 2 is strictly narrower than čl. 266 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c266_1_c266_2 : Settled n_c266_2 n_c266_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.procjena, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c266_1_c266_2 : ¬ GenuineConflict n_c266_1 n_c266_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c266_1_c266_2)

theorem collide_c266_1_c266_3 : Collide n_c266_1 n_c266_3 ⟨.procjena, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 266 st. 3 is strictly narrower than čl. 266 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c266_1_c266_3 : Settled n_c266_3 n_c266_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.procjena, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c266_1_c266_3 : ¬ GenuineConflict n_c266_1 n_c266_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c266_1_c266_3)

theorem collide_c266_2_c266_3 : Collide n_c266_2 n_c266_3 ⟨.procjena, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 266 st. 3 is strictly narrower than čl. 266 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c266_2_c266_3 : Settled n_c266_3 n_c266_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.procjena, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c266_2_c266_3 : ¬ GenuineConflict n_c266_2 n_c266_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c266_2_c266_3)

theorem collide_c273_1_c273_3_k1 : Collide n_c273_1 n_c273_3_k1 ⟨.osiguranje, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 273 st. 3 clause 1 is strictly narrower than čl. 273 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c273_1_c273_3_k1 : Settled n_c273_3_k1 n_c273_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.osiguranje, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c273_1_c273_3_k1 : ¬ GenuineConflict n_c273_1 n_c273_3_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c273_1_c273_3_k1)

theorem collide_c273_1_c273_3_k2 : Collide n_c273_1 n_c273_3_k2 ⟨.osiguranje, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 273 st. 3 clause 2 is strictly narrower than čl. 273 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c273_1_c273_3_k2 : Settled n_c273_3_k2 n_c273_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.osiguranje, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c273_1_c273_3_k2 : ¬ GenuineConflict n_c273_1 n_c273_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c273_1_c273_3_k2)

theorem collide_c273_3_k1_c273_3_k2 : Collide n_c273_3_k1 n_c273_3_k2 ⟨.osiguranje, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 273 st. 3 clause 2 is strictly narrower than čl. 273 st. 3 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c273_3_k1_c273_3_k2 : Settled n_c273_3_k2 n_c273_3_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.osiguranje, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c273_3_k1_c273_3_k2 : ¬ GenuineConflict n_c273_3_k1 n_c273_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c273_3_k1_c273_3_k2)

theorem collide_c277_1_c277_3_k1 : Collide n_c277_1 n_c277_3_k1 ⟨.cek, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 277 st. 3 clause 1 is strictly narrower than čl. 277 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c277_1_c277_3_k1 : Settled n_c277_3_k1 n_c277_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.cek, 1001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c277_1_c277_3_k1 : ¬ GenuineConflict n_c277_1 n_c277_3_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c277_1_c277_3_k1)

theorem collide_c277_1_c277_3_k2 : Collide n_c277_1 n_c277_3_k2 ⟨.cek, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 277 st. 3 clause 2 is strictly narrower than čl. 277 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c277_1_c277_3_k2 : Settled n_c277_3_k2 n_c277_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.cek, 1001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c277_1_c277_3_k2 : ¬ GenuineConflict n_c277_1 n_c277_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c277_1_c277_3_k2)

theorem collide_c277_3_k1_c277_3_k2 : Collide n_c277_3_k1 n_c277_3_k2 ⟨.cek, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 277 st. 3 clause 2 is strictly narrower than čl. 277 st. 3 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c277_3_k1_c277_3_k2 : Settled n_c277_3_k2 n_c277_3_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.cek, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c277_3_k1_c277_3_k2 : ¬ GenuineConflict n_c277_3_k1 n_c277_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c277_3_k1_c277_3_k2)

end BihLaw.Discovery.RsKzBands
