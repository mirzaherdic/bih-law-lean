import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zjn108

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zjn-108.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZJN čl. 108 st. 1 and 5: appeal fee by the estimated value of the procurement, or when that value is unknown or not published.

* act: Zakon o javnim nabavkama, Službeni glasnik BiH 39/14, 59/22, 50/24; jurisdiction `state`, rank `law`;
  version: the corpus rebuild of 39/14 with 59/22 and 50/24 applied (not an official consolidated text; 50/24 rewrote čl. 108 st. 1).
* situation: An appeal (žalba) to the URŽ, by the estimated value of the procurement (st. 2: from the tender documents; st. 3: of the lots appealed) and by whether that value was unknown when the appeal was lodged or not published (st. 5).
* measures: procijenjena vrijednost nabavke (KM; čl. 108 st. 2: "na osnovu podataka o procijenjenoj vrijednosti nabavke iz tenderske dokumentacije").
* feature `unknown` (yes/no): procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe ili nije objavljena (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every appeal, whether or not its estimated value is known and published: st. 1 obliges every appellant to pay a fee (čl. 108 st. 1: "Žalilac je obavezan platiti naknadu za pokretanje žalbenog postupka u iznosu od").
* exception read: čl. 108 st. 1 tač. a does not apply where unknown = true (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."): st. 5 is read as an exception to the bands of st. 1 for the fee paid when the appeal is lodged: st. 1 is paid on the estimated value in the tender documents (st. 2: 'na osnovu podataka o procijenjenoj vrijednosti nabavke iz tenderske dokumentacije'), and st. 5 names the case where that value is not known or not published and fixes 2.000,00 KM for it; what happens once the value is known (st. 5 sentence 2) is not modelled.
* exception read: čl. 108 st. 1 tač. b does not apply where unknown = true (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."): st. 5 is read as an exception to the bands of st. 1 for the fee paid when the appeal is lodged: st. 1 is paid on the estimated value in the tender documents (st. 2: 'na osnovu podataka o procijenjenoj vrijednosti nabavke iz tenderske dokumentacije'), and st. 5 names the case where that value is not known or not published and fixes 2.000,00 KM for it; what happens once the value is known (st. 5 sentence 2) is not modelled.
* exception read: čl. 108 st. 1 tač. c does not apply where unknown = true (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."): st. 5 is read as an exception to the bands of st. 1 for the fee paid when the appeal is lodged: st. 1 is paid on the estimated value in the tender documents (st. 2: 'na osnovu podataka o procijenjenoj vrijednosti nabavke iz tenderske dokumentacije'), and st. 5 names the case where that value is not known or not published and fixes 2.000,00 KM for it; what happens once the value is known (st. 5 sentence 2) is not modelled.
* exception read: čl. 108 st. 1 tač. d does not apply where unknown = true (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."): st. 5 is read as an exception to the bands of st. 1 for the fee paid when the appeal is lodged: st. 1 is paid on the estimated value in the tender documents (st. 2: 'na osnovu podataka o procijenjenoj vrijednosti nabavke iz tenderske dokumentacije'), and st. 5 names the case where that value is not known or not published and fixes 2.000,00 KM for it; what happens once the value is known (st. 5 sentence 2) is not modelled.
* exception read: čl. 108 st. 1 tač. e does not apply where unknown = true (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."): st. 5 is read as an exception to the bands of st. 1 for the fee paid when the appeal is lodged: st. 1 is paid on the estimated value in the tender documents (st. 2: 'na osnovu podataka o procijenjenoj vrijednosti nabavke iz tenderske dokumentacije'), and st. 5 names the case where that value is not known or not published and fixes 2.000,00 KM for it; what happens once the value is known (st. 5 sentence 2) is not modelled.
* exception read: čl. 108 st. 1 tač. f does not apply where unknown = true (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."): st. 5 is read as an exception to the bands of st. 1 for the fee paid when the appeal is lodged: st. 1 is paid on the estimated value in the tender documents (st. 2: 'na osnovu podataka o procijenjenoj vrijednosti nabavke iz tenderske dokumentacije'), and st. 5 names the case where that value is not known or not published and fixes 2.000,00 KM for it; what happens once the value is known (st. 5 sentence 2) is not modelled.
* exception read: čl. 108 st. 1 tač. g does not apply where unknown = true (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."): st. 5 is read as an exception to the bands of st. 1 for the fee paid when the appeal is lodged: st. 1 is paid on the estimated value in the tender documents (st. 2: 'na osnovu podataka o procijenjenoj vrijednosti nabavke iz tenderske dokumentacije'), and st. 5 names the case where that value is not known or not published and fixes 2.000,00 KM for it; what happens once the value is known (st. 5 sentence 2) is not modelled.
* reading: Measure in whole KM: every band of st. 1 is written in whole KM (50.000,00 / 50.001,00), so the primary reading counts the value in whole KM. The fening reading is run as a variant.
* reading: 'do X' is read inclusive (≤ X), 'od X' inclusive (≥ X), 'jednaka ili veća od X' as ≥ X, as the words say.
* reading: St. 3 only says which value is read (the lots appealed); it adds no condition.
* reading: The feature 'unknown' is one yes/no flag for 'nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena' (the two cases of st. 5 have one outcome, so they are not told apart). The value measure still ranges over every value when the flag is set: the procurement has an estimated value even when the appellant does not know it.
* not modelled (unsupported): čl. 108 st. 5, "URŽ će pozvati žalioca na plaćanje razlike naknade u određenom roku ako se tokom žalbenog postupka utvrdi da je naknada plaćena u nedovoljnom iznosu.": a computed outcome (the difference between the fee paid and the fee due once the value is established), later in the procedure; the schedule models the fee due when the appeal is lodged.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zjn108

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe ili nije objavljena (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena") -/
  unknown : Bool
  deriving DecidableEq, Repr

/-- unknown = false -/
def a0 : Features := ⟨false⟩
/-- unknown = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "KM" }]

/-- čl. 108 st. 1 tač. a, its own conditions: "750,00 KM za procijenjenu vrijednost nabavke do 50.000,00 KM" -/
def c108_1_a : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 50000 "KM"))⟩], 75000⟩
/-- čl. 108 st. 1 tač. a as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_a : FRule Features Nat := c108_1_a.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. b, its own conditions: "1.200,00 KM za procijenjenu vrijednost nabavke od 50.001,00 KM do 80.000,00 KM" -/
def c108_1_b : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 50001 "KM")) (.atom (.cmp 0 .le 80000 "KM")))⟩], 120000⟩
/-- čl. 108 st. 1 tač. b as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_b : FRule Features Nat := c108_1_b.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. c, its own conditions: "3.000,00 KM za procijenjenu vrijednost nabavke od 80.001,00 KM do 250.000,00 KM" -/
def c108_1_c : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 80001 "KM")) (.atom (.cmp 0 .le 250000 "KM")))⟩], 300000⟩
/-- čl. 108 st. 1 tač. c as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_c : FRule Features Nat := c108_1_c.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. d, its own conditions: "5.250,00 KM za procijenjenu vrijednost nabavke od 250.001,00 KM do 400.000,00 KM" -/
def c108_1_d : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 250001 "KM")) (.atom (.cmp 0 .le 400000 "KM")))⟩], 525000⟩
/-- čl. 108 st. 1 tač. d as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_d : FRule Features Nat := c108_1_d.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. e, its own conditions: "7.500,00 KM za procijenjenu vrijednost nabavke od 400.001,00 KM do 800.000,00 KM" -/
def c108_1_e : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 400001 "KM")) (.atom (.cmp 0 .le 800000 "KM")))⟩], 750000⟩
/-- čl. 108 st. 1 tač. e as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_e : FRule Features Nat := c108_1_e.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. f, its own conditions: "11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM" -/
def c108_1_f : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 800001 "KM")) (.atom (.cmp 0 .le 9000000 "KM")))⟩], 1125000⟩
/-- čl. 108 st. 1 tač. f as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_f : FRule Features Nat := c108_1_f.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. g, its own conditions: "15.000,00 KM kada je vrijednost nabavke jednaka ili veća od 9.000.000,00 KM" -/
def c108_1_g : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. g", [⟨fun _ => true, (.atom (.cmp 0 .ge 9000000 "KM"))⟩], 1500000⟩
/-- čl. 108 st. 1 tač. g as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_g : FRule Features Nat := c108_1_g.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 5, its own conditions: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM." -/
def c108_5 : FRule Features Nat :=
  ⟨"čl. 108 st. 5", [⟨fun f => decide (f.unknown = true), .always⟩], 200000⟩
