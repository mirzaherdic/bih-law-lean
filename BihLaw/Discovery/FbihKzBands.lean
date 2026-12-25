import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKzBands

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-bands.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 248, 250, 255, 257, 269, 273 and 294: penalty bands by the gain, damage or tax evaded.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: One offence of these articles, by the amount its paragraphs name.
* measures: iznos koristi, štete ili obaveze (KM; čl. 250 st. 2: "pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 10.000 KM").
* feature `offence` (`privatizacija` (u postupku privatizacije), `procjena` (prilikom procjene imovine pravne osobe), `burza` (poslovne podatke burze), `kartica` (lažnu kreditnu karticu), `banka` (bavi bankarskom djelatnošću), `porez` (izbjegne plaćanje davanja propisanih poreznim zakonodavstvom), `prijevara` (lažnim prikazivanjem ili prikrivanjem činjenica)): krivično djelo (član) (čl. 250 st. 1: "prilikom procjene imovine pravne osobe").
* the search runs once per feature assignment (7, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences; below 10.000 KM čl. 273 lays down no offence, which the misdemeanours of the tax laws cover..
* reading: The outcome is the penalty band as printed. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount ('koja prelazi 50.000 KM') is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* reading: The amount is the gain (čl. 255, 257, 269), the gain or damage (čl. 248, 250), the tax evaded (čl. 273) or the damage (čl. 294): each article is compared only with itself here.
* reading: Čl. 257 st. 2 (any gain) and čl. 294 st. 3 (small value) name no amount and are read by hand.
* not modelled (unsupported): čl. 257 st. 2, "pribavljena imovinska korist": any gain, no amount; read by hand: wider than st. 3 and 4.
* not modelled (unsupported): čl. 294 st. 3, "Ako je šteta male vrijednosti": 'mala vrijednost' has no amount in the act.
* not modelled (unsupported): čl. 246 st. 3, "šteta koja prelazi 500.000 KM, ili postupak sanacije ili stečaja": the amount is one alternative beside a fact; read by hand.
* not modelled (unsupported): čl. 252 st. 2, "prouzrokovana šteta koja prelazi 200.000 KM": the amount is one alternative beside a benefit received; read by hand.
* not modelled (unsupported): čl. 267 st. 2, "pribavljena imovinska korist koja prelazi 30.000 KM": the amount is one alternative beside a network or banned goods; read by hand.
* not modelled (unsupported): čl. 301 st. 2, "šteta koja prelazi 100.000 KM": the amount is one alternative beside the aim of defrauding an insurer; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKzBands

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- krivično djelo (član) (čl. 250 st. 1: "prilikom procjene imovine pravne osobe"). -/
inductive Kind where
  /-- u postupku privatizacije (čl. 248 st. 1) -/
  | privatizacija
  /-- prilikom procjene imovine pravne osobe (čl. 250 st. 1) -/
  | procjena
  /-- poslovne podatke burze (čl. 255 st. 1) -/
  | burza
  /-- lažnu kreditnu karticu (čl. 257 st. 1) -/
  | kartica
  /-- bavi bankarskom djelatnošću (čl. 269 st. 1) -/
  | banka
  /-- izbjegne plaćanje davanja propisanih poreznim zakonodavstvom (čl. 273 st. 1) -/
  | porez
  /-- lažnim prikazivanjem ili prikrivanjem činjenica (čl. 294 st. 1) -/
  | prijevara
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo (član) (čl. 250 st. 1: "prilikom procjene imovine pravne osobe") -/
  offence : Kind
  deriving DecidableEq, Repr

/-- offence = privatizacija -/
def a0 : Features := ⟨.privatizacija⟩
/-- offence = procjena -/
def a1 : Features := ⟨.procjena⟩
/-- offence = burza -/
def a2 : Features := ⟨.burza⟩
/-- offence = kartica -/
def a3 : Features := ⟨.kartica⟩
/-- offence = banka -/
def a4 : Features := ⟨.banka⟩
/-- offence = porez -/
def a5 : Features := ⟨.porez⟩
/-- offence = prijevara -/
def a6 : Features := ⟨.prijevara⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora do pet godina -/
  | y0to5
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  /-- kaznom zatvora od jedne do dvanaest godina -/
  | y1to12
  /-- kaznom zatvora od jedne do pet godina -/
  | y1to5
  /-- kaznom zatvora od jedne do osam godina -/
  | y1to8
  /-- kaznom zatvora od tri mjeseca do pet godina -/
  | m3to5
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  /-- kaznom zatvora do tri godine -/
  | y0to3
  /-- kaznom zatvora najmanje pet godina -/
  | y5
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- kaznom zatvora najmanje tri godine -/
  | y3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos koristi, štete ili obaveze", unit := "KM" }]

/-- čl. 248 st. 1, its own conditions: "Ko u postupku privatizacije, s ciljem da sebi ili drugoj osobi pribavi kakvu korist, drugom nanese kakvu štetu ili teže povrijedi prava drugog, smanji kupoprodajnu cijenu ili omogući kupnju znatno ispod cijene pravne osobe u privatizaciji, dajući netačne podatke ili skrivajući podatke o imovini, prihodima, teretima, rashodima i drugim pravima ili činjenicama od uticaja na utvrđivanje stvarne cijene, kaznit će se kaznom zatvora do pet godina." -/
def c248_1 : FRule Features Outcome :=
  ⟨"čl. 248 st. 1", [⟨fun f => decide (f.offence = .privatizacija), .always⟩], Outcome.y0to5⟩
def g248_1 : FRule Features Outcome := c248_1
/-- čl. 248 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 300.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do deset godina." -/
def c248_2 : FRule Features Outcome :=
  ⟨"čl. 248 st. 2", [⟨fun f => decide (f.offence = .privatizacija), (.atom (.cmp 0 .gt 300000 "KM"))⟩], Outcome.y1to10⟩
def g248_2 : FRule Features Outcome := c248_2
/-- čl. 248 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 800.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do dvanaest godina." -/
def c248_3 : FRule Features Outcome :=
  ⟨"čl. 248 st. 3", [⟨fun f => decide (f.offence = .privatizacija), (.atom (.cmp 0 .gt 800000 "KM"))⟩], Outcome.y1to12⟩
def g248_3 : FRule Features Outcome := c248_3
/-- čl. 250 st. 1, its own conditions: "Ovlašćeni procjenitelj koji prilikom procjene imovine pravne osobe zloupotrijebi svoju ovlast, pa time sebi ili drugom pribavi kakvu korist ili drugom nanese kakvu štetu, kaznit će se kaznom zatvora od jedne do pet godina." -/
def c250_1 : FRule Features Outcome :=
  ⟨"čl. 250 st. 1", [⟨fun f => decide (f.offence = .procjena), .always⟩], Outcome.y1to5⟩
def g250_1 : FRule Features Outcome := c250_1
/-- čl. 250 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do osam godina." -/
def c250_2 : FRule Features Outcome :=
  ⟨"čl. 250 st. 2", [⟨fun f => decide (f.offence = .procjena), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g250_2 : FRule Features Outcome := c250_2
/-- čl. 250 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do deset godina." -/
def c250_3 : FRule Features Outcome :=
  ⟨"čl. 250 st. 3", [⟨fun f => decide (f.offence = .procjena), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to10⟩
def g250_3 : FRule Features Outcome := c250_3
/-- čl. 255 st. 1, its own conditions: "Ko poslovne podatke burze koji nisu pristupačni svim sudionicima burze saopći nepozvanoj osobi, ili ko dođe do takvih podataka, pa njihovim korištenjem na burzi ostvari protupravnu imovinsku korist, kaznit će se kaznom zatvora od tri mjeseca do pet godina." -/
def c255_1 : FRule Features Outcome :=
  ⟨"čl. 255 st. 1", [⟨fun f => decide (f.offence = .burza), .always⟩], Outcome.m3to5⟩
def g255_1 : FRule Features Outcome := c255_1
/-- čl. 255 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do osam godina." -/
def c255_2 : FRule Features Outcome :=
  ⟨"čl. 255 st. 2", [⟨fun f => decide (f.offence = .burza), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g255_2 : FRule Features Outcome := c255_2
/-- čl. 255 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora od dvije do deset godina." -/
def c255_3 : FRule Features Outcome :=
  ⟨"čl. 255 st. 3", [⟨fun f => decide (f.offence = .burza), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g255_3 : FRule Features Outcome := c255_3
/-- čl. 257 st. 1, its own conditions: "Ko s ciljem da je upotrijebi kao pravu izradi lažnu kreditnu karticu ili drugu karticu bezgotovinskog plaćanja, ili ko preinači takvu pravu karticu, ili ko takvu lažnu karticu upotrijebi kao pravu, kaznit će se kaznom zatvora do tri godine." -/
def c257_1 : FRule Features Outcome :=
  ⟨"čl. 257 st. 1", [⟨fun f => decide (f.offence = .kartica), .always⟩], Outcome.y0to3⟩
def g257_1 : FRule Features Outcome := c257_1
/-- čl. 257 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinsku korist koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do osam godina." -/
def c257_3 : FRule Features Outcome :=
  ⟨"čl. 257 st. 3", [⟨fun f => decide (f.offence = .kartica), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g257_3 : FRule Features Outcome := c257_3
/-- čl. 257 st. 4, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinsku korist koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora od dvije do deset godina." -/
def c257_4 : FRule Features Outcome :=
  ⟨"čl. 257 st. 4", [⟨fun f => decide (f.offence = .kartica), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g257_4 : FRule Features Outcome := c257_4
/-- čl. 269 st. 1, its own conditions: "Ko se bez odobrenja ili protivno uvjetima pod kojima je odobrenje dano bavi bankarskom djelatnošću, kaznit će se kaznom zatvora od tri mjeseca do pet godina." -/
def c269_1 : FRule Features Outcome :=
  ⟨"čl. 269 st. 1", [⟨fun f => decide (f.offence = .banka), .always⟩], Outcome.m3to5⟩
def g269_1 : FRule Features Outcome := c269_1
/-- čl. 269 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do osam godina." -/
def c269_2 : FRule Features Outcome :=
  ⟨"čl. 269 st. 2", [⟨fun f => decide (f.offence = .banka), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g269_2 : FRule Features Outcome := c269_2
/-- čl. 269 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora od dvije do deset godina." -/
def c269_3 : FRule Features Outcome :=
  ⟨"čl. 269 st. 3", [⟨fun f => decide (f.offence = .banka), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g269_3 : FRule Features Outcome := c269_3
/-- čl. 269 st. 4, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 200.000 KM, učinitelj će se kazniti kaznom zatvora najmanje pet godina." -/
def c269_4 : FRule Features Outcome :=
  ⟨"čl. 269 st. 4", [⟨fun f => decide (f.offence = .banka), (.atom (.cmp 0 .gt 200000 "KM"))⟩], Outcome.y5⟩
def g269_4 : FRule Features Outcome := c269_4
/-- čl. 273 st. 1, its own conditions: "Ko za sebe ili drugog izbjegne plaćanje davanja propisanih poreznim zakonodavstvom u Federaciji ili doprinosa socijalnog osiguranja propisanih u Federaciji, ne dajući zahtjevane podatke ili dajući lažne podatke o svom stečenom oporezivom prihodu ili o drugim činjenicama koje su od uticaja na utvrđivanje iznosa takvih obaveza, a iznos obaveze čije se plaćanje izbjegava prelazi 10.000 KM, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c273_1 : FRule Features Outcome :=
  ⟨"čl. 273 st. 1", [⟨fun f => decide (f.offence = .porez), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.m6to5⟩
def g273_1 : FRule Features Outcome := c273_1
/-- čl. 273 st. 2, its own conditions: "Ko učini krivično djelo iz stava 1. ovog člana, a iznos obaveze čije se plaćanje izbjegava prelazi 50.000 KM, kaznit će se kaznom zatvora od jedne do deset godina." -/
def c273_2 : FRule Features Outcome :=
  ⟨"čl. 273 st. 2", [⟨fun f => decide (f.offence = .porez), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to10⟩
def g273_2 : FRule Features Outcome := c273_2
/-- čl. 273 st. 3, its own conditions: "Ko učini krivično djelo iz stava 1. ovog člana, a iznos obaveze čije se plaćanje izbjegava prelazi 200.000 KM, kaznit će se kaznom zatvora najmanje tri godine." -/
def c273_3 : FRule Features Outcome :=
  ⟨"čl. 273 st. 3", [⟨fun f => decide (f.offence = .porez), (.atom (.cmp 0 .gt 200000 "KM"))⟩], Outcome.y3⟩
def g273_3 : FRule Features Outcome := c273_3
/-- čl. 294 st. 1, its own conditions: "Ko s ciljem da sebi ili drugom pribavi protupravnu imovinsku korist dovede koga lažnim prikazivanjem ili prikrivanjem činjenica u zabludu ili ga održava u zabludi i time ga navede da na štetu svoje ili tuđe imovine što učini ili ne učini, kaznit će se kaznom zatvora do tri godine." -/
def c294_1 : FRule Features Outcome :=
  ⟨"čl. 294 st. 1", [⟨fun f => decide (f.offence = .prijevara), .always⟩], Outcome.y0to3⟩
def g294_1 : FRule Features Outcome := c294_1
/-- čl. 294 st. 2, its own conditions: "Ako šteta prelazi 30.000 KM, a učinitelj je postupao s ciljem pribavljanja imovinske koristi takve vrijednosti, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c294_2 : FRule Features Outcome :=
  ⟨"čl. 294 st. 2", [⟨fun f => decide (f.offence = .prijevara), (.atom (.cmp 0 .gt 30000 "KM"))⟩], Outcome.m6to5⟩
def g294_2 : FRule Features Outcome := c294_2

def rules : List (FRule Features Outcome) :=
  [g248_1, g248_2, g248_3, g250_1, g250_2, g250_3, g255_1, g255_2, g255_3, g257_1, g257_3, g257_4, g269_1, g269_2, g269_3, g269_4, g273_1, g273_2, g273_3, g294_1, g294_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([300001], "čl. 248 st. 1", "čl. 248 st. 2"),
      ([300001], "čl. 248 st. 2", "čl. 248 st. 1"),
      ([800001], "čl. 248 st. 1", "čl. 248 st. 2"),
      ([800001], "čl. 248 st. 1", "čl. 248 st. 3"),
      ([800001], "čl. 248 st. 2", "čl. 248 st. 1"),
      ([800001], "čl. 248 st. 2", "čl. 248 st. 3"),
      ([800001], "čl. 248 st. 3", "čl. 248 st. 1"),
      ([800001], "čl. 248 st. 3", "čl. 248 st. 2")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([10001], "čl. 250 st. 1", "čl. 250 st. 2"),
      ([10001], "čl. 250 st. 2", "čl. 250 st. 1"),
      ([50001], "čl. 250 st. 1", "čl. 250 st. 2"),
      ([50001], "čl. 250 st. 1", "čl. 250 st. 3"),
      ([50001], "čl. 250 st. 2", "čl. 250 st. 1"),
      ([50001], "čl. 250 st. 2", "čl. 250 st. 3"),
      ([50001], "čl. 250 st. 3", "čl. 250 st. 1"),
      ([50001], "čl. 250 st. 3", "čl. 250 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 255 st. 1", "čl. 255 st. 2"),
      ([10001], "čl. 255 st. 2", "čl. 255 st. 1"),
      ([50001], "čl. 255 st. 1", "čl. 255 st. 2"),
      ([50001], "čl. 255 st. 1", "čl. 255 st. 3"),
      ([50001], "čl. 255 st. 2", "čl. 255 st. 1"),
      ([50001], "čl. 255 st. 2", "čl. 255 st. 3"),
      ([50001], "čl. 255 st. 3", "čl. 255 st. 1"),
      ([50001], "čl. 255 st. 3", "čl. 255 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 257 st. 1", "čl. 257 st. 3"),
      ([10001], "čl. 257 st. 3", "čl. 257 st. 1"),
      ([50001], "čl. 257 st. 1", "čl. 257 st. 3"),
      ([50001], "čl. 257 st. 1", "čl. 257 st. 4"),
      ([50001], "čl. 257 st. 3", "čl. 257 st. 1"),
      ([50001], "čl. 257 st. 3", "čl. 257 st. 4"),
      ([50001], "čl. 257 st. 4", "čl. 257 st. 1"),
      ([50001], "čl. 257 st. 4", "čl. 257 st. 3")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([10001], "čl. 269 st. 1", "čl. 269 st. 2"),
      ([10001], "čl. 269 st. 2", "čl. 269 st. 1"),
      ([50001], "čl. 269 st. 1", "čl. 269 st. 2"),
      ([50001], "čl. 269 st. 1", "čl. 269 st. 3"),
      ([50001], "čl. 269 st. 2", "čl. 269 st. 1"),
      ([50001], "čl. 269 st. 2", "čl. 269 st. 3"),
      ([50001], "čl. 269 st. 3", "čl. 269 st. 1"),
      ([50001], "čl. 269 st. 3", "čl. 269 st. 2"),
      ([200001], "čl. 269 st. 1", "čl. 269 st. 2"),
      ([200001], "čl. 269 st. 1", "čl. 269 st. 3"),
      ([200001], "čl. 269 st. 1", "čl. 269 st. 4"),
      ([200001], "čl. 269 st. 2", "čl. 269 st. 1"),
      ([200001], "čl. 269 st. 2", "čl. 269 st. 3"),
      ([200001], "čl. 269 st. 2", "čl. 269 st. 4"),
      ([200001], "čl. 269 st. 3", "čl. 269 st. 1"),
      ([200001], "čl. 269 st. 3", "čl. 269 st. 2"),
      ([200001], "čl. 269 st. 3", "čl. 269 st. 4"),
      ([200001], "čl. 269 st. 4", "čl. 269 st. 1"),
      ([200001], "čl. 269 st. 4", "čl. 269 st. 2"),
      ([200001], "čl. 269 st. 4", "čl. 269 st. 3")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([50001], "čl. 273 st. 1", "čl. 273 st. 2"),
      ([50001], "čl. 273 st. 2", "čl. 273 st. 1"),
      ([200001], "čl. 273 st. 1", "čl. 273 st. 2"),
      ([200001], "čl. 273 st. 1", "čl. 273 st. 3"),
      ([200001], "čl. 273 st. 2", "čl. 273 st. 1"),
      ([200001], "čl. 273 st. 2", "čl. 273 st. 3"),
      ([200001], "čl. 273 st. 3", "čl. 273 st. 1"),
      ([200001], "čl. 273 st. 3", "čl. 273 st. 2")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([30001], "čl. 294 st. 1", "čl. 294 st. 2"),
      ([30001], "čl. 294 st. 2", "čl. 294 st. 1")] := by decide

theorem text_reach_c248_1 : Text.g248_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g248_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c248_2 : Text.g248_2.Holds a0 (Logic.vecFun [300001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g248_2.cond a0) = .found [[300001]] by decide)
    (List.Mem.head _)

theorem text_reach_c248_3 : Text.g248_3.Holds a0 (Logic.vecFun [800001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g248_3.cond a0) = .found [[800001]] by decide)
    (List.Mem.head _)

theorem text_reach_c250_1 : Text.g250_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g250_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c250_2 : Text.g250_2.Holds a1 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g250_2.cond a1) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c250_3 : Text.g250_3.Holds a1 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g250_3.cond a1) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c255_1 : Text.g255_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g255_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c255_2 : Text.g255_2.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g255_2.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c255_3 : Text.g255_3.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g255_3.cond a2) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c257_1 : Text.g257_1.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g257_1.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c257_3 : Text.g257_3.Holds a3 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g257_3.cond a3) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c257_4 : Text.g257_4.Holds a3 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g257_4.cond a3) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c269_1 : Text.g269_1.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g269_1.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c269_2 : Text.g269_2.Holds a4 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g269_2.cond a4) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c269_3 : Text.g269_3.Holds a4 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g269_3.cond a4) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c269_4 : Text.g269_4.Holds a4 (Logic.vecFun [200001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g269_4.cond a4) = .found [[200001]] by decide)
    (List.Mem.head _)

theorem text_reach_c273_1 : Text.g273_1.Holds a5 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g273_1.cond a5) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c273_2 : Text.g273_2.Holds a5 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g273_2.cond a5) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c273_3 : Text.g273_3.Holds a5 (Logic.vecFun [200001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g273_3.cond a5) = .found [[200001]] by decide)
    (List.Mem.head _)

theorem text_reach_c294_1 : Text.g294_1.Holds a6 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g294_1.cond a6) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c294_2 : Text.g294_2.Holds a6 (Logic.vecFun [30001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g294_2.cond a6) = .found [[30001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One offence of these articles, by the amount its paragraphs name. -/
structure Offence where
  /-- krivično djelo (član) -/
  offence : Kind
  /-- iznos koristi, štete ili obaveze, in KM -/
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

/-- čl. 248 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c248_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 248 st. 1") Text.c248_1 []

/-- čl. 248 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c248_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 248 st. 2") Text.c248_2 []

/-- čl. 248 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c248_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 248 st. 3") Text.c248_3 []

/-- čl. 250 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c250_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 250 st. 1") Text.c250_1 []

/-- čl. 250 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c250_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 250 st. 2") Text.c250_2 []

/-- čl. 250 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c250_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 250 st. 3") Text.c250_3 []

/-- čl. 255 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c255_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 255 st. 1") Text.c255_1 []

/-- čl. 255 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c255_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 255 st. 2") Text.c255_2 []

/-- čl. 255 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c255_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 255 st. 3") Text.c255_3 []

/-- čl. 257 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c257_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 257 st. 1") Text.c257_1 []

/-- čl. 257 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c257_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 257 st. 3") Text.c257_3 []

/-- čl. 257 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c257_4 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 257 st. 4") Text.c257_4 []

/-- čl. 269 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c269_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 269 st. 1") Text.c269_1 []

/-- čl. 269 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c269_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 269 st. 2") Text.c269_2 []

/-- čl. 269 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c269_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 269 st. 3") Text.c269_3 []

/-- čl. 269 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c269_4 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 269 st. 4") Text.c269_4 []

/-- čl. 273 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c273_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 273 st. 1") Text.c273_1 []

/-- čl. 273 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c273_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 273 st. 2") Text.c273_2 []

/-- čl. 273 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c273_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 273 st. 3") Text.c273_3 []

/-- čl. 294 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c294_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 294 st. 1") Text.c294_1 []

/-- čl. 294 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c294_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 294 st. 2") Text.c294_2 []

theorem collide_c248_1_c248_2 : Collide n_c248_1 n_c248_2 ⟨.privatizacija, 300001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 248 st. 2 is strictly narrower than čl. 248 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c248_1_c248_2 : Settled n_c248_2 n_c248_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.privatizacija, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c248_1_c248_2 : ¬ GenuineConflict n_c248_1 n_c248_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c248_1_c248_2)

theorem collide_c248_1_c248_3 : Collide n_c248_1 n_c248_3 ⟨.privatizacija, 800001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 248 st. 3 is strictly narrower than čl. 248 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c248_1_c248_3 : Settled n_c248_3 n_c248_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.privatizacija, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c248_1_c248_3 : ¬ GenuineConflict n_c248_1 n_c248_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c248_1_c248_3)

theorem collide_c248_2_c248_3 : Collide n_c248_2 n_c248_3 ⟨.privatizacija, 800001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 248 st. 3 is strictly narrower than čl. 248 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c248_2_c248_3 : Settled n_c248_3 n_c248_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.privatizacija, 300001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c248_2_c248_3 : ¬ GenuineConflict n_c248_2 n_c248_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c248_2_c248_3)

theorem collide_c250_1_c250_2 : Collide n_c250_1 n_c250_2 ⟨.procjena, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 250 st. 2 is strictly narrower than čl. 250 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c250_1_c250_2 : Settled n_c250_2 n_c250_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.procjena, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c250_1_c250_2 : ¬ GenuineConflict n_c250_1 n_c250_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c250_1_c250_2)

