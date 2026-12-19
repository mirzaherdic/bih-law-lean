import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.PnpMsPrijava

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/pnp-ms-prijava.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (58/12) čl. 5 st. 2, 10 st. 1, 12 st. 1 and 3, 13 and 33 st. 1: whether an adverse event with a medical device must be reported to the Agency, by who knows of it and what kind of event it is.

* act: Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava), Službeni glasnik BiH 58/12; jurisdiction `state`, rank `bylaw`;
  version: 58/12 as published (no amending act found by MH-653).
* situation: One adverse event with a medical device (čl. 4 tač. 2) known to one participant in the vigilance system (čl. 3), by six yes/no facts: the reporting criteria of čl. 5 st. 1 are met; the participant imports or trades in devices (čl. 33 st. 1); the event is of a kind čl. 10 st. 1 lists (items a–f, taken together); the event is a misuse of the device (čl. 12, čl. 4 tač. 15); the misuse led to death, serious deterioration of health or a serious threat to public health (čl. 12 st. 1); the event arose from unusual use (čl. 13, čl. 4 tač. 3). Independent here; which combinations occur is read by hand.
* measures: .
* feature `kriteriji` (yes/no): ispunjeni su kriteriji za prijavljivanje iz čl. 5 st. 1 (čl. 5 st. 2) (čl. 5 st. 2: "Kada su ispunjeni kriteriji iz prethodne tačke").
* feature `promet` (yes/no): sudionik vrši uvoz, promet na veliko ili malo medicinskim sredstvima (čl. 33 st. 1) (čl. 33 st. 1: "Pravne i fizičke osobe koje vrše uvoz, promet na veliko ili malo medicinskim sredstvima").
* feature `cl10` (yes/no): pojava je od vrste koju navodi čl. 10 st. 1 tač. a–f (čl. 10 st. 1: "Neželjene pojave koje nije potrebno prijavljivati su").
* feature `pogresno` (yes/no): pojava je pogrešno korištenje medicinskog sredstva (čl. 12, čl. 4 tač. 15) (čl. 12 st. 1: "pogrešno korištenje medicinskog sredstva").
* feature `ozbiljno` (yes/no): pogrešno korištenje dovelo je do smrti, ozbiljnog pogoršanja zdravstvenog stanja ili ozbiljne prijetnje javnom zdravlju (čl. 12 st. 1) (čl. 12 st. 1: "koje je dovelo do smrti ili do ozbiljnog pogoršanja zdravstvenog stanja ili do ozbiljne prijetnje javnom zdravlju").
* feature `neuobicajena` (yes/no): pojava je proizašla iz neuobičajene upotrebe medicinskog sredstva (čl. 13, čl. 4 tač. 3) (čl. 13: "proizašle iz neuobičajene upotrebe medicinskog sredstva").
* the search runs once per feature assignment (64, `assignments`), each a threshold grid.
* no gap search: the act names when an event is reported (čl. 5 st. 2 and the duties of čl. 6, 12, 33) and when it need not be (čl. 10, 12 st. 3, 13); an event none of them reaches carries no duty to report under this act, which is the rule, not a gap.
* exception read: čl. 5 st. 2 does not apply where cl10 = true (čl. 10 st. 1: "Neželjene pojave koje nije potrebno prijavljivati su"): čl. 10 st. 1 lists the adverse events 'koje nije potrebno prijavljivati' (items a–f); read as the exception to the duty to report an event that meets the criteria of čl. 5 (čl. 5 st. 2, čl. 6 st. 3 tač. b), as its place after those duties and its words say; it would have no effect otherwise, since every event it lists that is reportable at all meets čl. 5 st. 1
* exception read: čl. 5 st. 2 does not apply where neuobicajena = true (čl. 13: "Neželjene pojave proizašle iz neuobičajene upotrebe medicinskog sredstva nije potrebno prijavljivati Agenciji."): čl. 13 releases adverse events arising from unusual use (čl. 4 tač. 3) from reporting; read as the exception to the duty to report events meeting the criteria of čl. 5
* reading: The outcome is whether the participant reports the event: 'dužni prijaviti' (čl. 5 st. 2, čl. 6 st. 3), 'treba prijaviti' (čl. 12 st. 1) and 'moraju … izvijestiti' (čl. 33 st. 1) are duties to report; 'nije potrebno prijavljivati' (čl. 10 st. 1, 12 st. 3, 13) releases from reporting. The two values are read as exclusive (Outcomes.exact): a duty to report and a release clash exactly where both govern, which is a permission conflict (the release allows not reporting, the duty forbids it); two releases or two duties never clash.
* reading: čl. 10 st. 1 items a–f are one rule (the lead-in 'Neželjene pojave koje nije potrebno prijavljivati su'): they share the outcome, and their differences (detectable defects, the patient's condition, expiry, protective design, expected events, negligible risk; tač. f's second sentence, which brings back the duty after a death) are read by hand.
* reading: čl. 10 st. 1 and čl. 13 are read as exceptions to the duty of čl. 5 st. 2 (unless); čl. 12 st. 3 is not written as an exception, since the tool's exception tests one feature and the release covers only misuse that was not serious: its pair with čl. 5 st. 2 is reread (st. 3 is the narrower case of misuse and, read with st. 1, the act's own rule for misuse).
* reading: The manufacturer's own duty to report (čl. 6 st. 3 tač. b, 'prijaviti Agenciji neželjenu pojavu kada je udovoljeno kriterijima prijavljivanja shodno članu 5.') repeats čl. 5 st. 2 for manufacturers and registration holders and is left out (a seventh feature, the participant being the manufacturer, makes the probe too deep for the kernel); čl. 12 st. 1 ('Proizvođač treba prijaviti …') is written without its addressee, which is read by hand: every collision of čl. 12 st. 1 is reread for a manufacturer.
* reading: The releases of čl. 10, 12 st. 3 and 13 stand in Chapter II ('ULOGA PROIZVOĐAČA U SISTEMU MATERIOVIGILANSE') and čl. 33 in Chapter VI ('ULOGA OSTALIH SUDIONIKA U PROMETU'); the headings are not citable to the tool, so the rules are written without them and each collision between a release and čl. 33 is reread against them.
* not modelled (unsupported): čl. 15 st. 1, "Rokovi za prijavljivanje neželjenih pojava:": time limits (two, ten and thirty calendar days, 'ODMAH') are upper bounds on when the report is made, in days, which the tool's bound outcomes (KM only) do not take; read by hand: an event in two items (a serious threat to public health that also caused a death, tač. a and b) is under two bounds of which the shorter meets both, so no conduct is forbidden by one and required by the other.
* not modelled (unsupported): čl. 12 st. 2, "Pogrešno korištenje treba prijaviti Agenciji i u slučaju kada proizvođač:": a trend or a corrective action started by the manufacturer, facts about the manufacturer's conduct over many events, not about one event; read by hand: these duties widen st. 1 and do not meet st. 3's release except where a trend of non-serious misuse is observed, where st. 2 tač. a is the narrower case.
* not modelled (unsupported): čl. 11 st. 2, "Izvješće o trendu potrebno je dostaviti Agenciji kada dođe do značajnog povećanja učestalosti:": a trend report about many events, not the report of one event; read by hand: it reaches the events of čl. 10 (tač. b) only as a trend, which čl. 10 st. 1 tač. f also names, and so does not meet the release of one event.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.PnpMsPrijava

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava) (Službeni glasnik BiH 58/12). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava)",
    gazette := "Službeni glasnik BiH 58/12", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- ispunjeni su kriteriji za prijavljivanje iz čl. 5 st. 1 (čl. 5 st. 2) (čl. 5 st. 2: "Kada su ispunjeni kriteriji iz prethodne tačke") -/
  kriteriji : Bool
  /-- sudionik vrši uvoz, promet na veliko ili malo medicinskim sredstvima (čl. 33 st. 1) (čl. 33 st. 1: "Pravne i fizičke osobe koje vrše uvoz, promet na veliko ili malo medicinskim sredstvima") -/
  promet : Bool
  /-- pojava je od vrste koju navodi čl. 10 st. 1 tač. a–f (čl. 10 st. 1: "Neželjene pojave koje nije potrebno prijavljivati su") -/
  cl10 : Bool
  /-- pojava je pogrešno korištenje medicinskog sredstva (čl. 12, čl. 4 tač. 15) (čl. 12 st. 1: "pogrešno korištenje medicinskog sredstva") -/
  pogresno : Bool
  /-- pogrešno korištenje dovelo je do smrti, ozbiljnog pogoršanja zdravstvenog stanja ili ozbiljne prijetnje javnom zdravlju (čl. 12 st. 1) (čl. 12 st. 1: "koje je dovelo do smrti ili do ozbiljnog pogoršanja zdravstvenog stanja ili do ozbiljne prijetnje javnom zdravlju") -/
  ozbiljno : Bool
  /-- pojava je proizašla iz neuobičajene upotrebe medicinskog sredstva (čl. 13, čl. 4 tač. 3) (čl. 13: "proizašle iz neuobičajene upotrebe medicinskog sredstva") -/
  neuobicajena : Bool
  deriving DecidableEq, Repr

