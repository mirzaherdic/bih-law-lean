import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.MsrKlaseNiRane

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/msr-klase-ni-rane.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o medicinskim sredstvima (4/10, 21/22) čl. 12 (Pravilo 4) with čl. 9 (Pravilo 1): the class of a non-invasive device in contact with damaged skin, by its use as a mechanical barrier, for wounds that heal only by secondary intention, and by containing a medicine or animal tissue.

* act: Pravilnik o medicinskim sredstvima, Službeni glasnik BiH 4/10, 21/22; jurisdiction `state`, rank `bylaw`;
  version: 4/10 with 21/22 applied (čl. 5 st. 4 inserted and čl. 8 replaced by 21/22); not an official consolidated text.
* situation: A non-invasive medical device that is not active, by five yes/no facts: whether one of the kinds of čl. 9 tač. 1–4 applies (Pravilo 1); whether it comes into contact with damaged skin (čl. 12, lead-in); whether it is used as a mechanical barrier, for compression or for absorbing exudate from wounds (čl. 12 tač. a); whether it is used for wounds with a breached skin layer that can heal only by secondary intention (čl. 12 tač. c); whether it contains medicines or non-living animal tissue (čl. 12 tač. d). Independent here; which combinations occur is read by hand. Contact with damaged skin is a fact of its own here, on the reading of BIH-0582 that 'neinvazivna' means 'not invasive'; on the literal reading of čl. 4 st. 2 tač. a (BIH-0582) no non-invasive device has it and Rule 4 never applies.
* measures: .
* feature `pravilo1` (yes/no): na neinvazivno sredstvo odnosi se neko od pravila navedenih u čl. 9 tač. 1–4 (uzimanje tekućine iz tijela, imobilizacija, vanjska pomoć bolesniku, naočale i slično) (čl. 9: "ako se na njih odnosi bilo koje od dolje navedenih pravila").
* feature `ostecenaKoza` (yes/no): sredstvo dolazi u kontakt s oštećenom kožom (čl. 12) (čl. 12: "Sva neinvazivna medicinska sredstva koja dolaze u kontakt s oštećenom kožom").
* feature `prepreka` (yes/no): sredstvo se upotrebljava kao mehanička prepreka za kompresiju ili upijanje tekućine iz rana (čl. 12 tač. a) (čl. 12 tač. a: "Ako se upotrebljavaju kao mehanička prepreka za kompresiju ili upijanje tekućine iz rana").
* feature `sekundarno` (yes/no): sredstvo se koristi za rane sa oštećenim kožnim slojem gdje je moguće samo sekundarno zacjeljivanje (čl. 12 tač. c) (čl. 12 tač. c: "Ako se koriste za rane sa oštećenim kožnim slojem gdje je moguće samo sekundarno zacjeljivanje rana").
* feature `lijekTkivo` (yes/no): sredstvo sadrži lijekove ili životinjska neživa tkiva (čl. 12 tač. d) (čl. 12 tač. d: "Sva neinvazivna medicinska sredstva koja sadrže lijekove ili životinjska neživa tkiva.").
* the search runs once per feature assignment (32, `assignments`), each a threshold grid.
* no gap search: a part of the classification rules; a device none of these rules covers is classified by the others (other schedules, the rules outside), so a gap on this grid is not a gap of the act.
* reading: The outcome is the class of risk of čl. 4 st. 1 ('Medicinska se sredstva prema stupnju rizika za korisnika klasificiraju na: a) Klasu I … d) Klasu III'), read as exclusive values (Outcomes.exact): a device is in one class, which decides the documents of its entry in the register (čl. 59–68); the manufacturer classifies it (čl. 8 st. 8: 'Proizvođač uzima u obzir sva pravila razvrstavanja').
* reading: čl. 8 st. 7 (21/22) is an express priority rule the grid does not take, because it orders outcomes, not conditions: 'U slučaju da za isto medicinsko sredstva vrijedi više pravila s obzirom na namjenu i način djelovanja koje navodi proizvođač primjenjuju se najstroža pravila koja imaju za posljedicu razvrstavanje u višu klasu' (and st. 4 for a device not meant for one part of the body). The classes rise from I to III (čl. 4 st. 1, by degree of risk). Every raw collision is reread against it: the grid's verdict ('genuine' for crossing conditions, 'settled' for a strictly narrower one) is the verdict without čl. 8 st. 7. Read here: 'više pravila' are the act's numbered rules ('PRAVILO 1' … 'PRAVILO 18', the headings of čl. 9–26), so st. 7 orders a collision between two rules and the items of one rule are read together first (their own 'osim', 'u svim drugim slučajevima' and the narrower item); the wider reading, that every item is a rule for st. 7, is weighed for each collision within one rule.
* reading: The situation type is the non-invasive device (the headings of Rules 1–4, čl. 9 'Neinvazivna medicinska sredstva', čl. 11 st. 1 and čl. 12 'Sva neinvazivna medicinska sredstva'), not active (Rules 9–12); the restriction applies to every rule alike.
* reading: čl. 9 (Pravilo 1) classifies non-invasive devices 'ako se na njih odnosi bilo koje od dolje navedenih pravila' in class I; the 'pravila' below are read as its items 1–4 (devices for taking fluid from the body, for immobilising parts of the body, for external patient support, and glasses, stethoscopes, drapes, gels, electrodes, image software), one fact here. Read as 'the rules below' (čl. 10–26), Pravilo 1 would give class I to every device another rule classifies, a collision with each of them that čl. 8 st. 7 decides for the other rule; Directive 93/42/EEC has 'unless one of the rules set out hereinafter applies' (MH-644 read the same words as a dead-rule lead and dropped them).
* reading: 'U svim drugim slučajevima' of čl. 12 tač. b follows tač. a and is read as every case of the lead-in other than tač. a; whether it also leaves out the cases of tač. c and d, which follow it, the words do not say. On the narrower reading the collisions of tač. b with tač. c and d disappear.
* reading: čl. 12 tač. d is an item of the list whose lead-in names devices in contact with damaged skin, so it is read with that condition; its own words ('Sva neinvazivna medicinska sredstva koja sadrže …') could be read without it, and either way čl. 21 and čl. 25 tač. b give class III to the same devices (msr-klase-sastav).
* not modelled (unsupported): čl. 12 tač. b, "i koji imaju posebna svojstva s obzirom na reguliranje vlage i, temperature": an example of tač. b's cases ('uključujući …'), not a condition: tač. b covers every case other than tač. a.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.MsrKlaseNiRane

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- na neinvazivno sredstvo odnosi se neko od pravila navedenih u čl. 9 tač. 1–4 (uzimanje tekućine iz tijela, imobilizacija, vanjska pomoć bolesniku, naočale i slično) (čl. 9: "ako se na njih odnosi bilo koje od dolje navedenih pravila") -/
  pravilo1 : Bool
  /-- sredstvo dolazi u kontakt s oštećenom kožom (čl. 12) (čl. 12: "Sva neinvazivna medicinska sredstva koja dolaze u kontakt s oštećenom kožom") -/
  ostecenaKoza : Bool
  /-- sredstvo se upotrebljava kao mehanička prepreka za kompresiju ili upijanje tekućine iz rana (čl. 12 tač. a) (čl. 12 tač. a: "Ako se upotrebljavaju kao mehanička prepreka za kompresiju ili upijanje tekućine iz rana") -/
  prepreka : Bool
  /-- sredstvo se koristi za rane sa oštećenim kožnim slojem gdje je moguće samo sekundarno zacjeljivanje (čl. 12 tač. c) (čl. 12 tač. c: "Ako se koriste za rane sa oštećenim kožnim slojem gdje je moguće samo sekundarno zacjeljivanje rana") -/
  sekundarno : Bool
  /-- sredstvo sadrži lijekove ili životinjska neživa tkiva (čl. 12 tač. d) (čl. 12 tač. d: "Sva neinvazivna medicinska sredstva koja sadrže lijekove ili životinjska neživa tkiva.") -/
  lijekTkivo : Bool
  deriving DecidableEq, Repr

