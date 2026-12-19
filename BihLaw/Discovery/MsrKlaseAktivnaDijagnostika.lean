import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.MsrKlaseAktivnaDijagnostika

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/msr-klase-aktivna-dijagnostika.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o medicinskim sredstvima (4/10, 21/22) čl. 17 st. 2 and čl. 18 st. 1 (Pravila 9 and 10): the class of an active device for supplying or exchanging energy and of an active diagnostic device.

* act: Pravilnik o medicinskim sredstvima, Službeni glasnik BiH 4/10, 21/22; jurisdiction `state`, rank `bylaw`;
  version: 4/10 with 21/22 applied (čl. 5 st. 4 inserted and čl. 8 replaced by 21/22); not an official consolidated text.
* situation: An active medical device, by six yes/no facts: whether it is intended to supply or exchange energy (čl. 17 st. 2); whether its use is risky for patients (čl. 17 st. 2 tač. b); whether it belongs to ultrasound diagnostics, the monitoring of physiological signals, or therapeutic and diagnostic radiology (čl. 18 st. 1); whether it is intended to supply energy the body is to absorb (čl. 18 st. 1 tač. a 1); whether it is intended to emit ionising radiation for diagnostic or therapeutic radiology (tač. b 1); whether it is intended to monitor vital functions whose changes could endanger the patient (tač. b 2). Independent here; which combinations occur is read by hand.
* measures: .
* feature `energija` (yes/no): aktivno sredstvo namijenjeno za dovod ili izmjenu energije (čl. 17 st. 2) (čl. 17 st. 2: "Sva aktivna medicinska sredstva koja su namijenjena za dovod ili izmjenu energije").
* feature `rizicno` (yes/no): upotreba sredstva je za bolesnike rizična (čl. 17 st. 2 tač. b) (čl. 17 st. 2 tač. b: "Medicinska sredstva čija je upotreba za bolesnike rizična").
* feature `dijagnostika` (yes/no): aktivno sredstvo spada u područje ultrazvučne dijagnostike, praćenja fizioloških signala ili terapeutske i dijagnostičke radiologije (čl. 18 st. 1) (čl. 18 st. 1: "koja spadaju u područje ultrazvučne dijagnostike, praćenje fizioloških signala, u području terapeutske i dijagnostičke radiologije").
* feature `apsorpcija` (yes/no): sredstvo je namijenjeno za dovođenje energije koju ljudsko tijelo treba apsorbirati (čl. 18 st. 1 tač. a 1) (čl. 18 st. 1 tač. a: "ako su namijenjena za dovođenje energije koju ljudsko tijelo treba apsorbirati").
* feature `zracenje` (yes/no): sredstvo je namijenjeno za davanje jonizirajućeg zračenja (čl. 18 st. 1 tač. b 1) (čl. 18 st. 1 tač. b: "ako su namijenjena za davanje jonizirajućeg zračenja").
* feature `vitalno` (yes/no): sredstvo je namijenjeno za nadzor značajnih životnih funkcija (čl. 18 st. 1 tač. b 2) (čl. 18 st. 1 tač. b: "ako su namijenjena za nadzor značajnih životnih funkcija").
* the search runs once per feature assignment (64, `assignments`), each a threshold grid.
* no gap search: a part of the classification rules; an active device none of these rules covers is classified by Rule 12 (čl. 20, class I: every active device not covered by the earlier rules), so the act has no gap here.
* reading: The outcome is the class of risk of čl. 4 st. 1 ('Medicinska se sredstva prema stupnju rizika za korisnika klasificiraju na: a) Klasu I … d) Klasu III'), read as exclusive values (Outcomes.exact): a device is in one class, which decides the documents of its entry in the register (čl. 59–68); the manufacturer classifies it (čl. 8 st. 8: 'Proizvođač uzima u obzir sva pravila razvrstavanja').
* reading: čl. 8 st. 7 (21/22) is an express priority rule the grid does not take, because it orders outcomes, not conditions: 'U slučaju da za isto medicinsko sredstva vrijedi više pravila s obzirom na namjenu i način djelovanja koje navodi proizvođač primjenjuju se najstroža pravila koja imaju za posljedicu razvrstavanje u višu klasu' (and st. 4 for a device not meant for one part of the body). The classes rise from I to III (čl. 4 st. 1, by degree of risk). Every raw collision is reread against it: the grid's verdict ('genuine' for crossing conditions, 'settled' for a strictly narrower one) is the verdict without čl. 8 st. 7. Read here: 'više pravila' are the act's numbered rules ('PRAVILO 1' … 'PRAVILO 18', the headings of čl. 9–26), so st. 7 orders a collision between two rules and the items of one rule are read together first (their own 'osim', 'u svim drugim slučajevima' and the narrower item); the wider reading, that every item is a rule for st. 7, is weighed for each collision within one rule.
* reading: The situation type is the active device (čl. 4 st. 2 tač. c; the headings of Rules 9–12, čl. 17–20, each 'Aktivna medicinska sredstva …'); the restriction applies to every rule alike.
* reading: čl. 17 st. 2 tač. a lists five kinds of device by the energy they work with (stimulators, phototherapy, heating pads and cryosurgery, motor dermatomes and dental drills, hearing devices) without 'kao što su'; they are read as the kinds of the lead-in's devices, so tač. a covers every active device for supplying or exchanging energy, and tač. b (those whose use is risky for patients) is its narrower case, as Rule 9 of Directive 93/42/EEC has it ('unless … potentially hazardous'). On the reading that tač. a covers only its five kinds, the collisions of tač. a with other rules shrink to those kinds.
* reading: čl. 18 st. 1 tač. b 2 adds 'kod kojih je priroda promjena takva da bi mogla ugroziti bolesnika' to the vital functions; it is read as describing which functions are vital, part of the one fact.
* not modelled (unsupported): čl. 20, "sva aktivna medicinska sredstva koja nisu obuhvaćena u ranijim pravilima": Rule 12 classifies the active devices no earlier rule covers (class I); by its words it cannot collide with an earlier rule, and its items are examples. Not on the grid (it would need every earlier rule's features as false).
* not modelled (unsupported): čl. 18 st. 1 tač. a, "ako su namijenjena za in vivo prikaz izgleda radiofarmaka": the second and third alternatives of tač. a (in vivo imaging of radiopharmaceuticals; direct diagnosis or monitoring, 'ako omogućuju istovremeno dijagnozu') are not on the grid, to keep it to six features; read by hand: each gives IIa within the diagnostic area, the class tač. a 1 gives, so their collisions are those of tač. a 1 (with tač. b, decided within the rule by tač. b as the riskier case, and with Rule 9 tač. b by čl. 8 st. 7).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.MsrKlaseAktivnaDijagnostika

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- aktivno sredstvo namijenjeno za dovod ili izmjenu energije (čl. 17 st. 2) (čl. 17 st. 2: "Sva aktivna medicinska sredstva koja su namijenjena za dovod ili izmjenu energije") -/
  energija : Bool
  /-- upotreba sredstva je za bolesnike rizična (čl. 17 st. 2 tač. b) (čl. 17 st. 2 tač. b: "Medicinska sredstva čija je upotreba za bolesnike rizična") -/
  rizicno : Bool
  /-- aktivno sredstvo spada u područje ultrazvučne dijagnostike, praćenja fizioloških signala ili terapeutske i dijagnostičke radiologije (čl. 18 st. 1) (čl. 18 st. 1: "koja spadaju u područje ultrazvučne dijagnostike, praćenje fizioloških signala, u području terapeutske i dijagnostičke radiologije") -/
  dijagnostika : Bool
  /-- sredstvo je namijenjeno za dovođenje energije koju ljudsko tijelo treba apsorbirati (čl. 18 st. 1 tač. a 1) (čl. 18 st. 1 tač. a: "ako su namijenjena za dovođenje energije koju ljudsko tijelo treba apsorbirati") -/
  apsorpcija : Bool
  /-- sredstvo je namijenjeno za davanje jonizirajućeg zračenja (čl. 18 st. 1 tač. b 1) (čl. 18 st. 1 tač. b: "ako su namijenjena za davanje jonizirajućeg zračenja") -/
  zracenje : Bool
  /-- sredstvo je namijenjeno za nadzor značajnih životnih funkcija (čl. 18 st. 1 tač. b 2) (čl. 18 st. 1 tač. b: "ako su namijenjena za nadzor značajnih životnih funkcija") -/
  vitalno : Bool
  deriving DecidableEq, Repr

/-- energija = false, rizicno = false, dijagnostika = false, apsorpcija = false, zracenje = false, vitalno = false -/
def a0 : Features := ⟨false, false, false, false, false, false⟩
/-- energija = false, rizicno = false, dijagnostika = false, apsorpcija = false, zracenje = false, vitalno = true -/
def a1 : Features := ⟨false, false, false, false, false, true⟩
/-- energija = false, rizicno = false, dijagnostika = false, apsorpcija = false, zracenje = true, vitalno = false -/
def a2 : Features := ⟨false, false, false, false, true, false⟩
/-- energija = false, rizicno = false, dijagnostika = false, apsorpcija = false, zracenje = true, vitalno = true -/
def a3 : Features := ⟨false, false, false, false, true, true⟩
/-- energija = false, rizicno = false, dijagnostika = false, apsorpcija = true, zracenje = false, vitalno = false -/
def a4 : Features := ⟨false, false, false, true, false, false⟩
/-- energija = false, rizicno = false, dijagnostika = false, apsorpcija = true, zracenje = false, vitalno = true -/
def a5 : Features := ⟨false, false, false, true, false, true⟩
/-- energija = false, rizicno = false, dijagnostika = false, apsorpcija = true, zracenje = true, vitalno = false -/
def a6 : Features := ⟨false, false, false, true, true, false⟩
/-- energija = false, rizicno = false, dijagnostika = false, apsorpcija = true, zracenje = true, vitalno = true -/
def a7 : Features := ⟨false, false, false, true, true, true⟩
/-- energija = false, rizicno = false, dijagnostika = true, apsorpcija = false, zracenje = false, vitalno = false -/
def a8 : Features := ⟨false, false, true, false, false, false⟩
/-- energija = false, rizicno = false, dijagnostika = true, apsorpcija = false, zracenje = false, vitalno = true -/
def a9 : Features := ⟨false, false, true, false, false, true⟩
/-- energija = false, rizicno = false, dijagnostika = true, apsorpcija = false, zracenje = true, vitalno = false -/
def a10 : Features := ⟨false, false, true, false, true, false⟩
/-- energija = false, rizicno = false, dijagnostika = true, apsorpcija = false, zracenje = true, vitalno = true -/
def a11 : Features := ⟨false, false, true, false, true, true⟩
/-- energija = false, rizicno = false, dijagnostika = true, apsorpcija = true, zracenje = false, vitalno = false -/
def a12 : Features := ⟨false, false, true, true, false, false⟩
/-- energija = false, rizicno = false, dijagnostika = true, apsorpcija = true, zracenje = false, vitalno = true -/
def a13 : Features := ⟨false, false, true, true, false, true⟩
/-- energija = false, rizicno = false, dijagnostika = true, apsorpcija = true, zracenje = true, vitalno = false -/
def a14 : Features := ⟨false, false, true, true, true, false⟩
/-- energija = false, rizicno = false, dijagnostika = true, apsorpcija = true, zracenje = true, vitalno = true -/
def a15 : Features := ⟨false, false, true, true, true, true⟩
/-- energija = false, rizicno = true, dijagnostika = false, apsorpcija = false, zracenje = false, vitalno = false -/
def a16 : Features := ⟨false, true, false, false, false, false⟩
/-- energija = false, rizicno = true, dijagnostika = false, apsorpcija = false, zracenje = false, vitalno = true -/
def a17 : Features := ⟨false, true, false, false, false, true⟩
/-- energija = false, rizicno = true, dijagnostika = false, apsorpcija = false, zracenje = true, vitalno = false -/
def a18 : Features := ⟨false, true, false, false, true, false⟩
/-- energija = false, rizicno = true, dijagnostika = false, apsorpcija = false, zracenje = true, vitalno = true -/
def a19 : Features := ⟨false, true, false, false, true, true⟩
/-- energija = false, rizicno = true, dijagnostika = false, apsorpcija = true, zracenje = false, vitalno = false -/
def a20 : Features := ⟨false, true, false, true, false, false⟩
/-- energija = false, rizicno = true, dijagnostika = false, apsorpcija = true, zracenje = false, vitalno = true -/
def a21 : Features := ⟨false, true, false, true, false, true⟩
/-- energija = false, rizicno = true, dijagnostika = false, apsorpcija = true, zracenje = true, vitalno = false -/
def a22 : Features := ⟨false, true, false, true, true, false⟩
/-- energija = false, rizicno = true, dijagnostika = false, apsorpcija = true, zracenje = true, vitalno = true -/
def a23 : Features := ⟨false, true, false, true, true, true⟩
/-- energija = false, rizicno = true, dijagnostika = true, apsorpcija = false, zracenje = false, vitalno = false -/
def a24 : Features := ⟨false, true, true, false, false, false⟩
/-- energija = false, rizicno = true, dijagnostika = true, apsorpcija = false, zracenje = false, vitalno = true -/
def a25 : Features := ⟨false, true, true, false, false, true⟩
/-- energija = false, rizicno = true, dijagnostika = true, apsorpcija = false, zracenje = true, vitalno = false -/
def a26 : Features := ⟨false, true, true, false, true, false⟩
/-- energija = false, rizicno = true, dijagnostika = true, apsorpcija = false, zracenje = true, vitalno = true -/
def a27 : Features := ⟨false, true, true, false, true, true⟩
/-- energija = false, rizicno = true, dijagnostika = true, apsorpcija = true, zracenje = false, vitalno = false -/
def a28 : Features := ⟨false, true, true, true, false, false⟩
/-- energija = false, rizicno = true, dijagnostika = true, apsorpcija = true, zracenje = false, vitalno = true -/
def a29 : Features := ⟨false, true, true, true, false, true⟩
/-- energija = false, rizicno = true, dijagnostika = true, apsorpcija = true, zracenje = true, vitalno = false -/
def a30 : Features := ⟨false, true, true, true, true, false⟩
/-- energija = false, rizicno = true, dijagnostika = true, apsorpcija = true, zracenje = true, vitalno = true -/
def a31 : Features := ⟨false, true, true, true, true, true⟩
/-- energija = true, rizicno = false, dijagnostika = false, apsorpcija = false, zracenje = false, vitalno = false -/
def a32 : Features := ⟨true, false, false, false, false, false⟩
/-- energija = true, rizicno = false, dijagnostika = false, apsorpcija = false, zracenje = false, vitalno = true -/
def a33 : Features := ⟨true, false, false, false, false, true⟩
/-- energija = true, rizicno = false, dijagnostika = false, apsorpcija = false, zracenje = true, vitalno = false -/
def a34 : Features := ⟨true, false, false, false, true, false⟩
/-- energija = true, rizicno = false, dijagnostika = false, apsorpcija = false, zracenje = true, vitalno = true -/
def a35 : Features := ⟨true, false, false, false, true, true⟩
/-- energija = true, rizicno = false, dijagnostika = false, apsorpcija = true, zracenje = false, vitalno = false -/
def a36 : Features := ⟨true, false, false, true, false, false⟩
/-- energija = true, rizicno = false, dijagnostika = false, apsorpcija = true, zracenje = false, vitalno = true -/
def a37 : Features := ⟨true, false, false, true, false, true⟩
/-- energija = true, rizicno = false, dijagnostika = false, apsorpcija = true, zracenje = true, vitalno = false -/
def a38 : Features := ⟨true, false, false, true, true, false⟩
/-- energija = true, rizicno = false, dijagnostika = false, apsorpcija = true, zracenje = true, vitalno = true -/
def a39 : Features := ⟨true, false, false, true, true, true⟩
/-- energija = true, rizicno = false, dijagnostika = true, apsorpcija = false, zracenje = false, vitalno = false -/
def a40 : Features := ⟨true, false, true, false, false, false⟩
/-- energija = true, rizicno = false, dijagnostika = true, apsorpcija = false, zracenje = false, vitalno = true -/
def a41 : Features := ⟨true, false, true, false, false, true⟩
/-- energija = true, rizicno = false, dijagnostika = true, apsorpcija = false, zracenje = true, vitalno = false -/
def a42 : Features := ⟨true, false, true, false, true, false⟩
/-- energija = true, rizicno = false, dijagnostika = true, apsorpcija = false, zracenje = true, vitalno = true -/
def a43 : Features := ⟨true, false, true, false, true, true⟩
/-- energija = true, rizicno = false, dijagnostika = true, apsorpcija = true, zracenje = false, vitalno = false -/
def a44 : Features := ⟨true, false, true, true, false, false⟩
/-- energija = true, rizicno = false, dijagnostika = true, apsorpcija = true, zracenje = false, vitalno = true -/
def a45 : Features := ⟨true, false, true, true, false, true⟩
/-- energija = true, rizicno = false, dijagnostika = true, apsorpcija = true, zracenje = true, vitalno = false -/
def a46 : Features := ⟨true, false, true, true, true, false⟩
/-- energija = true, rizicno = false, dijagnostika = true, apsorpcija = true, zracenje = true, vitalno = true -/
def a47 : Features := ⟨true, false, true, true, true, true⟩
/-- energija = true, rizicno = true, dijagnostika = false, apsorpcija = false, zracenje = false, vitalno = false -/
def a48 : Features := ⟨true, true, false, false, false, false⟩
/-- energija = true, rizicno = true, dijagnostika = false, apsorpcija = false, zracenje = false, vitalno = true -/
def a49 : Features := ⟨true, true, false, false, false, true⟩
/-- energija = true, rizicno = true, dijagnostika = false, apsorpcija = false, zracenje = true, vitalno = false -/
def a50 : Features := ⟨true, true, false, false, true, false⟩
/-- energija = true, rizicno = true, dijagnostika = false, apsorpcija = false, zracenje = true, vitalno = true -/
def a51 : Features := ⟨true, true, false, false, true, true⟩
/-- energija = true, rizicno = true, dijagnostika = false, apsorpcija = true, zracenje = false, vitalno = false -/
def a52 : Features := ⟨true, true, false, true, false, false⟩
/-- energija = true, rizicno = true, dijagnostika = false, apsorpcija = true, zracenje = false, vitalno = true -/
def a53 : Features := ⟨true, true, false, true, false, true⟩
/-- energija = true, rizicno = true, dijagnostika = false, apsorpcija = true, zracenje = true, vitalno = false -/
def a54 : Features := ⟨true, true, false, true, true, false⟩
/-- energija = true, rizicno = true, dijagnostika = false, apsorpcija = true, zracenje = true, vitalno = true -/
def a55 : Features := ⟨true, true, false, true, true, true⟩
/-- energija = true, rizicno = true, dijagnostika = true, apsorpcija = false, zracenje = false, vitalno = false -/
def a56 : Features := ⟨true, true, true, false, false, false⟩
/-- energija = true, rizicno = true, dijagnostika = true, apsorpcija = false, zracenje = false, vitalno = true -/
def a57 : Features := ⟨true, true, true, false, false, true⟩
/-- energija = true, rizicno = true, dijagnostika = true, apsorpcija = false, zracenje = true, vitalno = false -/
def a58 : Features := ⟨true, true, true, false, true, false⟩
/-- energija = true, rizicno = true, dijagnostika = true, apsorpcija = false, zracenje = true, vitalno = true -/
def a59 : Features := ⟨true, true, true, false, true, true⟩
/-- energija = true, rizicno = true, dijagnostika = true, apsorpcija = true, zracenje = false, vitalno = false -/
def a60 : Features := ⟨true, true, true, true, false, false⟩
/-- energija = true, rizicno = true, dijagnostika = true, apsorpcija = true, zracenje = false, vitalno = true -/
def a61 : Features := ⟨true, true, true, true, false, true⟩
/-- energija = true, rizicno = true, dijagnostika = true, apsorpcija = true, zracenje = true, vitalno = false -/
def a62 : Features := ⟨true, true, true, true, true, false⟩
/-- energija = true, rizicno = true, dijagnostika = true, apsorpcija = true, zracenje = true, vitalno = true -/
def a63 : Features := ⟨true, true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31, a32, a33, a34, a35, a36, a37, a38, a39, a40, a41, a42, a43, a44, a45, a46, a47, a48, a49, a50, a51, a52, a53, a54, a55, a56, a57, a58, a59, a60, a61, a62, a63], fun f => by cases f with | mk x0 x1 x2 x3 x4 x5 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> cases x5 <;> decide⟩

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