theorem collide_c250_1_c250_3 : Collide n_c250_1 n_c250_3 ⟨.procjena, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 250 st. 3 is strictly narrower than čl. 250 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c250_1_c250_3 : Settled n_c250_3 n_c250_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.procjena, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c250_1_c250_3 : ¬ GenuineConflict n_c250_1 n_c250_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c250_1_c250_3)

theorem collide_c250_2_c250_3 : Collide n_c250_2 n_c250_3 ⟨.procjena, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 250 st. 3 is strictly narrower than čl. 250 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c250_2_c250_3 : Settled n_c250_3 n_c250_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.procjena, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c250_2_c250_3 : ¬ GenuineConflict n_c250_2 n_c250_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c250_2_c250_3)

theorem collide_c255_1_c255_2 : Collide n_c255_1 n_c255_2 ⟨.burza, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 255 st. 2 is strictly narrower than čl. 255 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c255_1_c255_2 : Settled n_c255_2 n_c255_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.burza, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c255_1_c255_2 : ¬ GenuineConflict n_c255_1 n_c255_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c255_1_c255_2)

theorem collide_c255_1_c255_3 : Collide n_c255_1 n_c255_3 ⟨.burza, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 255 st. 3 is strictly narrower than čl. 255 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c255_1_c255_3 : Settled n_c255_3 n_c255_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.burza, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c255_1_c255_3 : ¬ GenuineConflict n_c255_1 n_c255_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c255_1_c255_3)