/-- pravilo1 = false, ostecenaKoza = false, prepreka = false, sekundarno = false, lijekTkivo = false -/
def a0 : Features := ⟨false, false, false, false, false⟩
/-- pravilo1 = false, ostecenaKoza = false, prepreka = false, sekundarno = false, lijekTkivo = true -/
def a1 : Features := ⟨false, false, false, false, true⟩
/-- pravilo1 = false, ostecenaKoza = false, prepreka = false, sekundarno = true, lijekTkivo = false -/
def a2 : Features := ⟨false, false, false, true, false⟩
/-- pravilo1 = false, ostecenaKoza = false, prepreka = false, sekundarno = true, lijekTkivo = true -/
def a3 : Features := ⟨false, false, false, true, true⟩
/-- pravilo1 = false, ostecenaKoza = false, prepreka = true, sekundarno = false, lijekTkivo = false -/
def a4 : Features := ⟨false, false, true, false, false⟩
/-- pravilo1 = false, ostecenaKoza = false, prepreka = true, sekundarno = false, lijekTkivo = true -/
def a5 : Features := ⟨false, false, true, false, true⟩
/-- pravilo1 = false, ostecenaKoza = false, prepreka = true, sekundarno = true, lijekTkivo = false -/
def a6 : Features := ⟨false, false, true, true, false⟩
/-- pravilo1 = false, ostecenaKoza = false, prepreka = true, sekundarno = true, lijekTkivo = true -/
def a7 : Features := ⟨false, false, true, true, true⟩
/-- pravilo1 = false, ostecenaKoza = true, prepreka = false, sekundarno = false, lijekTkivo = false -/
def a8 : Features := ⟨false, true, false, false, false⟩
/-- pravilo1 = false, ostecenaKoza = true, prepreka = false, sekundarno = false, lijekTkivo = true -/
def a9 : Features := ⟨false, true, false, false, true⟩
/-- pravilo1 = false, ostecenaKoza = true, prepreka = false, sekundarno = true, lijekTkivo = false -/
def a10 : Features := ⟨false, true, false, true, false⟩
/-- pravilo1 = false, ostecenaKoza = true, prepreka = false, sekundarno = true, lijekTkivo = true -/
def a11 : Features := ⟨false, true, false, true, true⟩
/-- pravilo1 = false, ostecenaKoza = true, prepreka = true, sekundarno = false, lijekTkivo = false -/
def a12 : Features := ⟨false, true, true, false, false⟩
/-- pravilo1 = false, ostecenaKoza = true, prepreka = true, sekundarno = false, lijekTkivo = true -/
def a13 : Features := ⟨false, true, true, false, true⟩
/-- pravilo1 = false, ostecenaKoza = true, prepreka = true, sekundarno = true, lijekTkivo = false -/
def a14 : Features := ⟨false, true, true, true, false⟩
/-- pravilo1 = false, ostecenaKoza = true, prepreka = true, sekundarno = true, lijekTkivo = true -/
def a15 : Features := ⟨false, true, true, true, true⟩
/-- pravilo1 = true, ostecenaKoza = false, prepreka = false, sekundarno = false, lijekTkivo = false -/
def a16 : Features := ⟨true, false, false, false, false⟩
/-- pravilo1 = true, ostecenaKoza = false, prepreka = false, sekundarno = false, lijekTkivo = true -/
def a17 : Features := ⟨true, false, false, false, true⟩
/-- pravilo1 = true, ostecenaKoza = false, prepreka = false, sekundarno = true, lijekTkivo = false -/
def a18 : Features := ⟨true, false, false, true, false⟩
/-- pravilo1 = true, ostecenaKoza = false, prepreka = false, sekundarno = true, lijekTkivo = true -/
def a19 : Features := ⟨true, false, false, true, true⟩
/-- pravilo1 = true, ostecenaKoza = false, prepreka = true, sekundarno = false, lijekTkivo = false -/
def a20 : Features := ⟨true, false, true, false, false⟩
/-- pravilo1 = true, ostecenaKoza = false, prepreka = true, sekundarno = false, lijekTkivo = true -/
def a21 : Features := ⟨true, false, true, false, true⟩
/-- pravilo1 = true, ostecenaKoza = false, prepreka = true, sekundarno = true, lijekTkivo = false -/
def a22 : Features := ⟨true, false, true, true, false⟩
/-- pravilo1 = true, ostecenaKoza = false, prepreka = true, sekundarno = true, lijekTkivo = true -/
def a23 : Features := ⟨true, false, true, true, true⟩
/-- pravilo1 = true, ostecenaKoza = true, prepreka = false, sekundarno = false, lijekTkivo = false -/
def a24 : Features := ⟨true, true, false, false, false⟩
/-- pravilo1 = true, ostecenaKoza = true, prepreka = false, sekundarno = false, lijekTkivo = true -/
def a25 : Features := ⟨true, true, false, false, true⟩
/-- pravilo1 = true, ostecenaKoza = true, prepreka = false, sekundarno = true, lijekTkivo = false -/
def a26 : Features := ⟨true, true, false, true, false⟩
/-- pravilo1 = true, ostecenaKoza = true, prepreka = false, sekundarno = true, lijekTkivo = true -/
def a27 : Features := ⟨true, true, false, true, true⟩
/-- pravilo1 = true, ostecenaKoza = true, prepreka = true, sekundarno = false, lijekTkivo = false -/
def a28 : Features := ⟨true, true, true, false, false⟩
/-- pravilo1 = true, ostecenaKoza = true, prepreka = true, sekundarno = false, lijekTkivo = true -/
def a29 : Features := ⟨true, true, true, false, true⟩
/-- pravilo1 = true, ostecenaKoza = true, prepreka = true, sekundarno = true, lijekTkivo = false -/
def a30 : Features := ⟨true, true, true, true, false⟩
/-- pravilo1 = true, ostecenaKoza = true, prepreka = true, sekundarno = true, lijekTkivo = true -/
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
/-- čl. 12 tač. a, its own conditions: "a) Klasu I; Ako se upotrebljavaju kao mehanička prepreka za kompresiju ili upijanje tekućine iz rana" -/
def c12_a : FRule Features Outcome :=
  ⟨"čl. 12 tač. a", [⟨fun f => decide (f.ostecenaKoza = true) && decide (f.prepreka = true), .always⟩], Outcome.klasaI⟩
