import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0487, cross-check (MH-566)

Second formalization, written without reading `BihLaw.Findings.Bih0487` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-566 and the texts in
`corpus/fbih/zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine/` (33/02 with the eight amending acts applied
by the project, edits in `scripts/corpus/amendments/fbih-zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine.json`;
not an official consolidation) and `corpus/fbih/pravilnik-o-procedurama-prinudne-naplate-poreznih-obaveza/`
(the Tax Administration's unofficial consolidation to 27/25, corrected by the project).

**The texts.**

* Zakon o Poreznoj upravi FBiH čl. 43 st. 5 (its paragraphs are not numbered; the fifth): "Postupci prinudne
  naplate se mogu primjenjivati bilo kojim redoslijedom, … Imovina fizičkih lica koja se izuzima od postupaka
  prinudne naplate je: … - plaće u iznosu do 300,00 KM mjesečno, …". 40/10 čl. 19 replaced "250,00 KM" by
  "300,00 KM" (edit list). St. 2: enforced collection applies only to a tax obligation for which a payment order
  was served (čl. 41) and which was not paid on time; st. 3: the head of the tax office issues a decision opening
  it. No provision of the law carves wages out of the exemption.
* Pravilnik o procedurama prinudne naplate poreznih obaveza čl. 30 st. 1: "Imovina fizičkih lica koja ne podliježe
  pljenidbi je: … 4) plate ili naknade i druga lična primanja u iznosu do 250 KM mjesečno". čl. 37 st. 1:
  "Zapljena plaća, naknada, nadnica i penzija vrši se iz neto primanja sa slijedećim ograničenjima: 1) Zapljena se ne
  nalaže prema članu 43. stav 5. Zakona ako primanja ne prelaze mjesečni iznos od 250 KM; 2) Ako su mjesečna
  primanja od 250 KM do 500 KM, plijeni se 50% od iznosa primanja većih od 250 KM, …". The Pravilnik is the Federal
  Minister of Finance's bylaw under the law (čl. 43 st. 1: "Procedure i uvjeti za njihovu primjenu propisat će se
  podzakonskim aktima"); čl. 2 says enforced collection is carried out "na način i pod uslovima propisanim Zakonom
  …, ovim Pravilnikom": no clause gives either text priority.

**Readings.**

* *"plaće u iznosu do 300,00 KM mjesečno"* is read as a protected amount: the first 300 KM of each month's wage
  may not be taken (`lawProtected`). The other reading, that a monthly wage of at most 300 KM is exempt as a whole
  (`lawWhole`), gives the same answer on the witness, whose wage is below 300 KM: nothing of it may be seized
  (`conflict_whole`).
* Both texts are read on one amount: the monthly wage the debtor is paid (the Pravilnik says "iz neto primanja";
  the law says only "plaće", and is read on the same amount).