theorem collide_c255_2_c255_3 : Collide n_c255_2 n_c255_3 ⟨.burza, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 255 st. 3 is strictly narrower than čl. 255 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c255_2_c255_3 : Settled n_c255_3 n_c255_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.burza, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c255_2_c255_3 : ¬ GenuineConflict n_c255_2 n_c255_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c255_2_c255_3)

theorem collide_c257_1_c257_3 : Collide n_c257_1 n_c257_3 ⟨.kartica, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 257 st. 3 is strictly narrower than čl. 257 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c257_1_c257_3 : Settled n_c257_3 n_c257_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kartica, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c257_1_c257_3 : ¬ GenuineConflict n_c257_1 n_c257_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c257_1_c257_3)

theorem collide_c257_1_c257_4 : Collide n_c257_1 n_c257_4 ⟨.kartica, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 257 st. 4 is strictly narrower than čl. 257 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c257_1_c257_4 : Settled n_c257_4 n_c257_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kartica, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c257_1_c257_4 : ¬ GenuineConflict n_c257_1 n_c257_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c257_1_c257_4)

theorem collide_c257_3_c257_4 : Collide n_c257_3 n_c257_4 ⟨.kartica, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 257 st. 4 is strictly narrower than čl. 257 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c257_3_c257_4 : Settled n_c257_4 n_c257_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kartica, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c257_3_c257_4 : ¬ GenuineConflict n_c257_3 n_c257_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c257_3_c257_4)

