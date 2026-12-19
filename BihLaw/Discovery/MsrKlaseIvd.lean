import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.MsrKlaseIvd

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/msr-klase-ivd.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o medicinskim sredstvima (4/10, 21/22) čl. 5 st. 4 (21/22, Pravila 1 and 3–7): the class A, B, C or D of an in vitro diagnostic device by its purpose, self-testing, general laboratory use and controls without assigned values.

* act: Pravilnik o medicinskim sredstvima, Službeni glasnik BiH 4/10, 21/22; jurisdiction `state`, rank `bylaw`;
  version: 4/10 with 21/22 applied (čl. 5 st. 4 inserted and čl. 8 replaced by 21/22); not an official consolidated text.
* situation: An in vitro diagnostic device that is not for blood grouping or tissue typing (Pravilo 2 is outside: it restricts the situation type for every rule alike), by six yes/no facts: whether it is intended for one of the purposes of Pravilo 1 (tač. a 1–3: transmissible agents in blood, cells, tissues or organs for transfusion or transplantation; a transmissible agent causing a life-threatening disease with a high risk of spreading; the infectious load of a life-threatening disease); for one of the purposes of Pravilo 3 (tač. c 1–13); whether it is for self-testing (tač. d 1); whether it is one of the self-tests named in the exception of tač. d 1 (pregnancy, fertility, cholesterol, glucose, erythrocytes, leucocytes and bacteria in urine); whether it is one of the devices of Pravilo 5 (tač. e 1–3: general laboratory products, instruments for in vitro procedures, specimen receptacles); whether it is a control without a quantitative or qualitative assigned value (tač. g). Independent here; which combinations occur is read by hand.
* measures: .
* feature `svrhaD` (yes/no): sredstvo je predviđeno za neku od svrha Pravila 1 (čl. 5 st. 4 tač. a 1–3) (čl. 5 st. 4 tač. a: "Sredstva predviđena za upotrebu u slijedeće svrhe, svrstavaju se u klasu D").
* feature `svrhaC` (yes/no): sredstvo je namijenjeno za neku od svrha Pravila 3 (čl. 5 st. 4 tač. c 1–13) (čl. 5 st. 4 tač. c: "Sredstva se svrstavaju u klasu C ako su namijenjena").
* feature `samotest` (yes/no): sredstvo je namijenjeno za samotestiranje (čl. 5 st. 4 tač. d 1) (čl. 5 st. 4 tač. d: "Sredstva namijenjena za samotestiranje").
* feature `samotestB` (yes/no): sredstvo je za otkrivanje trudnoće, testiranje plodnosti, utvrđivanje nivoa holesterola ili otkrivanje glukoze, eritrocita, leukocita i bakterija u urinu (čl. 5 st. 4 tač. d 1, izuzetak) (čl. 5 st. 4 tač. d: "osim sredstava za otkrivanje trudnoće, testiranje plodnosti i utvrđivanje nivoa holesterola te sredstava za otkrivanje glukoze, eritrocita, leukocita i bakterija u urinu").
* feature `opceA` (yes/no): sredstvo je jedno od sredstava Pravila 5 (čl. 5 st. 4 tač. e 1–3) (čl. 5 st. 4 tač. e: "Slijedeća sredstva svrstavaju se u klasu A").
* feature `kontrola` (yes/no): sredstvo predstavlja kontrolu bez kvantitativne ili kvalitativne pripisane vrijednosti (čl. 5 st. 4 tač. g) (čl. 5 st. 4 tač. g: "kontrole bez kvantitativne ili kvalitativne pripisane vrijednosti").
* the search runs once per feature assignment (64, `assignments`), each a threshold grid.
* no gap search: Pravilo 6 (tač. f) classifies every device the rules above it do not cover, so only the self-tests of the exception of tač. d 1 (whose class B is outside) are without a rule on the grid, and they have one in the act.
* reading: The outcome is the class of čl. 5 st. 4 ('Za razvrstavanje in vitro medicinskih sredstava u Klase A, B, C i D'), read as exclusive values (Outcomes.exact).
* reading: čl. 8 st. 7 (21/22, with the in vitro rules st. 2 second sentence, 5, 6 and 9 inserted by the same amendment) orders collisions between rules by 'razvrstavanje u višu klasu', which the grid does not take. The act states no order of A–D (čl. 4 st. 1 orders only I–III by risk). Read here as rising from A to D: čl. 5 st. 4 lists them 'A, B, C i D'; Pravilo 4 gives the self-tests of lower risk B as the exception to C, and Pravilo 2 gives the critical blood-group systems (ABO, Rhesus, Kell, Kidd, Duffy) D as the exception to C; čl. 69 st. 1 tač. c exempts 'Klase A' from the certificate of conformity; and 21/22 čl. 5 says it takes over Annex VIII of Regulation (EU) 2017/746, whose classes rise from A to D (meta.json). Without that order, čl. 8 st. 7 would not decide a collision between two of these rules.
* reading: Each of Pravila 1, 3 and 5 is one feature (its purposes or devices, items 1–3, 1–13 and 1–3); the items are not tested one by one. Read by hand: Pravilo 3 tač. c 2 ('bez visokog rizika širenja') is written to exclude Pravilo 1 tač. a 2 ('s visokim rizikom širenja'), but tač. c 1 (a sexually transmitted agent) and tač. c 3 (an agent where a wrong result could cause death) meet tač. a 2 for HIV or hepatitis B and C tests.
* reading: Pravilo 6 (tač. f, 'koji nisu obuhvaćena gore navedenim pravilima') is the residual rule for the devices Pravila 1–5 do not cover; Pravilo 7, after it, is not among the rules 'gore navedenim'. A self-test of the exception of tač. d 1 is covered by Pravilo 4 (its class B is outside).
* reading: The exception of tač. d 1 ('osim sredstava za otkrivanje trudnoće …, koji su razvrstani u klasu B') is a condition of the class C branch; its class B branch has the same citation and is outside.
* not modelled (unsupported): čl. 5 st. 4 tač. b, "Sredstva predviđena za određivanje krvne grupe ili tipizaciju tkiva radi obezbjeđenja imunološke kompatibilnosti krvi": Pravilo 2 has two outcomes in one item (C, and D for the systems ABO, Rhesus, Kell, Kidd and Duffy, 'u tom slučaju svrstavaju se u klasu D'), which one citation cannot carry as two rules; left out of the situation type. Read by hand: its branches exclude each other by 'osim kada'; its purpose (compatibility for transfusion or transplantation) is none of Pravila 1, 3 or 4's (Pravilo 1 tač. a 1 screens for transmissible agents, not blood groups); with the instruments and receptacles of Pravilo 5 (A) and controls without values of Pravilo 7 (B) it collides as Pravila 1 and 3 do, and čl. 8 st. 7 decides for C or D on the reading of the order of A–D.
* not modelled (unsupported): čl. 5 st. 4 tač. d, "koji su razvrstani u klasu B": the class B branch of Pravilo 4 tač. d 1 (the self-tests of its exception), the second outcome of the item's citation; read by hand: against Pravilo 3 only where a cholesterol or glucose self-test is meant to monitor a level whose wrong result could lead to a life-threatening decision (tač. c 10), decided by čl. 8 st. 7 for C; against Pravilo 5 and 7 as the C branch.
* not modelled (unsupported): čl. 5 st. 4 tač. d, "Sredstva namijenjena za testiranje u blizini pacijenta razvrstavaju se odvojeno.": near-patient tests 'razvrstavaju se odvojeno': no class, an instruction to classify them on their own by the other rules.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.MsrKlaseIvd

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- sredstvo je predviđeno za neku od svrha Pravila 1 (čl. 5 st. 4 tač. a 1–3) (čl. 5 st. 4 tač. a: "Sredstva predviđena za upotrebu u slijedeće svrhe, svrstavaju se u klasu D") -/
  svrhaD : Bool
  /-- sredstvo je namijenjeno za neku od svrha Pravila 3 (čl. 5 st. 4 tač. c 1–13) (čl. 5 st. 4 tač. c: "Sredstva se svrstavaju u klasu C ako su namijenjena") -/
  svrhaC : Bool
  /-- sredstvo je namijenjeno za samotestiranje (čl. 5 st. 4 tač. d 1) (čl. 5 st. 4 tač. d: "Sredstva namijenjena za samotestiranje") -/
  samotest : Bool
  /-- sredstvo je za otkrivanje trudnoće, testiranje plodnosti, utvrđivanje nivoa holesterola ili otkrivanje glukoze, eritrocita, leukocita i bakterija u urinu (čl. 5 st. 4 tač. d 1, izuzetak) (čl. 5 st. 4 tač. d: "osim sredstava za otkrivanje trudnoće, testiranje plodnosti i utvrđivanje nivoa holesterola te sredstava za otkrivanje glukoze, eritrocita, leukocita i bakterija u urinu") -/
  samotestB : Bool
  /-- sredstvo je jedno od sredstava Pravila 5 (čl. 5 st. 4 tač. e 1–3) (čl. 5 st. 4 tač. e: "Slijedeća sredstva svrstavaju se u klasu A") -/
  opceA : Bool
  /-- sredstvo predstavlja kontrolu bez kvantitativne ili kvalitativne pripisane vrijednosti (čl. 5 st. 4 tač. g) (čl. 5 st. 4 tač. g: "kontrole bez kvantitativne ili kvalitativne pripisane vrijednosti") -/
  kontrola : Bool
  deriving DecidableEq, Repr

