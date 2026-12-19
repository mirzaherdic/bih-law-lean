import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zlms66

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zlms-66.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o lijekovima i medicinskim sredstvima (58/08) čl. 66 st. 3, 7 and 8: which body approves the import of a medicine without a marketing authorisation, by the purpose of the import and a state of emergency.

* act: Zakon o lijekovima i medicinskim sredstvima, Službeni glasnik BiH 58/08; jurisdiction `state`, rank `law`;
  version: 58/08 as published (no amending act found by MH-636).
* situation: One import of a medicine that has no marketing authorisation in BiH, by six yes/no facts: urgent import for individual treatment on a health institution's proposal (st. 3 tač. a); urgently needed import of limited quantities necessary to protect the population's health, on a health institution's proposal (tač. b); urgent import of medicines of humanitarian origin (tač. c); import of medicines needed for scientific research (tač. d); a state of emergency declared by the Council of Ministers, the medicines being necessary to prevent or remedy its consequences (st. 7); import of quantities needed for testing in the procedure for a marketing authorisation (st. 8). Independent here; which combinations occur is read by hand.
* measures: .
* feature `pojedinacno` (yes/no): hitan uvoz za potrebe pojedinačnog liječenja (čl. 66 st. 3 tač. a) (čl. 66 st. 3 tač. a: "hitnog uvoza za potrebe pojedinačnog liječenja").
* feature `ogranicene` (yes/no): hitno potreban uvoz ograničenih količina neophodnih za zaštitu zdravlja stanovništva (tač. b) (čl. 66 st. 3 tač. b: "hitno potrebnog uvoza ograničenih količina lijekova koji nemaju dozvolu za stavljanje u promet, a neophodni su za zaštitu zdravlja stanovništva").
* feature `humanitarno` (yes/no): hitan uvoz lijekova humanitarnog porijekla (tač. c) (čl. 66 st. 3 tač. c: "hitnog uvoza lijekova humanitarnog porijekla").
* feature `naucno` (yes/no): uvoz lijekova potrebnih za naučnoistraživački rad (tač. d) (čl. 66 st. 3 tač. d: "uvoza lijekova potrebnih za naučnoistraživački rad").
* feature `vanredno` (yes/no): Vijeće ministara BiH proglasilo je vanredno stanje, a lijekovi su neophodni za prevenciju ili otklanjanje njegovih posljedica (čl. 66 st. 7) (čl. 66 st. 7: "ukoliko Vijeće ministara BiH proglasi vanredno stanje").
* feature `ispitivanje` (yes/no): uvoz u količinama neophodnim za ispitivanje u postupku za davanje dozvole za stavljanje lijeka u promet (čl. 66 st. 8) (čl. 66 st. 8: "Uvoz lijeka u količinama neophodnim za ispitivanje u postupku za davanje dozvole za stavljanje lijeka u promet").
* the search runs once per feature assignment (64, `assignments`), each a threshold grid.
* no gap search: the law names the cases in which an unauthorised medicine may be imported (st. 3, 7, 8); an import outside them is not approved by anyone (čl. 66 st. 1–2 cover authorised medicines), which is the rule, not a gap.
* exception read: čl. 66 st. 3 does not apply where vanredno = true (čl. 66 st. 7: "Izuzetno od propisanog odredbom stava (3) ovog člana"): čl. 66 st. 7 opens with 'Izuzetno od propisanog odredbom stava (3) ovog člana': when the Council of Ministers has declared a state of emergency, the import of unauthorised medicines needed for it is approved by the Agency, not under st. 3
* reading: The outcome is the body that approves one import, read as exclusive values (Outcomes.exact): 'mogu odobriti' (st. 3), 'može odobriti' (st. 7) and 'odobrava' (st. 8) are read as giving the competence to decide on the approval to one body; read as permissions, the competences of st. 3 and st. 7 would never collide (two permissions do not clash), and only st. 8 ('odobrava') could collide with st. 3.
* reading: čl. 66 st. 7 opens with 'Izuzetno od propisanog odredbom stava (3) ovog člana': when the Council of Ministers has declared a state of emergency, the import of unauthorised medicines needed for it is approved by the Agency, not under st. 3.
* reading: st. 7's further conditions (the joint proposal of the entity ministries of health and the Brčko health department; the medicines being necessary for the emergency) are read with the declared emergency as one fact; an import in an emergency of a medicine not needed for it stays under st. 3.
* reading: The four cases of st. 3 are one rule with alternatives (`or`), the items a) to d).
* not modelled (unsupported): čl. 66 st. 2, "uvoznik lijeka dužan je od Agencije pribaviti dozvolu za uvoz rizičnih lijekova": the import of authorised high-risk medicines (an exception to st. 1, for medicines with a marketing authorisation), not an unauthorised medicine; read by hand: a high-risk medicine without an authorisation is approved under st. 3, 7 or 8, and st. 9 leaves the list and the procedures to the minister.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zlms66

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- hitan uvoz za potrebe pojedinačnog liječenja (čl. 66 st. 3 tač. a) (čl. 66 st. 3 tač. a: "hitnog uvoza za potrebe pojedinačnog liječenja") -/
  pojedinacno : Bool
  /-- hitno potreban uvoz ograničenih količina neophodnih za zaštitu zdravlja stanovništva (tač. b) (čl. 66 st. 3 tač. b: "hitno potrebnog uvoza ograničenih količina lijekova koji nemaju dozvolu za stavljanje u promet, a neophodni su za zaštitu zdravlja stanovništva") -/
  ogranicene : Bool
  /-- hitan uvoz lijekova humanitarnog porijekla (tač. c) (čl. 66 st. 3 tač. c: "hitnog uvoza lijekova humanitarnog porijekla") -/
  humanitarno : Bool
  /-- uvoz lijekova potrebnih za naučnoistraživački rad (tač. d) (čl. 66 st. 3 tač. d: "uvoza lijekova potrebnih za naučnoistraživački rad") -/
  naucno : Bool
  /-- Vijeće ministara BiH proglasilo je vanredno stanje, a lijekovi su neophodni za prevenciju ili otklanjanje njegovih posljedica (čl. 66 st. 7) (čl. 66 st. 7: "ukoliko Vijeće ministara BiH proglasi vanredno stanje") -/
  vanredno : Bool
  /-- uvoz u količinama neophodnim za ispitivanje u postupku za davanje dozvole za stavljanje lijeka u promet (čl. 66 st. 8) (čl. 66 st. 8: "Uvoz lijeka u količinama neophodnim za ispitivanje u postupku za davanje dozvole za stavljanje lijeka u promet") -/
  ispitivanje : Bool
  deriving DecidableEq, Repr