/-- čl. 17 st. 2 tač. a, its own conditions: "a) Klasu IIa, 1) stimulatori rada mišića" -/
def c17_2_a : FRule Features Outcome :=
  ⟨"čl. 17 st. 2 tač. a", [⟨fun f => decide (f.energija = true), .always⟩], Outcome.klasaIIa⟩
def g17_2_a : FRule Features Outcome := c17_2_a
/-- čl. 17 st. 2 tač. b, its own conditions: "b) Klasu IIb, Medicinska sredstva čija je upotreba za bolesnike rizična, a djeluju na bazi:" -/
def c17_2_b : FRule Features Outcome :=
  ⟨"čl. 17 st. 2 tač. b", [⟨fun f => decide (f.energija = true) && decide (f.rizicno = true), .always⟩], Outcome.klasaIIb⟩
def g17_2_b : FRule Features Outcome := c17_2_b
/-- čl. 18 st. 1 tač. a, its own conditions: "a) Klasu IIa: 1) ako su namijenjena za dovođenje energije koju ljudsko tijelo treba apsorbirati" -/
def c18_1_a : FRule Features Outcome :=
  ⟨"čl. 18 st. 1 tač. a", [⟨fun f => decide (f.dijagnostika = true) && decide (f.apsorpcija = true), .always⟩], Outcome.klasaIIa⟩