/-- kriteriji = false, promet = false, cl10 = false, pogresno = false, ozbiljno = false, neuobicajena = false -/
def a0 : Features := ⟨false, false, false, false, false, false⟩
/-- kriteriji = false, promet = false, cl10 = false, pogresno = false, ozbiljno = false, neuobicajena = true -/
def a1 : Features := ⟨false, false, false, false, false, true⟩
/-- kriteriji = false, promet = false, cl10 = false, pogresno = false, ozbiljno = true, neuobicajena = false -/
def a2 : Features := ⟨false, false, false, false, true, false⟩
/-- kriteriji = false, promet = false, cl10 = false, pogresno = false, ozbiljno = true, neuobicajena = true -/
def a3 : Features := ⟨false, false, false, false, true, true⟩
/-- kriteriji = false, promet = false, cl10 = false, pogresno = true, ozbiljno = false, neuobicajena = false -/
def a4 : Features := ⟨false, false, false, true, false, false⟩
/-- kriteriji = false, promet = false, cl10 = false, pogresno = true, ozbiljno = false, neuobicajena = true -/
def a5 : Features := ⟨false, false, false, true, false, true⟩
/-- kriteriji = false, promet = false, cl10 = false, pogresno = true, ozbiljno = true, neuobicajena = false -/
def a6 : Features := ⟨false, false, false, true, true, false⟩
/-- kriteriji = false, promet = false, cl10 = false, pogresno = true, ozbiljno = true, neuobicajena = true -/
def a7 : Features := ⟨false, false, false, true, true, true⟩
/-- kriteriji = false, promet = false, cl10 = true, pogresno = false, ozbiljno = false, neuobicajena = false -/
def a8 : Features := ⟨false, false, true, false, false, false⟩
/-- kriteriji = false, promet = false, cl10 = true, pogresno = false, ozbiljno = false, neuobicajena = true -/
def a9 : Features := ⟨false, false, true, false, false, true⟩
/-- kriteriji = false, promet = false, cl10 = true, pogresno = false, ozbiljno = true, neuobicajena = false -/
def a10 : Features := ⟨false, false, true, false, true, false⟩
/-- kriteriji = false, promet = false, cl10 = true, pogresno = false, ozbiljno = true, neuobicajena = true -/
def a11 : Features := ⟨false, false, true, false, true, true⟩
/-- kriteriji = false, promet = false, cl10 = true, pogresno = true, ozbiljno = false, neuobicajena = false -/
def a12 : Features := ⟨false, false, true, true, false, false⟩
/-- kriteriji = false, promet = false, cl10 = true, pogresno = true, ozbiljno = false, neuobicajena = true -/
def a13 : Features := ⟨false, false, true, true, false, true⟩
/-- kriteriji = false, promet = false, cl10 = true, pogresno = true, ozbiljno = true, neuobicajena = false -/
def a14 : Features := ⟨false, false, true, true, true, false⟩
/-- kriteriji = false, promet = false, cl10 = true, pogresno = true, ozbiljno = true, neuobicajena = true -/
def a15 : Features := ⟨false, false, true, true, true, true⟩
/-- kriteriji = false, promet = true, cl10 = false, pogresno = false, ozbiljno = false, neuobicajena = false -/
def a16 : Features := ⟨false, true, false, false, false, false⟩
/-- kriteriji = false, promet = true, cl10 = false, pogresno = false, ozbiljno = false, neuobicajena = true -/
def a17 : Features := ⟨false, true, false, false, false, true⟩
/-- kriteriji = false, promet = true, cl10 = false, pogresno = false, ozbiljno = true, neuobicajena = false -/
def a18 : Features := ⟨false, true, false, false, true, false⟩
/-- kriteriji = false, promet = true, cl10 = false, pogresno = false, ozbiljno = true, neuobicajena = true -/
def a19 : Features := ⟨false, true, false, false, true, true⟩
/-- kriteriji = false, promet = true, cl10 = false, pogresno = true, ozbiljno = false, neuobicajena = false -/
def a20 : Features := ⟨false, true, false, true, false, false⟩
/-- kriteriji = false, promet = true, cl10 = false, pogresno = true, ozbiljno = false, neuobicajena = true -/
def a21 : Features := ⟨false, true, false, true, false, true⟩
/-- kriteriji = false, promet = true, cl10 = false, pogresno = true, ozbiljno = true, neuobicajena = false -/
def a22 : Features := ⟨false, true, false, true, true, false⟩
/-- kriteriji = false, promet = true, cl10 = false, pogresno = true, ozbiljno = true, neuobicajena = true -/
def a23 : Features := ⟨false, true, false, true, true, true⟩
/-- kriteriji = false, promet = true, cl10 = true, pogresno = false, ozbiljno = false, neuobicajena = false -/
def a24 : Features := ⟨false, true, true, false, false, false⟩
/-- kriteriji = false, promet = true, cl10 = true, pogresno = false, ozbiljno = false, neuobicajena = true -/
def a25 : Features := ⟨false, true, true, false, false, true⟩
/-- kriteriji = false, promet = true, cl10 = true, pogresno = false, ozbiljno = true, neuobicajena = false -/
def a26 : Features := ⟨false, true, true, false, true, false⟩
/-- kriteriji = false, promet = true, cl10 = true, pogresno = false, ozbiljno = true, neuobicajena = true -/
def a27 : Features := ⟨false, true, true, false, true, true⟩
/-- kriteriji = false, promet = true, cl10 = true, pogresno = true, ozbiljno = false, neuobicajena = false -/
def a28 : Features := ⟨false, true, true, true, false, false⟩
/-- kriteriji = false, promet = true, cl10 = true, pogresno = true, ozbiljno = false, neuobicajena = true -/
def a29 : Features := ⟨false, true, true, true, false, true⟩
/-- kriteriji = false, promet = true, cl10 = true, pogresno = true, ozbiljno = true, neuobicajena = false -/
def a30 : Features := ⟨false, true, true, true, true, false⟩
/-- kriteriji = false, promet = true, cl10 = true, pogresno = true, ozbiljno = true, neuobicajena = true -/
def a31 : Features := ⟨false, true, true, true, true, true⟩
/-- kriteriji = true, promet = false, cl10 = false, pogresno = false, ozbiljno = false, neuobicajena = false -/
def a32 : Features := ⟨true, false, false, false, false, false⟩
/-- kriteriji = true, promet = false, cl10 = false, pogresno = false, ozbiljno = false, neuobicajena = true -/
def a33 : Features := ⟨true, false, false, false, false, true⟩
/-- kriteriji = true, promet = false, cl10 = false, pogresno = false, ozbiljno = true, neuobicajena = false -/
def a34 : Features := ⟨true, false, false, false, true, false⟩
/-- kriteriji = true, promet = false, cl10 = false, pogresno = false, ozbiljno = true, neuobicajena = true -/
def a35 : Features := ⟨true, false, false, false, true, true⟩
/-- kriteriji = true, promet = false, cl10 = false, pogresno = true, ozbiljno = false, neuobicajena = false -/
def a36 : Features := ⟨true, false, false, true, false, false⟩
/-- kriteriji = true, promet = false, cl10 = false, pogresno = true, ozbiljno = false, neuobicajena = true -/
def a37 : Features := ⟨true, false, false, true, false, true⟩
/-- kriteriji = true, promet = false, cl10 = false, pogresno = true, ozbiljno = true, neuobicajena = false -/
def a38 : Features := ⟨true, false, false, true, true, false⟩
/-- kriteriji = true, promet = false, cl10 = false, pogresno = true, ozbiljno = true, neuobicajena = true -/
def a39 : Features := ⟨true, false, false, true, true, true⟩
/-- kriteriji = true, promet = false, cl10 = true, pogresno = false, ozbiljno = false, neuobicajena = false -/
def a40 : Features := ⟨true, false, true, false, false, false⟩
/-- kriteriji = true, promet = false, cl10 = true, pogresno = false, ozbiljno = false, neuobicajena = true -/
def a41 : Features := ⟨true, false, true, false, false, true⟩
/-- kriteriji = true, promet = false, cl10 = true, pogresno = false, ozbiljno = true, neuobicajena = false -/
def a42 : Features := ⟨true, false, true, false, true, false⟩
/-- kriteriji = true, promet = false, cl10 = true, pogresno = false, ozbiljno = true, neuobicajena = true -/
def a43 : Features := ⟨true, false, true, false, true, true⟩
/-- kriteriji = true, promet = false, cl10 = true, pogresno = true, ozbiljno = false, neuobicajena = false -/
def a44 : Features := ⟨true, false, true, true, false, false⟩
/-- kriteriji = true, promet = false, cl10 = true, pogresno = true, ozbiljno = false, neuobicajena = true -/
def a45 : Features := ⟨true, false, true, true, false, true⟩
/-- kriteriji = true, promet = false, cl10 = true, pogresno = true, ozbiljno = true, neuobicajena = false -/
def a46 : Features := ⟨true, false, true, true, true, false⟩
/-- kriteriji = true, promet = false, cl10 = true, pogresno = true, ozbiljno = true, neuobicajena = true -/
def a47 : Features := ⟨true, false, true, true, true, true⟩
/-- kriteriji = true, promet = true, cl10 = false, pogresno = false, ozbiljno = false, neuobicajena = false -/
def a48 : Features := ⟨true, true, false, false, false, false⟩
/-- kriteriji = true, promet = true, cl10 = false, pogresno = false, ozbiljno = false, neuobicajena = true -/
def a49 : Features := ⟨true, true, false, false, false, true⟩
/-- kriteriji = true, promet = true, cl10 = false, pogresno = false, ozbiljno = true, neuobicajena = false -/
def a50 : Features := ⟨true, true, false, false, true, false⟩
/-- kriteriji = true, promet = true, cl10 = false, pogresno = false, ozbiljno = true, neuobicajena = true -/
def a51 : Features := ⟨true, true, false, false, true, true⟩
/-- kriteriji = true, promet = true, cl10 = false, pogresno = true, ozbiljno = false, neuobicajena = false -/
def a52 : Features := ⟨true, true, false, true, false, false⟩
/-- kriteriji = true, promet = true, cl10 = false, pogresno = true, ozbiljno = false, neuobicajena = true -/
def a53 : Features := ⟨true, true, false, true, false, true⟩
/-- kriteriji = true, promet = true, cl10 = false, pogresno = true, ozbiljno = true, neuobicajena = false -/
def a54 : Features := ⟨true, true, false, true, true, false⟩
/-- kriteriji = true, promet = true, cl10 = false, pogresno = true, ozbiljno = true, neuobicajena = true -/
def a55 : Features := ⟨true, true, false, true, true, true⟩
/-- kriteriji = true, promet = true, cl10 = true, pogresno = false, ozbiljno = false, neuobicajena = false -/
def a56 : Features := ⟨true, true, true, false, false, false⟩
/-- kriteriji = true, promet = true, cl10 = true, pogresno = false, ozbiljno = false, neuobicajena = true -/
def a57 : Features := ⟨true, true, true, false, false, true⟩
/-- kriteriji = true, promet = true, cl10 = true, pogresno = false, ozbiljno = true, neuobicajena = false -/
def a58 : Features := ⟨true, true, true, false, true, false⟩
/-- kriteriji = true, promet = true, cl10 = true, pogresno = false, ozbiljno = true, neuobicajena = true -/
def a59 : Features := ⟨true, true, true, false, true, true⟩
/-- kriteriji = true, promet = true, cl10 = true, pogresno = true, ozbiljno = false, neuobicajena = false -/
def a60 : Features := ⟨true, true, true, true, false, false⟩
/-- kriteriji = true, promet = true, cl10 = true, pogresno = true, ozbiljno = false, neuobicajena = true -/
def a61 : Features := ⟨true, true, true, true, false, true⟩
/-- kriteriji = true, promet = true, cl10 = true, pogresno = true, ozbiljno = true, neuobicajena = false -/
def a62 : Features := ⟨true, true, true, true, true, false⟩
/-- kriteriji = true, promet = true, cl10 = true, pogresno = true, ozbiljno = true, neuobicajena = true -/
def a63 : Features := ⟨true, true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31, a32, a33, a34, a35, a36, a37, a38, a39, a40, a41, a42, a43, a44, a45, a46, a47, a48, a49, a50, a51, a52, a53, a54, a55, a56, a57, a58, a59, a60, a61, a62, a63], fun f => by cases f with | mk x0 x1 x2 x3 x4 x5 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> cases x5 <;> decide⟩

