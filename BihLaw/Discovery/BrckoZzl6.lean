import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZzl6

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zzl-6.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o zaštiti lica s mentalnim poremećajima čl. 6, 7: whose consent a medical procedure needs.

* act: Zakon o zaštiti lica s mentalnim poremećajima, Službeni glasnik Brčko distrikta BiH 12/06; jurisdiction `brcko`, rank `law`;
  version: 12/06 as published.
* situation: A medical procedure on a person with mental disorders, by who can consent.
* measures: .
* feature `able` (yes/no): the person can understand the procedure and decide (čl. 6 st. 1: "koje može razumjeti prirodu, posljedice i opasnost predloženog ljekarskog postupka").
* feature `minor` (yes/no): a child or a minor (čl. 6 st. 3: "Dijete ili maloljetno lice").
* feature `alone` (yes/no): an adult without a representative (čl. 6 st. 4: "ako ga nema").
* feature `danger` (yes/no): obtaining consent would endanger life or health (čl. 7 st. 1: "ako bi zbog njegovog pribavljanja bio neposredno ugrožen život").
* feature `placed` (yes/no): involuntarily placed, treated for the disorder, grave harm without the procedure (čl. 7 st. 3: "koje je prisilno smješteno u zdravstvenu ustanovu").
* the search runs once per feature assignment (32, `assignments`), each a threshold grid.
* gap domain: every medical procedure on a person with mental disorders (čl. 6 st. 1: "Lice s mentalnim poremećajima").
* exception read: čl. 6 st. 1 does not apply where danger = true (čl. 7 st. 1: "ako bi zbog njegovog pribavljanja bio neposredno ugrožen život"): st. 1 names the paragraphs on consent and frees from them while the danger lasts
* exception read: čl. 6 st. 1 does not apply where placed = true (čl. 7 st. 3: "koje je prisilno smješteno u zdravstvenu ustanovu"): 'i bez … pristanka' makes this the special rule for the treatment of a person placed involuntarily
* exception read: čl. 6 st. 3 does not apply where danger = true (čl. 7 st. 1: "ako bi zbog njegovog pribavljanja bio neposredno ugrožen život"): st. 1 names the paragraphs on consent and frees from them while the danger lasts
* exception read: čl. 6 st. 3 does not apply where placed = true (čl. 7 st. 3: "koje je prisilno smješteno u zdravstvenu ustanovu"): 'i bez … pristanka' makes this the special rule for the treatment of a person placed involuntarily
* exception read: čl. 6 st. 4 clause 1 does not apply where danger = true (čl. 7 st. 1: "ako bi zbog njegovog pribavljanja bio neposredno ugrožen život"): st. 1 names the paragraphs on consent and frees from them while the danger lasts
* exception read: čl. 6 st. 4 clause 1 does not apply where placed = true (čl. 7 st. 3: "koje je prisilno smješteno u zdravstvenu ustanovu"): 'i bez … pristanka' makes this the special rule for the treatment of a person placed involuntarily
* exception read: čl. 6 st. 4 clause 1 does not apply where alone = true (čl. 6 st. 4 clause 2: "ako ga nema onda uz saglasnost komisije"): the same sentence gives the commission's consent where there is no representative
* exception read: čl. 6 st. 4 does not apply where danger = true (čl. 7 st. 1: "ako bi zbog njegovog pribavljanja bio neposredno ugrožen život"): st. 1 names the paragraphs on consent and frees from them while the danger lasts
* exception read: čl. 6 st. 4 does not apply where placed = true (čl. 7 st. 3: "koje je prisilno smješteno u zdravstvenu ustanovu"): 'i bez … pristanka' makes this the special rule for the treatment of a person placed involuntarily
* reading: Consent is needed from the person who can give it; the age does not matter for st. 1, whose words cover every person who can decide.
* reading: 'I bez pristanka' of the person placed involuntarily is read as freeing the procedure from consent altogether. Whether a representative's consent is still needed for a person who cannot consent is not written; the exception is therefore a reading.
* reading: 'Ukoliko se ne radi o hitnom slučaju' (čl. 6 st. 4) is read as the urgent case of čl. 7 st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZzl6

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o zaštiti lica s mentalnim poremećajima (Službeni glasnik Brčko distrikta BiH 12/06). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zaštiti lica s mentalnim poremećajima",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/06", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the person can understand the procedure and decide (čl. 6 st. 1: "koje može razumjeti prirodu, posljedice i opasnost predloženog ljekarskog postupka") -/
  able : Bool
  /-- a child or a minor (čl. 6 st. 3: "Dijete ili maloljetno lice") -/
  minor : Bool
  /-- an adult without a representative (čl. 6 st. 4: "ako ga nema") -/
  alone : Bool
  /-- obtaining consent would endanger life or health (čl. 7 st. 1: "ako bi zbog njegovog pribavljanja bio neposredno ugrožen život") -/
  danger : Bool
  /-- involuntarily placed, treated for the disorder, grave harm without the procedure (čl. 7 st. 3: "koje je prisilno smješteno u zdravstvenu ustanovu") -/
  placed : Bool
  deriving DecidableEq, Repr