/-- svrhaD = false, svrhaC = false, samotest = false, samotestB = false, opceA = false, kontrola = false -/
def a0 : Features := ⟨false, false, false, false, false, false⟩
/-- svrhaD = false, svrhaC = false, samotest = false, samotestB = false, opceA = false, kontrola = true -/
def a1 : Features := ⟨false, false, false, false, false, true⟩
/-- svrhaD = false, svrhaC = false, samotest = false, samotestB = false, opceA = true, kontrola = false -/
def a2 : Features := ⟨false, false, false, false, true, false⟩
/-- svrhaD = false, svrhaC = false, samotest = false, samotestB = false, opceA = true, kontrola = true -/
def a3 : Features := ⟨false, false, false, false, true, true⟩
/-- svrhaD = false, svrhaC = false, samotest = false, samotestB = true, opceA = false, kontrola = false -/
def a4 : Features := ⟨false, false, false, true, false, false⟩
/-- svrhaD = false, svrhaC = false, samotest = false, samotestB = true, opceA = false, kontrola = true -/
def a5 : Features := ⟨false, false, false, true, false, true⟩
/-- svrhaD = false, svrhaC = false, samotest = false, samotestB = true, opceA = true, kontrola = false -/
def a6 : Features := ⟨false, false, false, true, true, false⟩
/-- svrhaD = false, svrhaC = false, samotest = false, samotestB = true, opceA = true, kontrola = true -/
def a7 : Features := ⟨false, false, false, true, true, true⟩
/-- svrhaD = false, svrhaC = false, samotest = true, samotestB = false, opceA = false, kontrola = false -/
def a8 : Features := ⟨false, false, true, false, false, false⟩
/-- svrhaD = false, svrhaC = false, samotest = true, samotestB = false, opceA = false, kontrola = true -/
def a9 : Features := ⟨false, false, true, false, false, true⟩
/-- svrhaD = false, svrhaC = false, samotest = true, samotestB = false, opceA = true, kontrola = false -/
def a10 : Features := ⟨false, false, true, false, true, false⟩
/-- svrhaD = false, svrhaC = false, samotest = true, samotestB = false, opceA = true, kontrola = true -/
def a11 : Features := ⟨false, false, true, false, true, true⟩
/-- svrhaD = false, svrhaC = false, samotest = true, samotestB = true, opceA = false, kontrola = false -/
def a12 : Features := ⟨false, false, true, true, false, false⟩
/-- svrhaD = false, svrhaC = false, samotest = true, samotestB = true, opceA = false, kontrola = true -/
def a13 : Features := ⟨false, false, true, true, false, true⟩
/-- svrhaD = false, svrhaC = false, samotest = true, samotestB = true, opceA = true, kontrola = false -/
def a14 : Features := ⟨false, false, true, true, true, false⟩
/-- svrhaD = false, svrhaC = false, samotest = true, samotestB = true, opceA = true, kontrola = true -/
def a15 : Features := ⟨false, false, true, true, true, true⟩
/-- svrhaD = false, svrhaC = true, samotest = false, samotestB = false, opceA = false, kontrola = false -/
def a16 : Features := ⟨false, true, false, false, false, false⟩
/-- svrhaD = false, svrhaC = true, samotest = false, samotestB = false, opceA = false, kontrola = true -/
def a17 : Features := ⟨false, true, false, false, false, true⟩
/-- svrhaD = false, svrhaC = true, samotest = false, samotestB = false, opceA = true, kontrola = false -/
def a18 : Features := ⟨false, true, false, false, true, false⟩
/-- svrhaD = false, svrhaC = true, samotest = false, samotestB = false, opceA = true, kontrola = true -/
def a19 : Features := ⟨false, true, false, false, true, true⟩
/-- svrhaD = false, svrhaC = true, samotest = false, samotestB = true, opceA = false, kontrola = false -/
def a20 : Features := ⟨false, true, false, true, false, false⟩
/-- svrhaD = false, svrhaC = true, samotest = false, samotestB = true, opceA = false, kontrola = true -/
def a21 : Features := ⟨false, true, false, true, false, true⟩
/-- svrhaD = false, svrhaC = true, samotest = false, samotestB = true, opceA = true, kontrola = false -/
def a22 : Features := ⟨false, true, false, true, true, false⟩
/-- svrhaD = false, svrhaC = true, samotest = false, samotestB = true, opceA = true, kontrola = true -/
def a23 : Features := ⟨false, true, false, true, true, true⟩
/-- svrhaD = false, svrhaC = true, samotest = true, samotestB = false, opceA = false, kontrola = false -/
def a24 : Features := ⟨false, true, true, false, false, false⟩
/-- svrhaD = false, svrhaC = true, samotest = true, samotestB = false, opceA = false, kontrola = true -/
def a25 : Features := ⟨false, true, true, false, false, true⟩
/-- svrhaD = false, svrhaC = true, samotest = true, samotestB = false, opceA = true, kontrola = false -/
def a26 : Features := ⟨false, true, true, false, true, false⟩
/-- svrhaD = false, svrhaC = true, samotest = true, samotestB = false, opceA = true, kontrola = true -/
def a27 : Features := ⟨false, true, true, false, true, true⟩
/-- svrhaD = false, svrhaC = true, samotest = true, samotestB = true, opceA = false, kontrola = false -/
def a28 : Features := ⟨false, true, true, true, false, false⟩
/-- svrhaD = false, svrhaC = true, samotest = true, samotestB = true, opceA = false, kontrola = true -/
def a29 : Features := ⟨false, true, true, true, false, true⟩
/-- svrhaD = false, svrhaC = true, samotest = true, samotestB = true, opceA = true, kontrola = false -/
def a30 : Features := ⟨false, true, true, true, true, false⟩
/-- svrhaD = false, svrhaC = true, samotest = true, samotestB = true, opceA = true, kontrola = true -/
def a31 : Features := ⟨false, true, true, true, true, true⟩
/-- svrhaD = true, svrhaC = false, samotest = false, samotestB = false, opceA = false, kontrola = false -/
def a32 : Features := ⟨true, false, false, false, false, false⟩
/-- svrhaD = true, svrhaC = false, samotest = false, samotestB = false, opceA = false, kontrola = true -/
def a33 : Features := ⟨true, false, false, false, false, true⟩
/-- svrhaD = true, svrhaC = false, samotest = false, samotestB = false, opceA = true, kontrola = false -/
def a34 : Features := ⟨true, false, false, false, true, false⟩
/-- svrhaD = true, svrhaC = false, samotest = false, samotestB = false, opceA = true, kontrola = true -/
def a35 : Features := ⟨true, false, false, false, true, true⟩
/-- svrhaD = true, svrhaC = false, samotest = false, samotestB = true, opceA = false, kontrola = false -/
def a36 : Features := ⟨true, false, false, true, false, false⟩
/-- svrhaD = true, svrhaC = false, samotest = false, samotestB = true, opceA = false, kontrola = true -/
def a37 : Features := ⟨true, false, false, true, false, true⟩
/-- svrhaD = true, svrhaC = false, samotest = false, samotestB = true, opceA = true, kontrola = false -/
def a38 : Features := ⟨true, false, false, true, true, false⟩
/-- svrhaD = true, svrhaC = false, samotest = false, samotestB = true, opceA = true, kontrola = true -/
def a39 : Features := ⟨true, false, false, true, true, true⟩
/-- svrhaD = true, svrhaC = false, samotest = true, samotestB = false, opceA = false, kontrola = false -/
def a40 : Features := ⟨true, false, true, false, false, false⟩
/-- svrhaD = true, svrhaC = false, samotest = true, samotestB = false, opceA = false, kontrola = true -/
def a41 : Features := ⟨true, false, true, false, false, true⟩
/-- svrhaD = true, svrhaC = false, samotest = true, samotestB = false, opceA = true, kontrola = false -/
def a42 : Features := ⟨true, false, true, false, true, false⟩
/-- svrhaD = true, svrhaC = false, samotest = true, samotestB = false, opceA = true, kontrola = true -/
def a43 : Features := ⟨true, false, true, false, true, true⟩
/-- svrhaD = true, svrhaC = false, samotest = true, samotestB = true, opceA = false, kontrola = false -/
def a44 : Features := ⟨true, false, true, true, false, false⟩
/-- svrhaD = true, svrhaC = false, samotest = true, samotestB = true, opceA = false, kontrola = true -/
def a45 : Features := ⟨true, false, true, true, false, true⟩
/-- svrhaD = true, svrhaC = false, samotest = true, samotestB = true, opceA = true, kontrola = false -/
def a46 : Features := ⟨true, false, true, true, true, false⟩
/-- svrhaD = true, svrhaC = false, samotest = true, samotestB = true, opceA = true, kontrola = true -/
def a47 : Features := ⟨true, false, true, true, true, true⟩
/-- svrhaD = true, svrhaC = true, samotest = false, samotestB = false, opceA = false, kontrola = false -/
def a48 : Features := ⟨true, true, false, false, false, false⟩
/-- svrhaD = true, svrhaC = true, samotest = false, samotestB = false, opceA = false, kontrola = true -/
def a49 : Features := ⟨true, true, false, false, false, true⟩
/-- svrhaD = true, svrhaC = true, samotest = false, samotestB = false, opceA = true, kontrola = false -/
def a50 : Features := ⟨true, true, false, false, true, false⟩
/-- svrhaD = true, svrhaC = true, samotest = false, samotestB = false, opceA = true, kontrola = true -/
def a51 : Features := ⟨true, true, false, false, true, true⟩
/-- svrhaD = true, svrhaC = true, samotest = false, samotestB = true, opceA = false, kontrola = false -/
def a52 : Features := ⟨true, true, false, true, false, false⟩
/-- svrhaD = true, svrhaC = true, samotest = false, samotestB = true, opceA = false, kontrola = true -/
def a53 : Features := ⟨true, true, false, true, false, true⟩
/-- svrhaD = true, svrhaC = true, samotest = false, samotestB = true, opceA = true, kontrola = false -/
def a54 : Features := ⟨true, true, false, true, true, false⟩
/-- svrhaD = true, svrhaC = true, samotest = false, samotestB = true, opceA = true, kontrola = true -/
def a55 : Features := ⟨true, true, false, true, true, true⟩
/-- svrhaD = true, svrhaC = true, samotest = true, samotestB = false, opceA = false, kontrola = false -/
def a56 : Features := ⟨true, true, true, false, false, false⟩
/-- svrhaD = true, svrhaC = true, samotest = true, samotestB = false, opceA = false, kontrola = true -/
def a57 : Features := ⟨true, true, true, false, false, true⟩
/-- svrhaD = true, svrhaC = true, samotest = true, samotestB = false, opceA = true, kontrola = false -/
def a58 : Features := ⟨true, true, true, false, true, false⟩
/-- svrhaD = true, svrhaC = true, samotest = true, samotestB = false, opceA = true, kontrola = true -/
def a59 : Features := ⟨true, true, true, false, true, true⟩
/-- svrhaD = true, svrhaC = true, samotest = true, samotestB = true, opceA = false, kontrola = false -/
def a60 : Features := ⟨true, true, true, true, false, false⟩
/-- svrhaD = true, svrhaC = true, samotest = true, samotestB = true, opceA = false, kontrola = true -/
def a61 : Features := ⟨true, true, true, true, false, true⟩
/-- svrhaD = true, svrhaC = true, samotest = true, samotestB = true, opceA = true, kontrola = false -/
def a62 : Features := ⟨true, true, true, true, true, false⟩
/-- svrhaD = true, svrhaC = true, samotest = true, samotestB = true, opceA = true, kontrola = true -/
def a63 : Features := ⟨true, true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31, a32, a33, a34, a35, a36, a37, a38, a39, a40, a41, a42, a43, a44, a45, a46, a47, a48, a49, a50, a51, a52, a53, a54, a55, a56, a57, a58, a59, a60, a61, a62, a63], fun f => by cases f with | mk x0 x1 x2 x3 x4 x5 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> cases x5 <;> decide⟩

