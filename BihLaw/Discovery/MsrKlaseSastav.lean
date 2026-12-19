import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.MsrKlaseSastav

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/msr-klase-sastav.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o medicinskim sredstvima (4/10, 21/22) čl. 21, 22 tač. a, 25 and 26 st. 1: the rules that classify a device by what it contains or is for (a medicine, non-living animal tissue, contraception, a blood bag), across the kinds of device.

* act: Pravilnik o medicinskim sredstvima, Službeni glasnik BiH 4/10, 21/22; jurisdiction `state`, rank `bylaw`;
  version: 4/10 with 21/22 applied (čl. 5 st. 4 inserted and čl. 8 replaced by 21/22); not an official consolidated text.
* situation: A medical device (not an in vitro diagnostic device) of any kind, by five yes/no facts the rules of čl. 21, 22 tač. a, 25 and 26 st. 1 test: whether it contains a medicine or medicinal substance (čl. 21); whether it contains, is made of or contains derivatives of non-living animal tissue (čl. 25); whether it is in contact only with intact skin (čl. 25 tač. a); whether it is for contraception or for preventing the spread of sexually transmitted diseases (čl. 22 tač. a); whether it is a blood bag, including one with a blood-preserving solution (čl. 26 st. 1). The features are independent here; which combinations occur is read by hand (readings). The rules on the kinds of device (čl. 9–20, 23, 24) are other schedules (msr-klase-*).
* measures: .
* feature `lijek` (yes/no): sredstvo u svom sastavu ima lijek ili ljekovite tvari (čl. 21) (čl. 21: "Medicinska sredstva koja u svom sastavu imaju lijek ili ljekovite tvari").
* feature `tkivo` (yes/no): sredstvo sadržava neživa životinjska tkiva, kreirano je od njih ili sadrži njihove derivate (čl. 25) (čl. 25: "koja sadržavaju neživa životinjska tkiva ili su kreirana od njih ili sadrže derivate takvih tkiva").
* feature `netaknutaKoza` (yes/no): sredstvo je u kontaktu samo s neoštećenom kožom (čl. 25 tač. a) (čl. 25 tač. a: "koja su u kontaktu samo s neoštećenom kožom").
* feature `kontracepcija` (yes/no): sredstvo je za sprječavanje trudnoće ili širenja zaraznih spolnih bolesti (čl. 22 tač. a) (čl. 22 tač. a: "Medicinska sredstva za sprječavanje trudnoće (kontracepciju) ili sprječavanje širenja zaraznih spolnih bolesti").
* feature `vrecica` (yes/no): sredstvo je vrećica za krv, uključujući vrećicu s otopinom za čuvanje krvi (čl. 26 st. 1) (čl. 26 st. 1: "ovo pravilo obuhvaća samo vrećicu za krv, uključujući vrećice koje sadrže otopinu za čuvanje krvi").
* the search runs once per feature assignment (32, `assignments`), each a threshold grid.
* no gap search: the rules of this schedule are a part of the classification rules (čl. 9–26); a device none of them covers is classified by the others (other schedules and the rules outside), so a gap on this grid is not a gap of the act.
* exception read: čl. 21 does not apply where vrecica = true (čl. 26 st. 1: "Bez obzira na odredbe ranijih pravila razvrstavanja"): čl. 26 st. 1 sets the class of a blood bag 'Bez obzira na odredbe ranijih pravila razvrstavanja', so the earlier rules (here čl. 21, 22 and 25) give way for a bag it covers; st. 2 lets other rules apply to a bag whose role goes beyond storing blood (outside)
* exception read: čl. 22 tač. a does not apply where vrecica = true (čl. 26 st. 1: "Bez obzira na odredbe ranijih pravila razvrstavanja"): čl. 26 st. 1 sets the class of a blood bag 'Bez obzira na odredbe ranijih pravila razvrstavanja', so the earlier rules (here čl. 21, 22 and 25) give way for a bag it covers; st. 2 lets other rules apply to a bag whose role goes beyond storing blood (outside)
* exception read: čl. 25 tač. a does not apply where vrecica = true (čl. 26 st. 1: "Bez obzira na odredbe ranijih pravila razvrstavanja"): čl. 26 st. 1 sets the class of a blood bag 'Bez obzira na odredbe ranijih pravila razvrstavanja', so the earlier rules (here čl. 21, 22 and 25) give way for a bag it covers; st. 2 lets other rules apply to a bag whose role goes beyond storing blood (outside)
* exception read: čl. 25 tač. b does not apply where vrecica = true (čl. 26 st. 1: "Bez obzira na odredbe ranijih pravila razvrstavanja"): čl. 26 st. 1 sets the class of a blood bag 'Bez obzira na odredbe ranijih pravila razvrstavanja', so the earlier rules (here čl. 21, 22 and 25) give way for a bag it covers; st. 2 lets other rules apply to a bag whose role goes beyond storing blood (outside)
* reading: The outcome is the class of risk of čl. 4 st. 1 ('Medicinska se sredstva prema stupnju rizika za korisnika klasificiraju na: a) Klasu I … d) Klasu III'), read as exclusive values (Outcomes.exact): a device is in one class, which decides the documents of its entry in the register (čl. 59–68); the manufacturer classifies it (čl. 8 st. 8: 'Proizvođač uzima u obzir sva pravila razvrstavanja').
* reading: čl. 8 st. 7 (21/22) is an express priority rule the grid does not take, because it orders outcomes, not conditions: 'U slučaju da za isto medicinsko sredstva vrijedi više pravila s obzirom na namjenu i način djelovanja koje navodi proizvođač primjenjuju se najstroža pravila koja imaju za posljedicu razvrstavanje u višu klasu' (and st. 4 for a device not meant for one part of the body). The classes rise from I to III (čl. 4 st. 1, by degree of risk). Every raw collision is reread against it: the grid's verdict ('genuine' for crossing conditions, 'settled' for a strictly narrower one) is the verdict without čl. 8 st. 7. Read here: 'više pravila' are the act's numbered rules ('PRAVILO 1' … 'PRAVILO 18', the headings of čl. 9–26), so st. 7 orders a collision between two rules and the items of one rule are read together first (their own 'osim', 'u svim drugim slučajevima' and the narrower item); the wider reading, that every item is a rule for st. 7, is weighed for each collision within one rule.
* reading: čl. 25 tač. b names its cases only by examples ('Biološki srčani ventili, povezi sa svinjskim heterotransplantatima, …'); it is read with the lead-in of čl. 25 ('Sva medicinska sredstva, koja sadržavaju neživa životinjska tkiva …, razvrstavaju se u:') as every tissue device, and tač. a (tissue devices in contact only with intact skin) as its narrower case, as Rule 17 of Directive 93/42/EEC has it.
* reading: čl. 26 st. 1 sets the class of a blood bag 'Bez obzira na odredbe ranijih pravila razvrstavanja', so the earlier rules (here čl. 21, 22 and 25) give way for a bag it covers; st. 2 lets other rules apply to a bag whose role goes beyond storing blood (outside).
* reading: čl. 21 is encoded by its second sentence, which classifies ('Medicinska sredstva koja u svom sastavu imaju lijek ili ljekovite tvari svrstavaju se u: a) Klasu III'); the first ('kombinirana medicinska sredstva koja kao sastavni dio sadrže lijek za dodatno djelovanje') describes the rule's scope with the same fact.
* not modelled (unsupported): čl. 22 tač. b, "Implantabilna medicinska sredstva ili invazivna medicinska sredstva za dugotrajnu upotrebu": its words name every implantable or long-term invasive device; only the heading of čl. 22 ('PRAVILO 14 - Medicinska sredstva koja se upotrebljavaju za kontracepciju …'), which no citation of the tool reaches, limits it to contraceptives. Read by hand: an implantable or long-term invasive contraceptive (the example 'intrauterini ulošci') falls under tač. a (IIb) and tač. b (III); tač. b is the narrower case of the same rule, and čl. 8 st. 7 gives III too.
* not modelled (unsupported): čl. 26 st. 2, "mogu se upotrebljavati druga pravila, naprimjer Pravilo 13.": a blood bag whose role goes beyond storing blood: other rules 'mogu se upotrebljavati', an open permission with an example; read by hand: for such a bag čl. 26 st. 1 does not hold the other rules back and čl. 8 st. 7 orders them.
* not modelled (unsupported): čl. 12 tač. d, "Sva neinvazivna medicinska sredstva koja sadrže lijekove ili životinjska neživa tkiva.": an item of Rule 4 (non-invasive devices in contact with damaged skin), on the schedule msr-klase-ni-rane; its class III is the class of čl. 21 and čl. 25 tač. b.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.MsrKlaseSastav

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- sredstvo u svom sastavu ima lijek ili ljekovite tvari (čl. 21) (čl. 21: "Medicinska sredstva koja u svom sastavu imaju lijek ili ljekovite tvari") -/
  lijek : Bool
  /-- sredstvo sadržava neživa životinjska tkiva, kreirano je od njih ili sadrži njihove derivate (čl. 25) (čl. 25: "koja sadržavaju neživa životinjska tkiva ili su kreirana od njih ili sadrže derivate takvih tkiva") -/
  tkivo : Bool
  /-- sredstvo je u kontaktu samo s neoštećenom kožom (čl. 25 tač. a) (čl. 25 tač. a: "koja su u kontaktu samo s neoštećenom kožom") -/
  netaknutaKoza : Bool
  /-- sredstvo je za sprječavanje trudnoće ili širenja zaraznih spolnih bolesti (čl. 22 tač. a) (čl. 22 tač. a: "Medicinska sredstva za sprječavanje trudnoće (kontracepciju) ili sprječavanje širenja zaraznih spolnih bolesti") -/
  kontracepcija : Bool
  /-- sredstvo je vrećica za krv, uključujući vrećicu s otopinom za čuvanje krvi (čl. 26 st. 1) (čl. 26 st. 1: "ovo pravilo obuhvaća samo vrećicu za krv, uključujući vrećice koje sadrže otopinu za čuvanje krvi") -/
  vrecica : Bool
  deriving DecidableEq, Repr

