import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.PpvmsUvoz

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ppvms-uvoz.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (71/12, 64/13) čl. 13 st. 1 and čl. 14 st. 1–2: who approves the import of a medical device, by its entry in the register and the purpose of the import.

* act: Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava, Službeni glasnik BiH 71/12, ispravka 64/13; jurisdiction `state`, rank `bylaw`;
  version: 71/12 with the Ispravka 64/13 applied (no amending act found by MH-653).
* situation: One import of a medical device into BiH, by six yes/no facts: the device is entered in the Registar medicinskih sredstava (čl. 13 st. 1); it is urgently needed for the work of a hospital, clinic, clinical centre or institute (čl. 14 st. 1 tač. a); it is urgently needed for individual treatment on a health institution's proposal (tač. b); it is intended for scientific research (tač. c, first branch); it comes from humanitarian aid (čl. 14 st. 2); it is for a clinical trial (čl. 14 st. 2, and the exception in tač. c). Independent here; which combinations occur is read by hand.
* measures: .
* feature `registrovano` (yes/no): sredstvo je upisano u Registar medicinskih sredstava (čl. 13 st. 1) (čl. 13 st. 1: "za koja je izdato rješenje o upisu u Registar medicinskih sredstava").
* feature `bolnica` (yes/no): hitno potreban uvoz neophodan za rad bolnice, klinike, kliničkog centra ili instituta (čl. 14 st. 1 tač. a) (čl. 14 st. 1 tač. a: "ako je hitno potreban uvoz medicinskih sredstava neophodnih za rad bolnice, klinike, kliničkog centra ili instituta").
* feature `pojedinacno` (yes/no): hitno potreban uvoz neophodan za pojedinačno liječenje, na prijedlog zdravstvene ustanove (tač. b) (čl. 14 st. 1 tač. b: "ako je hitno potreban uvoz medicinskih sredstava neophodnih za pojedinačno liječenje, na prijedlog zdravstvene ustanove").
* feature `naucno` (yes/no): sredstva su namijenjena za naučno-istraživački rad (tač. c) (čl. 14 st. 1 tač. c: "ako su namijenjena za naučno-istraživački rad").
* feature `humanitarno` (yes/no): uvoz medicinskih sredstava iz humanitarne pomoći (čl. 14 st. 2) (čl. 14 st. 2: "Uvoz medicinskih sredstava iz humanitarne pomoći").
* feature `klinicko` (yes/no): uvoz za potrebe kliničkog ispitivanja (čl. 14 st. 2) (čl. 14 st. 2: "za potrebe kliničkog ispitivanja").
* the search runs once per feature assignment (64, `assignments`), each a threshold grid.
* no gap search: the rulebook names when an import needs no consent (čl. 13 st. 1) and the cases in which an unregistered device may be imported with a consent or approval (čl. 13 st. 2 and 7, čl. 14); an import of an unregistered device outside them is not approved by anyone, which is the rule (čl. 13 st. 2: 'samo uz saglasnost Agencije'), not a gap.
* reading: The outcome is who consents to or approves one import, read as exclusive values (Outcomes.exact), as in zlms-66: 'izdaje saglasnost' (čl. 14 st. 1) and 'odobravaju' (st. 2) are read as giving the decision on the import to one body; 'uvoze se bez posebne saglasnosti Agencije' (čl. 13 st. 1) as no consent of the Agency being needed. Read as cumulative approvals (an import needing both the Agency's consent and the ministries' approval), no pair would clash; each raw collision is reread against both readings.
* reading: čl. 14 st. 1 is read with čl. 13 st. 2 ('Medicinska sredstva koja nisu upisana u Registar medicinskih sredstava mogu se uvoziti samo uz saglasnost Agencije'): its cases are those of unregistered devices, as its lead-in says ('koja nisu upisana u Registar medicinskih sredstava').
* reading: The second branch of tač. c ('te ako su neophodna za rad većih privrednih sistema u državi') is left out (outside), as is čl. 13 st. 7 (Class I devices, the Agency's assessment).
* not modelled (unsupported): čl. 13 st. 7, "po odobrenju direktora Agencije": the condition 'ukoliko Agencija stručno procijeni da je navedeni uvoz opravdan' is an open term (the Agency's assessment), which the finite grid cannot decide; read by hand: the director approves for the Agency, so st. 7 gives the same body as čl. 14 st. 1; against the law's prohibition (čl. 108 st. 2) it is a new candidate of MH-670.
* not modelled (unsupported): čl. 14 st. 1 tač. c, "te ako su neophodna za rad većih privrednih sistema u državi": 'većih privrednih sistema' names no class the act defines; read by hand: it gives the Agency as tač. a–c do, and meets st. 2 only where the devices are humanitarian aid or for a clinical trial, read as in the reread of tač. a.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.PpvmsUvoz

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (Službeni glasnik BiH 71/12, ispravka 64/13). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava",
    gazette := "Službeni glasnik BiH 71/12, ispravka 64/13", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- sredstvo je upisano u Registar medicinskih sredstava (čl. 13 st. 1) (čl. 13 st. 1: "za koja je izdato rješenje o upisu u Registar medicinskih sredstava") -/
  registrovano : Bool
  /-- hitno potreban uvoz neophodan za rad bolnice, klinike, kliničkog centra ili instituta (čl. 14 st. 1 tač. a) (čl. 14 st. 1 tač. a: "ako je hitno potreban uvoz medicinskih sredstava neophodnih za rad bolnice, klinike, kliničkog centra ili instituta") -/
  bolnica : Bool
  /-- hitno potreban uvoz neophodan za pojedinačno liječenje, na prijedlog zdravstvene ustanove (tač. b) (čl. 14 st. 1 tač. b: "ako je hitno potreban uvoz medicinskih sredstava neophodnih za pojedinačno liječenje, na prijedlog zdravstvene ustanove") -/
  pojedinacno : Bool
  /-- sredstva su namijenjena za naučno-istraživački rad (tač. c) (čl. 14 st. 1 tač. c: "ako su namijenjena za naučno-istraživački rad") -/
  naucno : Bool
  /-- uvoz medicinskih sredstava iz humanitarne pomoći (čl. 14 st. 2) (čl. 14 st. 2: "Uvoz medicinskih sredstava iz humanitarne pomoći") -/
  humanitarno : Bool
  /-- uvoz za potrebe kliničkog ispitivanja (čl. 14 st. 2) (čl. 14 st. 2: "za potrebe kliničkog ispitivanja") -/
  klinicko : Bool
  deriving DecidableEq, Repr

/-- registrovano = false, bolnica = false, pojedinacno = false, naucno = false, humanitarno = false, klinicko = false -/
def a0 : Features := ⟨false, false, false, false, false, false⟩
/-- registrovano = false, bolnica = false, pojedinacno = false, naucno = false, humanitarno = false, klinicko = true -/
def a1 : Features := ⟨false, false, false, false, false, true⟩
/-- registrovano = false, bolnica = false, pojedinacno = false, naucno = false, humanitarno = true, klinicko = false -/
def a2 : Features := ⟨false, false, false, false, true, false⟩
/-- registrovano = false, bolnica = false, pojedinacno = false, naucno = false, humanitarno = true, klinicko = true -/
def a3 : Features := ⟨false, false, false, false, true, true⟩
/-- registrovano = false, bolnica = false, pojedinacno = false, naucno = true, humanitarno = false, klinicko = false -/
def a4 : Features := ⟨false, false, false, true, false, false⟩
/-- registrovano = false, bolnica = false, pojedinacno = false, naucno = true, humanitarno = false, klinicko = true -/
def a5 : Features := ⟨false, false, false, true, false, true⟩
/-- registrovano = false, bolnica = false, pojedinacno = false, naucno = true, humanitarno = true, klinicko = false -/
def a6 : Features := ⟨false, false, false, true, true, false⟩
/-- registrovano = false, bolnica = false, pojedinacno = false, naucno = true, humanitarno = true, klinicko = true -/
def a7 : Features := ⟨false, false, false, true, true, true⟩
/-- registrovano = false, bolnica = false, pojedinacno = true, naucno = false, humanitarno = false, klinicko = false -/
def a8 : Features := ⟨false, false, true, false, false, false⟩
/-- registrovano = false, bolnica = false, pojedinacno = true, naucno = false, humanitarno = false, klinicko = true -/
def a9 : Features := ⟨false, false, true, false, false, true⟩
/-- registrovano = false, bolnica = false, pojedinacno = true, naucno = false, humanitarno = true, klinicko = false -/
def a10 : Features := ⟨false, false, true, false, true, false⟩
/-- registrovano = false, bolnica = false, pojedinacno = true, naucno = false, humanitarno = true, klinicko = true -/
def a11 : Features := ⟨false, false, true, false, true, true⟩
/-- registrovano = false, bolnica = false, pojedinacno = true, naucno = true, humanitarno = false, klinicko = false -/
def a12 : Features := ⟨false, false, true, true, false, false⟩
/-- registrovano = false, bolnica = false, pojedinacno = true, naucno = true, humanitarno = false, klinicko = true -/
def a13 : Features := ⟨false, false, true, true, false, true⟩
/-- registrovano = false, bolnica = false, pojedinacno = true, naucno = true, humanitarno = true, klinicko = false -/
def a14 : Features := ⟨false, false, true, true, true, false⟩
/-- registrovano = false, bolnica = false, pojedinacno = true, naucno = true, humanitarno = true, klinicko = true -/
def a15 : Features := ⟨false, false, true, true, true, true⟩
/-- registrovano = false, bolnica = true, pojedinacno = false, naucno = false, humanitarno = false, klinicko = false -/
def a16 : Features := ⟨false, true, false, false, false, false⟩
/-- registrovano = false, bolnica = true, pojedinacno = false, naucno = false, humanitarno = false, klinicko = true -/
def a17 : Features := ⟨false, true, false, false, false, true⟩
/-- registrovano = false, bolnica = true, pojedinacno = false, naucno = false, humanitarno = true, klinicko = false -/
def a18 : Features := ⟨false, true, false, false, true, false⟩
/-- registrovano = false, bolnica = true, pojedinacno = false, naucno = false, humanitarno = true, klinicko = true -/
def a19 : Features := ⟨false, true, false, false, true, true⟩
/-- registrovano = false, bolnica = true, pojedinacno = false, naucno = true, humanitarno = false, klinicko = false -/
def a20 : Features := ⟨false, true, false, true, false, false⟩
/-- registrovano = false, bolnica = true, pojedinacno = false, naucno = true, humanitarno = false, klinicko = true -/
def a21 : Features := ⟨false, true, false, true, false, true⟩
/-- registrovano = false, bolnica = true, pojedinacno = false, naucno = true, humanitarno = true, klinicko = false -/
def a22 : Features := ⟨false, true, false, true, true, false⟩
/-- registrovano = false, bolnica = true, pojedinacno = false, naucno = true, humanitarno = true, klinicko = true -/
def a23 : Features := ⟨false, true, false, true, true, true⟩
/-- registrovano = false, bolnica = true, pojedinacno = true, naucno = false, humanitarno = false, klinicko = false -/
def a24 : Features := ⟨false, true, true, false, false, false⟩
/-- registrovano = false, bolnica = true, pojedinacno = true, naucno = false, humanitarno = false, klinicko = true -/
def a25 : Features := ⟨false, true, true, false, false, true⟩
/-- registrovano = false, bolnica = true, pojedinacno = true, naucno = false, humanitarno = true, klinicko = false -/
def a26 : Features := ⟨false, true, true, false, true, false⟩
/-- registrovano = false, bolnica = true, pojedinacno = true, naucno = false, humanitarno = true, klinicko = true -/
def a27 : Features := ⟨false, true, true, false, true, true⟩
/-- registrovano = false, bolnica = true, pojedinacno = true, naucno = true, humanitarno = false, klinicko = false -/
def a28 : Features := ⟨false, true, true, true, false, false⟩
/-- registrovano = false, bolnica = true, pojedinacno = true, naucno = true, humanitarno = false, klinicko = true -/
def a29 : Features := ⟨false, true, true, true, false, true⟩
/-- registrovano = false, bolnica = true, pojedinacno = true, naucno = true, humanitarno = true, klinicko = false -/
def a30 : Features := ⟨false, true, true, true, true, false⟩
/-- registrovano = false, bolnica = true, pojedinacno = true, naucno = true, humanitarno = true, klinicko = true -/
def a31 : Features := ⟨false, true, true, true, true, true⟩
/-- registrovano = true, bolnica = false, pojedinacno = false, naucno = false, humanitarno = false, klinicko = false -/
def a32 : Features := ⟨true, false, false, false, false, false⟩
/-- registrovano = true, bolnica = false, pojedinacno = false, naucno = false, humanitarno = false, klinicko = true -/
def a33 : Features := ⟨true, false, false, false, false, true⟩
/-- registrovano = true, bolnica = false, pojedinacno = false, naucno = false, humanitarno = true, klinicko = false -/
def a34 : Features := ⟨true, false, false, false, true, false⟩
/-- registrovano = true, bolnica = false, pojedinacno = false, naucno = false, humanitarno = true, klinicko = true -/
def a35 : Features := ⟨true, false, false, false, true, true⟩
/-- registrovano = true, bolnica = false, pojedinacno = false, naucno = true, humanitarno = false, klinicko = false -/
def a36 : Features := ⟨true, false, false, true, false, false⟩
/-- registrovano = true, bolnica = false, pojedinacno = false, naucno = true, humanitarno = false, klinicko = true -/
def a37 : Features := ⟨true, false, false, true, false, true⟩
/-- registrovano = true, bolnica = false, pojedinacno = false, naucno = true, humanitarno = true, klinicko = false -/
def a38 : Features := ⟨true, false, false, true, true, false⟩
/-- registrovano = true, bolnica = false, pojedinacno = false, naucno = true, humanitarno = true, klinicko = true -/
def a39 : Features := ⟨true, false, false, true, true, true⟩
/-- registrovano = true, bolnica = false, pojedinacno = true, naucno = false, humanitarno = false, klinicko = false -/
def a40 : Features := ⟨true, false, true, false, false, false⟩
/-- registrovano = true, bolnica = false, pojedinacno = true, naucno = false, humanitarno = false, klinicko = true -/
def a41 : Features := ⟨true, false, true, false, false, true⟩
/-- registrovano = true, bolnica = false, pojedinacno = true, naucno = false, humanitarno = true, klinicko = false -/
def a42 : Features := ⟨true, false, true, false, true, false⟩
/-- registrovano = true, bolnica = false, pojedinacno = true, naucno = false, humanitarno = true, klinicko = true -/
def a43 : Features := ⟨true, false, true, false, true, true⟩
/-- registrovano = true, bolnica = false, pojedinacno = true, naucno = true, humanitarno = false, klinicko = false -/
def a44 : Features := ⟨true, false, true, true, false, false⟩
/-- registrovano = true, bolnica = false, pojedinacno = true, naucno = true, humanitarno = false, klinicko = true -/
def a45 : Features := ⟨true, false, true, true, false, true⟩
/-- registrovano = true, bolnica = false, pojedinacno = true, naucno = true, humanitarno = true, klinicko = false -/
def a46 : Features := ⟨true, false, true, true, true, false⟩
/-- registrovano = true, bolnica = false, pojedinacno = true, naucno = true, humanitarno = true, klinicko = true -/
def a47 : Features := ⟨true, false, true, true, true, true⟩
/-- registrovano = true, bolnica = true, pojedinacno = false, naucno = false, humanitarno = false, klinicko = false -/
def a48 : Features := ⟨true, true, false, false, false, false⟩
/-- registrovano = true, bolnica = true, pojedinacno = false, naucno = false, humanitarno = false, klinicko = true -/
def a49 : Features := ⟨true, true, false, false, false, true⟩
/-- registrovano = true, bolnica = true, pojedinacno = false, naucno = false, humanitarno = true, klinicko = false -/
def a50 : Features := ⟨true, true, false, false, true, false⟩
/-- registrovano = true, bolnica = true, pojedinacno = false, naucno = false, humanitarno = true, klinicko = true -/
def a51 : Features := ⟨true, true, false, false, true, true⟩
/-- registrovano = true, bolnica = true, pojedinacno = false, naucno = true, humanitarno = false, klinicko = false -/
def a52 : Features := ⟨true, true, false, true, false, false⟩
/-- registrovano = true, bolnica = true, pojedinacno = false, naucno = true, humanitarno = false, klinicko = true -/
def a53 : Features := ⟨true, true, false, true, false, true⟩
/-- registrovano = true, bolnica = true, pojedinacno = false, naucno = true, humanitarno = true, klinicko = false -/
def a54 : Features := ⟨true, true, false, true, true, false⟩
/-- registrovano = true, bolnica = true, pojedinacno = false, naucno = true, humanitarno = true, klinicko = true -/
def a55 : Features := ⟨true, true, false, true, true, true⟩
/-- registrovano = true, bolnica = true, pojedinacno = true, naucno = false, humanitarno = false, klinicko = false -/
def a56 : Features := ⟨true, true, true, false, false, false⟩
/-- registrovano = true, bolnica = true, pojedinacno = true, naucno = false, humanitarno = false, klinicko = true -/
def a57 : Features := ⟨true, true, true, false, false, true⟩
/-- registrovano = true, bolnica = true, pojedinacno = true, naucno = false, humanitarno = true, klinicko = false -/
def a58 : Features := ⟨true, true, true, false, true, false⟩
/-- registrovano = true, bolnica = true, pojedinacno = true, naucno = false, humanitarno = true, klinicko = true -/
def a59 : Features := ⟨true, true, true, false, true, true⟩
/-- registrovano = true, bolnica = true, pojedinacno = true, naucno = true, humanitarno = false, klinicko = false -/
def a60 : Features := ⟨true, true, true, true, false, false⟩
/-- registrovano = true, bolnica = true, pojedinacno = true, naucno = true, humanitarno = false, klinicko = true -/
def a61 : Features := ⟨true, true, true, true, false, true⟩
/-- registrovano = true, bolnica = true, pojedinacno = true, naucno = true, humanitarno = true, klinicko = false -/
def a62 : Features := ⟨true, true, true, true, true, false⟩
/-- registrovano = true, bolnica = true, pojedinacno = true, naucno = true, humanitarno = true, klinicko = true -/
def a63 : Features := ⟨true, true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31, a32, a33, a34, a35, a36, a37, a38, a39, a40, a41, a42, a43, a44, a45, a46, a47, a48, a49, a50, a51, a52, a53, a54, a55, a56, a57, a58, a59, a60, a61, a62, a63], fun f => by cases f with | mk x0 x1 x2 x3 x4 x5 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> cases x5 <;> decide⟩

/-- who consents to or approves the import. -/
inductive Outcome where
  /-- bez posebne saglasnosti Agencije -/
  | bez
  /-- Agencija -/
  | agencija
  /-- nadležna entitetska ministarstva zdravlja -/
  | ministarstva
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 13 st. 1, its own conditions: "Medicinska sredstva za koja je izdato rješenje o upisu u Registar medicinskih sredstava, uvoze se bez posebne saglasnosti Agencije." -/
def c13_1 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1", [⟨fun f => decide (f.registrovano = true), .always⟩], Outcome.bez⟩
def g13_1 : FRule Features Outcome := c13_1
/-- čl. 14 st. 1 tač. a, its own conditions: "ako je hitno potreban uvoz medicinskih sredstava neophodnih za rad bolnice, klinike, kliničkog centra ili instituta;" -/
def c14_1_a : FRule Features Outcome :=
  ⟨"čl. 14 st. 1 tač. a", [⟨fun f => decide (f.registrovano = false) && decide (f.bolnica = true), .always⟩], Outcome.agencija⟩
def g14_1_a : FRule Features Outcome := c14_1_a
/-- čl. 14 st. 1 tač. b, its own conditions: "ako je hitno potreban uvoz medicinskih sredstava neophodnih za pojedinačno liječenje, na prijedlog zdravstvene ustanove;" -/
def c14_1_b : FRule Features Outcome :=
  ⟨"čl. 14 st. 1 tač. b", [⟨fun f => decide (f.registrovano = false) && decide (f.pojedinacno = true), .always⟩], Outcome.agencija⟩
def g14_1_b : FRule Features Outcome := c14_1_b
/-- čl. 14 st. 1 tač. c, its own conditions: "ako su namijenjena za naučno-istraživački rad, izuzev kliničkih ispitivanja" -/
def c14_1_c : FRule Features Outcome :=
  ⟨"čl. 14 st. 1 tač. c", [⟨fun f => decide (f.registrovano = false) && decide (f.naucno = true) && decide (f.klinicko = false), .always⟩], Outcome.agencija⟩
def g14_1_c : FRule Features Outcome := c14_1_c
/-- čl. 14 st. 2, its own conditions: "Uvoz medicinskih sredstava iz humanitarne pomoći i za potrebe kliničkog ispitivanja odobravaju nadležna entitetska ministarstva zdravlja i Odjel za zdravstvo Brčko Distrikta." | "Uvoz medicinskih sredstava iz humanitarne pomoći i za potrebe kliničkog ispitivanja odobravaju nadležna entitetska ministarstva zdravlja i Odjel za zdravstvo Brčko Distrikta." -/
def c14_2 : FRule Features Outcome :=
  ⟨"čl. 14 st. 2", [⟨fun f => decide (f.humanitarno = true), .always⟩, ⟨fun f => decide (f.klinicko = true), .always⟩], Outcome.ministarstva⟩
def g14_2 : FRule Features Outcome := c14_2

def rules : List (FRule Features Outcome) :=
  [g13_1, g14_1_a, g14_1_b, g14_1_c, g14_2]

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

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 14 st. 1 tač. c", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. c")] := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b")] := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 1 tač. c", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. c")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b")] := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a")] := by decide