theorem collide_c269_1_c269_2 : Collide n_c269_1 n_c269_2 ⟨.banka, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 269 st. 2 is strictly narrower than čl. 269 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c269_1_c269_2 : Settled n_c269_2 n_c269_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c269_1_c269_2 : ¬ GenuineConflict n_c269_1 n_c269_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c269_1_c269_2)

theorem collide_c269_1_c269_3 : Collide n_c269_1 n_c269_3 ⟨.banka, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 269 st. 3 is strictly narrower than čl. 269 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c269_1_c269_3 : Settled n_c269_3 n_c269_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c269_1_c269_3 : ¬ GenuineConflict n_c269_1 n_c269_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c269_1_c269_3)

theorem collide_c269_2_c269_3 : Collide n_c269_2 n_c269_3 ⟨.banka, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 269 st. 3 is strictly narrower than čl. 269 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c269_2_c269_3 : Settled n_c269_3 n_c269_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c269_2_c269_3 : ¬ GenuineConflict n_c269_2 n_c269_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c269_2_c269_3)

theorem collide_c269_1_c269_4 : Collide n_c269_1 n_c269_4 ⟨.banka, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 269 st. 4 is strictly narrower than čl. 269 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c269_1_c269_4 : Settled n_c269_4 n_c269_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c269_1_c269_4 : ¬ GenuineConflict n_c269_1 n_c269_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c269_1_c269_4)