/-- the class of an in vitro diagnostic device under čl. 5 st. 4 (Klase A, B, C i D). -/
inductive Outcome where
  /-- klasu A -/
  | klasaA
  /-- klasu B -/
  | klasaB
  /-- klasu C -/
  | klasaC
  /-- klasu D -/
  | klasaD
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5 st. 4 tač. a, its own conditions: "Sredstva predviđena za upotrebu u slijedeće svrhe, svrstavaju se u klasu D:" -/
def c5_4_a : FRule Features Outcome :=
  ⟨"čl. 5 st. 4 tač. a", [⟨fun f => decide (f.svrhaD = true), .always⟩], Outcome.klasaD⟩
def g5_4_a : FRule Features Outcome := c5_4_a
/-- čl. 5 st. 4 tač. c, its own conditions: "Sredstva se svrstavaju u klasu C ako su namijenjena:" -/
def c5_4_c : FRule Features Outcome :=
  ⟨"čl. 5 st. 4 tač. c", [⟨fun f => decide (f.svrhaC = true), .always⟩], Outcome.klasaC⟩
def g5_4_c : FRule Features Outcome := c5_4_c
/-- čl. 5 st. 4 tač. d, its own conditions: "1) Sredstva namijenjena za samotestiranje razvrstavaju se u klasu C, osim sredstava za otkrivanje trudnoće, testiranje plodnosti i utvrđivanje nivoa holesterola te sredstava za otkrivanje glukoze, eritrocita, leukocita i bakterija u urinu, koji su razvrstani u klasu B." -/
def c5_4_d : FRule Features Outcome :=
  ⟨"čl. 5 st. 4 tač. d", [⟨fun f => decide (f.samotest = true) && decide (f.samotestB = false), .always⟩], Outcome.klasaC⟩