/-- lijek = false, tkivo = false, netaknutaKoza = false, kontracepcija = false, vrecica = false -/
def a0 : Features := ⟨false, false, false, false, false⟩
/-- lijek = false, tkivo = false, netaknutaKoza = false, kontracepcija = false, vrecica = true -/
def a1 : Features := ⟨false, false, false, false, true⟩
/-- lijek = false, tkivo = false, netaknutaKoza = false, kontracepcija = true, vrecica = false -/
def a2 : Features := ⟨false, false, false, true, false⟩
/-- lijek = false, tkivo = false, netaknutaKoza = false, kontracepcija = true, vrecica = true -/
def a3 : Features := ⟨false, false, false, true, true⟩
/-- lijek = false, tkivo = false, netaknutaKoza = true, kontracepcija = false, vrecica = false -/
def a4 : Features := ⟨false, false, true, false, false⟩
/-- lijek = false, tkivo = false, netaknutaKoza = true, kontracepcija = false, vrecica = true -/
def a5 : Features := ⟨false, false, true, false, true⟩
/-- lijek = false, tkivo = false, netaknutaKoza = true, kontracepcija = true, vrecica = false -/
def a6 : Features := ⟨false, false, true, true, false⟩
/-- lijek = false, tkivo = false, netaknutaKoza = true, kontracepcija = true, vrecica = true -/
def a7 : Features := ⟨false, false, true, true, true⟩
/-- lijek = false, tkivo = true, netaknutaKoza = false, kontracepcija = false, vrecica = false -/
def a8 : Features := ⟨false, true, false, false, false⟩
/-- lijek = false, tkivo = true, netaknutaKoza = false, kontracepcija = false, vrecica = true -/
def a9 : Features := ⟨false, true, false, false, true⟩
/-- lijek = false, tkivo = true, netaknutaKoza = false, kontracepcija = true, vrecica = false -/
def a10 : Features := ⟨false, true, false, true, false⟩
/-- lijek = false, tkivo = true, netaknutaKoza = false, kontracepcija = true, vrecica = true -/
def a11 : Features := ⟨false, true, false, true, true⟩
/-- lijek = false, tkivo = true, netaknutaKoza = true, kontracepcija = false, vrecica = false -/
def a12 : Features := ⟨false, true, true, false, false⟩
/-- lijek = false, tkivo = true, netaknutaKoza = true, kontracepcija = false, vrecica = true -/
def a13 : Features := ⟨false, true, true, false, true⟩
/-- lijek = false, tkivo = true, netaknutaKoza = true, kontracepcija = true, vrecica = false -/
def a14 : Features := ⟨false, true, true, true, false⟩
/-- lijek = false, tkivo = true, netaknutaKoza = true, kontracepcija = true, vrecica = true -/
def a15 : Features := ⟨false, true, true, true, true⟩
/-- lijek = true, tkivo = false, netaknutaKoza = false, kontracepcija = false, vrecica = false -/
def a16 : Features := ⟨true, false, false, false, false⟩
/-- lijek = true, tkivo = false, netaknutaKoza = false, kontracepcija = false, vrecica = true -/
def a17 : Features := ⟨true, false, false, false, true⟩
/-- lijek = true, tkivo = false, netaknutaKoza = false, kontracepcija = true, vrecica = false -/
def a18 : Features := ⟨true, false, false, true, false⟩
/-- lijek = true, tkivo = false, netaknutaKoza = false, kontracepcija = true, vrecica = true -/
def a19 : Features := ⟨true, false, false, true, true⟩
/-- lijek = true, tkivo = false, netaknutaKoza = true, kontracepcija = false, vrecica = false -/
def a20 : Features := ⟨true, false, true, false, false⟩
/-- lijek = true, tkivo = false, netaknutaKoza = true, kontracepcija = false, vrecica = true -/
def a21 : Features := ⟨true, false, true, false, true⟩
/-- lijek = true, tkivo = false, netaknutaKoza = true, kontracepcija = true, vrecica = false -/
def a22 : Features := ⟨true, false, true, true, false⟩
/-- lijek = true, tkivo = false, netaknutaKoza = true, kontracepcija = true, vrecica = true -/
def a23 : Features := ⟨true, false, true, true, true⟩
/-- lijek = true, tkivo = true, netaknutaKoza = false, kontracepcija = false, vrecica = false -/
def a24 : Features := ⟨true, true, false, false, false⟩
/-- lijek = true, tkivo = true, netaknutaKoza = false, kontracepcija = false, vrecica = true -/
def a25 : Features := ⟨true, true, false, false, true⟩
/-- lijek = true, tkivo = true, netaknutaKoza = false, kontracepcija = true, vrecica = false -/
def a26 : Features := ⟨true, true, false, true, false⟩
/-- lijek = true, tkivo = true, netaknutaKoza = false, kontracepcija = true, vrecica = true -/
def a27 : Features := ⟨true, true, false, true, true⟩
/-- lijek = true, tkivo = true, netaknutaKoza = true, kontracepcija = false, vrecica = false -/
def a28 : Features := ⟨true, true, true, false, false⟩
/-- lijek = true, tkivo = true, netaknutaKoza = true, kontracepcija = false, vrecica = true -/
def a29 : Features := ⟨true, true, true, false, true⟩
/-- lijek = true, tkivo = true, netaknutaKoza = true, kontracepcija = true, vrecica = false -/
def a30 : Features := ⟨true, true, true, true, false⟩
/-- lijek = true, tkivo = true, netaknutaKoza = true, kontracepcija = true, vrecica = true -/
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