def g108_5 : FRule Features Nat := c108_5

def rules : List (FRule Features Nat) :=
  [g108_1_a, g108_1_b, g108_1_c, g108_1_d, g108_1_e, g108_1_f, g108_1_g, g108_5]

def schedule : FSchedule Features Nat :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Nat).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal, whether or not its estimated value is known and published: st. 1 obliges every appellant to pay a fee. -/
def domain : Condition := .always

end Text

namespace Fening

/-! Reading: the same bands with the value counted in fening (the value as a sum of money). -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "fening" }]

/-- čl. 108 st. 1 tač. a, its own conditions: "750,00 KM za procijenjenu vrijednost nabavke do 50.000,00 KM" -/
def c108_1_a : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 5000000 "fening"))⟩], 75000⟩
/-- čl. 108 st. 1 tač. a as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_a : FRule Features Nat := c108_1_a.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. b, its own conditions: "1.200,00 KM za procijenjenu vrijednost nabavke od 50.001,00 KM do 80.000,00 KM" -/
def c108_1_b : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5000100 "fening")) (.atom (.cmp 0 .le 8000000 "fening")))⟩], 120000⟩
/-- čl. 108 st. 1 tač. b as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_b : FRule Features Nat := c108_1_b.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. c, its own conditions: "3.000,00 KM za procijenjenu vrijednost nabavke od 80.001,00 KM do 250.000,00 KM" -/
def c108_1_c : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 8000100 "fening")) (.atom (.cmp 0 .le 25000000 "fening")))⟩], 300000⟩
/-- čl. 108 st. 1 tač. c as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_c : FRule Features Nat := c108_1_c.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. d, its own conditions: "5.250,00 KM za procijenjenu vrijednost nabavke od 250.001,00 KM do 400.000,00 KM" -/
def c108_1_d : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 25000100 "fening")) (.atom (.cmp 0 .le 40000000 "fening")))⟩], 525000⟩
/-- čl. 108 st. 1 tač. d as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_d : FRule Features Nat := c108_1_d.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. e, its own conditions: "7.500,00 KM za procijenjenu vrijednost nabavke od 400.001,00 KM do 800.000,00 KM" -/
def c108_1_e : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 40000100 "fening")) (.atom (.cmp 0 .le 80000000 "fening")))⟩], 750000⟩
/-- čl. 108 st. 1 tač. e as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_e : FRule Features Nat := c108_1_e.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. f, its own conditions: "11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM" -/
def c108_1_f : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 80000100 "fening")) (.atom (.cmp 0 .le 900000000 "fening")))⟩], 1125000⟩
/-- čl. 108 st. 1 tač. f as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_f : FRule Features Nat := c108_1_f.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. g, its own conditions: "15.000,00 KM kada je vrijednost nabavke jednaka ili veća od 9.000.000,00 KM" -/
def c108_1_g : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. g", [⟨fun _ => true, (.atom (.cmp 0 .ge 900000000 "fening"))⟩], 1500000⟩
/-- čl. 108 st. 1 tač. g as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_g : FRule Features Nat := c108_1_g.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 5, its own conditions: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM." -/
def c108_5 : FRule Features Nat :=
  ⟨"čl. 108 st. 5", [⟨fun f => decide (f.unknown = true), .always⟩], 200000⟩