def g5_4_d : FRule Features Outcome := c5_4_d
/-- čl. 5 st. 4 tač. e, its own conditions: "Slijedeća sredstva svrstavaju se u klasu A:" -/
def c5_4_e : FRule Features Outcome :=
  ⟨"čl. 5 st. 4 tač. e", [⟨fun f => decide (f.opceA = true), .always⟩], Outcome.klasaA⟩
def g5_4_e : FRule Features Outcome := c5_4_e
/-- čl. 5 st. 4 tač. f, its own conditions: "Sredstva koji nisu obuhvaćena gore navedenim pravilima razvrstavanja svrstavaju se u klasu B." -/
def c5_4_f : FRule Features Outcome :=
  ⟨"čl. 5 st. 4 tač. f", [⟨fun f => decide (f.svrhaD = false) && decide (f.svrhaC = false) && decide (f.samotest = false) && decide (f.opceA = false), .always⟩], Outcome.klasaB⟩
def g5_4_f : FRule Features Outcome := c5_4_f
/-- čl. 5 st. 4 tač. g, its own conditions: "Sredstva koja predstavljaju kontrole bez kvantitativne ili kvalitativne pripisane vrijednosti svrstavaju se u klasu B." -/
def c5_4_g : FRule Features Outcome :=
  ⟨"čl. 5 st. 4 tač. g", [⟨fun f => decide (f.kontrola = true), .always⟩], Outcome.klasaB⟩