/-- able = false, minor = false, alone = false, danger = false, placed = false -/
def a0 : Features := ⟨false, false, false, false, false⟩
/-- able = false, minor = false, alone = false, danger = false, placed = true -/
def a1 : Features := ⟨false, false, false, false, true⟩
/-- able = false, minor = false, alone = false, danger = true, placed = false -/
def a2 : Features := ⟨false, false, false, true, false⟩
/-- able = false, minor = false, alone = false, danger = true, placed = true -/
def a3 : Features := ⟨false, false, false, true, true⟩
/-- able = false, minor = false, alone = true, danger = false, placed = false -/
def a4 : Features := ⟨false, false, true, false, false⟩
/-- able = false, minor = false, alone = true, danger = false, placed = true -/
def a5 : Features := ⟨false, false, true, false, true⟩
/-- able = false, minor = false, alone = true, danger = true, placed = false -/
def a6 : Features := ⟨false, false, true, true, false⟩
/-- able = false, minor = false, alone = true, danger = true, placed = true -/
def a7 : Features := ⟨false, false, true, true, true⟩
/-- able = false, minor = true, alone = false, danger = false, placed = false -/
def a8 : Features := ⟨false, true, false, false, false⟩
/-- able = false, minor = true, alone = false, danger = false, placed = true -/
def a9 : Features := ⟨false, true, false, false, true⟩
/-- able = false, minor = true, alone = false, danger = true, placed = false -/
def a10 : Features := ⟨false, true, false, true, false⟩
/-- able = false, minor = true, alone = false, danger = true, placed = true -/
def a11 : Features := ⟨false, true, false, true, true⟩
/-- able = false, minor = true, alone = true, danger = false, placed = false -/
def a12 : Features := ⟨false, true, true, false, false⟩
/-- able = false, minor = true, alone = true, danger = false, placed = true -/
def a13 : Features := ⟨false, true, true, false, true⟩
/-- able = false, minor = true, alone = true, danger = true, placed = false -/
def a14 : Features := ⟨false, true, true, true, false⟩
/-- able = false, minor = true, alone = true, danger = true, placed = true -/
def a15 : Features := ⟨false, true, true, true, true⟩
/-- able = true, minor = false, alone = false, danger = false, placed = false -/
def a16 : Features := ⟨true, false, false, false, false⟩
/-- able = true, minor = false, alone = false, danger = false, placed = true -/
def a17 : Features := ⟨true, false, false, false, true⟩
/-- able = true, minor = false, alone = false, danger = true, placed = false -/
def a18 : Features := ⟨true, false, false, true, false⟩
/-- able = true, minor = false, alone = false, danger = true, placed = true -/
def a19 : Features := ⟨true, false, false, true, true⟩
/-- able = true, minor = false, alone = true, danger = false, placed = false -/
def a20 : Features := ⟨true, false, true, false, false⟩
/-- able = true, minor = false, alone = true, danger = false, placed = true -/
def a21 : Features := ⟨true, false, true, false, true⟩
/-- able = true, minor = false, alone = true, danger = true, placed = false -/
def a22 : Features := ⟨true, false, true, true, false⟩
/-- able = true, minor = false, alone = true, danger = true, placed = true -/
def a23 : Features := ⟨true, false, true, true, true⟩
/-- able = true, minor = true, alone = false, danger = false, placed = false -/
def a24 : Features := ⟨true, true, false, false, false⟩
/-- able = true, minor = true, alone = false, danger = false, placed = true -/
def a25 : Features := ⟨true, true, false, false, true⟩
/-- able = true, minor = true, alone = false, danger = true, placed = false -/
def a26 : Features := ⟨true, true, false, true, false⟩
/-- able = true, minor = true, alone = false, danger = true, placed = true -/
def a27 : Features := ⟨true, true, false, true, true⟩
/-- able = true, minor = true, alone = true, danger = false, placed = false -/
def a28 : Features := ⟨true, true, true, false, false⟩
/-- able = true, minor = true, alone = true, danger = false, placed = true -/
def a29 : Features := ⟨true, true, true, false, true⟩
/-- able = true, minor = true, alone = true, danger = true, placed = false -/
def a30 : Features := ⟨true, true, true, true, false⟩
/-- able = true, minor = true, alone = true, danger = true, placed = true -/
def a31 : Features := ⟨true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31], fun f => by cases f with | mk x0 x1 x2 x3 x4 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> decide⟩