/-- pojedinacno = false, ogranicene = false, humanitarno = false, naucno = false, vanredno = false, ispitivanje = false -/
def a0 : Features := ⟨false, false, false, false, false, false⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = false, naucno = false, vanredno = false, ispitivanje = true -/
def a1 : Features := ⟨false, false, false, false, false, true⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = false, naucno = false, vanredno = true, ispitivanje = false -/
def a2 : Features := ⟨false, false, false, false, true, false⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = false, naucno = false, vanredno = true, ispitivanje = true -/
def a3 : Features := ⟨false, false, false, false, true, true⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = false, naucno = true, vanredno = false, ispitivanje = false -/
def a4 : Features := ⟨false, false, false, true, false, false⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = false, naucno = true, vanredno = false, ispitivanje = true -/
def a5 : Features := ⟨false, false, false, true, false, true⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = false, naucno = true, vanredno = true, ispitivanje = false -/
def a6 : Features := ⟨false, false, false, true, true, false⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = false, naucno = true, vanredno = true, ispitivanje = true -/
def a7 : Features := ⟨false, false, false, true, true, true⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = true, naucno = false, vanredno = false, ispitivanje = false -/
def a8 : Features := ⟨false, false, true, false, false, false⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = true, naucno = false, vanredno = false, ispitivanje = true -/
def a9 : Features := ⟨false, false, true, false, false, true⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = true, naucno = false, vanredno = true, ispitivanje = false -/
def a10 : Features := ⟨false, false, true, false, true, false⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = true, naucno = false, vanredno = true, ispitivanje = true -/
def a11 : Features := ⟨false, false, true, false, true, true⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = true, naucno = true, vanredno = false, ispitivanje = false -/
def a12 : Features := ⟨false, false, true, true, false, false⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = true, naucno = true, vanredno = false, ispitivanje = true -/
def a13 : Features := ⟨false, false, true, true, false, true⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = true, naucno = true, vanredno = true, ispitivanje = false -/
def a14 : Features := ⟨false, false, true, true, true, false⟩
/-- pojedinacno = false, ogranicene = false, humanitarno = true, naucno = true, vanredno = true, ispitivanje = true -/
def a15 : Features := ⟨false, false, true, true, true, true⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = false, naucno = false, vanredno = false, ispitivanje = false -/
def a16 : Features := ⟨false, true, false, false, false, false⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = false, naucno = false, vanredno = false, ispitivanje = true -/
def a17 : Features := ⟨false, true, false, false, false, true⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = false, naucno = false, vanredno = true, ispitivanje = false -/
def a18 : Features := ⟨false, true, false, false, true, false⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = false, naucno = false, vanredno = true, ispitivanje = true -/
def a19 : Features := ⟨false, true, false, false, true, true⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = false, naucno = true, vanredno = false, ispitivanje = false -/
def a20 : Features := ⟨false, true, false, true, false, false⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = false, naucno = true, vanredno = false, ispitivanje = true -/
def a21 : Features := ⟨false, true, false, true, false, true⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = false, naucno = true, vanredno = true, ispitivanje = false -/
def a22 : Features := ⟨false, true, false, true, true, false⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = false, naucno = true, vanredno = true, ispitivanje = true -/
def a23 : Features := ⟨false, true, false, true, true, true⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = true, naucno = false, vanredno = false, ispitivanje = false -/
def a24 : Features := ⟨false, true, true, false, false, false⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = true, naucno = false, vanredno = false, ispitivanje = true -/
def a25 : Features := ⟨false, true, true, false, false, true⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = true, naucno = false, vanredno = true, ispitivanje = false -/
def a26 : Features := ⟨false, true, true, false, true, false⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = true, naucno = false, vanredno = true, ispitivanje = true -/
def a27 : Features := ⟨false, true, true, false, true, true⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = true, naucno = true, vanredno = false, ispitivanje = false -/
def a28 : Features := ⟨false, true, true, true, false, false⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = true, naucno = true, vanredno = false, ispitivanje = true -/
def a29 : Features := ⟨false, true, true, true, false, true⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = true, naucno = true, vanredno = true, ispitivanje = false -/
def a30 : Features := ⟨false, true, true, true, true, false⟩
/-- pojedinacno = false, ogranicene = true, humanitarno = true, naucno = true, vanredno = true, ispitivanje = true -/
def a31 : Features := ⟨false, true, true, true, true, true⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = false, naucno = false, vanredno = false, ispitivanje = false -/
def a32 : Features := ⟨true, false, false, false, false, false⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = false, naucno = false, vanredno = false, ispitivanje = true -/
def a33 : Features := ⟨true, false, false, false, false, true⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = false, naucno = false, vanredno = true, ispitivanje = false -/
def a34 : Features := ⟨true, false, false, false, true, false⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = false, naucno = false, vanredno = true, ispitivanje = true -/
def a35 : Features := ⟨true, false, false, false, true, true⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = false, naucno = true, vanredno = false, ispitivanje = false -/
def a36 : Features := ⟨true, false, false, true, false, false⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = false, naucno = true, vanredno = false, ispitivanje = true -/
def a37 : Features := ⟨true, false, false, true, false, true⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = false, naucno = true, vanredno = true, ispitivanje = false -/
def a38 : Features := ⟨true, false, false, true, true, false⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = false, naucno = true, vanredno = true, ispitivanje = true -/
def a39 : Features := ⟨true, false, false, true, true, true⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = true, naucno = false, vanredno = false, ispitivanje = false -/
def a40 : Features := ⟨true, false, true, false, false, false⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = true, naucno = false, vanredno = false, ispitivanje = true -/
def a41 : Features := ⟨true, false, true, false, false, true⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = true, naucno = false, vanredno = true, ispitivanje = false -/
def a42 : Features := ⟨true, false, true, false, true, false⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = true, naucno = false, vanredno = true, ispitivanje = true -/
def a43 : Features := ⟨true, false, true, false, true, true⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = true, naucno = true, vanredno = false, ispitivanje = false -/
def a44 : Features := ⟨true, false, true, true, false, false⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = true, naucno = true, vanredno = false, ispitivanje = true -/
def a45 : Features := ⟨true, false, true, true, false, true⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = true, naucno = true, vanredno = true, ispitivanje = false -/
def a46 : Features := ⟨true, false, true, true, true, false⟩
/-- pojedinacno = true, ogranicene = false, humanitarno = true, naucno = true, vanredno = true, ispitivanje = true -/
def a47 : Features := ⟨true, false, true, true, true, true⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = false, naucno = false, vanredno = false, ispitivanje = false -/
def a48 : Features := ⟨true, true, false, false, false, false⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = false, naucno = false, vanredno = false, ispitivanje = true -/
def a49 : Features := ⟨true, true, false, false, false, true⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = false, naucno = false, vanredno = true, ispitivanje = false -/
def a50 : Features := ⟨true, true, false, false, true, false⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = false, naucno = false, vanredno = true, ispitivanje = true -/
def a51 : Features := ⟨true, true, false, false, true, true⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = false, naucno = true, vanredno = false, ispitivanje = false -/
def a52 : Features := ⟨true, true, false, true, false, false⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = false, naucno = true, vanredno = false, ispitivanje = true -/
def a53 : Features := ⟨true, true, false, true, false, true⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = false, naucno = true, vanredno = true, ispitivanje = false -/
def a54 : Features := ⟨true, true, false, true, true, false⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = false, naucno = true, vanredno = true, ispitivanje = true -/
def a55 : Features := ⟨true, true, false, true, true, true⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = true, naucno = false, vanredno = false, ispitivanje = false -/
def a56 : Features := ⟨true, true, true, false, false, false⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = true, naucno = false, vanredno = false, ispitivanje = true -/
def a57 : Features := ⟨true, true, true, false, false, true⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = true, naucno = false, vanredno = true, ispitivanje = false -/
def a58 : Features := ⟨true, true, true, false, true, false⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = true, naucno = false, vanredno = true, ispitivanje = true -/
def a59 : Features := ⟨true, true, true, false, true, true⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = true, naucno = true, vanredno = false, ispitivanje = false -/
def a60 : Features := ⟨true, true, true, true, false, false⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = true, naucno = true, vanredno = false, ispitivanje = true -/
def a61 : Features := ⟨true, true, true, true, false, true⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = true, naucno = true, vanredno = true, ispitivanje = false -/
def a62 : Features := ⟨true, true, true, true, true, false⟩
/-- pojedinacno = true, ogranicene = true, humanitarno = true, naucno = true, vanredno = true, ispitivanje = true -/
def a63 : Features := ⟨true, true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31, a32, a33, a34, a35, a36, a37, a38, a39, a40, a41, a42, a43, a44, a45, a46, a47, a48, a49, a50, a51, a52, a53, a54, a55, a56, a57, a58, a59, a60, a61, a62, a63], fun f => by cases f with | mk x0 x1 x2 x3 x4 x5 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> cases x5 <;> decide⟩