def g5_4_g : FRule Features Outcome := c5_4_g

def rules : List (FRule Features Outcome) :=
  [g5_4_a, g5_4_c, g5_4_d, g5_4_e, g5_4_f, g5_4_g]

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
    .found [([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. d")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. d")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. d")] := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. d")] := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a28: no two rules give different outcomes for any value. -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) = .none := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a32: no two rules give different outcomes for any value. -/
theorem text_overlaps_32 : checkOverlaps (Text.schedule.at a32) = .none := by decide

/-- Text, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_33 : checkOverlaps (Text.schedule.at a33) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a34: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_34 : checkOverlaps (Text.schedule.at a34) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a35: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_35 : checkOverlaps (Text.schedule.at a35) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a36: no two rules give different outcomes for any value. -/
theorem text_overlaps_36 : checkOverlaps (Text.schedule.at a36) = .none := by decide

/-- Text, a37: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_37 : checkOverlaps (Text.schedule.at a37) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a38: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_38 : checkOverlaps (Text.schedule.at a38) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a39: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_39 : checkOverlaps (Text.schedule.at a39) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a40: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_40 : checkOverlaps (Text.schedule.at a40) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a41: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_41 : checkOverlaps (Text.schedule.at a41) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. d")] := by decide

/-- Text, a42: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_42 : checkOverlaps (Text.schedule.at a42) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. d")] := by decide

