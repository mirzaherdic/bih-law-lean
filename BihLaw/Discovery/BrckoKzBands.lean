import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoKzBands

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-kz-bands.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Krivični zakon čl. 242, 244, 249, 251, 263 and 267: penalty bands by the gain, damage or tax evaded.

* act: Krivični zakon Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; jurisdiction `brcko`, rank `law`;
  version: 19/20 (consolidated by the Assembly's Legislative Commission) with 3/24 and 14/24 applied here.
* situation: One offence of these articles, by the amount its paragraphs name.
* measures: iznos koristi, štete, vrijednosti ili obaveze (KM; čl. 244 st. 2: "imovinska korist ili prouzrokovana šteta koja prelazi 10.000 KM").
* feature `offence` (`privatizacija` (u postupku privatizacije), `procjena` (prilikom procjene imovine pravnog lica), `berza` (poslovne podatke berze), `kartica` (lažnu kreditnu karticu), `banka` (bavi bankarskom djelatnošću), `porez` (izbjegne plaćanje davanja)): krivično djelo (član) (čl. 242 st. 1: "u postupku privatizacije").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences, each article only with itself; acts below the first amount fall under the basic paragraph or under no offence of the article..
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* not modelled (unsupported): čl. 251 st. 2, "pribavljena imovinska korist": any gain, no amount; read by hand: wider than st. 3 and 4.
* not modelled (unsupported): čl. 242 st. 4, "Službeno ili odgovorno lice": another perpetrator, no amount; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoKzBands

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- krivično djelo (član) (čl. 242 st. 1: "u postupku privatizacije"). -/
inductive Kind where
  /-- u postupku privatizacije (čl. 242 st. 1) -/
  | privatizacija
  /-- prilikom procjene imovine pravnog lica (čl. 244 st. 1) -/
  | procjena
  /-- poslovne podatke berze (čl. 249 st. 1) -/
  | berza
  /-- lažnu kreditnu karticu (čl. 251 st. 1) -/
  | kartica
  /-- bavi bankarskom djelatnošću (čl. 263 st. 1) -/
  | banka
  /-- izbjegne plaćanje davanja (čl. 267 st. 1) -/
  | porez
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo (član) (čl. 242 st. 1: "u postupku privatizacije") -/
  offence : Kind
  deriving DecidableEq, Repr

/-- offence = privatizacija -/
def a0 : Features := ⟨.privatizacija⟩
/-- offence = procjena -/
def a1 : Features := ⟨.procjena⟩
/-- offence = berza -/
def a2 : Features := ⟨.berza⟩
/-- offence = kartica -/
def a3 : Features := ⟨.kartica⟩
/-- offence = banka -/
def a4 : Features := ⟨.banka⟩
/-- offence = porez -/
def a5 : Features := ⟨.porez⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora do pet godina -/
  | upto5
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
  | upto3
  /-- kaznom zatvora najmanje pet godina -/
  | min5
  /-- kaznom zatvora najmanje tri godine -/
  | min3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos koristi, štete, vrijednosti ili obaveze", unit := "KM" }]

/-- čl. 242 st. 1, its own conditions: "Ko u postupku privatizacije, s ciljem da sebi ili drugom licu pribavi kakvu korist, drugome nanese kakvu štetu ili teže povrijedi prava drugoga, smanji kupoprodajnu cijenu ili omogući kupnju znatno ispod cijene pravnog lica u privatizaciji, dajući netačne podatke ili skrivajući podatke o imovini, prihodima, teretima, rashodima i drugim pravima ili činjenicama od uticaja na utvrđivanje stvarne cijene, kaznit će se kaznom zatvora do pet godina." -/
def c242_1 : FRule Features Outcome :=
  ⟨"čl. 242 st. 1", [⟨fun f => decide (f.offence = .privatizacija), .always⟩], Outcome.upto5⟩
def g242_1 : FRule Features Outcome := c242_1
/-- čl. 242 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 300.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina." -/
def c242_2 : FRule Features Outcome :=
  ⟨"čl. 242 st. 2", [⟨fun f => decide (f.offence = .privatizacija), (.atom (.cmp 0 .gt 300000 "KM"))⟩], Outcome.y1to10⟩
def g242_2 : FRule Features Outcome := c242_2
/-- čl. 242 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 800.000 KM, učinilac će se kazniti kaznom zatvora od jedne do dvanaest godina." -/
def c242_3 : FRule Features Outcome :=
  ⟨"čl. 242 st. 3", [⟨fun f => decide (f.offence = .privatizacija), (.atom (.cmp 0 .gt 800000 "KM"))⟩], Outcome.y1to12⟩
def g242_3 : FRule Features Outcome := c242_3
/-- čl. 244 st. 1, its own conditions: "Ovlašteni procjenitelj koji prilikom procjene imovine pravnog lica zloupotrijebi svoju ovlast, pa time sebi ili drugome pribavi kakvu korist ili drugome nanese kakvu štetu, kaznit će se kaznom zatvora od jedne do pet godina." -/
def c244_1 : FRule Features Outcome :=
  ⟨"čl. 244 st. 1", [⟨fun f => decide (f.offence = .procjena), .always⟩], Outcome.y1to5⟩
def g244_1 : FRule Features Outcome := c244_1
/-- čl. 244 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina." -/
def c244_2 : FRule Features Outcome :=
  ⟨"čl. 244 st. 2", [⟨fun f => decide (f.offence = .procjena), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g244_2 : FRule Features Outcome := c244_2
/-- čl. 244 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist ili prouzrokovana šteta koja prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina." -/
def c244_3 : FRule Features Outcome :=
  ⟨"čl. 244 st. 3", [⟨fun f => decide (f.offence = .procjena), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to10⟩
def g244_3 : FRule Features Outcome := c244_3
/-- čl. 249 st. 1, its own conditions: "Ko poslovne podatke berze koji nisu pristupačni svim učesnicima berze priopšti nepozvanom licu, ili ko dođe do takvih podataka, pa njihovim korištenjem na berzi ostvari protivpravnu imovinsku korist, kaznit će se kaznom zatvora od tri mjeseca do pet godina." -/
def c249_1 : FRule Features Outcome :=
  ⟨"čl. 249 st. 1", [⟨fun f => decide (f.offence = .berza), .always⟩], Outcome.m3to5⟩
def g249_1 : FRule Features Outcome := c249_1
/-- čl. 249 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina." -/
def c249_2 : FRule Features Outcome :=
  ⟨"čl. 249 st. 2", [⟨fun f => decide (f.offence = .berza), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g249_2 : FRule Features Outcome := c249_2
/-- čl. 249 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora od dvije do deset godina." -/
def c249_3 : FRule Features Outcome :=
  ⟨"čl. 249 st. 3", [⟨fun f => decide (f.offence = .berza), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g249_3 : FRule Features Outcome := c249_3
/-- čl. 251 st. 1, its own conditions: "Ko s ciljem da je upotrijebi kao pravu izradi lažnu kreditnu karticu ili drugu karticu bezgotovinskog plaćanja, ili ko preinači takvu pravu karticu, ili ko takvu lažnu karticu upotrijebi kao pravu, kaznit će se kaznom zatvora do tri godine." -/
def c251_1 : FRule Features Outcome :=
  ⟨"čl. 251 st. 1", [⟨fun f => decide (f.offence = .kartica), .always⟩], Outcome.upto3⟩
def g251_1 : FRule Features Outcome := c251_1
/-- čl. 251 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina." -/
def c251_3 : FRule Features Outcome :=
  ⟨"čl. 251 st. 3", [⟨fun f => decide (f.offence = .kartica), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g251_3 : FRule Features Outcome := c251_3
/-- čl. 251 st. 4, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora od dvije do deset godina." -/
def c251_4 : FRule Features Outcome :=
  ⟨"čl. 251 st. 4", [⟨fun f => decide (f.offence = .kartica), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g251_4 : FRule Features Outcome := c251_4
/-- čl. 263 st. 1, its own conditions: "Ko se bez odobrenja ili protivno uslovima pod kojima je odobrenje dato bavi bankarskom djelatnošću, kaznit će se kaznom zatvora od tri mjeseca do pet godina." -/
def c263_1 : FRule Features Outcome :=
  ⟨"čl. 263 st. 1", [⟨fun f => decide (f.offence = .banka), .always⟩], Outcome.m3to5⟩
def g263_1 : FRule Features Outcome := c263_1
/-- čl. 263 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina." -/
def c263_2 : FRule Features Outcome :=
  ⟨"čl. 263 st. 2", [⟨fun f => decide (f.offence = .banka), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g263_2 : FRule Features Outcome := c263_2
/-- čl. 263 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora od dvije do deset godina." -/
def c263_3 : FRule Features Outcome :=
  ⟨"čl. 263 st. 3", [⟨fun f => decide (f.offence = .banka), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g263_3 : FRule Features Outcome := c263_3
/-- čl. 263 st. 4, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 200.000 KM, učinilac će se kazniti kaznom zatvora najmanje pet godina." -/
def c263_4 : FRule Features Outcome :=
  ⟨"čl. 263 st. 4", [⟨fun f => decide (f.offence = .banka), (.atom (.cmp 0 .gt 200000 "KM"))⟩], Outcome.min5⟩
def g263_4 : FRule Features Outcome := c263_4
/-- čl. 267 st. 1, its own conditions: "Ko za sebe ili drugoga izbjegne plaćanje davanja propisanih poreznim zakonodavstvom u Brčko distriktu ili doprinosa socijalnog osiguranja propisanih u Brčko distriktu, ne dajući zahtijevane podatke ili dajući lažne podatke o svom stečenom oporezivom prihodu ili o drugim činjenicama koje su od uticaja na utvrđivanje iznosa takvih obaveza, a iznos obaveze čije se plaćanje izbjegava prelazi 10.000 KM, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine." -/
def c267_1 : FRule Features Outcome :=
  ⟨"čl. 267 st. 1", [⟨fun f => decide (f.offence = .porez), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.upto3⟩
def g267_1 : FRule Features Outcome := c267_1
/-- čl. 267 st. 2, its own conditions: "Ko učini krivično djelo iz stava 1 ovoga člana, a iznos obaveze čije se plaćanje izbjegava prelazi 50.000 KM, kaznit će se kaznom zatvora od jedne do deset godina." -/
def c267_2 : FRule Features Outcome :=
  ⟨"čl. 267 st. 2", [⟨fun f => decide (f.offence = .porez), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to10⟩
def g267_2 : FRule Features Outcome := c267_2
/-- čl. 267 st. 3, its own conditions: "Ko učini krivično djelo iz stava 1 ovoga člana, a iznos obaveze čije se plaćanje izbjegava prelazi 200.000 KM, kaznit će se kaznom zatvora najmanje tri godine." -/
def c267_3 : FRule Features Outcome :=
  ⟨"čl. 267 st. 3", [⟨fun f => decide (f.offence = .porez), (.atom (.cmp 0 .gt 200000 "KM"))⟩], Outcome.min3⟩
def g267_3 : FRule Features Outcome := c267_3

def rules : List (FRule Features Outcome) :=
  [g242_1, g242_2, g242_3, g244_1, g244_2, g244_3, g249_1, g249_2, g249_3, g251_1, g251_3, g251_4, g263_1, g263_2, g263_3, g263_4, g267_1, g267_2, g267_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([300001], "čl. 242 st. 1", "čl. 242 st. 2"),
      ([300001], "čl. 242 st. 2", "čl. 242 st. 1"),
      ([800001], "čl. 242 st. 1", "čl. 242 st. 2"),
      ([800001], "čl. 242 st. 1", "čl. 242 st. 3"),
      ([800001], "čl. 242 st. 2", "čl. 242 st. 1"),
      ([800001], "čl. 242 st. 2", "čl. 242 st. 3"),
      ([800001], "čl. 242 st. 3", "čl. 242 st. 1"),
      ([800001], "čl. 242 st. 3", "čl. 242 st. 2")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([10001], "čl. 244 st. 1", "čl. 244 st. 2"),
      ([10001], "čl. 244 st. 2", "čl. 244 st. 1"),
      ([50001], "čl. 244 st. 1", "čl. 244 st. 2"),
      ([50001], "čl. 244 st. 1", "čl. 244 st. 3"),
      ([50001], "čl. 244 st. 2", "čl. 244 st. 1"),
      ([50001], "čl. 244 st. 2", "čl. 244 st. 3"),
      ([50001], "čl. 244 st. 3", "čl. 244 st. 1"),
      ([50001], "čl. 244 st. 3", "čl. 244 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 249 st. 1", "čl. 249 st. 2"),
      ([10001], "čl. 249 st. 2", "čl. 249 st. 1"),
      ([50001], "čl. 249 st. 1", "čl. 249 st. 2"),
      ([50001], "čl. 249 st. 1", "čl. 249 st. 3"),
      ([50001], "čl. 249 st. 2", "čl. 249 st. 1"),
      ([50001], "čl. 249 st. 2", "čl. 249 st. 3"),
      ([50001], "čl. 249 st. 3", "čl. 249 st. 1"),
      ([50001], "čl. 249 st. 3", "čl. 249 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 251 st. 1", "čl. 251 st. 3"),
      ([10001], "čl. 251 st. 3", "čl. 251 st. 1"),
      ([50001], "čl. 251 st. 1", "čl. 251 st. 3"),
      ([50001], "čl. 251 st. 1", "čl. 251 st. 4"),
      ([50001], "čl. 251 st. 3", "čl. 251 st. 1"),
      ([50001], "čl. 251 st. 3", "čl. 251 st. 4"),
      ([50001], "čl. 251 st. 4", "čl. 251 st. 1"),
      ([50001], "čl. 251 st. 4", "čl. 251 st. 3")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([10001], "čl. 263 st. 1", "čl. 263 st. 2"),
      ([10001], "čl. 263 st. 2", "čl. 263 st. 1"),
      ([50001], "čl. 263 st. 1", "čl. 263 st. 2"),
      ([50001], "čl. 263 st. 1", "čl. 263 st. 3"),
      ([50001], "čl. 263 st. 2", "čl. 263 st. 1"),
      ([50001], "čl. 263 st. 2", "čl. 263 st. 3"),
      ([50001], "čl. 263 st. 3", "čl. 263 st. 1"),
      ([50001], "čl. 263 st. 3", "čl. 263 st. 2"),
      ([200001], "čl. 263 st. 1", "čl. 263 st. 2"),
      ([200001], "čl. 263 st. 1", "čl. 263 st. 3"),
      ([200001], "čl. 263 st. 1", "čl. 263 st. 4"),
      ([200001], "čl. 263 st. 2", "čl. 263 st. 1"),
      ([200001], "čl. 263 st. 2", "čl. 263 st. 3"),
      ([200001], "čl. 263 st. 2", "čl. 263 st. 4"),
      ([200001], "čl. 263 st. 3", "čl. 263 st. 1"),
      ([200001], "čl. 263 st. 3", "čl. 263 st. 2"),
      ([200001], "čl. 263 st. 3", "čl. 263 st. 4"),
      ([200001], "čl. 263 st. 4", "čl. 263 st. 1"),
      ([200001], "čl. 263 st. 4", "čl. 263 st. 2"),
      ([200001], "čl. 263 st. 4", "čl. 263 st. 3")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([50001], "čl. 267 st. 1", "čl. 267 st. 2"),
      ([50001], "čl. 267 st. 2", "čl. 267 st. 1"),
      ([200001], "čl. 267 st. 1", "čl. 267 st. 2"),
      ([200001], "čl. 267 st. 1", "čl. 267 st. 3"),
      ([200001], "čl. 267 st. 2", "čl. 267 st. 1"),
      ([200001], "čl. 267 st. 2", "čl. 267 st. 3"),
      ([200001], "čl. 267 st. 3", "čl. 267 st. 1"),
      ([200001], "čl. 267 st. 3", "čl. 267 st. 2")] := by decide

theorem text_reach_c242_1 : Text.g242_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g242_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c242_2 : Text.g242_2.Holds a0 (Logic.vecFun [300001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g242_2.cond a0) = .found [[300001]] by decide)
    (List.Mem.head _)

theorem text_reach_c242_3 : Text.g242_3.Holds a0 (Logic.vecFun [800001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g242_3.cond a0) = .found [[800001]] by decide)
    (List.Mem.head _)

theorem text_reach_c244_1 : Text.g244_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g244_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c244_2 : Text.g244_2.Holds a1 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g244_2.cond a1) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c244_3 : Text.g244_3.Holds a1 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g244_3.cond a1) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c249_1 : Text.g249_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g249_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c249_2 : Text.g249_2.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g249_2.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c249_3 : Text.g249_3.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g249_3.cond a2) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c251_1 : Text.g251_1.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g251_1.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c251_3 : Text.g251_3.Holds a3 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g251_3.cond a3) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c251_4 : Text.g251_4.Holds a3 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g251_4.cond a3) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c263_1 : Text.g263_1.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g263_1.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c263_2 : Text.g263_2.Holds a4 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g263_2.cond a4) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c263_3 : Text.g263_3.Holds a4 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g263_3.cond a4) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c263_4 : Text.g263_4.Holds a4 (Logic.vecFun [200001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g263_4.cond a4) = .found [[200001]] by decide)
    (List.Mem.head _)

theorem text_reach_c267_1 : Text.g267_1.Holds a5 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g267_1.cond a5) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c267_2 : Text.g267_2.Holds a5 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g267_2.cond a5) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c267_3 : Text.g267_3.Holds a5 (Logic.vecFun [200001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g267_3.cond a5) = .found [[200001]] by decide)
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

/-- čl. 242 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c242_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 242 st. 1") Text.c242_1 []

/-- čl. 242 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c242_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 242 st. 2") Text.c242_2 []

/-- čl. 242 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c242_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 242 st. 3") Text.c242_3 []

/-- čl. 244 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c244_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 244 st. 1") Text.c244_1 []

/-- čl. 244 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c244_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 244 st. 2") Text.c244_2 []

/-- čl. 244 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c244_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 244 st. 3") Text.c244_3 []

/-- čl. 249 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c249_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 249 st. 1") Text.c249_1 []

/-- čl. 249 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c249_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 249 st. 2") Text.c249_2 []

/-- čl. 249 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c249_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 249 st. 3") Text.c249_3 []

/-- čl. 251 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c251_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 251 st. 1") Text.c251_1 []

/-- čl. 251 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c251_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 251 st. 3") Text.c251_3 []

/-- čl. 251 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c251_4 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 251 st. 4") Text.c251_4 []

/-- čl. 263 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c263_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 263 st. 1") Text.c263_1 []

/-- čl. 263 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c263_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 263 st. 2") Text.c263_2 []

/-- čl. 263 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c263_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 263 st. 3") Text.c263_3 []

/-- čl. 263 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c263_4 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 263 st. 4") Text.c263_4 []

/-- čl. 267 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c267_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 267 st. 1") Text.c267_1 []

/-- čl. 267 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c267_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 267 st. 2") Text.c267_2 []

/-- čl. 267 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c267_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 267 st. 3") Text.c267_3 []

theorem collide_c242_1_c242_2 : Collide n_c242_1 n_c242_2 ⟨.privatizacija, 300001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 242 st. 2 is strictly narrower than čl. 242 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c242_1_c242_2 : Settled n_c242_2 n_c242_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.privatizacija, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c242_1_c242_2 : ¬ GenuineConflict n_c242_1 n_c242_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c242_1_c242_2)

theorem collide_c242_1_c242_3 : Collide n_c242_1 n_c242_3 ⟨.privatizacija, 800001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 242 st. 3 is strictly narrower than čl. 242 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c242_1_c242_3 : Settled n_c242_3 n_c242_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.privatizacija, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c242_1_c242_3 : ¬ GenuineConflict n_c242_1 n_c242_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c242_1_c242_3)