def g108_5 : FRule Features Nat := c108_5

def rules : List (FRule Features Nat) :=
  [g108_1_a, g108_1_b, g108_1_c, g108_1_d, g108_1_e, g108_1_f, g108_1_g, g108_5]

def schedule : FSchedule Features Nat :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Nat).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal, whether or not its estimated value is known and published: st. 1 obliges every appellant to pay a fee. -/
def domain : Condition := .always

end Fening

namespace Repaired

/-! Control: repaired control: tač. g 'veća od 9.000.000,00 KM'; must come out with no overlap and no gap. -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "KM" }]

/-- čl. 108 st. 1 tač. a, its own conditions: "750,00 KM za procijenjenu vrijednost nabavke do 50.000,00 KM" -/
def c108_1_a : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 50000 "KM"))⟩], 75000⟩
/-- čl. 108 st. 1 tač. a as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_a : FRule Features Nat := c108_1_a.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. b, its own conditions: "1.200,00 KM za procijenjenu vrijednost nabavke od 50.001,00 KM do 80.000,00 KM" -/
def c108_1_b : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 50001 "KM")) (.atom (.cmp 0 .le 80000 "KM")))⟩], 120000⟩
/-- čl. 108 st. 1 tač. b as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_b : FRule Features Nat := c108_1_b.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. c, its own conditions: "3.000,00 KM za procijenjenu vrijednost nabavke od 80.001,00 KM do 250.000,00 KM" -/
def c108_1_c : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 80001 "KM")) (.atom (.cmp 0 .le 250000 "KM")))⟩], 300000⟩
/-- čl. 108 st. 1 tač. c as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_c : FRule Features Nat := c108_1_c.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. d, its own conditions: "5.250,00 KM za procijenjenu vrijednost nabavke od 250.001,00 KM do 400.000,00 KM" -/
def c108_1_d : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 250001 "KM")) (.atom (.cmp 0 .le 400000 "KM")))⟩], 525000⟩
/-- čl. 108 st. 1 tač. d as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_d : FRule Features Nat := c108_1_d.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. e, its own conditions: "7.500,00 KM za procijenjenu vrijednost nabavke od 400.001,00 KM do 800.000,00 KM" -/
def c108_1_e : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 400001 "KM")) (.atom (.cmp 0 .le 800000 "KM")))⟩], 750000⟩
/-- čl. 108 st. 1 tač. e as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_e : FRule Features Nat := c108_1_e.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. f, its own conditions: "11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM" -/
def c108_1_f : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 800001 "KM")) (.atom (.cmp 0 .le 9000000 "KM")))⟩], 1125000⟩
/-- čl. 108 st. 1 tač. f as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_f : FRule Features Nat := c108_1_f.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 1 tač. g (control: tač. g read 'veća od 9.000.000,00 KM' instead of 'jednaka ili veća od'), its own conditions: "15.000,00 KM kada je vrijednost nabavke jednaka ili veća od 9.000.000,00 KM" -/
def c108_1_g : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. g", [⟨fun _ => true, (.atom (.cmp 0 .gt 9000000 "KM"))⟩], 1500000⟩
/-- čl. 108 st. 1 tač. g as the grid takes it, minus its exceptions (čl. 108 st. 5: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM."). -/
def g108_1_g : FRule Features Nat := c108_1_g.minus [(fun f => decide (f.unknown = true))]
/-- čl. 108 st. 5, its own conditions: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM." -/
def c108_5 : FRule Features Nat :=
  ⟨"čl. 108 st. 5", [⟨fun f => decide (f.unknown = true), .always⟩], 200000⟩
def g108_5 : FRule Features Nat := c108_5

def rules : List (FRule Features Nat) :=
  [g108_1_a, g108_1_b, g108_1_c, g108_1_d, g108_1_e, g108_1_f, g108_1_g, g108_5]

def schedule : FSchedule Features Nat :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Nat).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal, whether or not its estimated value is known and published: st. 1 obliges every appellant to pay a fee. -/
def domain : Condition := .always