/-- Text, a43: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_43 : checkOverlaps (Text.schedule.at a43) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a44: no two rules give different outcomes for any value. -/
theorem text_overlaps_44 : checkOverlaps (Text.schedule.at a44) = .none := by decide

/-- Text, a45: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_45 : checkOverlaps (Text.schedule.at a45) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a46: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_46 : checkOverlaps (Text.schedule.at a46) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a47: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_47 : checkOverlaps (Text.schedule.at a47) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a48: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_48 : checkOverlaps (Text.schedule.at a48) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_49 : checkOverlaps (Text.schedule.at a49) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a50: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_50 : checkOverlaps (Text.schedule.at a50) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a51: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_51 : checkOverlaps (Text.schedule.at a51) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a52: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_52 : checkOverlaps (Text.schedule.at a52) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_53 : checkOverlaps (Text.schedule.at a53) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a54: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_54 : checkOverlaps (Text.schedule.at a54) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a55: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_55 : checkOverlaps (Text.schedule.at a55) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a56: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_56 : checkOverlaps (Text.schedule.at a56) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_57 : checkOverlaps (Text.schedule.at a57) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. d")] := by decide

/-- Text, a58: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_58 : checkOverlaps (Text.schedule.at a58) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. d")] := by decide

/-- Text, a59: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_59 : checkOverlaps (Text.schedule.at a59) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. d"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