theorem collide_c269_2_c269_4 : Collide n_c269_2 n_c269_4 ⟨.banka, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 269 st. 4 is strictly narrower than čl. 269 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c269_2_c269_4 : Settled n_c269_4 n_c269_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c269_2_c269_4 : ¬ GenuineConflict n_c269_2 n_c269_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c269_2_c269_4)

theorem collide_c269_3_c269_4 : Collide n_c269_3 n_c269_4 ⟨.banka, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 269 st. 4 is strictly narrower than čl. 269 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c269_3_c269_4 : Settled n_c269_4 n_c269_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c269_3_c269_4 : ¬ GenuineConflict n_c269_3 n_c269_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c269_3_c269_4)

theorem collide_c273_1_c273_2 : Collide n_c273_1 n_c273_2 ⟨.porez, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 273 st. 2 is strictly narrower than čl. 273 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c273_1_c273_2 : Settled n_c273_2 n_c273_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.porez, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c273_1_c273_2 : ¬ GenuineConflict n_c273_1 n_c273_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c273_1_c273_2)

theorem collide_c273_1_c273_3 : Collide n_c273_1 n_c273_3 ⟨.porez, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 273 st. 3 is strictly narrower than čl. 273 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c273_1_c273_3 : Settled n_c273_3 n_c273_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.porez, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c273_1_c273_3 : ¬ GenuineConflict n_c273_1 n_c273_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c273_1_c273_3)

theorem collide_c273_2_c273_3 : Collide n_c273_2 n_c273_3 ⟨.porez, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 273 st. 3 is strictly narrower than čl. 273 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c273_2_c273_3 : Settled n_c273_3 n_c273_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.porez, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c273_2_c273_3 : ¬ GenuineConflict n_c273_2 n_c273_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c273_2_c273_3)

theorem collide_c294_1_c294_2 : Collide n_c294_1 n_c294_2 ⟨.prijevara, 30001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 294 st. 2 is strictly narrower than čl. 294 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c294_1_c294_2 : Settled n_c294_2 n_c294_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.prijevara, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c294_1_c294_2 : ¬ GenuineConflict n_c294_1 n_c294_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c294_1_c294_2)

end BihLaw.Discovery.FbihKzBands
