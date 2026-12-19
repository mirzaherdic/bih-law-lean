import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.MsrKlaseNiTekucine

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/msr-klase-ni-tekucine.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o medicinskim sredstvima (4/10, 21/22) čl. 9–11 (Pravila 1–3): the class of a non-invasive device by its kind, by channelling or storing substances, by connection to an active device, and by changing or filtering blood.

* act: Pravilnik o medicinskim sredstvima, Službeni glasnik BiH 4/10, 21/22; jurisdiction `state`, rank `bylaw`;
  version: 4/10 with 21/22 applied (čl. 5 st. 4 inserted and čl. 8 replaced by 21/22); not an official consolidated text.
* situation: A non-invasive medical device that is not active, by five yes/no facts: whether one of the kinds of čl. 9 tač. 1–4 applies (Pravilo 1); whether it is used for channelling or storing substances, blood, organs, body fluids or tissues, liquids or gases for infusion (čl. 10 st. 1); whether it may be connected to an active device of class IIa or higher (čl. 10 st. 2); whether it is intended to change the biological or chemical composition of blood or other body fluids intended for parenteral use (čl. 11 st. 1); whether it is used for filtration, centrifugation or exchange of gases or heat (čl. 11 st. 2). Independent here; which combinations occur is read by hand.
* measures: .
* feature `pravilo1` (yes/no): na neinvazivno sredstvo odnosi se neko od pravila navedenih u čl. 9 tač. 1–4 (uzimanje tekućine iz tijela, imobilizacija, vanjska pomoć bolesniku, naočale i slično) (čl. 9: "ako se na njih odnosi bilo koje od dolje navedenih pravila").
* feature `usmjeravanje` (yes/no): sredstvo se koristi za usmjeravanje (provođenje) i čuvanje tvari, krvi, organa, tjelesnih tekućina ili tkiva, tekućina i plinova za infuziju (čl. 10 st. 1) (čl. 10 st. 1: "koriste za usmjeravanje (provođenje) i čuvanje tvari, krvi, organa, dijelova tijela, tjelesnih tekućina ili tkiva, tekućina i plinova za infuziju").
* feature `prikljucak` (yes/no): sredstvo se može priključiti na aktivno medicinsko sredstvo iz klase IIa ili više (čl. 10 st. 2) (čl. 10 st. 2: "Ako se medicinska sredstva mogu priključiti na aktivno medicinsko sredstvo iz klase IIa, ili više klase").
* feature `promjena` (yes/no): sredstvo je namijenjeno za promjenu biološkog ili kemijskog sastava krvi ili drugih tjelesnih tekućina namijenjenih za parenteralnu uporabu (čl. 11 st. 1) (čl. 11 st. 1: "namijenjena za promjenu biološkog ili kemijskog sastava krvi, drugih tjelesnih tekućina, koja su namijenjena za parenteralno uporabu").
* feature `filtracija` (yes/no): sredstvo se upotrebljava za filtraciju, centrifugiranje ili izmjenu plinova i topline (čl. 11 st. 2) (čl. 11 st. 2: "upotrebljavaju za filtraciju, centrifugiranje ili izmjenu plinova i topline").
* the search runs once per feature assignment (32, `assignments`), each a threshold grid.
* no gap search: a part of the classification rules; a device none of these rules covers is classified by the others (other schedules, the rules outside), so a gap on this grid is not a gap of the act.
* reading: The outcome is the class of risk of čl. 4 st. 1 ('Medicinska se sredstva prema stupnju rizika za korisnika klasificiraju na: a) Klasu I … d) Klasu III'), read as exclusive values (Outcomes.exact): a device is in one class, which decides the documents of its entry in the register (čl. 59–68); the manufacturer classifies it (čl. 8 st. 8: 'Proizvođač uzima u obzir sva pravila razvrstavanja').
* reading: čl. 8 st. 7 (21/22) is an express priority rule the grid does not take, because it orders outcomes, not conditions: 'U slučaju da za isto medicinsko sredstva vrijedi više pravila s obzirom na namjenu i način djelovanja koje navodi proizvođač primjenjuju se najstroža pravila koja imaju za posljedicu razvrstavanje u višu klasu' (and st. 4 for a device not meant for one part of the body). The classes rise from I to III (čl. 4 st. 1, by degree of risk). Every raw collision is reread against it: the grid's verdict ('genuine' for crossing conditions, 'settled' for a strictly narrower one) is the verdict without čl. 8 st. 7. Read here: 'više pravila' are the act's numbered rules ('PRAVILO 1' … 'PRAVILO 18', the headings of čl. 9–26), so st. 7 orders a collision between two rules and the items of one rule are read together first (their own 'osim', 'u svim drugim slučajevima' and the narrower item); the wider reading, that every item is a rule for st. 7, is weighed for each collision within one rule.
* reading: The situation type is the non-invasive device (the headings of Rules 1–4, čl. 9 'Neinvazivna medicinska sredstva', čl. 11 st. 1 and čl. 12 'Sva neinvazivna medicinska sredstva'), not active (Rules 9–12); the restriction applies to every rule alike.
* reading: čl. 9 (Pravilo 1) classifies non-invasive devices 'ako se na njih odnosi bilo koje od dolje navedenih pravila' in class I; the 'pravila' below are read as its items 1–4 (devices for taking fluid from the body, for immobilising parts of the body, for external patient support, and glasses, stethoscopes, drapes, gels, electrodes, image software), one fact here. Read as 'the rules below' (čl. 10–26), Pravilo 1 would give class I to every device another rule classifies, a collision with each of them that čl. 8 st. 7 decides for the other rule; Directive 93/42/EEC has 'unless one of the rules set out hereinafter applies' (MH-644 read the same words as a dead-rule lead and dropped them).
* reading: čl. 10 st. 3 ('U svim drugim slučajevima, medicinska sredstva iz prethodnog stava') is read as the channelling and storing devices of st. 1 that are not in the case of st. 2 (not connectable to an active device of class IIa or higher): st. 2 speaks of devices that 'mogu posredno biti invazivna' and names no kind of its own, and 'u svim drugim slučajevima' is the case st. 2 leaves. Read literally as the devices of st. 2 in other cases, st. 3 would name connectable devices that are not in the case of being connectable, and give no class.
* reading: čl. 11 st. 2 is encoded by its own words (filtration, centrifugation, exchange of gases and heat), not as a part of st. 1; its examples (filtration of blood parts, centrifuging blood for transfusion, warming and cooling blood in extracorporeal circulation) are means of changing blood, so a reading that makes st. 2 the narrower case of st. 1 (as Directive 93/42/EEC, Rule 3, has it: 'unless the treatment consists of filtration, centrifugation or exchanges of gas, heat') is weighed for its collision with st. 1.
* not modelled (unsupported): čl. 10 st. 2, "te se prema stupnju rizika za korisnika svrstavaju u višu klasu": the outcome is 'višu klasu', a class relative to another the paragraph does not name (higher than IIa of st. 1, or than the class of the active device?), not a value of the outcome type; its feature (prikljucak) is on the grid for st. 3's 'u svim drugim slučajevima'. Read by hand: for a connectable channelling device st. 1 gives IIa and st. 2 a higher class, so at least IIb under čl. 8 st. 4 and 7 if read as 'higher than IIa'.
* not modelled (unsupported): čl. 9 tač. 1, "medicinska sredstva za uzimanje tekućine iz tijela": the four kinds of čl. 9 tač. 1–4 are one feature (pravilo1); each is a kind named with examples, not a further condition the grid could test.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.MsrKlaseNiTekucine

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- na neinvazivno sredstvo odnosi se neko od pravila navedenih u čl. 9 tač. 1–4 (uzimanje tekućine iz tijela, imobilizacija, vanjska pomoć bolesniku, naočale i slično) (čl. 9: "ako se na njih odnosi bilo koje od dolje navedenih pravila") -/
  pravilo1 : Bool
  /-- sredstvo se koristi za usmjeravanje (provođenje) i čuvanje tvari, krvi, organa, tjelesnih tekućina ili tkiva, tekućina i plinova za infuziju (čl. 10 st. 1) (čl. 10 st. 1: "koriste za usmjeravanje (provođenje) i čuvanje tvari, krvi, organa, dijelova tijela, tjelesnih tekućina ili tkiva, tekućina i plinova za infuziju") -/
  usmjeravanje : Bool
  /-- sredstvo se može priključiti na aktivno medicinsko sredstvo iz klase IIa ili više (čl. 10 st. 2) (čl. 10 st. 2: "Ako se medicinska sredstva mogu priključiti na aktivno medicinsko sredstvo iz klase IIa, ili više klase") -/
  prikljucak : Bool
  /-- sredstvo je namijenjeno za promjenu biološkog ili kemijskog sastava krvi ili drugih tjelesnih tekućina namijenjenih za parenteralnu uporabu (čl. 11 st. 1) (čl. 11 st. 1: "namijenjena za promjenu biološkog ili kemijskog sastava krvi, drugih tjelesnih tekućina, koja su namijenjena za parenteralno uporabu") -/
  promjena : Bool
  /-- sredstvo se upotrebljava za filtraciju, centrifugiranje ili izmjenu plinova i topline (čl. 11 st. 2) (čl. 11 st. 2: "upotrebljavaju za filtraciju, centrifugiranje ili izmjenu plinova i topline") -/
  filtracija : Bool
  deriving DecidableEq, Repr