/-- Text, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a")] := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a")] := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a")] := by decide

/-- Text, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 1 tač. c", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. c")] := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a")] := by decide

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b")] := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b")] := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b")] := by decide

/-- Text, a28: no two rules give different outcomes for any value. -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) = .none := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 1 tač. c", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. c")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([], "čl. 14 st. 1 tač. a", "čl. 14 st. 2"),
      ([], "čl. 14 st. 1 tač. b", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. a"),
      ([], "čl. 14 st. 2", "čl. 14 st. 1 tač. b")] := by decide

/-- Text, a32: no two rules give different outcomes for any value. -/
theorem text_overlaps_32 : checkOverlaps (Text.schedule.at a32) = .none := by decide

/-- Text, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_33 : checkOverlaps (Text.schedule.at a33) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a34: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_34 : checkOverlaps (Text.schedule.at a34) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a35: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_35 : checkOverlaps (Text.schedule.at a35) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a36: no two rules give different outcomes for any value. -/
theorem text_overlaps_36 : checkOverlaps (Text.schedule.at a36) = .none := by decide

/-- Text, a37: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_37 : checkOverlaps (Text.schedule.at a37) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a38: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_38 : checkOverlaps (Text.schedule.at a38) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a39: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_39 : checkOverlaps (Text.schedule.at a39) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a40: no two rules give different outcomes for any value. -/
theorem text_overlaps_40 : checkOverlaps (Text.schedule.at a40) = .none := by decide

