import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.MsrKlaseKirurska

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/msr-klase-kirurska.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o medicinskim sredstvima (4/10, 21/22) čl. 14 st. 2 tač. a–b, čl. 15 tač. a and čl. 16 st. 2 tač. a–b (Pravila 6–8): the class of a surgically invasive device by its duration, whether it is a surgical instrument for single or repeated use, and whether it is implanted in the teeth.

* act: Pravilnik o medicinskim sredstvima, Službeni glasnik BiH 4/10, 21/22; jurisdiction `state`, rank `bylaw`;
  version: 4/10 with 21/22 applied (čl. 5 st. 4 inserted and čl. 8 replaced by 21/22); not an official consolidated text.
* situation: A surgically invasive medical device (Rules 6–8, čl. 14–16), by four facts: the duration class of its use (čl. 4 st. 3); whether it is a surgical instrument (čl. 14 st. 1 tač. b, st. 2); whether it is meant for single use (čl. 14 st. 2 tač. b; for repeated use, tač. a); whether it is meant to be implanted in the teeth (čl. 16 st. 2 tač. a). Independent here; which combinations occur is read by hand. The items of these rules that sort devices by purpose (energy as ionising radiation, bioactive or resorbable devices, drug delivery, chemical change in the body, contact with the heart, the central circulation or the central nervous system) are outside.
* measures: .
* feature `trajanje` (`prolazno` (prolazna), `kratkotrajno` (kratkotrajna), `dugotrajno` (dugotrajna)): dužina trajanja primjene u ili na ljudskom organizmu (čl. 4 st. 3) (čl. 4 st. 3: "Medicinska se sredstva prema dužini trajanja primjene u ili na ljudskom organizmu razvrstavaju na").
* feature `instrument` (yes/no): sredstvo je kirurški instrument (čl. 14 st. 2) (čl. 14 st. 2: "Svi kirurški instrumenti se razvrstavaju u").
* feature `jednokratno` (yes/no): sredstvo je namijenjeno za jednokratnu upotrebu (čl. 14 st. 2 tač. b) (čl. 14 st. 2 tač. b: "Kirurški instrumenti namijenjeni za jednokratnu upotrebu").
* feature `zubi` (yes/no): sredstvo je namijenjeno za ugradnju u zube (čl. 16 st. 2 tač. a) (čl. 16 st. 2 tač. a: "Ako su namijenjena za ugradnju u zube").
* the search runs once per feature assignment (24, `assignments`), each a threshold grid.
* no gap search: a part of the classification rules; a device none of these rules covers is classified by the items outside or by other rules, so a gap on this grid is not a gap of the act.
* reading: The outcome is the class of risk of čl. 4 st. 1 ('Medicinska se sredstva prema stupnju rizika za korisnika klasificiraju na: a) Klasu I … d) Klasu III'), read as exclusive values (Outcomes.exact): a device is in one class, which decides the documents of its entry in the register (čl. 59–68); the manufacturer classifies it (čl. 8 st. 8: 'Proizvođač uzima u obzir sva pravila razvrstavanja').
* reading: čl. 8 st. 7 (21/22) is an express priority rule the grid does not take, because it orders outcomes, not conditions: 'U slučaju da za isto medicinsko sredstva vrijedi više pravila s obzirom na namjenu i način djelovanja koje navodi proizvođač primjenjuju se najstroža pravila koja imaju za posljedicu razvrstavanje u višu klasu' (and st. 4 for a device not meant for one part of the body). The classes rise from I to III (čl. 4 st. 1, by degree of risk). Every raw collision is reread against it: the grid's verdict ('genuine' for crossing conditions, 'settled' for a strictly narrower one) is the verdict without čl. 8 st. 7. Read here: 'više pravila' are the act's numbered rules ('PRAVILO 1' … 'PRAVILO 18', the headings of čl. 9–26), so st. 7 orders a collision between two rules and the items of one rule are read together first (their own 'osim', 'u svim drugim slučajevima' and the narrower item); the wider reading, that every item is a rule for st. 7, is weighed for each collision within one rule.
* reading: The duration classes of čl. 4 st. 3 are one feature with three exclusive values, as the rules use them (a transient device is not counted as short-term): 'do 30 dana' has no lower bound, so read literally every transient use is also short-term (MH-644, threshold_grid); on that reading the collisions between a rule for transient use and one for short-term use would be added, and čl. 8 st. 7 would decide those between two rules.
* reading: čl. 14 (Pravilo 6) sorts surgical instruments without a duration in its paragraphs; only its heading ('Kirurška invazivna sredstva za prolaznu-privremenu upotrebu') limits it to transient use, and no citation of the tool reaches a heading. The rule is encoded by its paragraphs' words, so its collisions with Rules 7 and 8 for instruments used short-term or long-term are reread against the heading.
* reading: čl. 15 tač. a ('Svi hiruški invazivni proizvodi koji su namjenjeni za kratkotrajnu uporabu …, osim dalje nabrojanih izuzetaka') is the general rule of Rule 7; its exceptions are the items of tač. b and c, which sort by purpose and are outside, so on this grid tač. a has no exception (a device of tač. b or c is not on the grid).
* reading: čl. 16 st. 2 tač. b names every long-term surgically invasive implant; tač. a (implants in the teeth) is its narrower case.
* not modelled (unsupported): čl. 14 st. 2 tač. c, "medicinska sredstva namijenjena za dovođenje energije u obliku jonizirajućeg zračenja": the IIb and III items of Rules 6–8 (čl. 14 st. 2 tač. c–d, čl. 15 tač. b–c, čl. 16 st. 2 tač. c) sort devices by purposes and contacts named with examples (ionising energy, bioactive or resorbable devices, drug delivery, chemical change, the heart, the central circulation, the central nervous system), each worded differently in each rule; read by hand: within each rule they are exceptions to its general item (čl. 15 tač. a 'osim dalje nabrojanih izuzetaka') or narrower cases of it, and čl. 15 tač. c 1 ('spone, infuzione kanile, pomoćna sredstva za šivanje rana', III) names as an exception the very devices tač. a gives as its examples ('spojke, infuzijske kanile, proizvodi za šivanje rana', IIa): tač. a's own exception decides for III, which leaves its examples without effect, a drafting slip and not a conflict.
* not modelled (unsupported): čl. 14 st. 1, "U kirurška invazivna sredstva spadaju tri glavne grupe medicinskih sredstava": names the groups of surgically invasive devices (passages through the skin, instruments, catheters); no class.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.MsrKlaseKirurska

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- dužina trajanja primjene u ili na ljudskom organizmu (čl. 4 st. 3) (čl. 4 st. 3: "Medicinska se sredstva prema dužini trajanja primjene u ili na ljudskom organizmu razvrstavaju na"). -/
inductive Trajanje where
  /-- prolazna (čl. 4 st. 3 tač. a) -/
  | prolazno
  /-- kratkotrajna (čl. 4 st. 3 tač. b) -/
  | kratkotrajno
  /-- dugotrajna (čl. 4 st. 3 tač. c) -/
  | dugotrajno
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- dužina trajanja primjene u ili na ljudskom organizmu (čl. 4 st. 3) (čl. 4 st. 3: "Medicinska se sredstva prema dužini trajanja primjene u ili na ljudskom organizmu razvrstavaju na") -/
  trajanje : Trajanje
  /-- sredstvo je kirurški instrument (čl. 14 st. 2) (čl. 14 st. 2: "Svi kirurški instrumenti se razvrstavaju u") -/
  instrument : Bool
  /-- sredstvo je namijenjeno za jednokratnu upotrebu (čl. 14 st. 2 tač. b) (čl. 14 st. 2 tač. b: "Kirurški instrumenti namijenjeni za jednokratnu upotrebu") -/
  jednokratno : Bool
  /-- sredstvo je namijenjeno za ugradnju u zube (čl. 16 st. 2 tač. a) (čl. 16 st. 2 tač. a: "Ako su namijenjena za ugradnju u zube") -/
  zubi : Bool
  deriving DecidableEq, Repr