/-- pravilo1 = false, usmjeravanje = false, prikljucak = false, promjena = false, filtracija = false -/
def a0 : Features := ⟨false, false, false, false, false⟩
/-- pravilo1 = false, usmjeravanje = false, prikljucak = false, promjena = false, filtracija = true -/
def a1 : Features := ⟨false, false, false, false, true⟩
/-- pravilo1 = false, usmjeravanje = false, prikljucak = false, promjena = true, filtracija = false -/
def a2 : Features := ⟨false, false, false, true, false⟩
/-- pravilo1 = false, usmjeravanje = false, prikljucak = false, promjena = true, filtracija = true -/
def a3 : Features := ⟨false, false, false, true, true⟩
/-- pravilo1 = false, usmjeravanje = false, prikljucak = true, promjena = false, filtracija = false -/
def a4 : Features := ⟨false, false, true, false, false⟩
/-- pravilo1 = false, usmjeravanje = false, prikljucak = true, promjena = false, filtracija = true -/
def a5 : Features := ⟨false, false, true, false, true⟩
/-- pravilo1 = false, usmjeravanje = false, prikljucak = true, promjena = true, filtracija = false -/
def a6 : Features := ⟨false, false, true, true, false⟩
/-- pravilo1 = false, usmjeravanje = false, prikljucak = true, promjena = true, filtracija = true -/
def a7 : Features := ⟨false, false, true, true, true⟩
/-- pravilo1 = false, usmjeravanje = true, prikljucak = false, promjena = false, filtracija = false -/
def a8 : Features := ⟨false, true, false, false, false⟩
/-- pravilo1 = false, usmjeravanje = true, prikljucak = false, promjena = false, filtracija = true -/
def a9 : Features := ⟨false, true, false, false, true⟩
/-- pravilo1 = false, usmjeravanje = true, prikljucak = false, promjena = true, filtracija = false -/
def a10 : Features := ⟨false, true, false, true, false⟩
/-- pravilo1 = false, usmjeravanje = true, prikljucak = false, promjena = true, filtracija = true -/
def a11 : Features := ⟨false, true, false, true, true⟩
/-- pravilo1 = false, usmjeravanje = true, prikljucak = true, promjena = false, filtracija = false -/
def a12 : Features := ⟨false, true, true, false, false⟩
/-- pravilo1 = false, usmjeravanje = true, prikljucak = true, promjena = false, filtracija = true -/
def a13 : Features := ⟨false, true, true, false, true⟩
/-- pravilo1 = false, usmjeravanje = true, prikljucak = true, promjena = true, filtracija = false -/
def a14 : Features := ⟨false, true, true, true, false⟩
/-- pravilo1 = false, usmjeravanje = true, prikljucak = true, promjena = true, filtracija = true -/
def a15 : Features := ⟨false, true, true, true, true⟩
/-- pravilo1 = true, usmjeravanje = false, prikljucak = false, promjena = false, filtracija = false -/
def a16 : Features := ⟨true, false, false, false, false⟩
/-- pravilo1 = true, usmjeravanje = false, prikljucak = false, promjena = false, filtracija = true -/
def a17 : Features := ⟨true, false, false, false, true⟩
/-- pravilo1 = true, usmjeravanje = false, prikljucak = false, promjena = true, filtracija = false -/
def a18 : Features := ⟨true, false, false, true, false⟩
/-- pravilo1 = true, usmjeravanje = false, prikljucak = false, promjena = true, filtracija = true -/
def a19 : Features := ⟨true, false, false, true, true⟩
/-- pravilo1 = true, usmjeravanje = false, prikljucak = true, promjena = false, filtracija = false -/
def a20 : Features := ⟨true, false, true, false, false⟩
/-- pravilo1 = true, usmjeravanje = false, prikljucak = true, promjena = false, filtracija = true -/
def a21 : Features := ⟨true, false, true, false, true⟩
/-- pravilo1 = true, usmjeravanje = false, prikljucak = true, promjena = true, filtracija = false -/
def a22 : Features := ⟨true, false, true, true, false⟩
/-- pravilo1 = true, usmjeravanje = false, prikljucak = true, promjena = true, filtracija = true -/
def a23 : Features := ⟨true, false, true, true, true⟩
/-- pravilo1 = true, usmjeravanje = true, prikljucak = false, promjena = false, filtracija = false -/
def a24 : Features := ⟨true, true, false, false, false⟩
/-- pravilo1 = true, usmjeravanje = true, prikljucak = false, promjena = false, filtracija = true -/
def a25 : Features := ⟨true, true, false, false, true⟩
/-- pravilo1 = true, usmjeravanje = true, prikljucak = false, promjena = true, filtracija = false -/
def a26 : Features := ⟨true, true, false, true, false⟩
/-- pravilo1 = true, usmjeravanje = true, prikljucak = false, promjena = true, filtracija = true -/
def a27 : Features := ⟨true, true, false, true, true⟩
/-- pravilo1 = true, usmjeravanje = true, prikljucak = true, promjena = false, filtracija = false -/
def a28 : Features := ⟨true, true, true, false, false⟩
/-- pravilo1 = true, usmjeravanje = true, prikljucak = true, promjena = false, filtracija = true -/
def a29 : Features := ⟨true, true, true, false, true⟩
/-- pravilo1 = true, usmjeravanje = true, prikljucak = true, promjena = true, filtracija = false -/
def a30 : Features := ⟨true, true, true, true, false⟩
/-- pravilo1 = true, usmjeravanje = true, prikljucak = true, promjena = true, filtracija = true -/
def a31 : Features := ⟨true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31], fun f => by cases f with | mk x0 x1 x2 x3 x4 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> decide⟩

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