/-- Text, a41: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_41 : checkOverlaps (Text.schedule.at a41) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a42: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_42 : checkOverlaps (Text.schedule.at a42) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a43: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_43 : checkOverlaps (Text.schedule.at a43) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a44: no two rules give different outcomes for any value. -/
theorem text_overlaps_44 : checkOverlaps (Text.schedule.at a44) = .none := by decide

/-- Text, a45: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_45 : checkOverlaps (Text.schedule.at a45) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a46: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_46 : checkOverlaps (Text.schedule.at a46) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a47: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_47 : checkOverlaps (Text.schedule.at a47) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a48: no two rules give different outcomes for any value. -/
theorem text_overlaps_48 : checkOverlaps (Text.schedule.at a48) = .none := by decide

/-- Text, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_49 : checkOverlaps (Text.schedule.at a49) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a50: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_50 : checkOverlaps (Text.schedule.at a50) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a51: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_51 : checkOverlaps (Text.schedule.at a51) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a52: no two rules give different outcomes for any value. -/
theorem text_overlaps_52 : checkOverlaps (Text.schedule.at a52) = .none := by decide

/-- Text, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_53 : checkOverlaps (Text.schedule.at a53) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a54: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_54 : checkOverlaps (Text.schedule.at a54) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a55: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_55 : checkOverlaps (Text.schedule.at a55) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a56: no two rules give different outcomes for any value. -/
theorem text_overlaps_56 : checkOverlaps (Text.schedule.at a56) = .none := by decide