/-- whose consent the procedure needs. -/
inductive Outcome where
  /-- njegov pismeni pristanak -/
  | own
  /-- pristanak njegovog zakonskog zastupnika -/
  | rep
  /-- saglasnost komisije -/
  | com
  /-- nije obavezno -/
  | none
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 6 st. 1, its own conditions: "Lice s mentalnim poremećajima koje može razumjeti prirodu, posljedice i opasnost predloženog ljekarskog postupka i koje na osnovu toga može donijeti odluku i izraziti svoju volju, može se pregledati ili podvrgnuti ljekarskom postupku samo uz njegov pismeni pristanak i potpisivanje ugovora o liječenju." -/
def c6_1 : FRule Features Outcome :=
  ⟨"čl. 6 st. 1", [⟨fun f => decide (f.able = true), .always⟩], Outcome.own⟩
/-- čl. 6 st. 1 as the grid takes it, minus its exceptions (čl. 7 st. 1: "ako bi zbog njegovog pribavljanja bio neposredno ugrožen život"; čl. 7 st. 3: "koje je prisilno smješteno u zdravstvenu ustanovu"). -/
def g6_1 : FRule Features Outcome := c6_1.minus [(fun f => decide (f.danger = true)), (fun f => decide (f.placed = true))]
/-- čl. 6 st. 3, its own conditions: "Dijete ili maloljetno lice s mentalnim poremećajima koje nije sposobno dati pristanak može se podvrgnuti pregledu ili drugom ljekarskom postupku samo uz pristanak njegovog zakonskog zastupnika." -/
def c6_3 : FRule Features Outcome :=
  ⟨"čl. 6 st. 3", [⟨fun f => decide (f.able = false) && decide (f.minor = true), .always⟩], Outcome.rep⟩
/-- čl. 6 st. 3 as the grid takes it, minus its exceptions (čl. 7 st. 1: "ako bi zbog njegovog pribavljanja bio neposredno ugrožen život"; čl. 7 st. 3: "koje je prisilno smješteno u zdravstvenu ustanovu"). -/
def g6_3 : FRule Features Outcome := c6_3.minus [(fun f => decide (f.danger = true)), (fun f => decide (f.placed = true))]
/-- čl. 6 st. 4 clause 1, its own conditions: "Punoljetno lice s mentalnim poremećajima koje nije sposobno dati pristanak može se podvrgnuti pregledu ili drugom ljekarskom postupku samo uz pristanak njegovog staraoca" -/
def c6_4_k1 : FRule Features Outcome :=
  ⟨"čl. 6 st. 4 clause 1", [⟨fun f => decide (f.able = false) && decide (f.minor = false), .always⟩], Outcome.rep⟩
/-- čl. 6 st. 4 clause 1 as the grid takes it, minus its exceptions (čl. 7 st. 1: "ako bi zbog njegovog pribavljanja bio neposredno ugrožen život"; čl. 7 st. 3: "koje je prisilno smješteno u zdravstvenu ustanovu"; čl. 6 st. 4 clause 2: "ako ga nema onda uz saglasnost komisije"). -/
def g6_4_k1 : FRule Features Outcome := c6_4_k1.minus [(fun f => decide (f.danger = true)), (fun f => decide (f.placed = true)), (fun f => decide (f.alone = true))]
/-- čl. 6 st. 4, its own conditions: "Punoljetno lice s mentalnim poremećajima koje nije sposobno dati pristanak može se podvrgnuti pregledu ili drugom ljekarskom postupku samo uz pristanak njegovog staraoca, a ako ga nema onda uz saglasnost komisije za zaštitu lica s mentalnim poremećajima, ukoliko se ne radi o hitnom slučaju." -/
def c6_4 : FRule Features Outcome :=
  ⟨"čl. 6 st. 4", [⟨fun f => decide (f.alone = true) && decide (f.minor = false) && decide (f.able = false), .always⟩], Outcome.com⟩
/-- čl. 6 st. 4 as the grid takes it, minus its exceptions (čl. 7 st. 1: "ako bi zbog njegovog pribavljanja bio neposredno ugrožen život"; čl. 7 st. 3: "koje je prisilno smješteno u zdravstvenu ustanovu"). -/
def g6_4 : FRule Features Outcome := c6_4.minus [(fun f => decide (f.danger = true)), (fun f => decide (f.placed = true))]
/-- čl. 7 st. 1, its own conditions: "Traženje pristanka iz člana 6 stavova 1, 3 i 4 nije obavezno ako bi zbog njegovog pribavljanja bio neposredno ugrožen život lica s mentalnim poremećajima ili bi prijetila ozbiljna i neposredna opasnost od težeg narušavanja njegovog zdravlja." -/
def c7_1 : FRule Features Outcome :=
  ⟨"čl. 7 st. 1", [⟨fun f => decide (f.danger = true), .always⟩], Outcome.none⟩
def g7_1 : FRule Features Outcome := c7_1
/-- čl. 7 st. 3, its own conditions: "Lice s mentalnim poremećajima koje je prisilno smješteno u zdravstvenu ustanovu može se i bez njegovog pristanka podvrgnuti pregledu ili drugom ljekarskom postupku koji služi liječenju mentalnih poremećaja zbog kojih je prisilno smješteno u zdravstvenu ustanovu samo ako bi bez provođenja tog postupka nastupilo teško oštećenje zdravlja tog lica." -/
def c7_3 : FRule Features Outcome :=
  ⟨"čl. 7 st. 3", [⟨fun f => decide (f.placed = true), .always⟩], Outcome.none⟩