/-- trajanje = prolazno, instrument = false, jednokratno = false, zubi = false -/
def a0 : Features := ⟨.prolazno, false, false, false⟩
/-- trajanje = prolazno, instrument = false, jednokratno = false, zubi = true -/
def a1 : Features := ⟨.prolazno, false, false, true⟩
/-- trajanje = prolazno, instrument = false, jednokratno = true, zubi = false -/
def a2 : Features := ⟨.prolazno, false, true, false⟩
/-- trajanje = prolazno, instrument = false, jednokratno = true, zubi = true -/
def a3 : Features := ⟨.prolazno, false, true, true⟩
/-- trajanje = prolazno, instrument = true, jednokratno = false, zubi = false -/
def a4 : Features := ⟨.prolazno, true, false, false⟩
/-- trajanje = prolazno, instrument = true, jednokratno = false, zubi = true -/
def a5 : Features := ⟨.prolazno, true, false, true⟩
/-- trajanje = prolazno, instrument = true, jednokratno = true, zubi = false -/
def a6 : Features := ⟨.prolazno, true, true, false⟩
/-- trajanje = prolazno, instrument = true, jednokratno = true, zubi = true -/
def a7 : Features := ⟨.prolazno, true, true, true⟩
/-- trajanje = kratkotrajno, instrument = false, jednokratno = false, zubi = false -/
def a8 : Features := ⟨.kratkotrajno, false, false, false⟩
/-- trajanje = kratkotrajno, instrument = false, jednokratno = false, zubi = true -/
def a9 : Features := ⟨.kratkotrajno, false, false, true⟩
/-- trajanje = kratkotrajno, instrument = false, jednokratno = true, zubi = false -/
def a10 : Features := ⟨.kratkotrajno, false, true, false⟩
/-- trajanje = kratkotrajno, instrument = false, jednokratno = true, zubi = true -/
def a11 : Features := ⟨.kratkotrajno, false, true, true⟩
/-- trajanje = kratkotrajno, instrument = true, jednokratno = false, zubi = false -/
def a12 : Features := ⟨.kratkotrajno, true, false, false⟩
/-- trajanje = kratkotrajno, instrument = true, jednokratno = false, zubi = true -/
def a13 : Features := ⟨.kratkotrajno, true, false, true⟩
/-- trajanje = kratkotrajno, instrument = true, jednokratno = true, zubi = false -/
def a14 : Features := ⟨.kratkotrajno, true, true, false⟩
/-- trajanje = kratkotrajno, instrument = true, jednokratno = true, zubi = true -/
def a15 : Features := ⟨.kratkotrajno, true, true, true⟩
/-- trajanje = dugotrajno, instrument = false, jednokratno = false, zubi = false -/
def a16 : Features := ⟨.dugotrajno, false, false, false⟩
/-- trajanje = dugotrajno, instrument = false, jednokratno = false, zubi = true -/
def a17 : Features := ⟨.dugotrajno, false, false, true⟩
/-- trajanje = dugotrajno, instrument = false, jednokratno = true, zubi = false -/
def a18 : Features := ⟨.dugotrajno, false, true, false⟩
/-- trajanje = dugotrajno, instrument = false, jednokratno = true, zubi = true -/
def a19 : Features := ⟨.dugotrajno, false, true, true⟩
/-- trajanje = dugotrajno, instrument = true, jednokratno = false, zubi = false -/
def a20 : Features := ⟨.dugotrajno, true, false, false⟩
/-- trajanje = dugotrajno, instrument = true, jednokratno = false, zubi = true -/
def a21 : Features := ⟨.dugotrajno, true, false, true⟩
/-- trajanje = dugotrajno, instrument = true, jednokratno = true, zubi = false -/
def a22 : Features := ⟨.dugotrajno, true, true, false⟩
/-- trajanje = dugotrajno, instrument = true, jednokratno = true, zubi = true -/
def a23 : Features := ⟨.dugotrajno, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the class of risk the device is classified in (čl. 4 st. 1: Klasa I, IIa, IIb, III). -/
inductive Outcome where
  /-- Klasu I -/
  | klasaI
  /-- Klasu IIa -/
  | klasaIIa
  /-- Klasu IIb -/
  | klasaIIb
  /-- Klasu III -/
  | klasaIII
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 14 st. 2 tač. a, its own conditions: "a) Klasu I: Kirurški instrumenti za višekratnu ili ponovnu upotrebu" -/
def c14_2_a : FRule Features Outcome :=
  ⟨"čl. 14 st. 2 tač. a", [⟨fun f => decide (f.instrument = true) && decide (f.jednokratno = false), .always⟩], Outcome.klasaI⟩