/-- Text, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_57 : checkOverlaps (Text.schedule.at a57) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a58: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_58 : checkOverlaps (Text.schedule.at a58) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a59: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_59 : checkOverlaps (Text.schedule.at a59) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a60: no two rules give different outcomes for any value. -/
theorem text_overlaps_60 : checkOverlaps (Text.schedule.at a60) = .none := by decide

/-- Text, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_61 : checkOverlaps (Text.schedule.at a61) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a62: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_62 : checkOverlaps (Text.schedule.at a62) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

/-- Text, a63: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_63 : checkOverlaps (Text.schedule.at a63) =
    .found [([], "čl. 13 st. 1", "čl. 14 st. 2"),
      ([], "čl. 14 st. 2", "čl. 13 st. 1")] := by decide

theorem text_reach_c13_1 : Text.g13_1.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_1_a : Text.g14_1_a.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_1_a.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_1_b : Text.g14_1_b.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_1_b.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_1_c : Text.g14_1_c.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_1_c.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_2 : Text.g14_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One import of a medical device into BiH, by six yes/no facts: the device is entered in the Registar medicinskih sredstava (čl. 13 st. 1); it is urgently needed for the work of a hospital, clinic, clinical centre or institute (čl. 14 st. 1 tač. a); it is urgently needed for individual treatment on a health institution's proposal (tač. b); it is intended for scientific research (tač. c, first branch); it comes from humanitarian aid (čl. 14 st. 2); it is for a clinical trial (čl. 14 st. 2, and the exception in tač. c). Independent here; which combinations occur is read by hand. -/
structure Import where
  /-- sredstvo je upisano u Registar medicinskih sredstava (čl. 13 st. 1) -/
  registrovano : Bool
  /-- hitno potreban uvoz neophodan za rad bolnice, klinike, kliničkog centra ili instituta (čl. 14 st. 1 tač. a) -/
  bolnica : Bool
  /-- hitno potreban uvoz neophodan za pojedinačno liječenje, na prijedlog zdravstvene ustanove (tač. b) -/
  pojedinacno : Bool
  /-- sredstva su namijenjena za naučno-istraživački rad (tač. c) -/
  naucno : Bool
  /-- uvoz medicinskih sredstava iz humanitarne pomoći (čl. 14 st. 2) -/
  humanitarno : Bool
  /-- uvoz za potrebe kliničkog ispitivanja (čl. 14 st. 2) -/
  klinicko : Bool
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
def feat (s : Import) : Features := ⟨s.registrovano, s.bolnica, s.pojedinacno, s.naucno, s.humanitarno, s.klinicko⟩