/-- the body that approves the import. -/
inductive Outcome where
  /-- Nadležna entitetska ministarstva i Odjel za zdravstvo Brčko Distrikta -/
  | ministarstva
  /-- Agencija -/
  | agencija
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 66 st. 3, its own conditions: "Nadležna entitetska ministarstva i Odjel za zdravstvo Brčko Distrikta mogu odobriti uvoz lijekova koji nisu dobili dozvolu za stavljanje lijeka u promet u slučajevima: a) hitnog uvoza za potrebe pojedinačnog liječenja" | "b) hitno potrebnog uvoza ograničenih količina lijekova koji nemaju dozvolu za stavljanje u promet, a neophodni su za zaštitu zdravlja stanovništva" | "c) hitnog uvoza lijekova humanitarnog porijekla" | "d) uvoza lijekova potrebnih za naučnoistraživački rad" -/
def c66_3 : FRule Features Outcome :=
  ⟨"čl. 66 st. 3", [⟨fun f => decide (f.pojedinacno = true), .always⟩, ⟨fun f => decide (f.ogranicene = true), .always⟩, ⟨fun f => decide (f.humanitarno = true), .always⟩, ⟨fun f => decide (f.naucno = true), .always⟩], Outcome.ministarstva⟩
/-- čl. 66 st. 3 as the grid takes it, minus its exceptions (čl. 66 st. 7: "Izuzetno od propisanog odredbom stava (3) ovog člana"). -/
def g66_3 : FRule Features Outcome := c66_3.minus [(fun f => decide (f.vanredno = true))]
/-- čl. 66 st. 7, its own conditions: "ukoliko Vijeće ministara BiH proglasi vanredno stanje, na zajednički prijedlog entitetskih ministarstava zdravstva i Odjela za zdravstvo Brčko Distrikta, Agencija može odobriti uvoz lijekova koji nisu dobili dozvolu za stavljanje u promet ukoliko su ti lijekovi neophodni za prevenciju, odnosno otklanjanje posljedica takvog stanja." -/
def c66_7 : FRule Features Outcome :=
  ⟨"čl. 66 st. 7", [⟨fun f => decide (f.vanredno = true), .always⟩], Outcome.agencija⟩