def g14_2_a : FRule Features Outcome := c14_2_a
/-- čl. 14 st. 2 tač. b, its own conditions: "b) Klasu IIa: Kirurški instrumenti namijenjeni za jednokratnu upotrebu" -/
def c14_2_b : FRule Features Outcome :=
  ⟨"čl. 14 st. 2 tač. b", [⟨fun f => decide (f.instrument = true) && decide (f.jednokratno = true), .always⟩], Outcome.klasaIIa⟩
def g14_2_b : FRule Features Outcome := c14_2_b
/-- čl. 15 tač. a, its own conditions: "a) Klasa IIa, Svi hiruški invazivni proizvodi koji su namjenjeni za kratkotrajnu uporabu-spojke, infuzijske kanile, proizvodi za šivanje rana, osim dalje nabrojanih izuzetaka." -/
def c15_a : FRule Features Outcome :=
  ⟨"čl. 15 tač. a", [⟨fun f => decide (f.trajanje = .kratkotrajno), .always⟩], Outcome.klasaIIa⟩
def g15_a : FRule Features Outcome := c15_a
/-- čl. 16 st. 2 tač. a, its own conditions: "a) Klasu IIa, Ako su namijenjena za ugradnju u zube" -/
def c16_2_a : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 tač. a", [⟨fun f => decide (f.trajanje = .dugotrajno) && decide (f.zubi = true), .always⟩], Outcome.klasaIIa⟩
def g16_2_a : FRule Features Outcome := c16_2_a
/-- čl. 16 st. 2 tač. b, its own conditions: "b) Klasu IIb, Kirurška invazivna medicinska sredstva za ugrađivanje i invazivni proizvodi u kiruršku koji se upotrebljavaju dugotrajno" -/
def c16_2_b : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 tač. b", [⟨fun f => decide (f.trajanje = .dugotrajno), .always⟩], Outcome.klasaIIb⟩
def g16_2_b : FRule Features Outcome := c16_2_b

