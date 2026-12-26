import BihLaw.Defeasible

/-!
# BIH-2323, cross-check (MH-2155)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A federal ruling on naturalisation or release goes to the Ministry of Civil Affairs. The FBiH citizenship law puts it in
force 60 days after it is delivered there (čl. 36 st. 1); the BiH citizenship law two months after it is sent
(čl. 32 st. 2).

**Readings**

* It is one ruling: the entity authorities decide on BiH citizenship under čl. 9 to 14, 21 and 22 of the BiH law
  (its čl. 31 st. 2), and the FBiH law calls the same decisions its rulings under čl. 8 to 13, 20 and 21.
* The conduct is the day given as the day of entry into force. The Federal Ministry must write one on the ruling
  ('stavlja klauzulu o danu stupanja na snagu', rulebook 85/16 čl. 60 st. 1).
* A period in months ends on the day with the same number, or on the last day of a shorter month (BiH Zakon o upravnom
  postupku čl. 91 st. 2; FBiH čl. 98 st. 2 the same).
* 'Dostave' may be read as delivered or as sent. The witness is sent and delivered on one day, so both readings give the
  same result, and only the length differs: 60 days against two months.
* Čl. 1 of the FBiH law ('u skladu sa … Zakonom o državljanstvu Bosne i Hercegovine') states an aim, not that a different
  rule gives way; čl. 36 has no such words. So no `yields`.
-/

namespace BihLaw.Findings.Bih2323CrossCheck

/-- The article a federal ruling rests on: FBiH law / BiH law. -/
inductive Ground where
  /-- Descent, birth or finding, adoption: FBiH čl. 5 to 7, BiH čl. 6 to 8. -/
  | registration
  /-- Naturalisation: FBiH čl. 8, BiH čl. 9. -/
  | naturalisation
  /-- Facilitated naturalisation of a spouse: FBiH čl. 9, BiH čl. 10. -/
  | spouse
  /-- Naturalisation of a child: FBiH čl. 10, BiH čl. 11. -/
  | child
  /-- Stateless persons and refugees: FBiH čl. 11, BiH čl. 12. -/
  | statelessOrRefugee
  /-- Emigrants, their descendants and spouses: FBiH čl. 12, BiH čl. 13. -/
  | emigrant
  /-- Acquisition again: FBiH čl. 13, BiH čl. 14. -/
  | again
  /-- Release of an adult: FBiH čl. 20, BiH čl. 21. -/
  | release
  /-- Release of a child: FBiH čl. 21, BiH čl. 22. -/
  | releaseChild
  /-- The transitional cases: FBiH čl. 47, BiH čl. 42. -/
  | transitional
  /-- An international agreement: FBiH čl. 15 and 24, BiH čl. 5 e) and 18 d). -/
  | treaty

/-- A ground whose rulings go to the Ministry: FBiH čl. 36 st. 1 'prema čl. 8., 9., 10., 11., 12. i 13., odnosno … čl. 20.
i 21.'; BiH čl. 32 st. 1 with čl. 31 st. 2: čl. 9 to 14, 21 and 22, 'izuzev … čl. 6., 7., 8. i 42.'. -/
def Ground.goesToMinistry : Ground → Prop
  | .registration | .transitional | .treaty => False
  | _ => True

/-- Days before the first of the month, in an ordinary year. -/
def before : Nat → Nat
  | 2 => 31 | 3 => 59 | 4 => 90 | 5 => 120 | 6 => 151 | 7 => 181 | 8 => 212 | 9 => 243 | 10 => 273 | 11 => 304
  | 12 => 334 | 13 => 365 | 14 => 396 | _ => 0

/-- Days of the month, in an ordinary year; 13 and 14 are January and February of the next. -/
def length : Nat → Nat
  | 2 | 14 => 28
  | 4 | 6 | 9 | 11 => 30
  | _ => 31

/-- The number of a day, counted from 1 January. -/
def dayNo (month day : Nat) : Nat := before month + day