def g7_3 : FRule Features Outcome := c7_3

def rules : List (FRule Features Outcome) :=
  [g6_1, g6_3, g6_4_k1, g6_4, g7_1, g7_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every medical procedure on a person with mental disorders. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 6 st. 1, its own conditions: "Lice s mentalnim poremećajima koje može razumjeti prirodu, posljedice i opasnost predloženog ljekarskog postupka i koje na osnovu toga može donijeti odluku i izraziti svoju volju, može se pregledati ili podvrgnuti ljekarskom postupku samo uz njegov pismeni pristanak i potpisivanje ugovora o liječenju." -/
def c6_1 : FRule Features Outcome :=
  ⟨"čl. 6 st. 1", [⟨fun f => decide (f.able = true), .always⟩], Outcome.own⟩
def g6_1 : FRule Features Outcome := c6_1
/-- čl. 6 st. 3, its own conditions: "Dijete ili maloljetno lice s mentalnim poremećajima koje nije sposobno dati pristanak može se podvrgnuti pregledu ili drugom ljekarskom postupku samo uz pristanak njegovog zakonskog zastupnika." -/
def c6_3 : FRule Features Outcome :=
  ⟨"čl. 6 st. 3", [⟨fun f => decide (f.able = false) && decide (f.minor = true), .always⟩], Outcome.rep⟩
def g6_3 : FRule Features Outcome := c6_3
/-- čl. 6 st. 4 clause 1, its own conditions: "Punoljetno lice s mentalnim poremećajima koje nije sposobno dati pristanak može se podvrgnuti pregledu ili drugom ljekarskom postupku samo uz pristanak njegovog staraoca" -/
def c6_4_k1 : FRule Features Outcome :=
  ⟨"čl. 6 st. 4 clause 1", [⟨fun f => decide (f.able = false) && decide (f.minor = false), .always⟩], Outcome.rep⟩
def g6_4_k1 : FRule Features Outcome := c6_4_k1
/-- čl. 6 st. 4, its own conditions: "Punoljetno lice s mentalnim poremećajima koje nije sposobno dati pristanak može se podvrgnuti pregledu ili drugom ljekarskom postupku samo uz pristanak njegovog staraoca, a ako ga nema onda uz saglasnost komisije za zaštitu lica s mentalnim poremećajima, ukoliko se ne radi o hitnom slučaju." -/
def c6_4 : FRule Features Outcome :=
  ⟨"čl. 6 st. 4", [⟨fun f => decide (f.alone = true) && decide (f.minor = false) && decide (f.able = false), .always⟩], Outcome.com⟩
def g6_4 : FRule Features Outcome := c6_4
/-- čl. 7 st. 1, its own conditions: "Traženje pristanka iz člana 6 stavova 1, 3 i 4 nije obavezno ako bi zbog njegovog pribavljanja bio neposredno ugrožen život lica s mentalnim poremećajima ili bi prijetila ozbiljna i neposredna opasnost od težeg narušavanja njegovog zdravlja." -/
def c7_1 : FRule Features Outcome :=
  ⟨"čl. 7 st. 1", [⟨fun f => decide (f.danger = true), .always⟩], Outcome.none⟩
def g7_1 : FRule Features Outcome := c7_1
/-- čl. 7 st. 3, its own conditions: "Lice s mentalnim poremećajima koje je prisilno smješteno u zdravstvenu ustanovu može se i bez njegovog pristanka podvrgnuti pregledu ili drugom ljekarskom postupku koji služi liječenju mentalnih poremećaja zbog kojih je prisilno smješteno u zdravstvenu ustanovu samo ako bi bez provođenja tog postupka nastupilo teško oštećenje zdravlja tog lica." -/
def c7_3 : FRule Features Outcome :=
  ⟨"čl. 7 st. 3", [⟨fun f => decide (f.placed = true), .always⟩], Outcome.none⟩
def g7_3 : FRule Features Outcome := c7_3

def rules : List (FRule Features Outcome) :=
  [g6_1, g6_3, g6_4_k1, g6_4, g7_1, g7_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every medical procedure on a person with mental disorders. -/
def domain : Condition := .always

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

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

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

/-- Text, a29: no two rules give different outcomes for any value. -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) = .none := by decide

/-- Text, a30: no two rules give different outcomes for any value. -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) = .none := by decide

/-- Text, a31: no two rules give different outcomes for any value. -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: every value of the domain has an outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .none := by decide

/-- Text, a11: every value of the domain has an outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .none := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text, a13: every value of the domain has an outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .none := by decide