def rules : List (FRule Features Outcome) :=
  [g14_2_a, g14_2_b, g15_a, g16_2_a, g16_2_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 14 st. 2 tač. a", "čl. 15 tač. a"),
      ([], "čl. 15 tač. a", "čl. 14 st. 2 tač. a")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 14 st. 2 tač. a", "čl. 15 tač. a"),
      ([], "čl. 15 tač. a", "čl. 14 st. 2 tač. a")] := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([], "čl. 16 st. 2 tač. a", "čl. 16 st. 2 tač. b"),
      ([], "čl. 16 st. 2 tač. b", "čl. 16 st. 2 tač. a")] := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([], "čl. 16 st. 2 tač. a", "čl. 16 st. 2 tač. b"),
      ([], "čl. 16 st. 2 tač. b", "čl. 16 st. 2 tač. a")] := by decide

/-- Text, a20: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) =
    .found [([], "čl. 14 st. 2 tač. a", "čl. 16 st. 2 tač. b"),
      ([], "čl. 16 st. 2 tač. b", "čl. 14 st. 2 tač. a")] := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([], "čl. 14 st. 2 tač. a", "čl. 16 st. 2 tač. a"),
      ([], "čl. 14 st. 2 tač. a", "čl. 16 st. 2 tač. b"),
      ([], "čl. 16 st. 2 tač. a", "čl. 14 st. 2 tač. a"),
      ([], "čl. 16 st. 2 tač. a", "čl. 16 st. 2 tač. b"),
      ([], "čl. 16 st. 2 tač. b", "čl. 14 st. 2 tač. a"),
      ([], "čl. 16 st. 2 tač. b", "čl. 16 st. 2 tač. a")] := by decide

/-- Text, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) =
    .found [([], "čl. 14 st. 2 tač. b", "čl. 16 st. 2 tač. b"),
      ([], "čl. 16 st. 2 tač. b", "čl. 14 st. 2 tač. b")] := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([], "čl. 14 st. 2 tač. b", "čl. 16 st. 2 tač. b"),
      ([], "čl. 16 st. 2 tač. a", "čl. 16 st. 2 tač. b"),
      ([], "čl. 16 st. 2 tač. b", "čl. 14 st. 2 tač. b"),
      ([], "čl. 16 st. 2 tač. b", "čl. 16 st. 2 tač. a")] := by decide