/-- Text, a60: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_60 : checkOverlaps (Text.schedule.at a60) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a")] := by decide

/-- Text, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_61 : checkOverlaps (Text.schedule.at a61) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a62: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_62 : checkOverlaps (Text.schedule.at a62) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c")] := by decide

/-- Text, a63: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_63 : checkOverlaps (Text.schedule.at a63) =
    .found [([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"),
      ([], "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. a"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. c"),
      ([], "čl. 5 st. 4 tač. g", "čl. 5 st. 4 tač. e")] := by decide

theorem text_reach_c5_4_a : Text.g5_4_a.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_4_a.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5_4_c : Text.g5_4_c.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_4_c.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5_4_d : Text.g5_4_d.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_4_d.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5_4_e : Text.g5_4_e.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_4_e.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5_4_f : Text.g5_4_f.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_4_f.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5_4_g : Text.g5_4_g.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_4_g.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An in vitro diagnostic device that is not for blood grouping or tissue typing (Pravilo 2 is outside: it restricts the situation type for every rule alike), by six yes/no facts: whether it is intended for one of the purposes of Pravilo 1 (tač. a 1–3: transmissible agents in blood, cells, tissues or organs for transfusion or transplantation; a transmissible agent causing a life-threatening disease with a high risk of spreading; the infectious load of a life-threatening disease); for one of the purposes of Pravilo 3 (tač. c 1–13); whether it is for self-testing (tač. d 1); whether it is one of the self-tests named in the exception of tač. d 1 (pregnancy, fertility, cholesterol, glucose, erythrocytes, leucocytes and bacteria in urine); whether it is one of the devices of Pravilo 5 (tač. e 1–3: general laboratory products, instruments for in vitro procedures, specimen receptacles); whether it is a control without a quantitative or qualitative assigned value (tač. g). Independent here; which combinations occur is read by hand. -/
structure Device where
  /-- sredstvo je predviđeno za neku od svrha Pravila 1 (čl. 5 st. 4 tač. a 1–3) -/
  svrhaD : Bool
  /-- sredstvo je namijenjeno za neku od svrha Pravila 3 (čl. 5 st. 4 tač. c 1–13) -/
  svrhaC : Bool
  /-- sredstvo je namijenjeno za samotestiranje (čl. 5 st. 4 tač. d 1) -/
  samotest : Bool
  /-- sredstvo je za otkrivanje trudnoće, testiranje plodnosti, utvrđivanje nivoa holesterola ili otkrivanje glukoze, eritrocita, leukocita i bakterija u urinu (čl. 5 st. 4 tač. d 1, izuzetak) -/
  samotestB : Bool
  /-- sredstvo je jedno od sredstava Pravila 5 (čl. 5 st. 4 tač. e 1–3) -/
  opceA : Bool
  /-- sredstvo predstavlja kontrolu bez kvantitativne ili kvalitativne pripisane vrijednosti (čl. 5 st. 4 tač. g) -/
  kontrola : Bool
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
def feat (s : Device) : Features := ⟨s.svrhaD, s.svrhaC, s.samotest, s.samotestB, s.opceA, s.kontrola⟩

/-- čl. 5 st. 4 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c5_4_e : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5 st. 4 tač. e") Text.c5_4_e []

/-- čl. 5 st. 4 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c5_4_g : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5 st. 4 tač. g") Text.c5_4_g []

/-- čl. 5 st. 4 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c5_4_d : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5 st. 4 tač. d") Text.c5_4_d []

/-- čl. 5 st. 4 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c5_4_c : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5 st. 4 tač. c") Text.c5_4_c []

/-- čl. 5 st. 4 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c5_4_a : Norm Device Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5 st. 4 tač. a") Text.c5_4_a []

theorem collide_c5_4_e_c5_4_g : Collide n_c5_4_e n_c5_4_g ⟨false, false, false, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 st. 4 tač. e only, one under čl. 5 st. 4 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c5_4_e_c5_4_g : GenuineConflictAt n_c5_4_e n_c5_4_g ⟨false, false, false, false, true, true⟩ :=
  ⟨collide_c5_4_e_c5_4_g, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c5_4_d_c5_4_g : Collide n_c5_4_d n_c5_4_g ⟨false, false, true, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 st. 4 tač. d only, one under čl. 5 st. 4 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c5_4_d_c5_4_g : GenuineConflictAt n_c5_4_d n_c5_4_g ⟨false, false, true, false, false, true⟩ :=
  ⟨collide_c5_4_d_c5_4_g, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c5_4_d_c5_4_e : Collide n_c5_4_d n_c5_4_e ⟨false, false, true, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 st. 4 tač. d only, one under čl. 5 st. 4 tač. e only): no
priority rule settles the collision. -/
theorem genuine_c5_4_d_c5_4_e : GenuineConflictAt n_c5_4_d n_c5_4_e ⟨false, false, true, false, true, false⟩ :=
  ⟨collide_c5_4_d_c5_4_e, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c5_4_c_c5_4_g : Collide n_c5_4_c n_c5_4_g ⟨false, true, false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 st. 4 tač. c only, one under čl. 5 st. 4 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c5_4_c_c5_4_g : GenuineConflictAt n_c5_4_c n_c5_4_g ⟨false, true, false, false, false, true⟩ :=
  ⟨collide_c5_4_c_c5_4_g, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c5_4_c_c5_4_e : Collide n_c5_4_c n_c5_4_e ⟨false, true, false, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 st. 4 tač. c only, one under čl. 5 st. 4 tač. e only): no
priority rule settles the collision. -/
theorem genuine_c5_4_c_c5_4_e : GenuineConflictAt n_c5_4_c n_c5_4_e ⟨false, true, false, false, true, false⟩ :=
  ⟨collide_c5_4_c_c5_4_e, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c5_4_a_c5_4_g : Collide n_c5_4_a n_c5_4_g ⟨true, false, false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 st. 4 tač. a only, one under čl. 5 st. 4 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c5_4_a_c5_4_g : GenuineConflictAt n_c5_4_a n_c5_4_g ⟨true, false, false, false, false, true⟩ :=
  ⟨collide_c5_4_a_c5_4_g, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c5_4_a_c5_4_e : Collide n_c5_4_a n_c5_4_e ⟨true, false, false, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 st. 4 tač. a only, one under čl. 5 st. 4 tač. e only): no
priority rule settles the collision. -/
theorem genuine_c5_4_a_c5_4_e : GenuineConflictAt n_c5_4_a n_c5_4_e ⟨true, false, false, false, true, false⟩ :=
  ⟨collide_c5_4_a_c5_4_e, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c5_4_a_c5_4_d : Collide n_c5_4_a n_c5_4_d ⟨true, false, true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 st. 4 tač. a only, one under čl. 5 st. 4 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c5_4_a_c5_4_d : GenuineConflictAt n_c5_4_a n_c5_4_d ⟨true, false, true, false, false, false⟩ :=
  ⟨collide_c5_4_a_c5_4_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c5_4_a_c5_4_c : Collide n_c5_4_a n_c5_4_c ⟨true, true, false, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 5 st. 4 tač. a only, one under čl. 5 st. 4 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c5_4_a_c5_4_c : GenuineConflictAt n_c5_4_a n_c5_4_c ⟨true, true, false, false, false, false⟩ :=
  ⟨collide_c5_4_a_c5_4_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.MsrKlaseIvd