/-- Text, a14: every value of the domain has an outcome. -/
theorem text_gaps_14 : checkGaps (Text.schedule.at a14) Text.domain = .none := by decide

/-- Text, a15: every value of the domain has an outcome. -/
theorem text_gaps_15 : checkGaps (Text.schedule.at a15) Text.domain = .none := by decide

/-- Text, a16: every value of the domain has an outcome. -/
theorem text_gaps_16 : checkGaps (Text.schedule.at a16) Text.domain = .none := by decide

/-- Text, a17: every value of the domain has an outcome. -/
theorem text_gaps_17 : checkGaps (Text.schedule.at a17) Text.domain = .none := by decide

/-- Text, a18: every value of the domain has an outcome. -/
theorem text_gaps_18 : checkGaps (Text.schedule.at a18) Text.domain = .none := by decide

/-- Text, a19: every value of the domain has an outcome. -/
theorem text_gaps_19 : checkGaps (Text.schedule.at a19) Text.domain = .none := by decide

/-- Text, a20: every value of the domain has an outcome. -/
theorem text_gaps_20 : checkGaps (Text.schedule.at a20) Text.domain = .none := by decide

/-- Text, a21: every value of the domain has an outcome. -/
theorem text_gaps_21 : checkGaps (Text.schedule.at a21) Text.domain = .none := by decide

/-- Text, a22: every value of the domain has an outcome. -/
theorem text_gaps_22 : checkGaps (Text.schedule.at a22) Text.domain = .none := by decide

/-- Text, a23: every value of the domain has an outcome. -/
theorem text_gaps_23 : checkGaps (Text.schedule.at a23) Text.domain = .none := by decide

/-- Text, a24: every value of the domain has an outcome. -/
theorem text_gaps_24 : checkGaps (Text.schedule.at a24) Text.domain = .none := by decide

/-- Text, a25: every value of the domain has an outcome. -/
theorem text_gaps_25 : checkGaps (Text.schedule.at a25) Text.domain = .none := by decide

/-- Text, a26: every value of the domain has an outcome. -/
theorem text_gaps_26 : checkGaps (Text.schedule.at a26) Text.domain = .none := by decide

/-- Text, a27: every value of the domain has an outcome. -/
theorem text_gaps_27 : checkGaps (Text.schedule.at a27) Text.domain = .none := by decide

/-- Text, a28: every value of the domain has an outcome. -/
theorem text_gaps_28 : checkGaps (Text.schedule.at a28) Text.domain = .none := by decide

/-- Text, a29: every value of the domain has an outcome. -/
theorem text_gaps_29 : checkGaps (Text.schedule.at a29) Text.domain = .none := by decide

/-- Text, a30: every value of the domain has an outcome. -/
theorem text_gaps_30 : checkGaps (Text.schedule.at a30) Text.domain = .none := by decide

/-- Text, a31: every value of the domain has an outcome. -/
theorem text_gaps_31 : checkGaps (Text.schedule.at a31) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c6_1 : Text.g6_1.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_1.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c6_3 : Text.g6_3.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_3.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c6_4_k1 : Text.g6_4_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_4_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c6_4 : Text.g6_4.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_4.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c7_1 : Text.g7_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c7_3 : Text.g7_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 6 st. 4 clause 1", "čl. 7 st. 3"),
      ([], "čl. 7 st. 3", "čl. 6 st. 4 clause 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 6 st. 4 clause 1", "čl. 7 st. 1"),
      ([], "čl. 7 st. 1", "čl. 6 st. 4 clause 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 6 st. 4 clause 1", "čl. 7 st. 1"),
      ([], "čl. 6 st. 4 clause 1", "čl. 7 st. 3"),
      ([], "čl. 7 st. 1", "čl. 6 st. 4 clause 1"),
      ([], "čl. 7 st. 3", "čl. 6 st. 4 clause 1")] := by decide

/-- Noexc, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) =
    .found [([], "čl. 6 st. 4 clause 1", "čl. 6 st. 4"),
      ([], "čl. 6 st. 4", "čl. 6 st. 4 clause 1")] := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 6 st. 4 clause 1", "čl. 6 st. 4"),
      ([], "čl. 6 st. 4 clause 1", "čl. 7 st. 3"),
      ([], "čl. 6 st. 4", "čl. 6 st. 4 clause 1"),
      ([], "čl. 6 st. 4", "čl. 7 st. 3"),
      ([], "čl. 7 st. 3", "čl. 6 st. 4 clause 1"),
      ([], "čl. 7 st. 3", "čl. 6 st. 4")] := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 6 st. 4 clause 1", "čl. 6 st. 4"),
      ([], "čl. 6 st. 4 clause 1", "čl. 7 st. 1"),
      ([], "čl. 6 st. 4", "čl. 6 st. 4 clause 1"),
      ([], "čl. 6 st. 4", "čl. 7 st. 1"),
      ([], "čl. 7 st. 1", "čl. 6 st. 4 clause 1"),
      ([], "čl. 7 st. 1", "čl. 6 st. 4")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 6 st. 4 clause 1", "čl. 6 st. 4"),
      ([], "čl. 6 st. 4 clause 1", "čl. 7 st. 1"),
      ([], "čl. 6 st. 4 clause 1", "čl. 7 st. 3"),
      ([], "čl. 6 st. 4", "čl. 6 st. 4 clause 1"),
      ([], "čl. 6 st. 4", "čl. 7 st. 1"),
      ([], "čl. 6 st. 4", "čl. 7 st. 3"),
      ([], "čl. 7 st. 1", "čl. 6 st. 4 clause 1"),
      ([], "čl. 7 st. 1", "čl. 6 st. 4"),
      ([], "čl. 7 st. 3", "čl. 6 st. 4 clause 1"),
      ([], "čl. 7 st. 3", "čl. 6 st. 4")] := by decide