def g18_1_a : FRule Features Outcome := c18_1_a
/-- čl. 18 st. 1 tač. b, its own conditions: "b) Klasu IIB: 1) ako su namijenjena za davanje jonizirajućeg zračenja" | "2) ako su namijenjena za nadzor značajnih životnih funkcija, kod kojih je priroda promjena takva da bi mogla ugroziti bolesnika" -/
def c18_1_b : FRule Features Outcome :=
  ⟨"čl. 18 st. 1 tač. b", [⟨fun f => decide (f.dijagnostika = true) && decide (f.zracenje = true), .always⟩, ⟨fun f => decide (f.dijagnostika = true) && decide (f.vitalno = true), .always⟩], Outcome.klasaIIb⟩
def g18_1_b : FRule Features Outcome := c18_1_b

def rules : List (FRule Features Outcome) :=
  [g17_2_a, g17_2_b, g18_1_a, g18_1_b]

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

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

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

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: no two rules give different outcomes for any value. -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) = .none := by decide

/-- Text, a26: no two rules give different outcomes for any value. -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) = .none := by decide

/-- Text, a27: no two rules give different outcomes for any value. -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) = .none := by decide

/-- Text, a28: no two rules give different outcomes for any value. -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) = .none := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

/-- Text, a32: no two rules give different outcomes for any value. -/
theorem text_overlaps_32 : checkOverlaps (Text.schedule.at a32) = .none := by decide