def g66_7 : FRule Features Outcome := c66_7
/-- čl. 66 st. 8, its own conditions: "Uvoz lijeka u količinama neophodnim za ispitivanje u postupku za davanje dozvole za stavljanje lijeka u promet odobrava Agencija." -/
def c66_8 : FRule Features Outcome :=
  ⟨"čl. 66 st. 8", [⟨fun f => decide (f.ispitivanje = true), .always⟩], Outcome.agencija⟩
def g66_8 : FRule Features Outcome := c66_8

def rules : List (FRule Features Outcome) :=
  [g66_3, g66_7, g66_8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 66 st. 3, its own conditions: "Nadležna entitetska ministarstva i Odjel za zdravstvo Brčko Distrikta mogu odobriti uvoz lijekova koji nisu dobili dozvolu za stavljanje lijeka u promet u slučajevima: a) hitnog uvoza za potrebe pojedinačnog liječenja" | "b) hitno potrebnog uvoza ograničenih količina lijekova koji nemaju dozvolu za stavljanje u promet, a neophodni su za zaštitu zdravlja stanovništva" | "c) hitnog uvoza lijekova humanitarnog porijekla" | "d) uvoza lijekova potrebnih za naučnoistraživački rad" -/
def c66_3 : FRule Features Outcome :=
  ⟨"čl. 66 st. 3", [⟨fun f => decide (f.pojedinacno = true), .always⟩, ⟨fun f => decide (f.ogranicene = true), .always⟩, ⟨fun f => decide (f.humanitarno = true), .always⟩, ⟨fun f => decide (f.naucno = true), .always⟩], Outcome.ministarstva⟩
def g66_3 : FRule Features Outcome := c66_3
/-- čl. 66 st. 7, its own conditions: "ukoliko Vijeće ministara BiH proglasi vanredno stanje, na zajednički prijedlog entitetskih ministarstava zdravstva i Odjela za zdravstvo Brčko Distrikta, Agencija može odobriti uvoz lijekova koji nisu dobili dozvolu za stavljanje u promet ukoliko su ti lijekovi neophodni za prevenciju, odnosno otklanjanje posljedica takvog stanja." -/
def c66_7 : FRule Features Outcome :=
  ⟨"čl. 66 st. 7", [⟨fun f => decide (f.vanredno = true), .always⟩], Outcome.agencija⟩
def g66_7 : FRule Features Outcome := c66_7
/-- čl. 66 st. 8, its own conditions: "Uvoz lijeka u količinama neophodnim za ispitivanje u postupku za davanje dozvole za stavljanje lijeka u promet odobrava Agencija." -/
def c66_8 : FRule Features Outcome :=
  ⟨"čl. 66 st. 8", [⟨fun f => decide (f.ispitivanje = true), .always⟩], Outcome.agencija⟩
def g66_8 : FRule Features Outcome := c66_8

def rules : List (FRule Features Outcome) :=
  [g66_3, g66_7, g66_8]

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

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: no two rules give different outcomes for any value. -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) = .none := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a22: no two rules give different outcomes for any value. -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) = .none := by decide