/-- čl. 9, its own conditions: "Neinvazivna medicinska sredstva, ako se na njih odnosi bilo koje od dolje navedenih pravila, razvrstavaju se u: Klasu I, kao što su:" -/
def c9 : FRule Features Outcome :=
  ⟨"čl. 9", [⟨fun f => decide (f.pravilo1 = true), .always⟩], Outcome.klasaI⟩
def g9 : FRule Features Outcome := c9
/-- čl. 10 st. 1, its own conditions: "Medicinska sredstva koja se koriste za usmjeravanje (provođenje) i čuvanje tvari, krvi, organa, dijelova tijela, tjelesnih tekućina ili tkiva, tekućina i plinova za infuziju, razvrstavaju se u: Klasu IIa, kao što su:" -/
def c10_1 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1", [⟨fun f => decide (f.usmjeravanje = true), .always⟩], Outcome.klasaIIa⟩
def g10_1 : FRule Features Outcome := c10_1
/-- čl. 10 st. 3, its own conditions: "U svim drugim slučajevima, medicinska sredstva iz prethodnog stava, svrstavaju se u Klasu I, kao što su:" -/
def c10_3 : FRule Features Outcome :=
  ⟨"čl. 10 st. 3", [⟨fun f => decide (f.usmjeravanje = true) && decide (f.prikljucak = false), .always⟩], Outcome.klasaI⟩