/-- čl. 14 st. 1 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c14_1_c : Norm Import Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 1 tač. c") Text.c14_1_c []

/-- čl. 14 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c14_2 : Norm Import Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 2") Text.c14_2 []

/-- čl. 14 st. 1 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c14_1_b : Norm Import Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 1 tač. b") Text.c14_1_b []

/-- čl. 14 st. 1 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c14_1_a : Norm Import Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 1 tač. a") Text.c14_1_a []

/-- čl. 13 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c13_1 : Norm Import Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1") Text.c13_1 []

theorem collide_c14_1_c_c14_2 : Collide n_c14_1_c n_c14_2 ⟨false, false, false, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 st. 1 tač. c only, one under čl. 14 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c14_1_c_c14_2 : GenuineConflictAt n_c14_1_c n_c14_2 ⟨false, false, false, true, true, false⟩ :=
  ⟨collide_c14_1_c_c14_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c14_1_b_c14_2 : Collide n_c14_1_b n_c14_2 ⟨false, false, true, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 st. 1 tač. b only, one under čl. 14 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c14_1_b_c14_2 : GenuineConflictAt n_c14_1_b n_c14_2 ⟨false, false, true, false, false, true⟩ :=
  ⟨collide_c14_1_b_c14_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c14_1_a_c14_2 : Collide n_c14_1_a n_c14_2 ⟨false, true, false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 st. 1 tač. a only, one under čl. 14 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c14_1_a_c14_2 : GenuineConflictAt n_c14_1_a n_c14_2 ⟨false, true, false, false, false, true⟩ :=
  ⟨collide_c14_1_a_c14_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c13_1_c14_2 : Collide n_c13_1 n_c14_2 ⟨true, false, false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 13 st. 1 only, one under čl. 14 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c13_1_c14_2 : GenuineConflictAt n_c13_1 n_c14_2 ⟨true, false, false, false, false, true⟩ :=
  ⟨collide_c13_1_c14_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.PpvmsUvoz