/-- Text, a23: no two rules give different outcomes for any value. -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) = .none := by decide

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a26: no two rules give different outcomes for any value. -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) = .none := by decide

/-- Text, a27: no two rules give different outcomes for any value. -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) = .none := by decide

/-- Text, a28: no two rules give different outcomes for any value. -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) = .none := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a30: no two rules give different outcomes for any value. -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) = .none := by decide

/-- Text, a31: no two rules give different outcomes for any value. -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) = .none := by decide

/-- Text, a32: no two rules give different outcomes for any value. -/
theorem text_overlaps_32 : checkOverlaps (Text.schedule.at a32) = .none := by decide

/-- Text, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_33 : checkOverlaps (Text.schedule.at a33) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a34: no two rules give different outcomes for any value. -/
theorem text_overlaps_34 : checkOverlaps (Text.schedule.at a34) = .none := by decide

/-- Text, a35: no two rules give different outcomes for any value. -/
theorem text_overlaps_35 : checkOverlaps (Text.schedule.at a35) = .none := by decide

/-- Text, a36: no two rules give different outcomes for any value. -/
theorem text_overlaps_36 : checkOverlaps (Text.schedule.at a36) = .none := by decide

/-- Text, a37: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_37 : checkOverlaps (Text.schedule.at a37) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a38: no two rules give different outcomes for any value. -/
theorem text_overlaps_38 : checkOverlaps (Text.schedule.at a38) = .none := by decide