/-- čl. 21, its own conditions: "Medicinska sredstva koja u svom sastavu imaju lijek ili ljekovite tvari svrstavaju se u: a) Klasu III" -/
def c21 : FRule Features Outcome :=
  ⟨"čl. 21", [⟨fun f => decide (f.lijek = true), .always⟩], Outcome.klasaIII⟩
/-- čl. 21 as the grid takes it, minus its exceptions (čl. 26 st. 1: "Bez obzira na odredbe ranijih pravila razvrstavanja"). -/
def g21 : FRule Features Outcome := c21.minus [(fun f => decide (f.vrecica = true))]
/-- čl. 22 tač. a, its own conditions: "a) Klasu IIB: Medicinska sredstva za sprječavanje trudnoće (kontracepciju) ili sprječavanje širenja zaraznih spolnih bolesti" -/
def c22_a : FRule Features Outcome :=
  ⟨"čl. 22 tač. a", [⟨fun f => decide (f.kontracepcija = true), .always⟩], Outcome.klasaIIb⟩
/-- čl. 22 tač. a as the grid takes it, minus its exceptions (čl. 26 st. 1: "Bez obzira na odredbe ranijih pravila razvrstavanja"). -/
def g22_a : FRule Features Outcome := c22_a.minus [(fun f => decide (f.vrecica = true))]
/-- čl. 25 tač. a, its own conditions: "a) Klasu I: Medicinska sredstva kreirana iz neživog životinjskog tkiva koja su u kontaktu samo s neoštećenom kožom" -/
def c25_a : FRule Features Outcome :=
  ⟨"čl. 25 tač. a", [⟨fun f => decide (f.tkivo = true) && decide (f.netaknutaKoza = true), .always⟩], Outcome.klasaI⟩