/-- Text, a33: no two rules give different outcomes for any value. -/
theorem text_overlaps_33 : checkOverlaps (Text.schedule.at a33) = .none := by decide

/-- Text, a34: no two rules give different outcomes for any value. -/
theorem text_overlaps_34 : checkOverlaps (Text.schedule.at a34) = .none := by decide

/-- Text, a35: no two rules give different outcomes for any value. -/
theorem text_overlaps_35 : checkOverlaps (Text.schedule.at a35) = .none := by decide

/-- Text, a36: no two rules give different outcomes for any value. -/
theorem text_overlaps_36 : checkOverlaps (Text.schedule.at a36) = .none := by decide

/-- Text, a37: no two rules give different outcomes for any value. -/
theorem text_overlaps_37 : checkOverlaps (Text.schedule.at a37) = .none := by decide

/-- Text, a38: no two rules give different outcomes for any value. -/
theorem text_overlaps_38 : checkOverlaps (Text.schedule.at a38) = .none := by decide

/-- Text, a39: no two rules give different outcomes for any value. -/
theorem text_overlaps_39 : checkOverlaps (Text.schedule.at a39) = .none := by decide

/-- Text, a40: no two rules give different outcomes for any value. -/
theorem text_overlaps_40 : checkOverlaps (Text.schedule.at a40) = .none := by decide