/-- Text, a39: no two rules give different outcomes for any value. -/
theorem text_overlaps_39 : checkOverlaps (Text.schedule.at a39) = .none := by decide

/-- Text, a40: no two rules give different outcomes for any value. -/
theorem text_overlaps_40 : checkOverlaps (Text.schedule.at a40) = .none := by decide

/-- Text, a41: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_41 : checkOverlaps (Text.schedule.at a41) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a42: no two rules give different outcomes for any value. -/
theorem text_overlaps_42 : checkOverlaps (Text.schedule.at a42) = .none := by decide

/-- Text, a43: no two rules give different outcomes for any value. -/
theorem text_overlaps_43 : checkOverlaps (Text.schedule.at a43) = .none := by decide

/-- Text, a44: no two rules give different outcomes for any value. -/
theorem text_overlaps_44 : checkOverlaps (Text.schedule.at a44) = .none := by decide

/-- Text, a45: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_45 : checkOverlaps (Text.schedule.at a45) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a46: no two rules give different outcomes for any value. -/
theorem text_overlaps_46 : checkOverlaps (Text.schedule.at a46) = .none := by decide

/-- Text, a47: no two rules give different outcomes for any value. -/
theorem text_overlaps_47 : checkOverlaps (Text.schedule.at a47) = .none := by decide

/-- Text, a48: no two rules give different outcomes for any value. -/
theorem text_overlaps_48 : checkOverlaps (Text.schedule.at a48) = .none := by decide

/-- Text, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_49 : checkOverlaps (Text.schedule.at a49) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a50: no two rules give different outcomes for any value. -/
theorem text_overlaps_50 : checkOverlaps (Text.schedule.at a50) = .none := by decide

/-- Text, a51: no two rules give different outcomes for any value. -/
theorem text_overlaps_51 : checkOverlaps (Text.schedule.at a51) = .none := by decide

/-- Text, a52: no two rules give different outcomes for any value. -/
theorem text_overlaps_52 : checkOverlaps (Text.schedule.at a52) = .none := by decide

/-- Text, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_53 : checkOverlaps (Text.schedule.at a53) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a54: no two rules give different outcomes for any value. -/
theorem text_overlaps_54 : checkOverlaps (Text.schedule.at a54) = .none := by decide

/-- Text, a55: no two rules give different outcomes for any value. -/
theorem text_overlaps_55 : checkOverlaps (Text.schedule.at a55) = .none := by decide

/-- Text, a56: no two rules give different outcomes for any value. -/
theorem text_overlaps_56 : checkOverlaps (Text.schedule.at a56) = .none := by decide

/-- Text, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_57 : checkOverlaps (Text.schedule.at a57) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a58: no two rules give different outcomes for any value. -/
theorem text_overlaps_58 : checkOverlaps (Text.schedule.at a58) = .none := by decide