/-- čl. 25 tač. a as the grid takes it, minus its exceptions (čl. 26 st. 1: "Bez obzira na odredbe ranijih pravila razvrstavanja"). -/
def g25_a : FRule Features Outcome := c25_a.minus [(fun f => decide (f.vrecica = true))]
/-- čl. 25 tač. b, its own conditions: "b) Klasu III: Biološki srčani ventili, povezi sa svinjskim heterotransplantatima, ketgut konci, implantati i povezi od kolagenih vlakana i slično." -/
def c25_b : FRule Features Outcome :=
  ⟨"čl. 25 tač. b", [⟨fun f => decide (f.tkivo = true), .always⟩], Outcome.klasaIII⟩
/-- čl. 25 tač. b as the grid takes it, minus its exceptions (čl. 26 st. 1: "Bez obzira na odredbe ranijih pravila razvrstavanja"). -/
def g25_b : FRule Features Outcome := c25_b.minus [(fun f => decide (f.vrecica = true))]
/-- čl. 26 st. 1, its own conditions: "Bez obzira na odredbe ranijih pravila razvrstavanja, ovo pravilo obuhvaća samo vrećicu za krv, uključujući vrećice koje sadrže otopinu za čuvanje krvi, i svrstavaju se u Klasu II b." -/
def c26_1 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1", [⟨fun f => decide (f.vrecica = true), .always⟩], Outcome.klasaIIb⟩
def g26_1 : FRule Features Outcome := c26_1