/-- The day two months after a date: the same number, or the last day of a shorter month. -/
def twoMonthsAfter (month day : Nat) : Nat := dayNo (month + 2) (min day (length (month + 2)))

/-- A ruling of the Federal Ministry of the Interior. Dates are in an ordinary year. -/
structure Ruling where
  ground : Ground
  /-- The ruling grants the application ('o sticanju', 'o prestanku'). -/
  granted : Bool
  sentMonth : Nat
  sentDay : Nat
  /-- Day of delivery to the Ministry of Civil Affairs, counted from 1 January. -/
  delivered : Nat
  /-- The Ministry found that the conditions of the BiH law are not met. -/
  objection : Bool

/-- The day given as the day the ruling enters into force. -/
abbrev Day := Nat

def fbihSrc (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 34/16"
  article := article

def stateSrc (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o državljanstvu Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
  article := article

/-- FBiH law čl. 36 st. 1: 'Rješenja o sticanju državljanstva Federacije prema čl. 8., 9., 10., 11., 12. i 13., odnosno
rješenja o prestanku državljanstva Federacije prema čl. 20. i 21. ovog zakona moraju se dostaviti Ministarstvu civilnih
poslova … Ta rješenja stupaju na snagu 60 dana nakon što se dostave Ministarstvu civilnih poslova.' Exception, st. 2: where
the Ministry finds the ruling contrary to the BiH law, 'predmet se vraća … na ponovno razmatranje'. -/
def sixtyDays : Norm Ruling Day where
  source := fbihSrc "čl. 36 st. 1"
  scope r := r.ground.goesToMinistry ∧ r.granted = true
  exceptions := [{ source := fbihSrc "čl. 36 st. 2", holds := fun r => r.objection = true }]
  deontic := .duty fun r c => c = r.delivered + 60

/-- BiH law čl. 32 st. 2: 'Odluka kompetentne vlasti entiteta stupa na snagu dva mjeseca nakon slanja Ministarstvu, ukoliko
Ministarstvo ne odredi da nisu ispunjeni uslovi iz čl. 9., 10., 11., 12., 13., 14., 21. i 22.' It speaks of the decisions of
st. 1. The clause 'ukoliko … ne odredi' is the exception. -/
def twoMonths : Norm Ruling Day where
  source := stateSrc "čl. 32 st. 2"
  scope r := r.ground.goesToMinistry
  exceptions := [{ source := stateSrc "čl. 32 st. 2", holds := fun r => r.objection = true }]
  deontic := .duty fun r c => c = twoMonthsAfter r.sentMonth r.sentDay

/-- A naturalisation sent on 1 July and delivered the same day, without objection. -/
def witness : Ruling where
  ground := .naturalisation
  granted := true
  sentMonth := 7
  sentDay := 1
  delivered := dayNo 7 1
  objection := false

/-- The Ministry of Civil Affairs gets a ruling on naturalisation on the day it is sent, 1 July, and does not object. By the
FBiH law it is in force on 30 August (60 days), by the BiH law on 1 September (two months). Both articles name rulings on
naturalisation, and the day written on the ruling can be only one. -/
theorem conflict : GenuineConflict sixtyDays twoMonths := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · refine ⟨⟨trivial, rfl⟩, ?_⟩
    intro e he
    simp [sixtyDays] at he
    subst he
    simp [witness]
  · refine ⟨trivial, ?_⟩
    intro e he
    simp [twoMonths] at he
    subst he
    simp [witness]
  · rintro c ⟨h₁, h₂⟩
    have h₁' : c = 242 := h₁
    have h₂' : c = 244 := h₂
    exact absurd (h₁'.symm.trans h₂') (by decide)

/-- Control: two days in the post make the two dates of the witness meet, so the clash depends on the calendar and the way of
delivery; it is not there for every ruling. -/
theorem dates_can_meet : dayNo 7 3 + 60 = twoMonthsAfter 7 1 := by decide

end BihLaw.Findings.Bih2323CrossCheck