/-- Text, a59: no two rules give different outcomes for any value. -/
theorem text_overlaps_59 : checkOverlaps (Text.schedule.at a59) = .none := by decide

/-- Text, a60: no two rules give different outcomes for any value. -/
theorem text_overlaps_60 : checkOverlaps (Text.schedule.at a60) = .none := by decide

/-- Text, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_61 : checkOverlaps (Text.schedule.at a61) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Text, a62: no two rules give different outcomes for any value. -/
theorem text_overlaps_62 : checkOverlaps (Text.schedule.at a62) = .none := by decide

/-- Text, a63: no two rules give different outcomes for any value. -/
theorem text_overlaps_63 : checkOverlaps (Text.schedule.at a63) = .none := by decide

theorem text_reach_c66_3 : Text.g66_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g66_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c66_7 : Text.g66_7.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g66_7.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c66_8 : Text.g66_8.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g66_8.cond a1) = .found [[]] by decide)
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

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a8: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) = .none := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a12: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) = .none := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a16: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_16 : checkOverlaps (Noexc.schedule.at a16) = .none := by decide

/-- Noexc, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_17 : checkOverlaps (Noexc.schedule.at a17) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_18 : checkOverlaps (Noexc.schedule.at a18) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_19 : checkOverlaps (Noexc.schedule.at a19) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a20: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_20 : checkOverlaps (Noexc.schedule.at a20) = .none := by decide

/-- Noexc, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_21 : checkOverlaps (Noexc.schedule.at a21) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_22 : checkOverlaps (Noexc.schedule.at a22) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_23 : checkOverlaps (Noexc.schedule.at a23) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a24: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_24 : checkOverlaps (Noexc.schedule.at a24) = .none := by decide

/-- Noexc, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_25 : checkOverlaps (Noexc.schedule.at a25) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_26 : checkOverlaps (Noexc.schedule.at a26) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_27 : checkOverlaps (Noexc.schedule.at a27) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a28: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_28 : checkOverlaps (Noexc.schedule.at a28) = .none := by decide

/-- Noexc, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_29 : checkOverlaps (Noexc.schedule.at a29) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_30 : checkOverlaps (Noexc.schedule.at a30) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_31 : checkOverlaps (Noexc.schedule.at a31) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a32: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_32 : checkOverlaps (Noexc.schedule.at a32) = .none := by decide

/-- Noexc, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_33 : checkOverlaps (Noexc.schedule.at a33) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a34: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_34 : checkOverlaps (Noexc.schedule.at a34) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a35: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_35 : checkOverlaps (Noexc.schedule.at a35) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a36: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_36 : checkOverlaps (Noexc.schedule.at a36) = .none := by decide

/-- Noexc, a37: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_37 : checkOverlaps (Noexc.schedule.at a37) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a38: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_38 : checkOverlaps (Noexc.schedule.at a38) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a39: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_39 : checkOverlaps (Noexc.schedule.at a39) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a40: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_40 : checkOverlaps (Noexc.schedule.at a40) = .none := by decide

/-- Noexc, a41: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_41 : checkOverlaps (Noexc.schedule.at a41) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a42: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_42 : checkOverlaps (Noexc.schedule.at a42) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a43: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_43 : checkOverlaps (Noexc.schedule.at a43) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a44: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_44 : checkOverlaps (Noexc.schedule.at a44) = .none := by decide

/-- Noexc, a45: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_45 : checkOverlaps (Noexc.schedule.at a45) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a46: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_46 : checkOverlaps (Noexc.schedule.at a46) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a47: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_47 : checkOverlaps (Noexc.schedule.at a47) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a48: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_48 : checkOverlaps (Noexc.schedule.at a48) = .none := by decide

/-- Noexc, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_49 : checkOverlaps (Noexc.schedule.at a49) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a50: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_50 : checkOverlaps (Noexc.schedule.at a50) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a51: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_51 : checkOverlaps (Noexc.schedule.at a51) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a52: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_52 : checkOverlaps (Noexc.schedule.at a52) = .none := by decide

/-- Noexc, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_53 : checkOverlaps (Noexc.schedule.at a53) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a54: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_54 : checkOverlaps (Noexc.schedule.at a54) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a55: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_55 : checkOverlaps (Noexc.schedule.at a55) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a56: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_56 : checkOverlaps (Noexc.schedule.at a56) = .none := by decide