def g10_3 : FRule Features Outcome := c10_3
/-- čl. 11 st. 1, its own conditions: "Sva neinvazivna medicinska sredstva namijenjena za promjenu biološkog ili kemijskog sastava krvi, drugih tjelesnih tekućina, koja su namijenjena za parenteralno uporabu, a mogu biti posredno invazivna, svrstavaju se u: Klasu IIb, kao što su:" -/
def c11_1 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1", [⟨fun f => decide (f.promjena = true), .always⟩], Outcome.klasaIIb⟩
def g11_1 : FRule Features Outcome := c11_1
/-- čl. 11 st. 2, its own conditions: "Medicinska sredstva koja se upotrebljavaju za filtraciju, centrifugiranje ili izmjenu plinova i topline, svrstavaju se u: Klasu IIa, kao što su:" -/
def c11_2 : FRule Features Outcome :=
  ⟨"čl. 11 st. 2", [⟨fun f => decide (f.filtracija = true), .always⟩], Outcome.klasaIIa⟩
def g11_2 : FRule Features Outcome := c11_2

def rules : List (FRule Features Outcome) :=
  [g9, g10_1, g10_3, g11_1, g11_2]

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

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1")] := by decide

/-- Text, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) =
    .found [([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1"),
      ([], "čl. 10 st. 3", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 10 st. 3")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 1", "čl. 11 st. 1"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1"),
      ([], "čl. 10 st. 3", "čl. 11 st. 1"),
      ([], "čl. 11 st. 1", "čl. 10 st. 1"),
      ([], "čl. 11 st. 1", "čl. 10 st. 3")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 1", "čl. 11 st. 1"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1"),
      ([], "čl. 10 st. 3", "čl. 11 st. 1"),
      ([], "čl. 10 st. 3", "čl. 11 st. 2"),
      ([], "čl. 11 st. 1", "čl. 10 st. 1"),
      ([], "čl. 11 st. 1", "čl. 10 st. 3"),
      ([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 10 st. 3"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1")] := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 10 st. 1", "čl. 11 st. 1"),
      ([], "čl. 11 st. 1", "čl. 10 st. 1")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 10 st. 1", "čl. 11 st. 1"),
      ([], "čl. 11 st. 1", "čl. 10 st. 1"),
      ([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1")] := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([], "čl. 9", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 9")] := by decide

/-- Text, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) =
    .found [([], "čl. 9", "čl. 11 st. 1"),
      ([], "čl. 11 st. 1", "čl. 9")] := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([], "čl. 9", "čl. 11 st. 1"),
      ([], "čl. 9", "čl. 11 st. 2"),
      ([], "čl. 11 st. 1", "čl. 9"),
      ([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 9"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1")] := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([], "čl. 9", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 9")] := by decide

/-- Text, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) =
    .found [([], "čl. 9", "čl. 11 st. 1"),
      ([], "čl. 11 st. 1", "čl. 9")] := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([], "čl. 9", "čl. 11 st. 1"),
      ([], "čl. 9", "čl. 11 st. 2"),
      ([], "čl. 11 st. 1", "čl. 9"),
      ([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 9"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1")] := by decide

/-- Text, a24: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) =
    .found [([], "čl. 9", "čl. 10 st. 1"),
      ([], "čl. 10 st. 1", "čl. 9"),
      ([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 9", "čl. 10 st. 1"),
      ([], "čl. 9", "čl. 11 st. 2"),
      ([], "čl. 10 st. 1", "čl. 9"),
      ([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1"),
      ([], "čl. 10 st. 3", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 9"),
      ([], "čl. 11 st. 2", "čl. 10 st. 3")] := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([], "čl. 9", "čl. 10 st. 1"),
      ([], "čl. 9", "čl. 11 st. 1"),
      ([], "čl. 10 st. 1", "čl. 9"),
      ([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 1", "čl. 11 st. 1"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1"),
      ([], "čl. 10 st. 3", "čl. 11 st. 1"),
      ([], "čl. 11 st. 1", "čl. 9"),
      ([], "čl. 11 st. 1", "čl. 10 st. 1"),
      ([], "čl. 11 st. 1", "čl. 10 st. 3")] := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([], "čl. 9", "čl. 10 st. 1"),
      ([], "čl. 9", "čl. 11 st. 1"),
      ([], "čl. 9", "čl. 11 st. 2"),
      ([], "čl. 10 st. 1", "čl. 9"),
      ([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 1", "čl. 11 st. 1"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1"),
      ([], "čl. 10 st. 3", "čl. 11 st. 1"),
      ([], "čl. 10 st. 3", "čl. 11 st. 2"),
      ([], "čl. 11 st. 1", "čl. 9"),
      ([], "čl. 11 st. 1", "čl. 10 st. 1"),
      ([], "čl. 11 st. 1", "čl. 10 st. 3"),
      ([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 9"),
      ([], "čl. 11 st. 2", "čl. 10 st. 3"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1")] := by decide

/-- Text, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) =
    .found [([], "čl. 9", "čl. 10 st. 1"),
      ([], "čl. 10 st. 1", "čl. 9")] := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 9", "čl. 10 st. 1"),
      ([], "čl. 9", "čl. 11 st. 2"),
      ([], "čl. 10 st. 1", "čl. 9"),
      ([], "čl. 11 st. 2", "čl. 9")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([], "čl. 9", "čl. 10 st. 1"),
      ([], "čl. 9", "čl. 11 st. 1"),
      ([], "čl. 10 st. 1", "čl. 9"),
      ([], "čl. 10 st. 1", "čl. 11 st. 1"),
      ([], "čl. 11 st. 1", "čl. 9"),
      ([], "čl. 11 st. 1", "čl. 10 st. 1")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([], "čl. 9", "čl. 10 st. 1"),
      ([], "čl. 9", "čl. 11 st. 1"),
      ([], "čl. 9", "čl. 11 st. 2"),
      ([], "čl. 10 st. 1", "čl. 9"),
      ([], "čl. 10 st. 1", "čl. 11 st. 1"),
      ([], "čl. 11 st. 1", "čl. 9"),
      ([], "čl. 11 st. 1", "čl. 10 st. 1"),
      ([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 9"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1")] := by decide

theorem text_reach_c9 : Text.g9.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_1 : Text.g10_1.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_3 : Text.g10_3.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_3.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_1 : Text.g11_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_2 : Text.g11_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A non-invasive medical device that is not active, by five yes/no facts: whether one of the kinds of čl. 9 tač. 1–4 applies (Pravilo 1); whether it is used for channelling or storing substances, blood, organs, body fluids or tissues, liquids or gases for infusion (čl. 10 st. 1); whether it may be connected to an active device of class IIa or higher (čl. 10 st. 2); whether it is intended to change the biological or chemical composition of blood or other body fluids intended for parenteral use (čl. 11 st. 1); whether it is used for filtration, centrifugation or exchange of gases or heat (čl. 11 st. 2). Independent here; which combinations occur is read by hand. -/
structure Device where
  /-- na neinvazivno sredstvo odnosi se neko od pravila navedenih u čl. 9 tač. 1–4 (uzimanje tekućine iz tijela, imobilizacija, vanjska pomoć bolesniku, naočale i slično) -/
  pravilo1 : Bool
  /-- sredstvo se koristi za usmjeravanje (provođenje) i čuvanje tvari, krvi, organa, tjelesnih tekućina ili tkiva, tekućina i plinova za infuziju (čl. 10 st. 1) -/
  usmjeravanje : Bool
  /-- sredstvo se može priključiti na aktivno medicinsko sredstvo iz klase IIa ili više (čl. 10 st. 2) -/
  prikljucak : Bool
  /-- sredstvo je namijenjeno za promjenu biološkog ili kemijskog sastava krvi ili drugih tjelesnih tekućina namijenjenih za parenteralnu uporabu (čl. 11 st. 1) -/
  promjena : Bool
  /-- sredstvo se upotrebljava za filtraciju, centrifugiranje ili izmjenu plinova i topline (čl. 11 st. 2) -/
  filtracija : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Device`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Device where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Device`. -/
def feat (s : Device) : Features := ⟨s.pravilo1, s.usmjeravanje, s.prikljucak, s.promjena, s.filtracija⟩

/-- čl. 11 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c11_1 : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 1") Text.c11_1 []

/-- čl. 11 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c11_2 : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 2") Text.c11_2 []

/-- čl. 10 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c10_1 : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 1") Text.c10_1 []

/-- čl. 10 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c10_3 : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 3") Text.c10_3 []

/-- čl. 9, a duty with no exception written elsewhere. -/
abbrev n_c9 : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9") Text.c9 []

theorem collide_c11_1_c11_2 : Collide n_c11_1 n_c11_2 ⟨false, false, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 11 st. 1 only, one under čl. 11 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c11_1_c11_2 : GenuineConflictAt n_c11_1 n_c11_2 ⟨false, false, false, true, true⟩ :=
  ⟨collide_c11_1_c11_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c10_1_c10_3 : Collide n_c10_1 n_c10_3 ⟨false, true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 10 st. 3 is strictly narrower than čl. 10 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_1_c10_3 : Settled n_c10_3 n_c10_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_1_c10_3 : ¬ GenuineConflict n_c10_1 n_c10_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c10_1_c10_3)

theorem collide_c10_3_c11_2 : Collide n_c10_3 n_c11_2 ⟨false, true, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 10 st. 3 only, one under čl. 11 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c10_3_c11_2 : GenuineConflictAt n_c10_3 n_c11_2 ⟨false, true, false, false, true⟩ :=
  ⟨collide_c10_3_c11_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c10_1_c11_1 : Collide n_c10_1 n_c11_1 ⟨false, true, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 10 st. 1 only, one under čl. 11 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c10_1_c11_1 : GenuineConflictAt n_c10_1 n_c11_1 ⟨false, true, false, true, false⟩ :=
  ⟨collide_c10_1_c11_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c10_3_c11_1 : Collide n_c10_3 n_c11_1 ⟨false, true, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 10 st. 3 only, one under čl. 11 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c10_3_c11_1 : GenuineConflictAt n_c10_3 n_c11_1 ⟨false, true, false, true, false⟩ :=
  ⟨collide_c10_3_c11_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c9_c11_2 : Collide n_c9 n_c11_2 ⟨true, false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 only, one under čl. 11 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c9_c11_2 : GenuineConflictAt n_c9 n_c11_2 ⟨true, false, false, false, true⟩ :=
  ⟨collide_c9_c11_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c9_c11_1 : Collide n_c9 n_c11_1 ⟨true, false, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 only, one under čl. 11 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c9_c11_1 : GenuineConflictAt n_c9 n_c11_1 ⟨true, false, false, true, false⟩ :=
  ⟨collide_c9_c11_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c9_c10_1 : Collide n_c9 n_c10_1 ⟨true, true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 only, one under čl. 10 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c9_c10_1 : GenuineConflictAt n_c9 n_c10_1 ⟨true, true, false, false, false⟩ :=
  ⟨collide_c9_c10_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.MsrKlaseNiTekucine