/-- whether the participant reports the event to the Agency. -/
inductive Outcome where
  /-- prijaviti -/
  | prijava
  /-- nije potrebno prijavljivati -/
  | bez
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5 st. 2, its own conditions: "Kada su ispunjeni kriteriji iz prethodne tačke, sudionici u sistemu vigilanse medicinskih sredstava su dužni prijaviti Agenciji tu neželjenu pojavu putem pošte, faksa ili e-maila." -/
def c5_2 : FRule Features Outcome :=
  ⟨"čl. 5 st. 2", [⟨fun f => decide (f.kriteriji = true), .always⟩], Outcome.prijava⟩
/-- čl. 5 st. 2 as the grid takes it, minus its exceptions (čl. 10 st. 1: "Neželjene pojave koje nije potrebno prijavljivati su"; čl. 13: "Neželjene pojave proizašle iz neuobičajene upotrebe medicinskog sredstva nije potrebno prijavljivati Agenciji."). -/
def g5_2 : FRule Features Outcome := c5_2.minus [(fun f => decide (f.cl10 = true)), (fun f => decide (f.neuobicajena = true))]
/-- čl. 10 st. 1, its own conditions: "Neželjene pojave koje nije potrebno prijavljivati su" -/
def c10_1 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1", [⟨fun f => decide (f.cl10 = true), .always⟩], Outcome.bez⟩
def g10_1 : FRule Features Outcome := c10_1
/-- čl. 12 st. 1, its own conditions: "Proizvođač treba prijaviti Agenciji pogrešno korištenje medicinskog sredstva koje je dovelo do smrti ili do ozbiljnog pogoršanja zdravstvenog stanja ili do ozbiljne prijetnje javnom zdravlju." -/
def c12_1 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1", [⟨fun f => decide (f.pogresno = true) && decide (f.ozbiljno = true), .always⟩], Outcome.prijava⟩
def g12_1 : FRule Features Outcome := c12_1
/-- čl. 12 st. 3, its own conditions: "Pogrešno korištenje medicinskih sredstava koje nije dovelo do smrti ili do ozbiljnog pogoršanja zdravstvenog stanja, niti do ozbiljne prijetnje javnom zdravlju, nije potrebno prijavljivati." -/
def c12_3 : FRule Features Outcome :=
  ⟨"čl. 12 st. 3", [⟨fun f => decide (f.pogresno = true) && decide (f.ozbiljno = false), .always⟩], Outcome.bez⟩