/-- Noexc, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_57 : checkOverlaps (Noexc.schedule.at a57) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a58: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_58 : checkOverlaps (Noexc.schedule.at a58) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a59: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_59 : checkOverlaps (Noexc.schedule.at a59) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a60: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_60 : checkOverlaps (Noexc.schedule.at a60) = .none := by decide

/-- Noexc, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_61 : checkOverlaps (Noexc.schedule.at a61) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

/-- Noexc, a62: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_62 : checkOverlaps (Noexc.schedule.at a62) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3")] := by decide

/-- Noexc, a63: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_63 : checkOverlaps (Noexc.schedule.at a63) =
    .found [([], "čl. 66 st. 3", "čl. 66 st. 7"),
      ([], "čl. 66 st. 3", "čl. 66 st. 8"),
      ([], "čl. 66 st. 7", "čl. 66 st. 3"),
      ([], "čl. 66 st. 8", "čl. 66 st. 3")] := by decide

theorem noexc_reach_c66_3 : Noexc.g66_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g66_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c66_7 : Noexc.g66_7.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g66_7.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c66_8 : Noexc.g66_8.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g66_8.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One import of a medicine that has no marketing authorisation in BiH, by six yes/no facts: urgent import for individual treatment on a health institution's proposal (st. 3 tač. a); urgently needed import of limited quantities necessary to protect the population's health, on a health institution's proposal (tač. b); urgent import of medicines of humanitarian origin (tač. c); import of medicines needed for scientific research (tač. d); a state of emergency declared by the Council of Ministers, the medicines being necessary to prevent or remedy its consequences (st. 7); import of quantities needed for testing in the procedure for a marketing authorisation (st. 8). Independent here; which combinations occur is read by hand. -/
structure Import where
  /-- hitan uvoz za potrebe pojedinačnog liječenja (čl. 66 st. 3 tač. a) -/
  pojedinacno : Bool
  /-- hitno potreban uvoz ograničenih količina neophodnih za zaštitu zdravlja stanovništva (tač. b) -/
  ogranicene : Bool
  /-- hitan uvoz lijekova humanitarnog porijekla (tač. c) -/
  humanitarno : Bool
  /-- uvoz lijekova potrebnih za naučnoistraživački rad (tač. d) -/
  naucno : Bool
  /-- Vijeće ministara BiH proglasilo je vanredno stanje, a lijekovi su neophodni za prevenciju ili otklanjanje njegovih posljedica (čl. 66 st. 7) -/
  vanredno : Bool
  /-- uvoz u količinama neophodnim za ispitivanje u postupku za davanje dozvole za stavljanje lijeka u promet (čl. 66 st. 8) -/
  ispitivanje : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Import`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Import where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Import`. -/
def feat (s : Import) : Features := ⟨s.pojedinacno, s.ogranicene, s.humanitarno, s.naucno, s.vanredno, s.ispitivanje⟩

/-- čl. 66 st. 3, a duty with its exceptions čl. 66 st. 7. -/
abbrev n_c66_3 : Norm Import Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 66 st. 3") Text.c66_3 [(src "čl. 66 st. 7", fun f => decide (f.vanredno = true))]

/-- čl. 66 st. 8, a duty with no exception written elsewhere. -/
abbrev n_c66_8 : Norm Import Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 66 st. 8") Text.c66_8 []

/-- čl. 66 st. 7, a duty with no exception written elsewhere. -/
abbrev n_c66_7 : Norm Import Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 66 st. 7") Text.c66_7 []

theorem collide_c66_3_c66_8 : Collide n_c66_3 n_c66_8 ⟨false, false, false, true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 66 st. 3 only, one under čl. 66 st. 8 only): no
priority rule settles the collision. -/
theorem genuine_c66_3_c66_8 : GenuineConflictAt n_c66_3 n_c66_8 ⟨false, false, false, true, false, true⟩ :=
  ⟨collide_c66_3_c66_8, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 66 st. 3 and čl. 66 st. 7 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c66_3_c66_7 : ∀ s, ¬ Collide n_c66_3 n_c66_7 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.Zlms66