def g12_a : FRule Features Outcome := c12_a
/-- čl. 12 tač. b, its own conditions: "b) klasu IIa; U svim drugim slučajevima, uključujući medicinska sredstva koja su zajedno s fizičkim sredstvima namijenjena za iscjeljivanje rana" -/
def c12_b : FRule Features Outcome :=
  ⟨"čl. 12 tač. b", [⟨fun f => decide (f.ostecenaKoza = true) && decide (f.prepreka = false), .always⟩], Outcome.klasaIIa⟩
def g12_b : FRule Features Outcome := c12_b
/-- čl. 12 tač. c, its own conditions: "c) Klasu IIb, Ako se koriste za rane sa oštećenim kožnim slojem gdje je moguće samo sekundarno zacjeljivanje rana" -/
def c12_c : FRule Features Outcome :=
  ⟨"čl. 12 tač. c", [⟨fun f => decide (f.ostecenaKoza = true) && decide (f.sekundarno = true), .always⟩], Outcome.klasaIIb⟩
def g12_c : FRule Features Outcome := c12_c
/-- čl. 12 tač. d, its own conditions: "d) Klasu III, Sva neinvazivna medicinska sredstva koja sadrže lijekove ili životinjska neživa tkiva." -/
def c12_d : FRule Features Outcome :=
  ⟨"čl. 12 tač. d", [⟨fun f => decide (f.ostecenaKoza = true) && decide (f.lijekTkivo = true), .always⟩], Outcome.klasaIII⟩