def g12_3 : FRule Features Outcome := c12_3
/-- čl. 13, its own conditions: "Neželjene pojave proizašle iz neuobičajene upotrebe medicinskog sredstva nije potrebno prijavljivati Agenciji." -/
def c13 : FRule Features Outcome :=
  ⟨"čl. 13", [⟨fun f => decide (f.neuobicajena = true), .always⟩], Outcome.bez⟩
def g13 : FRule Features Outcome := c13
/-- čl. 33 st. 1, its own conditions: "Pravne i fizičke osobe koje vrše uvoz, promet na veliko ili malo medicinskim sredstvima moraju odmah, u roku od 24 sata od kada su upoznati s neželjenom pojavom u vezi s medicinskim sredstvom, o tome izvijestiti Agenciji" -/
def c33_1 : FRule Features Outcome :=
  ⟨"čl. 33 st. 1", [⟨fun f => decide (f.promet = true), .always⟩], Outcome.prijava⟩
def g33_1 : FRule Features Outcome := c33_1

def rules : List (FRule Features Outcome) :=
  [g5_2, g10_1, g12_1, g12_3, g13, g33_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 5 st. 2, its own conditions: "Kada su ispunjeni kriteriji iz prethodne tačke, sudionici u sistemu vigilanse medicinskih sredstava su dužni prijaviti Agenciji tu neželjenu pojavu putem pošte, faksa ili e-maila." -/
def c5_2 : FRule Features Outcome :=
  ⟨"čl. 5 st. 2", [⟨fun f => decide (f.kriteriji = true), .always⟩], Outcome.prijava⟩
def g5_2 : FRule Features Outcome := c5_2
/-- čl. 10 st. 1, its own conditions: "Neželjene pojave koje nije potrebno prijavljivati su" -/
def c10_1 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1", [⟨fun f => decide (f.cl10 = true), .always⟩], Outcome.bez⟩
def g10_1 : FRule Features Outcome := c10_1
/-- čl. 12 st. 1, its own conditions: "Proizvođač treba prijaviti Agenciji pogrešno korištenje medicinskog sredstva koje je dovelo do smrti ili do ozbiljnog pogoršanja zdravstvenog stanja ili do ozbiljne prijetnje javnom zdravlju." -/
def c12_1 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1", [⟨fun f => decide (f.pogresno = true) && decide (f.ozbiljno = true), .always⟩], Outcome.prijava⟩
def g12_1 : FRule Features Outcome := c12_1
/-- čl. 12 st. 3, its own conditions: "Pogrešno korištenje medicinskih sredstava koje nije dovelo do smrti ili do ozbiljnog pogoršanja zdravstvenog stanja, niti do ozbiljne prijetnje javnom zdravlju, nije potrebno prijavljivati." -/
def c12_3 : FRule Features Outcome :=
  ⟨"čl. 12 st. 3", [⟨fun f => decide (f.pogresno = true) && decide (f.ozbiljno = false), .always⟩], Outcome.bez⟩
def g12_3 : FRule Features Outcome := c12_3
/-- čl. 13, its own conditions: "Neželjene pojave proizašle iz neuobičajene upotrebe medicinskog sredstva nije potrebno prijavljivati Agenciji." -/
def c13 : FRule Features Outcome :=
  ⟨"čl. 13", [⟨fun f => decide (f.neuobicajena = true), .always⟩], Outcome.bez⟩
def g13 : FRule Features Outcome := c13
/-- čl. 33 st. 1, its own conditions: "Pravne i fizičke osobe koje vrše uvoz, promet na veliko ili malo medicinskim sredstvima moraju odmah, u roku od 24 sata od kada su upoznati s neželjenom pojavom u vezi s medicinskim sredstvom, o tome izvijestiti Agenciji" -/
def c33_1 : FRule Features Outcome :=
  ⟨"čl. 33 st. 1", [⟨fun f => decide (f.promet = true), .always⟩], Outcome.prijava⟩
def g33_1 : FRule Features Outcome := c33_1

def rules : List (FRule Features Outcome) :=
  [g5_2, g10_1, g12_1, g12_3, g13, g33_1]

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

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1")] := by decide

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

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1")] := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a20: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) =
    .found [([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3")] := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a22: no two rules give different outcomes for any value. -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) = .none := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a24: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3")] := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a32: no two rules give different outcomes for any value. -/
theorem text_overlaps_32 : checkOverlaps (Text.schedule.at a32) = .none := by decide

/-- Text, a33: no two rules give different outcomes for any value. -/
theorem text_overlaps_33 : checkOverlaps (Text.schedule.at a33) = .none := by decide

/-- Text, a34: no two rules give different outcomes for any value. -/
theorem text_overlaps_34 : checkOverlaps (Text.schedule.at a34) = .none := by decide

/-- Text, a35: no two rules give different outcomes for any value. -/
theorem text_overlaps_35 : checkOverlaps (Text.schedule.at a35) = .none := by decide

/-- Text, a36: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_36 : checkOverlaps (Text.schedule.at a36) =
    .found [([], "čl. 5 st. 2", "čl. 12 st. 3"),
      ([], "čl. 12 st. 3", "čl. 5 st. 2")] := by decide

/-- Text, a37: no two rules give different outcomes for any value. -/
theorem text_overlaps_37 : checkOverlaps (Text.schedule.at a37) = .none := by decide

/-- Text, a38: no two rules give different outcomes for any value. -/
theorem text_overlaps_38 : checkOverlaps (Text.schedule.at a38) = .none := by decide

/-- Text, a39: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_39 : checkOverlaps (Text.schedule.at a39) =
    .found [([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1")] := by decide

/-- Text, a40: no two rules give different outcomes for any value. -/
theorem text_overlaps_40 : checkOverlaps (Text.schedule.at a40) = .none := by decide

/-- Text, a41: no two rules give different outcomes for any value. -/
theorem text_overlaps_41 : checkOverlaps (Text.schedule.at a41) = .none := by decide

/-- Text, a42: no two rules give different outcomes for any value. -/
theorem text_overlaps_42 : checkOverlaps (Text.schedule.at a42) = .none := by decide

/-- Text, a43: no two rules give different outcomes for any value. -/
theorem text_overlaps_43 : checkOverlaps (Text.schedule.at a43) = .none := by decide

/-- Text, a44: no two rules give different outcomes for any value. -/
theorem text_overlaps_44 : checkOverlaps (Text.schedule.at a44) = .none := by decide

/-- Text, a45: no two rules give different outcomes for any value. -/
theorem text_overlaps_45 : checkOverlaps (Text.schedule.at a45) = .none := by decide

/-- Text, a46: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_46 : checkOverlaps (Text.schedule.at a46) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1")] := by decide

/-- Text, a47: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_47 : checkOverlaps (Text.schedule.at a47) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1")] := by decide

/-- Text, a48: no two rules give different outcomes for any value. -/
theorem text_overlaps_48 : checkOverlaps (Text.schedule.at a48) = .none := by decide

/-- Text, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_49 : checkOverlaps (Text.schedule.at a49) =
    .found [([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a50: no two rules give different outcomes for any value. -/
theorem text_overlaps_50 : checkOverlaps (Text.schedule.at a50) = .none := by decide

/-- Text, a51: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_51 : checkOverlaps (Text.schedule.at a51) =
    .found [([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a52: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_52 : checkOverlaps (Text.schedule.at a52) =
    .found [([], "čl. 5 st. 2", "čl. 12 st. 3"),
      ([], "čl. 12 st. 3", "čl. 5 st. 2"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3")] := by decide

/-- Text, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_53 : checkOverlaps (Text.schedule.at a53) =
    .found [([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a54: no two rules give different outcomes for any value. -/
theorem text_overlaps_54 : checkOverlaps (Text.schedule.at a54) = .none := by decide

/-- Text, a55: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_55 : checkOverlaps (Text.schedule.at a55) =
    .found [([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a56: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_56 : checkOverlaps (Text.schedule.at a56) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Text, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_57 : checkOverlaps (Text.schedule.at a57) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a58: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_58 : checkOverlaps (Text.schedule.at a58) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Text, a59: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_59 : checkOverlaps (Text.schedule.at a59) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a60: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_60 : checkOverlaps (Text.schedule.at a60) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3")] := by decide

/-- Text, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_61 : checkOverlaps (Text.schedule.at a61) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Text, a62: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_62 : checkOverlaps (Text.schedule.at a62) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Text, a63: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_63 : checkOverlaps (Text.schedule.at a63) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

theorem text_reach_c5_2 : Text.g5_2.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_2.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_1 : Text.g10_1.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1 : Text.g12_1.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_3 : Text.g12_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13 : Text.g13.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c33_1 : Text.g33_1.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_1.cond a16) = .found [[]] by decide)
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

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1")] := by decide

/-- Noexc, a8: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) = .none := by decide

/-- Noexc, a9: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) = .none := by decide

/-- Noexc, a10: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) = .none := by decide

/-- Noexc, a11: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) = .none := by decide

/-- Noexc, a12: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) = .none := by decide

/-- Noexc, a13: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) = .none := by decide

/-- Noexc, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1")] := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1")] := by decide

/-- Noexc, a16: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_16 : checkOverlaps (Noexc.schedule.at a16) = .none := by decide

/-- Noexc, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_17 : checkOverlaps (Noexc.schedule.at a17) =
    .found [([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a18: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_18 : checkOverlaps (Noexc.schedule.at a18) = .none := by decide

/-- Noexc, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_19 : checkOverlaps (Noexc.schedule.at a19) =
    .found [([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a20: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_20 : checkOverlaps (Noexc.schedule.at a20) =
    .found [([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3")] := by decide

/-- Noexc, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_21 : checkOverlaps (Noexc.schedule.at a21) =
    .found [([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a22: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_22 : checkOverlaps (Noexc.schedule.at a22) = .none := by decide

/-- Noexc, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_23 : checkOverlaps (Noexc.schedule.at a23) =
    .found [([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a24: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_24 : checkOverlaps (Noexc.schedule.at a24) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Noexc, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_25 : checkOverlaps (Noexc.schedule.at a25) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_26 : checkOverlaps (Noexc.schedule.at a26) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Noexc, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_27 : checkOverlaps (Noexc.schedule.at a27) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_28 : checkOverlaps (Noexc.schedule.at a28) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3")] := by decide

/-- Noexc, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_29 : checkOverlaps (Noexc.schedule.at a29) =
    .found [([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_30 : checkOverlaps (Noexc.schedule.at a30) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Noexc, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_31 : checkOverlaps (Noexc.schedule.at a31) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 12 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a32: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_32 : checkOverlaps (Noexc.schedule.at a32) = .none := by decide

/-- Noexc, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_33 : checkOverlaps (Noexc.schedule.at a33) =
    .found [([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 13", "čl. 5 st. 2")] := by decide

/-- Noexc, a34: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_34 : checkOverlaps (Noexc.schedule.at a34) = .none := by decide

/-- Noexc, a35: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_35 : checkOverlaps (Noexc.schedule.at a35) =
    .found [([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 13", "čl. 5 st. 2")] := by decide

/-- Noexc, a36: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_36 : checkOverlaps (Noexc.schedule.at a36) =
    .found [([], "čl. 5 st. 2", "čl. 12 st. 3"),
      ([], "čl. 12 st. 3", "čl. 5 st. 2")] := by decide

/-- Noexc, a37: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_37 : checkOverlaps (Noexc.schedule.at a37) =
    .found [([], "čl. 5 st. 2", "čl. 12 st. 3"),
      ([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 12 st. 3", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 5 st. 2")] := by decide

/-- Noexc, a38: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_38 : checkOverlaps (Noexc.schedule.at a38) = .none := by decide

/-- Noexc, a39: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_39 : checkOverlaps (Noexc.schedule.at a39) =
    .found [([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 12 st. 1")] := by decide

/-- Noexc, a40: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_40 : checkOverlaps (Noexc.schedule.at a40) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2")] := by decide

/-- Noexc, a41: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_41 : checkOverlaps (Noexc.schedule.at a41) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 5 st. 2")] := by decide

/-- Noexc, a42: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_42 : checkOverlaps (Noexc.schedule.at a42) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2")] := by decide

/-- Noexc, a43: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_43 : checkOverlaps (Noexc.schedule.at a43) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 5 st. 2")] := by decide

/-- Noexc, a44: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_44 : checkOverlaps (Noexc.schedule.at a44) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 5 st. 2", "čl. 12 st. 3"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 12 st. 3", "čl. 5 st. 2")] := by decide

/-- Noexc, a45: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_45 : checkOverlaps (Noexc.schedule.at a45) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 5 st. 2", "čl. 12 st. 3"),
      ([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 12 st. 3", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 5 st. 2")] := by decide

/-- Noexc, a46: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_46 : checkOverlaps (Noexc.schedule.at a46) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1")] := by decide

/-- Noexc, a47: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_47 : checkOverlaps (Noexc.schedule.at a47) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 12 st. 1")] := by decide

/-- Noexc, a48: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_48 : checkOverlaps (Noexc.schedule.at a48) = .none := by decide

/-- Noexc, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_49 : checkOverlaps (Noexc.schedule.at a49) =
    .found [([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 13", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a50: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_50 : checkOverlaps (Noexc.schedule.at a50) = .none := by decide

/-- Noexc, a51: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_51 : checkOverlaps (Noexc.schedule.at a51) =
    .found [([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 13", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a52: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_52 : checkOverlaps (Noexc.schedule.at a52) =
    .found [([], "čl. 5 st. 2", "čl. 12 st. 3"),
      ([], "čl. 12 st. 3", "čl. 5 st. 2"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3")] := by decide

/-- Noexc, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_53 : checkOverlaps (Noexc.schedule.at a53) =
    .found [([], "čl. 5 st. 2", "čl. 12 st. 3"),
      ([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 12 st. 3", "čl. 5 st. 2"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a54: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_54 : checkOverlaps (Noexc.schedule.at a54) = .none := by decide

/-- Noexc, a55: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_55 : checkOverlaps (Noexc.schedule.at a55) =
    .found [([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 12 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a56: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_56 : checkOverlaps (Noexc.schedule.at a56) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Noexc, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_57 : checkOverlaps (Noexc.schedule.at a57) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a58: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_58 : checkOverlaps (Noexc.schedule.at a58) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Noexc, a59: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_59 : checkOverlaps (Noexc.schedule.at a59) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a60: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_60 : checkOverlaps (Noexc.schedule.at a60) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 5 st. 2", "čl. 12 st. 3"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 3", "čl. 5 st. 2"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3")] := by decide

/-- Noexc, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_61 : checkOverlaps (Noexc.schedule.at a61) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 5 st. 2", "čl. 12 st. 3"),
      ([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 3", "čl. 5 st. 2"),
      ([], "čl. 12 st. 3", "čl. 33 st. 1"),
      ([], "čl. 13", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 12 st. 3"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

/-- Noexc, a62: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_62 : checkOverlaps (Noexc.schedule.at a62) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1")] := by decide

/-- Noexc, a63: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_63 : checkOverlaps (Noexc.schedule.at a63) =
    .found [([], "čl. 5 st. 2", "čl. 10 st. 1"),
      ([], "čl. 5 st. 2", "čl. 13"),
      ([], "čl. 10 st. 1", "čl. 5 st. 2"),
      ([], "čl. 10 st. 1", "čl. 12 st. 1"),
      ([], "čl. 10 st. 1", "čl. 33 st. 1"),
      ([], "čl. 12 st. 1", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1", "čl. 13"),
      ([], "čl. 13", "čl. 5 st. 2"),
      ([], "čl. 13", "čl. 12 st. 1"),
      ([], "čl. 13", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 10 st. 1"),
      ([], "čl. 33 st. 1", "čl. 13")] := by decide

theorem noexc_reach_c5_2 : Noexc.g5_2.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g5_2.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c10_1 : Noexc.g10_1.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g10_1.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_1 : Noexc.g12_1.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_1.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_3 : Noexc.g12_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c13 : Noexc.g13.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g13.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c33_1 : Noexc.g33_1.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g33_1.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One adverse event with a medical device (čl. 4 tač. 2) known to one participant in the vigilance system (čl. 3), by six yes/no facts: the reporting criteria of čl. 5 st. 1 are met; the participant imports or trades in devices (čl. 33 st. 1); the event is of a kind čl. 10 st. 1 lists (items a–f, taken together); the event is a misuse of the device (čl. 12, čl. 4 tač. 15); the misuse led to death, serious deterioration of health or a serious threat to public health (čl. 12 st. 1); the event arose from unusual use (čl. 13, čl. 4 tač. 3). Independent here; which combinations occur is read by hand. -/
structure Event where
  /-- ispunjeni su kriteriji za prijavljivanje iz čl. 5 st. 1 (čl. 5 st. 2) -/
  kriteriji : Bool
  /-- sudionik vrši uvoz, promet na veliko ili malo medicinskim sredstvima (čl. 33 st. 1) -/
  promet : Bool
  /-- pojava je od vrste koju navodi čl. 10 st. 1 tač. a–f -/
  cl10 : Bool
  /-- pojava je pogrešno korištenje medicinskog sredstva (čl. 12, čl. 4 tač. 15) -/
  pogresno : Bool
  /-- pogrešno korištenje dovelo je do smrti, ozbiljnog pogoršanja zdravstvenog stanja ili ozbiljne prijetnje javnom zdravlju (čl. 12 st. 1) -/
  ozbiljno : Bool
  /-- pojava je proizašla iz neuobičajene upotrebe medicinskog sredstva (čl. 13, čl. 4 tač. 3) -/
  neuobicajena : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Event`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Event where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Event`. -/
def feat (s : Event) : Features := ⟨s.kriteriji, s.promet, s.cl10, s.pogresno, s.ozbiljno, s.neuobicajena⟩

/-- čl. 12 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c12_1 : Norm Event Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1") Text.c12_1 []

/-- čl. 13, a duty with no exception written elsewhere. -/
abbrev n_c13 : Norm Event Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13") Text.c13 []

/-- čl. 10 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c10_1 : Norm Event Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 1") Text.c10_1 []

/-- čl. 33 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c33_1 : Norm Event Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 33 st. 1") Text.c33_1 []

/-- čl. 12 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c12_3 : Norm Event Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 3") Text.c12_3 []

/-- čl. 5 st. 2, a duty with its exceptions čl. 10 st. 1, čl. 13. -/
abbrev n_c5_2 : Norm Event Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5 st. 2") Text.c5_2 [(src "čl. 10 st. 1", fun f => decide (f.cl10 = true)), (src "čl. 13", fun f => decide (f.neuobicajena = true))]

theorem collide_c12_1_c13 : Collide n_c12_1 n_c13 ⟨false, false, false, true, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 st. 1 only, one under čl. 13 only): no
priority rule settles the collision. -/
theorem genuine_c12_1_c13 : GenuineConflictAt n_c12_1 n_c13 ⟨false, false, false, true, true, true⟩ :=
  ⟨collide_c12_1_c13, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, true, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c10_1_c12_1 : Collide n_c10_1 n_c12_1 ⟨false, false, true, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 10 st. 1 only, one under čl. 12 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c10_1_c12_1 : GenuineConflictAt n_c10_1 n_c12_1 ⟨false, false, true, true, true, false⟩ :=
  ⟨collide_c10_1_c12_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c13_c33_1 : Collide n_c13 n_c33_1 ⟨false, true, false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 13 only, one under čl. 33 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c13_c33_1 : GenuineConflictAt n_c13 n_c33_1 ⟨false, true, false, false, false, true⟩ :=
  ⟨collide_c13_c33_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c12_3_c33_1 : Collide n_c12_3 n_c33_1 ⟨false, true, false, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 st. 3 only, one under čl. 33 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c12_3_c33_1 : GenuineConflictAt n_c12_3 n_c33_1 ⟨false, true, false, true, false, false⟩ :=
  ⟨collide_c12_3_c33_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c10_1_c33_1 : Collide n_c10_1 n_c33_1 ⟨false, true, true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 10 st. 1 only, one under čl. 33 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c10_1_c33_1 : GenuineConflictAt n_c10_1 n_c33_1 ⟨false, true, true, false, false, false⟩ :=
  ⟨collide_c10_1_c33_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c5_2_c12_3 : Collide n_c5_2 n_c12_3 ⟨true, false, false, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 st. 2 only, one under čl. 12 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c5_2_c12_3 : GenuineConflictAt n_c5_2 n_c12_3 ⟨true, false, false, true, false, false⟩ :=
  ⟨collide_c5_2_c12_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 5 st. 2 and čl. 13 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c5_2_c13 : ∀ s, ¬ Collide n_c5_2 n_c13 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 5 st. 2 and čl. 10 st. 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c5_2_c10_1 : ∀ s, ¬ Collide n_c5_2 n_c10_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.PnpMsPrijava