/-- Noexc, a8: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) = .none := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 6 st. 3", "čl. 7 st. 3"),
      ([], "čl. 7 st. 3", "čl. 6 st. 3")] := by decide

/-- Noexc, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) =
    .found [([], "čl. 6 st. 3", "čl. 7 st. 1"),
      ([], "čl. 7 st. 1", "čl. 6 st. 3")] := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 6 st. 3", "čl. 7 st. 1"),
      ([], "čl. 6 st. 3", "čl. 7 st. 3"),
      ([], "čl. 7 st. 1", "čl. 6 st. 3"),
      ([], "čl. 7 st. 3", "čl. 6 st. 3")] := by decide

/-- Noexc, a12: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) = .none := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 6 st. 3", "čl. 7 st. 3"),
      ([], "čl. 7 st. 3", "čl. 6 st. 3")] := by decide

/-- Noexc, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) =
    .found [([], "čl. 6 st. 3", "čl. 7 st. 1"),
      ([], "čl. 7 st. 1", "čl. 6 st. 3")] := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 6 st. 3", "čl. 7 st. 1"),
      ([], "čl. 6 st. 3", "čl. 7 st. 3"),
      ([], "čl. 7 st. 1", "čl. 6 st. 3"),
      ([], "čl. 7 st. 3", "čl. 6 st. 3")] := by decide

/-- Noexc, a16: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_16 : checkOverlaps (Noexc.schedule.at a16) = .none := by decide

/-- Noexc, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_17 : checkOverlaps (Noexc.schedule.at a17) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 3"),
      ([], "čl. 7 st. 3", "čl. 6 st. 1")] := by decide

/-- Noexc, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_18 : checkOverlaps (Noexc.schedule.at a18) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 1"),
      ([], "čl. 7 st. 1", "čl. 6 st. 1")] := by decide

/-- Noexc, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_19 : checkOverlaps (Noexc.schedule.at a19) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 1"),
      ([], "čl. 6 st. 1", "čl. 7 st. 3"),
      ([], "čl. 7 st. 1", "čl. 6 st. 1"),
      ([], "čl. 7 st. 3", "čl. 6 st. 1")] := by decide

/-- Noexc, a20: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_20 : checkOverlaps (Noexc.schedule.at a20) = .none := by decide

/-- Noexc, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_21 : checkOverlaps (Noexc.schedule.at a21) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 3"),
      ([], "čl. 7 st. 3", "čl. 6 st. 1")] := by decide

/-- Noexc, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_22 : checkOverlaps (Noexc.schedule.at a22) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 1"),
      ([], "čl. 7 st. 1", "čl. 6 st. 1")] := by decide

/-- Noexc, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_23 : checkOverlaps (Noexc.schedule.at a23) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 1"),
      ([], "čl. 6 st. 1", "čl. 7 st. 3"),
      ([], "čl. 7 st. 1", "čl. 6 st. 1"),
      ([], "čl. 7 st. 3", "čl. 6 st. 1")] := by decide

/-- Noexc, a24: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_24 : checkOverlaps (Noexc.schedule.at a24) = .none := by decide

/-- Noexc, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_25 : checkOverlaps (Noexc.schedule.at a25) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 3"),
      ([], "čl. 7 st. 3", "čl. 6 st. 1")] := by decide

/-- Noexc, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_26 : checkOverlaps (Noexc.schedule.at a26) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 1"),
      ([], "čl. 7 st. 1", "čl. 6 st. 1")] := by decide

/-- Noexc, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_27 : checkOverlaps (Noexc.schedule.at a27) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 1"),
      ([], "čl. 6 st. 1", "čl. 7 st. 3"),
      ([], "čl. 7 st. 1", "čl. 6 st. 1"),
      ([], "čl. 7 st. 3", "čl. 6 st. 1")] := by decide

/-- Noexc, a28: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_28 : checkOverlaps (Noexc.schedule.at a28) = .none := by decide

/-- Noexc, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_29 : checkOverlaps (Noexc.schedule.at a29) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 3"),
      ([], "čl. 7 st. 3", "čl. 6 st. 1")] := by decide