def g12_d : FRule Features Outcome := c12_d

def rules : List (FRule Features Outcome) :=
  [g9, g12_a, g12_b, g12_c, g12_d]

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

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 12 tač. b", "čl. 12 tač. d"),
      ([], "čl. 12 tač. d", "čl. 12 tač. b")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 12 tač. b", "čl. 12 tač. c"),
      ([], "čl. 12 tač. c", "čl. 12 tač. b")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 12 tač. b", "čl. 12 tač. c"),
      ([], "čl. 12 tač. b", "čl. 12 tač. d"),
      ([], "čl. 12 tač. c", "čl. 12 tač. b"),
      ([], "čl. 12 tač. c", "čl. 12 tač. d"),
      ([], "čl. 12 tač. d", "čl. 12 tač. b"),
      ([], "čl. 12 tač. d", "čl. 12 tač. c")] := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 12 tač. a", "čl. 12 tač. d"),
      ([], "čl. 12 tač. d", "čl. 12 tač. a")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 12 tač. a", "čl. 12 tač. c"),
      ([], "čl. 12 tač. c", "čl. 12 tač. a")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 12 tač. a", "čl. 12 tač. c"),
      ([], "čl. 12 tač. a", "čl. 12 tač. d"),
      ([], "čl. 12 tač. c", "čl. 12 tač. a"),
      ([], "čl. 12 tač. c", "čl. 12 tač. d"),
      ([], "čl. 12 tač. d", "čl. 12 tač. a"),
      ([], "čl. 12 tač. d", "čl. 12 tač. c")] := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: no two rules give different outcomes for any value. -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) = .none := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: no two rules give different outcomes for any value. -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) = .none := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: no two rules give different outcomes for any value. -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) = .none := by decide