end Repaired

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "KM" }]

/-- čl. 108 st. 1 tač. a, its own conditions: "750,00 KM za procijenjenu vrijednost nabavke do 50.000,00 KM" -/
def c108_1_a : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 50000 "KM"))⟩], 75000⟩
def g108_1_a : FRule Features Nat := c108_1_a
/-- čl. 108 st. 1 tač. b, its own conditions: "1.200,00 KM za procijenjenu vrijednost nabavke od 50.001,00 KM do 80.000,00 KM" -/
def c108_1_b : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 50001 "KM")) (.atom (.cmp 0 .le 80000 "KM")))⟩], 120000⟩
def g108_1_b : FRule Features Nat := c108_1_b
/-- čl. 108 st. 1 tač. c, its own conditions: "3.000,00 KM za procijenjenu vrijednost nabavke od 80.001,00 KM do 250.000,00 KM" -/
def c108_1_c : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 80001 "KM")) (.atom (.cmp 0 .le 250000 "KM")))⟩], 300000⟩
def g108_1_c : FRule Features Nat := c108_1_c
/-- čl. 108 st. 1 tač. d, its own conditions: "5.250,00 KM za procijenjenu vrijednost nabavke od 250.001,00 KM do 400.000,00 KM" -/
def c108_1_d : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 250001 "KM")) (.atom (.cmp 0 .le 400000 "KM")))⟩], 525000⟩
def g108_1_d : FRule Features Nat := c108_1_d
/-- čl. 108 st. 1 tač. e, its own conditions: "7.500,00 KM za procijenjenu vrijednost nabavke od 400.001,00 KM do 800.000,00 KM" -/
def c108_1_e : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 400001 "KM")) (.atom (.cmp 0 .le 800000 "KM")))⟩], 750000⟩
def g108_1_e : FRule Features Nat := c108_1_e
/-- čl. 108 st. 1 tač. f, its own conditions: "11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM" -/
def c108_1_f : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 800001 "KM")) (.atom (.cmp 0 .le 9000000 "KM")))⟩], 1125000⟩
def g108_1_f : FRule Features Nat := c108_1_f
/-- čl. 108 st. 1 tač. g, its own conditions: "15.000,00 KM kada je vrijednost nabavke jednaka ili veća od 9.000.000,00 KM" -/
def c108_1_g : FRule Features Nat :=
  ⟨"čl. 108 st. 1 tač. g", [⟨fun _ => true, (.atom (.cmp 0 .ge 9000000 "KM"))⟩], 1500000⟩