def rules : List (FRule Features Outcome) :=
  [g21, g22_a, g25_a, g25_b, g26_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 21, its own conditions: "Medicinska sredstva koja u svom sastavu imaju lijek ili ljekovite tvari svrstavaju se u: a) Klasu III" -/
def c21 : FRule Features Outcome :=
  ⟨"čl. 21", [⟨fun f => decide (f.lijek = true), .always⟩], Outcome.klasaIII⟩
def g21 : FRule Features Outcome := c21
/-- čl. 22 tač. a, its own conditions: "a) Klasu IIB: Medicinska sredstva za sprječavanje trudnoće (kontracepciju) ili sprječavanje širenja zaraznih spolnih bolesti" -/
def c22_a : FRule Features Outcome :=
  ⟨"čl. 22 tač. a", [⟨fun f => decide (f.kontracepcija = true), .always⟩], Outcome.klasaIIb⟩
def g22_a : FRule Features Outcome := c22_a
/-- čl. 25 tač. a, its own conditions: "a) Klasu I: Medicinska sredstva kreirana iz neživog životinjskog tkiva koja su u kontaktu samo s neoštećenom kožom" -/
def c25_a : FRule Features Outcome :=
  ⟨"čl. 25 tač. a", [⟨fun f => decide (f.tkivo = true) && decide (f.netaknutaKoza = true), .always⟩], Outcome.klasaI⟩
def g25_a : FRule Features Outcome := c25_a
/-- čl. 25 tač. b, its own conditions: "b) Klasu III: Biološki srčani ventili, povezi sa svinjskim heterotransplantatima, ketgut konci, implantati i povezi od kolagenih vlakana i slično." -/
def c25_b : FRule Features Outcome :=
  ⟨"čl. 25 tač. b", [⟨fun f => decide (f.tkivo = true), .always⟩], Outcome.klasaIII⟩
def g25_b : FRule Features Outcome := c25_b
/-- čl. 26 st. 1, its own conditions: "Bez obzira na odredbe ranijih pravila razvrstavanja, ovo pravilo obuhvaća samo vrećicu za krv, uključujući vrećice koje sadrže otopinu za čuvanje krvi, i svrstavaju se u Klasu II b." -/
def c26_1 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1", [⟨fun f => decide (f.vrecica = true), .always⟩], Outcome.klasaIIb⟩
def g26_1 : FRule Features Outcome := c26_1

def rules : List (FRule Features Outcome) :=
  [g21, g22_a, g25_a, g25_b, g26_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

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

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a")] := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a")] := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 22 tač. a", "čl. 25 tač. a"),
      ([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. a", "čl. 22 tač. a"),
      ([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a")] := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: no two rules give different outcomes for any value. -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) = .none := by decide

/-- Text, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 22 tač. a", "čl. 21")] := by decide

/-- Text, a19: no two rules give different outcomes for any value. -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) = .none := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: no two rules give different outcomes for any value. -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) = .none := by decide

/-- Text, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 22 tač. a", "čl. 21")] := by decide

/-- Text, a23: no two rules give different outcomes for any value. -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) = .none := by decide

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: no two rules give different outcomes for any value. -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) = .none := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 22 tač. a", "čl. 21"),
      ([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a")] := by decide

/-- Text, a27: no two rules give different outcomes for any value. -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) = .none := by decide

/-- Text, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) =
    .found [([], "čl. 21", "čl. 25 tač. a"),
      ([], "čl. 25 tač. a", "čl. 21"),
      ([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a")] := by decide

/-- Text, a29: no two rules give different outcomes for any value. -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) = .none := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 21", "čl. 25 tač. a"),
      ([], "čl. 22 tač. a", "čl. 21"),
      ([], "čl. 22 tač. a", "čl. 25 tač. a"),
      ([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. a", "čl. 21"),
      ([], "čl. 25 tač. a", "čl. 22 tač. a"),
      ([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a")] := by decide

/-- Text, a31: no two rules give different outcomes for any value. -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) = .none := by decide

theorem text_reach_c21 : Text.g21.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_a : Text.g22_a.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_a.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c25_a : Text.g25_a.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g25_a.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c25_b : Text.g25_b.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g25_b.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1 : Text.g26_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) = .none := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) = .none := by decide

/-- Noexc, a4: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) = .none := by decide

/-- Noexc, a5: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) = .none := by decide

/-- Noexc, a6: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) = .none := by decide