/-- Text, a22: no two rules give different outcomes for any value. -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) = .none := by decide

/-- Text, a23: no two rules give different outcomes for any value. -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) = .none := by decide

/-- Text, a24: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) =
    .found [([], "čl. 9", "čl. 12 tač. b"),
      ([], "čl. 12 tač. b", "čl. 9")] := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 9", "čl. 12 tač. b"),
      ([], "čl. 9", "čl. 12 tač. d"),
      ([], "čl. 12 tač. b", "čl. 9"),
      ([], "čl. 12 tač. b", "čl. 12 tač. d"),
      ([], "čl. 12 tač. d", "čl. 9"),
      ([], "čl. 12 tač. d", "čl. 12 tač. b")] := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([], "čl. 9", "čl. 12 tač. b"),
      ([], "čl. 9", "čl. 12 tač. c"),
      ([], "čl. 12 tač. b", "čl. 9"),
      ([], "čl. 12 tač. b", "čl. 12 tač. c"),
      ([], "čl. 12 tač. c", "čl. 9"),
      ([], "čl. 12 tač. c", "čl. 12 tač. b")] := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([], "čl. 9", "čl. 12 tač. b"),
      ([], "čl. 9", "čl. 12 tač. c"),
      ([], "čl. 9", "čl. 12 tač. d"),
      ([], "čl. 12 tač. b", "čl. 9"),
      ([], "čl. 12 tač. b", "čl. 12 tač. c"),
      ([], "čl. 12 tač. b", "čl. 12 tač. d"),
      ([], "čl. 12 tač. c", "čl. 9"),
      ([], "čl. 12 tač. c", "čl. 12 tač. b"),
      ([], "čl. 12 tač. c", "čl. 12 tač. d"),
      ([], "čl. 12 tač. d", "čl. 9"),
      ([], "čl. 12 tač. d", "čl. 12 tač. b"),
      ([], "čl. 12 tač. d", "čl. 12 tač. c")] := by decide

/-- Text, a28: no two rules give different outcomes for any value. -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) = .none := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 9", "čl. 12 tač. d"),
      ([], "čl. 12 tač. a", "čl. 12 tač. d"),
      ([], "čl. 12 tač. d", "čl. 9"),
      ([], "čl. 12 tač. d", "čl. 12 tač. a")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([], "čl. 9", "čl. 12 tač. c"),
      ([], "čl. 12 tač. a", "čl. 12 tač. c"),
      ([], "čl. 12 tač. c", "čl. 9"),
      ([], "čl. 12 tač. c", "čl. 12 tač. a")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([], "čl. 9", "čl. 12 tač. c"),
      ([], "čl. 9", "čl. 12 tač. d"),
      ([], "čl. 12 tač. a", "čl. 12 tač. c"),
      ([], "čl. 12 tač. a", "čl. 12 tač. d"),
      ([], "čl. 12 tač. c", "čl. 9"),
      ([], "čl. 12 tač. c", "čl. 12 tač. a"),
      ([], "čl. 12 tač. c", "čl. 12 tač. d"),
      ([], "čl. 12 tač. d", "čl. 9"),
      ([], "čl. 12 tač. d", "čl. 12 tač. a"),
      ([], "čl. 12 tač. d", "čl. 12 tač. c")] := by decide