* *čl. 37 st. 1 tač. 2* is read as a permission (the claim's kind): the Tax Administration may seize half of the
  part above 250 KM. Read as a duty ("plijeni se") the clash is the same.
* The conditions both texts share are put in both norms alike: a natural person, a tax debt with a served,
  unpaid payment order, enforced collection opened, the seizure of the wage.

**The witness.** A natural person with an unpaid tax debt under enforced collection, whose monthly wage is
280 KM. The Pravilnik lets the Tax Administration seize 15 KM (half of 30 KM); the law exempts the whole wage.
On the protected-amount reading every monthly wage from 250,02 KM to 349,98 KM collides the same way (half of
the part above 250 KM, rounded down to the fening, eats into the protected 300 KM); the witness is one of them.
-/

namespace BihLaw.Findings.Bih0487CrossCheck

open BihLaw

/-- A natural person's wage in an enforced collection of a tax debt. Amounts in fening. -/
structure Situation where
  /-- "fizičko lice" -/
  naturalPerson : Bool
  /-- a payment order was served for the tax obligation and it was not paid on time (čl. 43 st. 2) -/
  orderServedUnpaid : Bool
  /-- the decision opening enforced collection was issued and served (čl. 43 st. 3) -/
  enforcementOpened : Bool
  /-- the property is the person's monthly wage ("plaće", "plata") -/
  wage : Bool
  /-- the monthly wage paid, in fening -/
  monthlyWage : Nat

/-- What the Tax Administration takes from the month's wage, in fening. -/
structure Conduct where
  seized : Nat

def zpu (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o procedurama prinudne naplate poreznih obaveza",
    gazette := "Službene novine Federacije BiH 50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25",
    article }

/-- The conditions both texts share. -/
def Base (s : Situation) : Prop :=
  s.naturalPerson = true ∧ s.orderServedUnpaid = true ∧ s.enforcementOpened = true ∧ s.wage = true

instance (s : Situation) : Decidable (Base s) := by unfold Base; infer_instance

/-- 300,00 KM in fening. -/
def lawFloor : Nat := 30000

/-- 250 KM in fening. -/
def bylawFloor : Nat := 25000

/-- 500 KM in fening. -/
def bylawBandTop : Nat := 50000

/-- čl. 43 st. 5, alineja 4 (protected-amount reading): "Imovina fizičkih lica koja se izuzima od postupaka
prinudne naplate je: … - plaće u iznosu do 300,00 KM mjesečno". What is seized leaves at least 300 KM of the
month's wage, or all of it where it is lower. -/
def lawProtected : Duty Situation Conduct :=
  { source := zpu "čl. 43 st. 5 alineja 4"
    applies := Base
    compliant := fun s c => c.seized + min s.monthlyWage lawFloor ≤ s.monthlyWage }

/-- The same alineja read as exempting a monthly wage of at most 300 KM as a whole. -/
def lawWhole : Duty Situation Conduct :=
  { source := zpu "čl. 43 st. 5 alineja 4"
    applies := Base
    compliant := fun s c => s.monthlyWage ≤ lawFloor → c.seized = 0 }

/-- Pravilnik čl. 37 st. 1 tač. 2: "Ako su mjesečna primanja od 250 KM do 500 KM, plijeni se 50% od iznosa
primanja većih od 250 KM". Conditions: the shared ones and a monthly wage above 250 KM (tač. 1: no seizure "ako
primanja ne prelaze mjesečni iznos od 250 KM") and at most 500 KM. Allows seizing half of the part above
250 KM, rounded down to the fening. -/
def bylawHalf : Permission Situation Conduct :=
  { source := pravilnik "čl. 37 st. 1 tač. 2"
    applies := fun s => Base s ∧ bylawFloor < s.monthlyWage ∧ s.monthlyWage ≤ bylawBandTop
    allows := fun s c => c.seized = (s.monthlyWage - bylawFloor) / 2 }

def a : Norm Situation Conduct := bylawHalf.toNorm
def b : Norm Situation Conduct := lawProtected.toNorm
def bWhole : Norm Situation Conduct := lawWhole.toNorm

/-- A natural person in enforced collection, monthly wage 280 KM. -/
def witness : Situation :=
  { naturalPerson := true, orderServedUnpaid := true, enforcementOpened := true, wage := true,
    monthlyWage := 28000 }

/-- 15 KM, half of the 30 KM above 250 KM. -/
def seizeHalf : Conduct := ⟨1500⟩

theorem collision : PermissionConflict bylawHalf lawProtected :=
  ⟨witness, seizeHalf, ⟨⟨rfl, rfl, rfl, rfl⟩, by decide, by decide⟩, ⟨rfl, rfl, rfl, rfl⟩, rfl,
    by show ¬ (1500 + min 28000 30000 ≤ 28000); decide⟩

theorem collision_whole : PermissionConflict bylawHalf lawWhole :=
  ⟨witness, seizeHalf, ⟨⟨rfl, rfl, rfl, rfl⟩, by decide, by decide⟩, ⟨rfl, rfl, rfl, rfl⟩, rfl,
    fun h => absurd (h (show 28000 ≤ 30000 by decide)) (by show ¬ ((1500 : Nat) = 0); decide)⟩

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- A bylaw against its law, neither yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

/-- The same on the whole-wage reading. -/
theorem conflict_whole : GenuineConflict a bWhole := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision_whole
  exact ⟨s, hc, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0487CrossCheck