theorem collide_c242_2_c242_3 : Collide n_c242_2 n_c242_3 ⟨.privatizacija, 800001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 242 st. 3 is strictly narrower than čl. 242 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c242_2_c242_3 : Settled n_c242_3 n_c242_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.privatizacija, 300001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c242_2_c242_3 : ¬ GenuineConflict n_c242_2 n_c242_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c242_2_c242_3)

theorem collide_c244_1_c244_2 : Collide n_c244_1 n_c244_2 ⟨.procjena, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 244 st. 2 is strictly narrower than čl. 244 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c244_1_c244_2 : Settled n_c244_2 n_c244_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.procjena, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c244_1_c244_2 : ¬ GenuineConflict n_c244_1 n_c244_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c244_1_c244_2)

theorem collide_c244_1_c244_3 : Collide n_c244_1 n_c244_3 ⟨.procjena, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 244 st. 3 is strictly narrower than čl. 244 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c244_1_c244_3 : Settled n_c244_3 n_c244_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.procjena, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c244_1_c244_3 : ¬ GenuineConflict n_c244_1 n_c244_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c244_1_c244_3)

theorem collide_c244_2_c244_3 : Collide n_c244_2 n_c244_3 ⟨.procjena, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 244 st. 3 is strictly narrower than čl. 244 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c244_2_c244_3 : Settled n_c244_3 n_c244_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.procjena, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c244_2_c244_3 : ¬ GenuineConflict n_c244_2 n_c244_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c244_2_c244_3)