/-- Text, a41: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_41 : checkOverlaps (Text.schedule.at a41) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a42: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_42 : checkOverlaps (Text.schedule.at a42) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a43: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_43 : checkOverlaps (Text.schedule.at a43) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a44: no two rules give different outcomes for any value. -/
theorem text_overlaps_44 : checkOverlaps (Text.schedule.at a44) = .none := by decide

/-- Text, a45: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_45 : checkOverlaps (Text.schedule.at a45) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

/-- Text, a46: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_46 : checkOverlaps (Text.schedule.at a46) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

/-- Text, a47: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_47 : checkOverlaps (Text.schedule.at a47) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

/-- Text, a48: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_48 : checkOverlaps (Text.schedule.at a48) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_49 : checkOverlaps (Text.schedule.at a49) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a50: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_50 : checkOverlaps (Text.schedule.at a50) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a51: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_51 : checkOverlaps (Text.schedule.at a51) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a52: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_52 : checkOverlaps (Text.schedule.at a52) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_53 : checkOverlaps (Text.schedule.at a53) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a54: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_54 : checkOverlaps (Text.schedule.at a54) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a55: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_55 : checkOverlaps (Text.schedule.at a55) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a56: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_56 : checkOverlaps (Text.schedule.at a56) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_57 : checkOverlaps (Text.schedule.at a57) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a58: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_58 : checkOverlaps (Text.schedule.at a58) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a59: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_59 : checkOverlaps (Text.schedule.at a59) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a")] := by decide