/-- Noexc, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_30 : checkOverlaps (Noexc.schedule.at a30) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 1"),
      ([], "čl. 7 st. 1", "čl. 6 st. 1")] := by decide

/-- Noexc, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_31 : checkOverlaps (Noexc.schedule.at a31) =
    .found [([], "čl. 6 st. 1", "čl. 7 st. 1"),
      ([], "čl. 6 st. 1", "čl. 7 st. 3"),
      ([], "čl. 7 st. 1", "čl. 6 st. 1"),
      ([], "čl. 7 st. 3", "čl. 6 st. 1")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc, a4: every value of the domain has an outcome. -/
theorem noexc_gaps_4 : checkGaps (Noexc.schedule.at a4) Noexc.domain = .none := by decide

/-- Noexc, a5: every value of the domain has an outcome. -/
theorem noexc_gaps_5 : checkGaps (Noexc.schedule.at a5) Noexc.domain = .none := by decide

/-- Noexc, a6: every value of the domain has an outcome. -/
theorem noexc_gaps_6 : checkGaps (Noexc.schedule.at a6) Noexc.domain = .none := by decide

/-- Noexc, a7: every value of the domain has an outcome. -/
theorem noexc_gaps_7 : checkGaps (Noexc.schedule.at a7) Noexc.domain = .none := by decide

/-- Noexc, a8: every value of the domain has an outcome. -/
theorem noexc_gaps_8 : checkGaps (Noexc.schedule.at a8) Noexc.domain = .none := by decide

/-- Noexc, a9: every value of the domain has an outcome. -/
theorem noexc_gaps_9 : checkGaps (Noexc.schedule.at a9) Noexc.domain = .none := by decide

/-- Noexc, a10: every value of the domain has an outcome. -/
theorem noexc_gaps_10 : checkGaps (Noexc.schedule.at a10) Noexc.domain = .none := by decide

/-- Noexc, a11: every value of the domain has an outcome. -/
theorem noexc_gaps_11 : checkGaps (Noexc.schedule.at a11) Noexc.domain = .none := by decide

/-- Noexc, a12: every value of the domain has an outcome. -/
theorem noexc_gaps_12 : checkGaps (Noexc.schedule.at a12) Noexc.domain = .none := by decide

/-- Noexc, a13: every value of the domain has an outcome. -/
theorem noexc_gaps_13 : checkGaps (Noexc.schedule.at a13) Noexc.domain = .none := by decide

/-- Noexc, a14: every value of the domain has an outcome. -/
theorem noexc_gaps_14 : checkGaps (Noexc.schedule.at a14) Noexc.domain = .none := by decide

/-- Noexc, a15: every value of the domain has an outcome. -/
theorem noexc_gaps_15 : checkGaps (Noexc.schedule.at a15) Noexc.domain = .none := by decide

/-- Noexc, a16: every value of the domain has an outcome. -/
theorem noexc_gaps_16 : checkGaps (Noexc.schedule.at a16) Noexc.domain = .none := by decide

/-- Noexc, a17: every value of the domain has an outcome. -/
theorem noexc_gaps_17 : checkGaps (Noexc.schedule.at a17) Noexc.domain = .none := by decide

/-- Noexc, a18: every value of the domain has an outcome. -/
theorem noexc_gaps_18 : checkGaps (Noexc.schedule.at a18) Noexc.domain = .none := by decide

/-- Noexc, a19: every value of the domain has an outcome. -/
theorem noexc_gaps_19 : checkGaps (Noexc.schedule.at a19) Noexc.domain = .none := by decide

/-- Noexc, a20: every value of the domain has an outcome. -/
theorem noexc_gaps_20 : checkGaps (Noexc.schedule.at a20) Noexc.domain = .none := by decide

/-- Noexc, a21: every value of the domain has an outcome. -/
theorem noexc_gaps_21 : checkGaps (Noexc.schedule.at a21) Noexc.domain = .none := by decide

/-- Noexc, a22: every value of the domain has an outcome. -/
theorem noexc_gaps_22 : checkGaps (Noexc.schedule.at a22) Noexc.domain = .none := by decide

/-- Noexc, a23: every value of the domain has an outcome. -/
theorem noexc_gaps_23 : checkGaps (Noexc.schedule.at a23) Noexc.domain = .none := by decide

/-- Noexc, a24: every value of the domain has an outcome. -/
theorem noexc_gaps_24 : checkGaps (Noexc.schedule.at a24) Noexc.domain = .none := by decide

/-- Noexc, a25: every value of the domain has an outcome. -/
theorem noexc_gaps_25 : checkGaps (Noexc.schedule.at a25) Noexc.domain = .none := by decide

/-- Noexc, a26: every value of the domain has an outcome. -/
theorem noexc_gaps_26 : checkGaps (Noexc.schedule.at a26) Noexc.domain = .none := by decide

/-- Noexc, a27: every value of the domain has an outcome. -/
theorem noexc_gaps_27 : checkGaps (Noexc.schedule.at a27) Noexc.domain = .none := by decide

/-- Noexc, a28: every value of the domain has an outcome. -/
theorem noexc_gaps_28 : checkGaps (Noexc.schedule.at a28) Noexc.domain = .none := by decide

/-- Noexc, a29: every value of the domain has an outcome. -/
theorem noexc_gaps_29 : checkGaps (Noexc.schedule.at a29) Noexc.domain = .none := by decide

/-- Noexc, a30: every value of the domain has an outcome. -/
theorem noexc_gaps_30 : checkGaps (Noexc.schedule.at a30) Noexc.domain = .none := by decide

/-- Noexc, a31: every value of the domain has an outcome. -/
theorem noexc_gaps_31 : checkGaps (Noexc.schedule.at a31) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c6_1 : Noexc.g6_1.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g6_1.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c6_3 : Noexc.g6_3.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g6_3.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c6_4_k1 : Noexc.g6_4_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g6_4_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c6_4 : Noexc.g6_4.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g6_4.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c7_1 : Noexc.g7_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g7_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c7_3 : Noexc.g7_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g7_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A medical procedure on a person with mental disorders, by who can consent. -/
structure Consent where
  /-- the person can understand the procedure and decide -/
  able : Bool
  /-- a child or a minor -/
  minor : Bool
  /-- an adult without a representative -/
  alone : Bool
  /-- obtaining consent would endanger life or health -/
  danger : Bool
  /-- involuntarily placed, treated for the disorder, grave harm without the procedure -/
  placed : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Consent`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Consent where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Consent`. -/
def feat (s : Consent) : Features := ⟨s.able, s.minor, s.alone, s.danger, s.placed⟩

/-- čl. 6 st. 4 clause 1, a duty with its exceptions čl. 7 st. 1, čl. 7 st. 3, čl. 6 st. 4 clause 2. -/
abbrev n_c6_4_k1 : Norm Consent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 6 st. 4 clause 1") Text.c6_4_k1 [(src "čl. 7 st. 1", fun f => decide (f.danger = true)), (src "čl. 7 st. 3", fun f => decide (f.placed = true)), (src "čl. 6 st. 4 clause 2", fun f => decide (f.alone = true))]

/-- čl. 7 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c7_3 : Norm Consent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 7 st. 3") Text.c7_3 []

/-- čl. 7 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c7_1 : Norm Consent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 7 st. 1") Text.c7_1 []

/-- čl. 6 st. 4, a duty with its exceptions čl. 7 st. 1, čl. 7 st. 3. -/
abbrev n_c6_4 : Norm Consent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 6 st. 4") Text.c6_4 [(src "čl. 7 st. 1", fun f => decide (f.danger = true)), (src "čl. 7 st. 3", fun f => decide (f.placed = true))]

/-- čl. 6 st. 3, a duty with its exceptions čl. 7 st. 1, čl. 7 st. 3. -/
abbrev n_c6_3 : Norm Consent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 6 st. 3") Text.c6_3 [(src "čl. 7 st. 1", fun f => decide (f.danger = true)), (src "čl. 7 st. 3", fun f => decide (f.placed = true))]

/-- čl. 6 st. 1, a duty with its exceptions čl. 7 st. 1, čl. 7 st. 3. -/
abbrev n_c6_1 : Norm Consent Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 6 st. 1") Text.c6_1 [(src "čl. 7 st. 1", fun f => decide (f.danger = true)), (src "čl. 7 st. 3", fun f => decide (f.placed = true))]

/-- Without the exceptions čl. 6 st. 4 clause 1 and čl. 7 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_4_k1_c7_3 : ∀ s, ¬ Collide n_c6_4_k1 n_c7_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 6 st. 4 clause 1 and čl. 7 st. 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_4_k1_c7_1 : ∀ s, ¬ Collide n_c6_4_k1 n_c7_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 6 st. 4 clause 1 and čl. 6 st. 4 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_4_k1_c6_4 : ∀ s, ¬ Collide n_c6_4_k1 n_c6_4 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 6 st. 4 and čl. 7 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_4_c7_3 : ∀ s, ¬ Collide n_c6_4 n_c7_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 6 st. 4 and čl. 7 st. 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_4_c7_1 : ∀ s, ¬ Collide n_c6_4 n_c7_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 6 st. 3 and čl. 7 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_3_c7_3 : ∀ s, ¬ Collide n_c6_3 n_c7_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 6 st. 3 and čl. 7 st. 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_3_c7_1 : ∀ s, ¬ Collide n_c6_3 n_c7_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 6 st. 1 and čl. 7 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_1_c7_3 : ∀ s, ¬ Collide n_c6_1 n_c7_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 6 st. 1 and čl. 7 st. 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_1_c7_1 : ∀ s, ¬ Collide n_c6_1 n_c7_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BrckoZzl6