theorem collide_c249_1_c249_2 : Collide n_c249_1 n_c249_2 ⟨.berza, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 249 st. 2 is strictly narrower than čl. 249 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c249_1_c249_2 : Settled n_c249_2 n_c249_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.berza, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c249_1_c249_2 : ¬ GenuineConflict n_c249_1 n_c249_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c249_1_c249_2)

theorem collide_c249_1_c249_3 : Collide n_c249_1 n_c249_3 ⟨.berza, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 249 st. 3 is strictly narrower than čl. 249 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c249_1_c249_3 : Settled n_c249_3 n_c249_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.berza, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c249_1_c249_3 : ¬ GenuineConflict n_c249_1 n_c249_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c249_1_c249_3)

theorem collide_c249_2_c249_3 : Collide n_c249_2 n_c249_3 ⟨.berza, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 249 st. 3 is strictly narrower than čl. 249 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c249_2_c249_3 : Settled n_c249_3 n_c249_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.berza, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c249_2_c249_3 : ¬ GenuineConflict n_c249_2 n_c249_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c249_2_c249_3)

theorem collide_c251_1_c251_3 : Collide n_c251_1 n_c251_3 ⟨.kartica, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 251 st. 3 is strictly narrower than čl. 251 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c251_1_c251_3 : Settled n_c251_3 n_c251_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kartica, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c251_1_c251_3 : ¬ GenuineConflict n_c251_1 n_c251_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c251_1_c251_3)