/-- Noexc, a7: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) = .none := by decide

/-- Noexc, a8: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) = .none := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 25 tač. b", "čl. 26 st. 1"),
      ([], "čl. 26 st. 1", "čl. 25 tač. b")] := by decide

/-- Noexc, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) =
    .found [([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a")] := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a"),
      ([], "čl. 25 tač. b", "čl. 26 st. 1"),
      ([], "čl. 26 st. 1", "čl. 25 tač. b")] := by decide

/-- Noexc, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) =
    .found [([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a")] := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. a", "čl. 26 st. 1"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a"),
      ([], "čl. 25 tač. b", "čl. 26 st. 1"),
      ([], "čl. 26 st. 1", "čl. 25 tač. a"),
      ([], "čl. 26 st. 1", "čl. 25 tač. b")] := by decide

/-- Noexc, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) =
    .found [([], "čl. 22 tač. a", "čl. 25 tač. a"),
      ([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. a", "čl. 22 tač. a"),
      ([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a")] := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 22 tač. a", "čl. 25 tač. a"),
      ([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. a", "čl. 22 tač. a"),
      ([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. a", "čl. 26 st. 1"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a"),
      ([], "čl. 25 tač. b", "čl. 26 st. 1"),
      ([], "čl. 26 st. 1", "čl. 25 tač. a"),
      ([], "čl. 26 st. 1", "čl. 25 tač. b")] := by decide

/-- Noexc, a16: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_16 : checkOverlaps (Noexc.schedule.at a16) = .none := by decide

/-- Noexc, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_17 : checkOverlaps (Noexc.schedule.at a17) =
    .found [([], "čl. 21", "čl. 26 st. 1"),
      ([], "čl. 26 st. 1", "čl. 21")] := by decide

/-- Noexc, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_18 : checkOverlaps (Noexc.schedule.at a18) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 22 tač. a", "čl. 21")] := by decide

/-- Noexc, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_19 : checkOverlaps (Noexc.schedule.at a19) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 21", "čl. 26 st. 1"),
      ([], "čl. 22 tač. a", "čl. 21"),
      ([], "čl. 26 st. 1", "čl. 21")] := by decide

/-- Noexc, a20: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_20 : checkOverlaps (Noexc.schedule.at a20) = .none := by decide

/-- Noexc, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_21 : checkOverlaps (Noexc.schedule.at a21) =
    .found [([], "čl. 21", "čl. 26 st. 1"),
      ([], "čl. 26 st. 1", "čl. 21")] := by decide

/-- Noexc, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_22 : checkOverlaps (Noexc.schedule.at a22) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 22 tač. a", "čl. 21")] := by decide

/-- Noexc, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_23 : checkOverlaps (Noexc.schedule.at a23) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 21", "čl. 26 st. 1"),
      ([], "čl. 22 tač. a", "čl. 21"),
      ([], "čl. 26 st. 1", "čl. 21")] := by decide

/-- Noexc, a24: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_24 : checkOverlaps (Noexc.schedule.at a24) = .none := by decide

/-- Noexc, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_25 : checkOverlaps (Noexc.schedule.at a25) =
    .found [([], "čl. 21", "čl. 26 st. 1"),
      ([], "čl. 25 tač. b", "čl. 26 st. 1"),
      ([], "čl. 26 st. 1", "čl. 21"),
      ([], "čl. 26 st. 1", "čl. 25 tač. b")] := by decide

/-- Noexc, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_26 : checkOverlaps (Noexc.schedule.at a26) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 22 tač. a", "čl. 21"),
      ([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a")] := by decide

/-- Noexc, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_27 : checkOverlaps (Noexc.schedule.at a27) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 21", "čl. 26 st. 1"),
      ([], "čl. 22 tač. a", "čl. 21"),
      ([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a"),
      ([], "čl. 25 tač. b", "čl. 26 st. 1"),
      ([], "čl. 26 st. 1", "čl. 21"),
      ([], "čl. 26 st. 1", "čl. 25 tač. b")] := by decide

/-- Noexc, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_28 : checkOverlaps (Noexc.schedule.at a28) =
    .found [([], "čl. 21", "čl. 25 tač. a"),
      ([], "čl. 25 tač. a", "čl. 21"),
      ([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a")] := by decide

/-- Noexc, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_29 : checkOverlaps (Noexc.schedule.at a29) =
    .found [([], "čl. 21", "čl. 25 tač. a"),
      ([], "čl. 21", "čl. 26 st. 1"),
      ([], "čl. 25 tač. a", "čl. 21"),
      ([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. a", "čl. 26 st. 1"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a"),
      ([], "čl. 25 tač. b", "čl. 26 st. 1"),
      ([], "čl. 26 st. 1", "čl. 21"),
      ([], "čl. 26 st. 1", "čl. 25 tač. a"),
      ([], "čl. 26 st. 1", "čl. 25 tač. b")] := by decide

/-- Noexc, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_30 : checkOverlaps (Noexc.schedule.at a30) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 21", "čl. 25 tač. a"),
      ([], "čl. 22 tač. a", "čl. 21"),
      ([], "čl. 22 tač. a", "čl. 25 tač. a"),
      ([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. a", "čl. 21"),
      ([], "čl. 25 tač. a", "čl. 22 tač. a"),
      ([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a")] := by decide

/-- Noexc, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_31 : checkOverlaps (Noexc.schedule.at a31) =
    .found [([], "čl. 21", "čl. 22 tač. a"),
      ([], "čl. 21", "čl. 25 tač. a"),
      ([], "čl. 21", "čl. 26 st. 1"),
      ([], "čl. 22 tač. a", "čl. 21"),
      ([], "čl. 22 tač. a", "čl. 25 tač. a"),
      ([], "čl. 22 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. a", "čl. 21"),
      ([], "čl. 25 tač. a", "čl. 22 tač. a"),
      ([], "čl. 25 tač. a", "čl. 25 tač. b"),
      ([], "čl. 25 tač. a", "čl. 26 st. 1"),
      ([], "čl. 25 tač. b", "čl. 22 tač. a"),
      ([], "čl. 25 tač. b", "čl. 25 tač. a"),
      ([], "čl. 25 tač. b", "čl. 26 st. 1"),
      ([], "čl. 26 st. 1", "čl. 21"),
      ([], "čl. 26 st. 1", "čl. 25 tač. a"),
      ([], "čl. 26 st. 1", "čl. 25 tač. b")] := by decide

theorem noexc_reach_c21 : Noexc.g21.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g21.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c22_a : Noexc.g22_a.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g22_a.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c25_a : Noexc.g25_a.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g25_a.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c25_b : Noexc.g25_b.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g25_b.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c26_1 : Noexc.g26_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g26_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A medical device (not an in vitro diagnostic device) of any kind, by five yes/no facts the rules of čl. 21, 22 tač. a, 25 and 26 st. 1 test: whether it contains a medicine or medicinal substance (čl. 21); whether it contains, is made of or contains derivatives of non-living animal tissue (čl. 25); whether it is in contact only with intact skin (čl. 25 tač. a); whether it is for contraception or for preventing the spread of sexually transmitted diseases (čl. 22 tač. a); whether it is a blood bag, including one with a blood-preserving solution (čl. 26 st. 1). The features are independent here; which combinations occur is read by hand (readings). The rules on the kinds of device (čl. 9–20, 23, 24) are other schedules (msr-klase-*). -/
structure Device where
  /-- sredstvo u svom sastavu ima lijek ili ljekovite tvari (čl. 21) -/
  lijek : Bool
  /-- sredstvo sadržava neživa životinjska tkiva, kreirano je od njih ili sadrži njihove derivate (čl. 25) -/
  tkivo : Bool
  /-- sredstvo je u kontaktu samo s neoštećenom kožom (čl. 25 tač. a) -/
  netaknutaKoza : Bool
  /-- sredstvo je za sprječavanje trudnoće ili širenja zaraznih spolnih bolesti (čl. 22 tač. a) -/
  kontracepcija : Bool
  /-- sredstvo je vrećica za krv, uključujući vrećicu s otopinom za čuvanje krvi (čl. 26 st. 1) -/
  vrecica : Bool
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
def feat (s : Device) : Features := ⟨s.lijek, s.tkivo, s.netaknutaKoza, s.kontracepcija, s.vrecica⟩

/-- čl. 22 tač. a, a duty with its exceptions čl. 26 st. 1. -/
abbrev n_c22_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 tač. a") Text.c22_a [(src "čl. 26 st. 1", fun f => decide (f.vrecica = true))]

/-- čl. 25 tač. b, a duty with its exceptions čl. 26 st. 1. -/
abbrev n_c25_b : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 25 tač. b") Text.c25_b [(src "čl. 26 st. 1", fun f => decide (f.vrecica = true))]

/-- čl. 25 tač. a, a duty with its exceptions čl. 26 st. 1. -/
abbrev n_c25_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 25 tač. a") Text.c25_a [(src "čl. 26 st. 1", fun f => decide (f.vrecica = true))]

/-- čl. 21, a duty with its exceptions čl. 26 st. 1. -/
abbrev n_c21 : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 21") Text.c21 [(src "čl. 26 st. 1", fun f => decide (f.vrecica = true))]

/-- čl. 26 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c26_1 : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 1") Text.c26_1 []

theorem collide_c22_a_c25_b : Collide n_c22_a n_c25_b ⟨false, true, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 22 tač. a only, one under čl. 25 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c22_a_c25_b : GenuineConflictAt n_c22_a n_c25_b ⟨false, true, false, true, false⟩ :=
  ⟨collide_c22_a_c25_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c25_a_c25_b : Collide n_c25_a n_c25_b ⟨false, true, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 25 tač. a is strictly narrower than čl. 25 tač. b for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c25_a_c25_b : Settled n_c25_a n_c25_b :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c25_a_c25_b : ¬ GenuineConflict n_c25_a n_c25_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c25_a_c25_b)

theorem collide_c22_a_c25_a : Collide n_c22_a n_c25_a ⟨false, true, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 22 tač. a only, one under čl. 25 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c22_a_c25_a : GenuineConflictAt n_c22_a n_c25_a ⟨false, true, true, true, false⟩ :=
  ⟨collide_c22_a_c25_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c21_c22_a : Collide n_c21 n_c22_a ⟨true, false, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 21 only, one under čl. 22 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c21_c22_a : GenuineConflictAt n_c21 n_c22_a ⟨true, false, false, true, false⟩ :=
  ⟨collide_c21_c22_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c21_c25_a : Collide n_c21 n_c25_a ⟨true, true, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 21 only, one under čl. 25 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c21_c25_a : GenuineConflictAt n_c21 n_c25_a ⟨true, true, true, false, false⟩ :=
  ⟨collide_c21_c25_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 25 tač. b and čl. 26 st. 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c25_b_c26_1 : ∀ s, ¬ Collide n_c25_b n_c26_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 25 tač. a and čl. 26 st. 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c25_a_c26_1 : ∀ s, ¬ Collide n_c25_a n_c26_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 21 and čl. 26 st. 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c21_c26_1 : ∀ s, ¬ Collide n_c21 n_c26_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.MsrKlaseSastav
