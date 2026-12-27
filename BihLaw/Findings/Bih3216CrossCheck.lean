import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3216, cross-check (MH-2410)

Second formalization, written without reading `BihLaw.Findings.Bih3216` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2410 and the texts in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` ("the law") and
`corpus/state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost/` ("the rulebook").

**The texts.**

* Law čl. 53 st. 1: "Svaki obveznik koji nema uspostavljeno poslovanje u Bosni i Hercegovini ima pravo na povrat ulaznog poreza koji mu
  je obračunat na promet dobara i usluga izvršenih od strane obveznika iz Bosne i Hercegovine ili koji je obračunat na uvezenu robu u
  Bosnu i Hercegovinu, pod uslovima i na način propisan ovim zakonom."
* St. 2: the right exists if 1. the goods or services serve the business carried on abroad, and it would have the right to deduct were it carried on
  in BiH; 2. in the period it makes no supplies in BiH, except those of a) to c). St. 3: "Obveznici imaju pravo na povrat ulaznog poreza u
  određenom periodu na osnovu zahtjeva koji podnesu UIO." St. 4: "Propise kojima će se bliže regulirati uslovi i način povrata ulaznog poreza donosi UIO."
* Rulebook čl. 94 st. 3: a claim covers three months at least (less only in the last quarter) and a calendar year at most. St. 5: "Zahtjev za povrat PDV
  podnosi se samo za iznose PDV-a veće od 800 konvertibilnih maraka." St. 6: "Izuzetno od stava (5) ovog člana, ukoliko se zahtjev za
  povrat PDV podnosi za period od jedne kalendarske godine, iznos PDV-a za koji se traži povrat ne može biti manji od 100 konvertibilnih maraka."

**Reading.** A sum too small for a quarter can still be claimed for the year (st. 6), so st. 5 alone may only postpone a claim. A
business with less than 100 KM in the whole year has no claim it may file, and st. 4 of the same article ends the year on 30 June.
The law ties the right to conditions "propisan ovim zakonom", and it sets no lowest amount; "bliže regulirati" is not taken to
cover removing the right.
-/

namespace BihLaw.Findings.Bih3216CrossCheck

open BihLaw

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25"
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26"
    article }

/-- A foreign business and one calendar year. -/
structure Situation where
  /-- a taxable person (law čl. 12) without an established business in BiH (čl. 53 st. 1) -/
  taxablePerson : Bool
  establishedInBih : Bool
  /-- purchases or imports for its business abroad, with a right to deduct were it carried on in BiH (st. 2 tač. 1) -/
  deductiblePurpose : Bool
  /-- supplies in BiH other than those of st. 2 tač. 2 podtač. a to c -/
  otherSuppliesInBih : Bool
  /-- input tax charged in BiH in the calendar year, in fening -/
  yearVat : Nat
  /-- the rulebook's other requirements: representative, record number, original invoices, form, deadline (čl. 93, čl. 94 st. 1, 2 and 4) -/
  paperworkInOrder : Bool
  deriving DecidableEq, Repr

/-- Claiming a refund: for the whole calendar year or for a shorter period, and for how much (fening). -/
structure Conduct where
  wholeYear : Bool
  amount : Nat
  deriving DecidableEq, Repr

/-- Law čl. 53 st. 1 to 3: the refund, on a claim, of input tax actually charged. -/
def lawRefund : Norm Situation Conduct :=
  { source := zpdv "čl. 53 st. 1 i 2"
    scope := fun s => s.taxablePerson = true ∧ s.establishedInBih = false ∧ s.deductiblePurpose = true ∧
      s.otherSuppliesInBih = false ∧ 0 < s.yearVat
    deontic := .permission fun s c => 0 < c.amount ∧ c.amount ≤ s.yearVat }

/-- Rulebook čl. 94 st. 5 and 6: more than 800 KM, or at least 100 KM for a calendar year. -/
def rulebookThreshold : Norm Situation Conduct :=
  { source := pravilnik "čl. 94 st. 5 i 6"
    scope := fun s => s.taxablePerson = true ∧ s.establishedInBih = false
    deontic := .duty fun _ c => 80000 < c.amount ∨ (c.wholeYear = true ∧ 10000 ≤ c.amount) }

/-- Below 100 KM in the year, no claim the law allows may be filed, for any period. -/
theorem every_claim_barred (s : Situation) (hv : s.yearVat < 10000) (c : Conduct) (hc : c.amount ≤ s.yearVat) :
    ¬ (80000 < c.amount ∨ (c.wholeYear = true ∧ 10000 ≤ c.amount)) := by
  omega

theorem collide_below_100 (s : Situation) (h : lawRefund.applies s) (hv : s.yearVat < 10000) :
    Collide lawRefund rulebookThreshold s :=
  ⟨h, Norm.applies_of_no_exceptions rfl ⟨h.1.1, h.1.2.1⟩, ⟨true, s.yearVat⟩, ⟨h.1.2.2.2.2, Nat.le_refl _⟩,
    every_claim_barred s hv _ (Nat.le_refl _)⟩

/-- A Slovenian company registered for VAT there sent an employee to a fair in Sarajevo; the hotel and stand invoices carry 90 KM
of VAT, its only one that year. It has a representative and the original invoices. -/
def witness : Situation :=
  { taxablePerson := true, establishedInBih := false, deductiblePurpose := true, otherSuppliesInBih := false
    yearVat := 9000, paperworkInOrder := true }

theorem witness_law : lawRefund.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩

theorem unsettled : ¬ Settled lawRefund rulebookThreshold ∧ ¬ Settled rulebookThreshold lawRefund :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3216.** The law gives the witness the refund of its 90 KM on a claim; the rulebook lets it file none. A bylaw does not displace
its law. -/
theorem conflict : GenuineConflict lawRefund rulebookThreshold :=
  ⟨witness, collide_below_100 witness witness_law (by decide), unsettled⟩

/-- Control: čl. 53 st. 4 read as making the right of st. 1 give way to whatever the Authority prescribes. -/
def ifLawYields : Norm Situation Conduct :=
  { lawRefund with yields := fun src => src.rank = .bylaw }

theorem settled_if_law_yields : Settled rulebookThreshold ifLawYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.law = Rank.bylaw)
  | posterior => cases (h.2.1 : Rank.law = Rank.bylaw)
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3216CrossCheck