theorem collide_c251_1_c251_4 : Collide n_c251_1 n_c251_4 ⟨.kartica, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 251 st. 4 is strictly narrower than čl. 251 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c251_1_c251_4 : Settled n_c251_4 n_c251_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kartica, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c251_1_c251_4 : ¬ GenuineConflict n_c251_1 n_c251_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c251_1_c251_4)

theorem collide_c251_3_c251_4 : Collide n_c251_3 n_c251_4 ⟨.kartica, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 251 st. 4 is strictly narrower than čl. 251 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c251_3_c251_4 : Settled n_c251_4 n_c251_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.kartica, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c251_3_c251_4 : ¬ GenuineConflict n_c251_3 n_c251_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c251_3_c251_4)

theorem collide_c263_1_c263_2 : Collide n_c263_1 n_c263_2 ⟨.banka, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 263 st. 2 is strictly narrower than čl. 263 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c263_1_c263_2 : Settled n_c263_2 n_c263_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c263_1_c263_2 : ¬ GenuineConflict n_c263_1 n_c263_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c263_1_c263_2)

theorem collide_c263_1_c263_3 : Collide n_c263_1 n_c263_3 ⟨.banka, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 263 st. 3 is strictly narrower than čl. 263 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c263_1_c263_3 : Settled n_c263_3 n_c263_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c263_1_c263_3 : ¬ GenuineConflict n_c263_1 n_c263_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c263_1_c263_3)