theorem text_reach_c14_2_a : Text.g14_2_a.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_2_a.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_2_b : Text.g14_2_b.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_2_b.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c15_a : Text.g15_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g15_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_a : Text.g16_2_a.Holds a17 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_a.cond a17) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_b : Text.g16_2_b.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_b.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A surgically invasive medical device (Rules 6–8, čl. 14–16), by four facts: the duration class of its use (čl. 4 st. 3); whether it is a surgical instrument (čl. 14 st. 1 tač. b, st. 2); whether it is meant for single use (čl. 14 st. 2 tač. b; for repeated use, tač. a); whether it is meant to be implanted in the teeth (čl. 16 st. 2 tač. a). Independent here; which combinations occur is read by hand. The items of these rules that sort devices by purpose (energy as ionising radiation, bioactive or resorbable devices, drug delivery, chemical change in the body, contact with the heart, the central circulation or the central nervous system) are outside. -/
structure Device where
  /-- dužina trajanja primjene u ili na ljudskom organizmu (čl. 4 st. 3) -/
  trajanje : Trajanje
  /-- sredstvo je kirurški instrument (čl. 14 st. 2) -/
  instrument : Bool
  /-- sredstvo je namijenjeno za jednokratnu upotrebu (čl. 14 st. 2 tač. b) -/
  jednokratno : Bool
  /-- sredstvo je namijenjeno za ugradnju u zube (čl. 16 st. 2 tač. a) -/
  zubi : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Device`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Device where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.prolazno, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Device`. -/
def feat (s : Device) : Features := ⟨s.trajanje, s.instrument, s.jednokratno, s.zubi⟩

/-- čl. 14 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c14_2_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 2 tač. a") Text.c14_2_a []

/-- čl. 15 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c15_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 15 tač. a") Text.c15_a []

/-- čl. 16 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c16_2_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 2 tač. a") Text.c16_2_a []

/-- čl. 16 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c16_2_b : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 2 tač. b") Text.c16_2_b []

/-- čl. 14 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c14_2_b : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 2 tač. b") Text.c14_2_b []

theorem collide_c14_2_a_c15_a : Collide n_c14_2_a n_c15_a ⟨.kratkotrajno, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 st. 2 tač. a only, one under čl. 15 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c14_2_a_c15_a : GenuineConflictAt n_c14_2_a n_c15_a ⟨.kratkotrajno, true, false, false⟩ :=
  ⟨collide_c14_2_a_c15_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.prolazno, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.kratkotrajno, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c16_2_a_c16_2_b : Collide n_c16_2_a n_c16_2_b ⟨.dugotrajno, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 16 st. 2 tač. a is strictly narrower than čl. 16 st. 2 tač. b for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c16_2_a_c16_2_b : Settled n_c16_2_a n_c16_2_b :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.dugotrajno, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c16_2_a_c16_2_b : ¬ GenuineConflict n_c16_2_a n_c16_2_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c16_2_a_c16_2_b)

theorem collide_c14_2_a_c16_2_b : Collide n_c14_2_a n_c16_2_b ⟨.dugotrajno, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 st. 2 tač. a only, one under čl. 16 st. 2 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c14_2_a_c16_2_b : GenuineConflictAt n_c14_2_a n_c16_2_b ⟨.dugotrajno, true, false, false⟩ :=
  ⟨collide_c14_2_a_c16_2_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.prolazno, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.dugotrajno, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c14_2_a_c16_2_a : Collide n_c14_2_a n_c16_2_a ⟨.dugotrajno, true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 st. 2 tač. a only, one under čl. 16 st. 2 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c14_2_a_c16_2_a : GenuineConflictAt n_c14_2_a n_c16_2_a ⟨.dugotrajno, true, false, true⟩ :=
  ⟨collide_c14_2_a_c16_2_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.prolazno, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.dugotrajno, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c14_2_b_c16_2_b : Collide n_c14_2_b n_c16_2_b ⟨.dugotrajno, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 st. 2 tač. b only, one under čl. 16 st. 2 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c14_2_b_c16_2_b : GenuineConflictAt n_c14_2_b n_c16_2_b ⟨.dugotrajno, true, true, false⟩ :=
  ⟨collide_c14_2_b_c16_2_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.prolazno, true, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.dugotrajno, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.MsrKlaseKirurska