/-- Text, a60: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_60 : checkOverlaps (Text.schedule.at a60) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 17 st. 2 tač. b", "čl. 18 st. 1 tač. a"),
      ([], "čl. 18 st. 1 tač. a", "čl. 17 st. 2 tač. b")] := by decide

/-- Text, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_61 : checkOverlaps (Text.schedule.at a61) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 17 st. 2 tač. b", "čl. 18 st. 1 tač. a"),
      ([], "čl. 18 st. 1 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

/-- Text, a62: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_62 : checkOverlaps (Text.schedule.at a62) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 17 st. 2 tač. b", "čl. 18 st. 1 tač. a"),
      ([], "čl. 18 st. 1 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

/-- Text, a63: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_63 : checkOverlaps (Text.schedule.at a63) =
    .found [([], "čl. 17 st. 2 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 17 st. 2 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 17 st. 2 tač. b", "čl. 18 st. 1 tač. a"),
      ([], "čl. 18 st. 1 tač. a", "čl. 17 st. 2 tač. b"),
      ([], "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"),
      ([], "čl. 18 st. 1 tač. b", "čl. 17 st. 2 tač. a"),
      ([], "čl. 18 st. 1 tač. b", "čl. 18 st. 1 tač. a")] := by decide

theorem text_reach_c17_2_a : Text.g17_2_a.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_2_a.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_2_b : Text.g17_2_b.Holds a48 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_2_b.cond a48) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_1_a : Text.g18_1_a.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_1_a.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_1_b : Text.g18_1_b.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_1_b.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An active medical device, by six yes/no facts: whether it is intended to supply or exchange energy (čl. 17 st. 2); whether its use is risky for patients (čl. 17 st. 2 tač. b); whether it belongs to ultrasound diagnostics, the monitoring of physiological signals, or therapeutic and diagnostic radiology (čl. 18 st. 1); whether it is intended to supply energy the body is to absorb (čl. 18 st. 1 tač. a 1); whether it is intended to emit ionising radiation for diagnostic or therapeutic radiology (tač. b 1); whether it is intended to monitor vital functions whose changes could endanger the patient (tač. b 2). Independent here; which combinations occur is read by hand. -/
structure Device where
  /-- aktivno sredstvo namijenjeno za dovod ili izmjenu energije (čl. 17 st. 2) -/
  energija : Bool
  /-- upotreba sredstva je za bolesnike rizična (čl. 17 st. 2 tač. b) -/
  rizicno : Bool
  /-- aktivno sredstvo spada u područje ultrazvučne dijagnostike, praćenja fizioloških signala ili terapeutske i dijagnostičke radiologije (čl. 18 st. 1) -/
  dijagnostika : Bool
  /-- sredstvo je namijenjeno za dovođenje energije koju ljudsko tijelo treba apsorbirati (čl. 18 st. 1 tač. a 1) -/
  apsorpcija : Bool
  /-- sredstvo je namijenjeno za davanje jonizirajućeg zračenja (čl. 18 st. 1 tač. b 1) -/
  zracenje : Bool
  /-- sredstvo je namijenjeno za nadzor značajnih životnih funkcija (čl. 18 st. 1 tač. b 2) -/
  vitalno : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Device`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Device where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Device`. -/
def feat (s : Device) : Features := ⟨s.energija, s.rizicno, s.dijagnostika, s.apsorpcija, s.zracenje, s.vitalno⟩

/-- čl. 18 st. 1 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c18_1_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 18 st. 1 tač. a") Text.c18_1_a []

/-- čl. 18 st. 1 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c18_1_b : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 18 st. 1 tač. b") Text.c18_1_b []

/-- čl. 17 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c17_2_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 17 st. 2 tač. a") Text.c17_2_a []

/-- čl. 17 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c17_2_b : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 17 st. 2 tač. b") Text.c17_2_b []

theorem collide_c18_1_a_c18_1_b : Collide n_c18_1_a n_c18_1_b ⟨false, false, true, true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 18 st. 1 tač. a only, one under čl. 18 st. 1 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c18_1_a_c18_1_b : GenuineConflictAt n_c18_1_a n_c18_1_b ⟨false, false, true, true, false, true⟩ :=
  ⟨collide_c18_1_a_c18_1_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c17_2_a_c18_1_b : Collide n_c17_2_a n_c18_1_b ⟨true, false, true, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 17 st. 2 tač. a only, one under čl. 18 st. 1 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c17_2_a_c18_1_b : GenuineConflictAt n_c17_2_a n_c18_1_b ⟨true, false, true, false, false, true⟩ :=
  ⟨collide_c17_2_a_c18_1_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c17_2_a_c17_2_b : Collide n_c17_2_a n_c17_2_b ⟨true, true, false, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 17 st. 2 tač. b is strictly narrower than čl. 17 st. 2 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c17_2_a_c17_2_b : Settled n_c17_2_b n_c17_2_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c17_2_a_c17_2_b : ¬ GenuineConflict n_c17_2_a n_c17_2_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c17_2_a_c17_2_b)

theorem collide_c17_2_b_c18_1_a : Collide n_c17_2_b n_c18_1_a ⟨true, true, true, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 17 st. 2 tač. b only, one under čl. 18 st. 1 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c17_2_b_c18_1_a : GenuineConflictAt n_c17_2_b n_c18_1_a ⟨true, true, true, true, false, false⟩ :=
  ⟨collide_c17_2_b_c18_1_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.MsrKlaseAktivnaDijagnostika