theorem collide_c263_2_c263_3 : Collide n_c263_2 n_c263_3 ⟨.banka, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 263 st. 3 is strictly narrower than čl. 263 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c263_2_c263_3 : Settled n_c263_3 n_c263_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c263_2_c263_3 : ¬ GenuineConflict n_c263_2 n_c263_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c263_2_c263_3)

theorem collide_c263_1_c263_4 : Collide n_c263_1 n_c263_4 ⟨.banka, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 263 st. 4 is strictly narrower than čl. 263 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c263_1_c263_4 : Settled n_c263_4 n_c263_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c263_1_c263_4 : ¬ GenuineConflict n_c263_1 n_c263_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c263_1_c263_4)

theorem collide_c263_2_c263_4 : Collide n_c263_2 n_c263_4 ⟨.banka, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 263 st. 4 is strictly narrower than čl. 263 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c263_2_c263_4 : Settled n_c263_4 n_c263_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c263_2_c263_4 : ¬ GenuineConflict n_c263_2 n_c263_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c263_2_c263_4)

theorem collide_c263_3_c263_4 : Collide n_c263_3 n_c263_4 ⟨.banka, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 263 st. 4 is strictly narrower than čl. 263 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c263_3_c263_4 : Settled n_c263_4 n_c263_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.banka, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c263_3_c263_4 : ¬ GenuineConflict n_c263_3 n_c263_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c263_3_c263_4)

theorem collide_c267_1_c267_2 : Collide n_c267_1 n_c267_2 ⟨.porez, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 267 st. 2 is strictly narrower than čl. 267 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c267_1_c267_2 : Settled n_c267_2 n_c267_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.porez, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c267_1_c267_2 : ¬ GenuineConflict n_c267_1 n_c267_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c267_1_c267_2)

theorem collide_c267_1_c267_3 : Collide n_c267_1 n_c267_3 ⟨.porez, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 267 st. 3 is strictly narrower than čl. 267 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c267_1_c267_3 : Settled n_c267_3 n_c267_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.porez, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c267_1_c267_3 : ¬ GenuineConflict n_c267_1 n_c267_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c267_1_c267_3)

theorem collide_c267_2_c267_3 : Collide n_c267_2 n_c267_3 ⟨.porez, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 267 st. 3 is strictly narrower than čl. 267 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c267_2_c267_3 : Settled n_c267_3 n_c267_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.porez, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c267_2_c267_3 : ¬ GenuineConflict n_c267_2 n_c267_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c267_2_c267_3)

end BihLaw.Discovery.BrckoKzBands