theorem text_reach_c9 : Text.g9.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_a : Text.g12_a.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_a.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_b : Text.g12_b.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_b.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_c : Text.g12_c.Holds a10 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_c.cond a10) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_d : Text.g12_d.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_d.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A non-invasive medical device that is not active, by five yes/no facts: whether one of the kinds of čl. 9 tač. 1–4 applies (Pravilo 1); whether it comes into contact with damaged skin (čl. 12, lead-in); whether it is used as a mechanical barrier, for compression or for absorbing exudate from wounds (čl. 12 tač. a); whether it is used for wounds with a breached skin layer that can heal only by secondary intention (čl. 12 tač. c); whether it contains medicines or non-living animal tissue (čl. 12 tač. d). Independent here; which combinations occur is read by hand. Contact with damaged skin is a fact of its own here, on the reading of BIH-0582 that 'neinvazivna' means 'not invasive'; on the literal reading of čl. 4 st. 2 tač. a (BIH-0582) no non-invasive device has it and Rule 4 never applies. -/
structure Device where
  /-- na neinvazivno sredstvo odnosi se neko od pravila navedenih u čl. 9 tač. 1–4 (uzimanje tekućine iz tijela, imobilizacija, vanjska pomoć bolesniku, naočale i slično) -/
  pravilo1 : Bool
  /-- sredstvo dolazi u kontakt s oštećenom kožom (čl. 12) -/
  ostecenaKoza : Bool
  /-- sredstvo se upotrebljava kao mehanička prepreka za kompresiju ili upijanje tekućine iz rana (čl. 12 tač. a) -/
  prepreka : Bool
  /-- sredstvo se koristi za rane sa oštećenim kožnim slojem gdje je moguće samo sekundarno zacjeljivanje (čl. 12 tač. c) -/
  sekundarno : Bool
  /-- sredstvo sadrži lijekove ili životinjska neživa tkiva (čl. 12 tač. d) -/
  lijekTkivo : Bool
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
def feat (s : Device) : Features := ⟨s.pravilo1, s.ostecenaKoza, s.prepreka, s.sekundarno, s.lijekTkivo⟩

/-- čl. 12 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c12_b : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 tač. b") Text.c12_b []

/-- čl. 12 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c12_d : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 tač. d") Text.c12_d []

/-- čl. 12 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c12_c : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 tač. c") Text.c12_c []

/-- čl. 12 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c12_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 tač. a") Text.c12_a []

/-- čl. 9, a duty with no exception written elsewhere. -/
abbrev n_c9 : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9") Text.c9 []

theorem collide_c12_b_c12_d : Collide n_c12_b n_c12_d ⟨false, true, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 tač. b only, one under čl. 12 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c12_b_c12_d : GenuineConflictAt n_c12_b n_c12_d ⟨false, true, false, false, true⟩ :=
  ⟨collide_c12_b_c12_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, true, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c12_b_c12_c : Collide n_c12_b n_c12_c ⟨false, true, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 tač. b only, one under čl. 12 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c12_b_c12_c : GenuineConflictAt n_c12_b n_c12_c ⟨false, true, false, true, false⟩ :=
  ⟨collide_c12_b_c12_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, true, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c12_c_c12_d : Collide n_c12_c n_c12_d ⟨false, true, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 tač. c only, one under čl. 12 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c12_c_c12_d : GenuineConflictAt n_c12_c n_c12_d ⟨false, true, false, true, true⟩ :=
  ⟨collide_c12_c_c12_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c12_a_c12_d : Collide n_c12_a n_c12_d ⟨false, true, true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 tač. a only, one under čl. 12 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c12_a_c12_d : GenuineConflictAt n_c12_a n_c12_d ⟨false, true, true, false, true⟩ :=
  ⟨collide_c12_a_c12_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c12_a_c12_c : Collide n_c12_a n_c12_c ⟨false, true, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 tač. a only, one under čl. 12 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c12_a_c12_c : GenuineConflictAt n_c12_a n_c12_c ⟨false, true, true, true, false⟩ :=
  ⟨collide_c12_a_c12_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c9_c12_b : Collide n_c9 n_c12_b ⟨true, true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 only, one under čl. 12 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c9_c12_b : GenuineConflictAt n_c9 n_c12_b ⟨true, true, false, false, false⟩ :=
  ⟨collide_c9_c12_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c9_c12_d : Collide n_c9 n_c12_d ⟨true, true, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 only, one under čl. 12 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c9_c12_d : GenuineConflictAt n_c9 n_c12_d ⟨true, true, false, false, true⟩ :=
  ⟨collide_c9_c12_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c9_c12_c : Collide n_c9 n_c12_c ⟨true, true, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 only, one under čl. 12 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c9_c12_c : GenuineConflictAt n_c9 n_c12_c ⟨true, true, false, true, false⟩ :=
  ⟨collide_c9_c12_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.MsrKlaseNiRane