def g108_1_g : FRule Features Nat := c108_1_g
/-- čl. 108 st. 5, its own conditions: "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM." -/
def c108_5 : FRule Features Nat :=
  ⟨"čl. 108 st. 5", [⟨fun f => decide (f.unknown = true), .always⟩], 200000⟩
def g108_5 : FRule Features Nat := c108_5

def rules : List (FRule Features Nat) :=
  [g108_1_a, g108_1_b, g108_1_c, g108_1_d, g108_1_e, g108_1_f, g108_1_g, g108_5]

def schedule : FSchedule Features Nat :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Nat).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal, whether or not its estimated value is known and published: st. 1 obliges every appellant to pay a fee. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([9000000], "čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g"),
      ([9000000], "čl. 108 st. 1 tač. g", "čl. 108 st. 1 tač. f")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c108_1_a : Text.g108_1_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_1_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_b : Text.g108_1_b.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_1_b.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_c : Text.g108_1_c.Holds a0 (Logic.vecFun [80001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_1_c.cond a0) = .found [[80001]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_d : Text.g108_1_d.Holds a0 (Logic.vecFun [250001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_1_d.cond a0) = .found [[250001]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_e : Text.g108_1_e.Holds a0 (Logic.vecFun [400001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_1_e.cond a0) = .found [[400001]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_f : Text.g108_1_f.Holds a0 (Logic.vecFun [800001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_1_f.cond a0) = .found [[800001]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_g : Text.g108_1_g.Holds a0 (Logic.vecFun [9000000]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_1_g.cond a0) = .found [[9000000]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_5 : Text.g108_5.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_5.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Fening, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem fening_overlaps_0 : checkOverlaps (Fening.schedule.at a0) =
    .found [([900000000], "čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g"),
      ([900000000], "čl. 108 st. 1 tač. g", "čl. 108 st. 1 tač. f")] := by decide

/-- Fening, a1: no two rules give different outcomes for any value. -/
theorem fening_overlaps_1 : checkOverlaps (Fening.schedule.at a1) = .none := by decide

/-- Fening, a0: values of the domain with no outcome. -/
theorem fening_gaps_0 : checkGaps (Fening.schedule.at a0) Fening.domain = .found [[5000001], [8000001], [25000001], [40000001], [80000001]] := by decide

/-- Fening, a1: every value of the domain has an outcome. -/
theorem fening_gaps_1 : checkGaps (Fening.schedule.at a1) Fening.domain = .none := by decide

theorem fening_reach_c108_1_a : Fening.g108_1_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g108_1_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_b : Fening.g108_1_b.Holds a0 (Logic.vecFun [5000100]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g108_1_b.cond a0) = .found [[5000100]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_c : Fening.g108_1_c.Holds a0 (Logic.vecFun [8000100]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g108_1_c.cond a0) = .found [[8000100]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_d : Fening.g108_1_d.Holds a0 (Logic.vecFun [25000100]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g108_1_d.cond a0) = .found [[25000100]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_e : Fening.g108_1_e.Holds a0 (Logic.vecFun [40000100]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g108_1_e.cond a0) = .found [[40000100]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_f : Fening.g108_1_f.Holds a0 (Logic.vecFun [80000100]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g108_1_f.cond a0) = .found [[80000100]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_g : Fening.g108_1_g.Holds a0 (Logic.vecFun [900000000]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g108_1_g.cond a0) = .found [[900000000]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_5 : Fening.g108_5.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g108_5.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Repaired, a0: no two rules give different outcomes for any value. -/
theorem repaired_overlaps_0 : checkOverlaps (Repaired.schedule.at a0) = .none := by decide

/-- Repaired, a1: no two rules give different outcomes for any value. -/
theorem repaired_overlaps_1 : checkOverlaps (Repaired.schedule.at a1) = .none := by decide

/-- Repaired: no overlap for any feature assignment and any value. -/
theorem repaired_consistent : Repaired.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Repaired, a0: every value of the domain has an outcome. -/
theorem repaired_gaps_0 : checkGaps (Repaired.schedule.at a0) Repaired.domain = .none := by decide

/-- Repaired, a1: every value of the domain has an outcome. -/
theorem repaired_gaps_1 : checkGaps (Repaired.schedule.at a1) Repaired.domain = .none := by decide

/-- Repaired: no gap on the domain for any feature assignment. -/
theorem repaired_complete : Repaired.schedule.Complete Repaired.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem repaired_reach_c108_1_a : Repaired.g108_1_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Repaired.measures []) (Repaired.g108_1_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_b : Repaired.g108_1_b.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Repaired.measures []) (Repaired.g108_1_b.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_c : Repaired.g108_1_c.Holds a0 (Logic.vecFun [80001]) :=
  reachable_of_found' (show checkGaps (probe Repaired.measures []) (Repaired.g108_1_c.cond a0) = .found [[80001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_d : Repaired.g108_1_d.Holds a0 (Logic.vecFun [250001]) :=
  reachable_of_found' (show checkGaps (probe Repaired.measures []) (Repaired.g108_1_d.cond a0) = .found [[250001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_e : Repaired.g108_1_e.Holds a0 (Logic.vecFun [400001]) :=
  reachable_of_found' (show checkGaps (probe Repaired.measures []) (Repaired.g108_1_e.cond a0) = .found [[400001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_f : Repaired.g108_1_f.Holds a0 (Logic.vecFun [800001]) :=
  reachable_of_found' (show checkGaps (probe Repaired.measures []) (Repaired.g108_1_f.cond a0) = .found [[800001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_g : Repaired.g108_1_g.Holds a0 (Logic.vecFun [9000001]) :=
  reachable_of_found' (show checkGaps (probe Repaired.measures []) (Repaired.g108_1_g.cond a0) = .found [[9000001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_5 : Repaired.g108_5.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Repaired.measures []) (Repaired.g108_5.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) =
    .found [([9000000], "čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g"),
      ([9000000], "čl. 108 st. 1 tač. g", "čl. 108 st. 1 tač. f")] := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([0], "čl. 108 st. 1 tač. a", "čl. 108 st. 5"),
      ([0], "čl. 108 st. 5", "čl. 108 st. 1 tač. a"),
      ([50001], "čl. 108 st. 1 tač. b", "čl. 108 st. 5"),
      ([50001], "čl. 108 st. 5", "čl. 108 st. 1 tač. b"),
      ([80001], "čl. 108 st. 1 tač. c", "čl. 108 st. 5"),
      ([80001], "čl. 108 st. 5", "čl. 108 st. 1 tač. c"),
      ([250001], "čl. 108 st. 1 tač. d", "čl. 108 st. 5"),
      ([250001], "čl. 108 st. 5", "čl. 108 st. 1 tač. d"),
      ([400001], "čl. 108 st. 1 tač. e", "čl. 108 st. 5"),
      ([400001], "čl. 108 st. 5", "čl. 108 st. 1 tač. e"),
      ([800001], "čl. 108 st. 1 tač. f", "čl. 108 st. 5"),
      ([800001], "čl. 108 st. 5", "čl. 108 st. 1 tač. f"),
      ([9000001], "čl. 108 st. 1 tač. g", "čl. 108 st. 5"),
      ([9000001], "čl. 108 st. 5", "čl. 108 st. 1 tač. g"),
      ([9000000], "čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g"),
      ([9000000], "čl. 108 st. 1 tač. f", "čl. 108 st. 5"),
      ([9000000], "čl. 108 st. 1 tač. g", "čl. 108 st. 1 tač. f"),
      ([9000000], "čl. 108 st. 1 tač. g", "čl. 108 st. 5"),
      ([9000000], "čl. 108 st. 5", "čl. 108 st. 1 tač. f"),
      ([9000000], "čl. 108 st. 5", "čl. 108 st. 1 tač. g")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c108_1_a : Noexc.g108_1_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g108_1_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c108_1_b : Noexc.g108_1_b.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g108_1_b.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c108_1_c : Noexc.g108_1_c.Holds a0 (Logic.vecFun [80001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g108_1_c.cond a0) = .found [[80001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c108_1_d : Noexc.g108_1_d.Holds a0 (Logic.vecFun [250001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g108_1_d.cond a0) = .found [[250001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c108_1_e : Noexc.g108_1_e.Holds a0 (Logic.vecFun [400001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g108_1_e.cond a0) = .found [[400001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c108_1_f : Noexc.g108_1_f.Holds a0 (Logic.vecFun [800001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g108_1_f.cond a0) = .found [[800001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c108_1_g : Noexc.g108_1_g.Holds a0 (Logic.vecFun [9000000]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g108_1_g.cond a0) = .found [[9000000]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c108_5 : Noexc.g108_5.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g108_5.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An appeal (žalba) to the URŽ, by the estimated value of the procurement (st. 2: from the tender documents; st. 3: of the lots appealed) and by whether that value was unknown when the appeal was lodged or not published (st. 5). -/
structure Appeal where
  /-- procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe ili nije objavljena -/
  unknown : Bool
  /-- procijenjena vrijednost nabavke, in KM -/
  value : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Appeal`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Appeal where
  measures := Text.measures
  read s _ := s.value
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Appeal`. -/
def feat (s : Appeal) : Features := ⟨s.unknown⟩

/-- čl. 108 st. 1 tač. f, a duty with its exceptions čl. 108 st. 5. -/
abbrev n_c108_1_f : Norm Appeal Nat :=
  fnorm (Outcomes.exact Nat) reading feat (src "čl. 108 st. 1 tač. f") Text.c108_1_f [(src "čl. 108 st. 5", fun f => decide (f.unknown = true))]

/-- čl. 108 st. 1 tač. g, a duty with its exceptions čl. 108 st. 5. -/
abbrev n_c108_1_g : Norm Appeal Nat :=
  fnorm (Outcomes.exact Nat) reading feat (src "čl. 108 st. 1 tač. g") Text.c108_1_g [(src "čl. 108 st. 5", fun f => decide (f.unknown = true))]

/-- čl. 108 st. 1 tač. a, a duty with its exceptions čl. 108 st. 5. -/
abbrev n_c108_1_a : Norm Appeal Nat :=
  fnorm (Outcomes.exact Nat) reading feat (src "čl. 108 st. 1 tač. a") Text.c108_1_a [(src "čl. 108 st. 5", fun f => decide (f.unknown = true))]

/-- čl. 108 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c108_5 : Norm Appeal Nat :=
  fnorm (Outcomes.exact Nat) reading feat (src "čl. 108 st. 5") Text.c108_5 []

/-- čl. 108 st. 1 tač. b, a duty with its exceptions čl. 108 st. 5. -/
abbrev n_c108_1_b : Norm Appeal Nat :=
  fnorm (Outcomes.exact Nat) reading feat (src "čl. 108 st. 1 tač. b") Text.c108_1_b [(src "čl. 108 st. 5", fun f => decide (f.unknown = true))]

/-- čl. 108 st. 1 tač. c, a duty with its exceptions čl. 108 st. 5. -/
abbrev n_c108_1_c : Norm Appeal Nat :=
  fnorm (Outcomes.exact Nat) reading feat (src "čl. 108 st. 1 tač. c") Text.c108_1_c [(src "čl. 108 st. 5", fun f => decide (f.unknown = true))]

/-- čl. 108 st. 1 tač. d, a duty with its exceptions čl. 108 st. 5. -/
abbrev n_c108_1_d : Norm Appeal Nat :=
  fnorm (Outcomes.exact Nat) reading feat (src "čl. 108 st. 1 tač. d") Text.c108_1_d [(src "čl. 108 st. 5", fun f => decide (f.unknown = true))]

/-- čl. 108 st. 1 tač. e, a duty with its exceptions čl. 108 st. 5. -/
abbrev n_c108_1_e : Norm Appeal Nat :=
  fnorm (Outcomes.exact Nat) reading feat (src "čl. 108 st. 1 tač. e") Text.c108_1_e [(src "čl. 108 st. 5", fun f => decide (f.unknown = true))]

theorem collide_c108_1_f_c108_1_g : Collide n_c108_1_f n_c108_1_g ⟨false, 9000000⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 108 st. 1 tač. f only, one under čl. 108 st. 1 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c108_1_f_c108_1_g : GenuineConflictAt n_c108_1_f n_c108_1_g ⟨false, 9000000⟩ :=
  ⟨collide_c108_1_f_c108_1_g, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 800001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, 9000001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 108 st. 1 tač. a and čl. 108 st. 5 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c108_1_a_c108_5 : ∀ s, ¬ Collide n_c108_1_a n_c108_5 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 108 st. 1 tač. b and čl. 108 st. 5 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c108_1_b_c108_5 : ∀ s, ¬ Collide n_c108_1_b n_c108_5 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 108 st. 1 tač. c and čl. 108 st. 5 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c108_1_c_c108_5 : ∀ s, ¬ Collide n_c108_1_c n_c108_5 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 108 st. 1 tač. d and čl. 108 st. 5 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c108_1_d_c108_5 : ∀ s, ¬ Collide n_c108_1_d n_c108_5 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 108 st. 1 tač. e and čl. 108 st. 5 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c108_1_e_c108_5 : ∀ s, ¬ Collide n_c108_1_e n_c108_5 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 108 st. 1 tač. f and čl. 108 st. 5 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c108_1_f_c108_5 : ∀ s, ¬ Collide n_c108_1_f n_c108_5 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 108 st. 1 tač. g and čl. 108 st. 5 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c108_1_g_c108_5 : ∀ s, ¬ Collide n_c108_1_g n_c108_5 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.Zjn108
