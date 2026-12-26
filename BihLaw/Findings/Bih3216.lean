import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3216: VAT refund to a foreign business for a year in which it paid less than 100 KM of VAT in BiH: due (Zakon o PDV čl. 53 st. 1 and 2) vs no claim (Pravilnik o primjeni Zakona o PDV čl. 94 st. 5 and 6)

Zakon o porezu na dodatu vrijednost (BiH; Službeni glasnik BiH 9/05 to 20/25; the Parliamentary Assembly's unofficial
consolidated text) and the Governing Board of the Indirect Taxation Authority's Pravilnik o primjeni Zakona o porezu na
dodatu vrijednost (93/05 to 45/26; 93/05 with the thirteen amending rulebooks applied in `corpus/`). Formalized in MH-2214.

Modelling choices.
* Situation: a foreign taxable person's claim for a refund, with its period and amount. Conduct: the refund is granted or
  not.
* Law čl. 53 st. 1 and 2 are read as a permission: granting the refund is lawful wherever their conditions hold. The words
  'pod uslovima i na način propisan ovim zakonom' point to the conditions of the law itself, which names no least amount.
* Rulebook čl. 94 st. 5 ('samo za iznose PDV-a veće od 800') and its exception st. 6 for a calendar year ('ne može biti
  manji od 100') are read as one duty not to grant a claim below the amounts. The rulebook's other conditions (čl. 93) are
  taken as met in the witness and are not part of the clash.
* The law's st. 4 has the UIO regulate 'bliže … uslovi i način povrata': read as working out the law's conditions and the
  procedure, not as leave to add a least amount. If 'uslovi' covered one, nothing would collide.
-/

namespace BihLaw.Findings.Bih3216

open BihLaw

/-- A claim for the refund of input VAT by a foreign business. -/
structure Claim where
  /-- It independently carries on an economic activity: a taxable person (law čl. 12 st. 1). -/
  taxablePerson : Bool
  /-- It has established business in BiH (law čl. 53 st. 1, negated there). -/
  establishedInBiH : Bool
  /-- The goods or services were bought for its business abroad, which would carry a right to deduct in BiH (law čl. 53
  st. 2 tač. 1). -/
  deductibleBusinessAbroad : Bool
  /-- In the period it makes supplies deemed made in BiH other than those of law čl. 53 st. 2 tač. 2 a to c. -/
  suppliesInBiH : Bool
  /-- It files a claim with the UIO (law čl. 53 st. 3; rulebook čl. 94 st. 1). -/
  filed : Bool
  /-- The claim covers a whole calendar year (rulebook čl. 94 st. 6); otherwise a shorter period (st. 3). -/
  calendarYear : Bool
  /-- The input VAT charged and claimed, in fening. -/
  vat : Nat
  deriving Repr

/-- Whether the refund is granted. -/
structure Decision where
  granted : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The law's conditions (čl. 12 st. 1, čl. 53 st. 1 to 3), with some VAT charged. -/
def lawConditions (c : Claim) : Prop :=
  c.taxablePerson = true ∧ c.establishedInBiH = false ∧ c.deductibleBusinessAbroad = true ∧ c.suppliesInBiH = false ∧
    c.filed = true ∧ 0 < c.vat

/-- The amounts of rulebook čl. 94: at least 100 KM for a calendar year (st. 6), otherwise more than 800 KM (st. 5). -/
def amountAdmitted (c : Claim) : Prop :=
  (c.calendarYear = true ∧ 10000 ≤ c.vat) ∨ (c.calendarYear = false ∧ 80000 < c.vat)

/-- Law čl. 53 st. 1: "Svaki obveznik koji nema uspostavljeno poslovanje u Bosni i Hercegovini ima pravo na povrat ulaznog
poreza koji mu je obračunat na promet dobara i usluga … pod uslovima i na način propisan ovim zakonom."; st. 2: "Obveznik
iz stava 1. ovog člana ima pravo na povrat ulaznog poreza ako: 1. … 2. …"; st. 3: "na osnovu zahtjeva koji podnesu UIO".

Conditions encoded: `lawConditions`. Allowed: the refund is granted. -/
def lawRefund : Norm Claim Decision :=
  { source := lawSrc "čl. 53 st. 1-2"
    scope := lawConditions
    deontic := .permission fun _ d => d.granted = true }

/-- Rulebook čl. 94 st. 5: "Zahtjev za povrat PDV podnosi se samo za iznose PDV-a veće od 800 konvertibilnih maraka.";
st. 6: "Izuzetno od stava (5) ovog člana, ukoliko se zahtjev za povrat PDV podnosi za period od jedne kalendarske godine,
iznos PDV-a za koji se traži povrat ne može biti manji od 100 konvertibilnih maraka."

Conditions encoded: a claim under law čl. 53 by a taxable person not established in BiH, for an amount that st. 5 with
st. 6 does not admit. Compliant: the refund is not granted. -/
def rulebookMinimum : Norm Claim Decision :=
  { source := rulebookSrc "čl. 94 st. 5-6"
    scope := fun c => c.taxablePerson = true ∧ c.establishedInBiH = false ∧ c.filed = true ∧ ¬ amountAdmitted c
    deontic := .duty fun _ d => d.granted = false }

/-- Witness: 90 KM of VAT in a calendar year. -/
def witness : Claim :=
  { taxablePerson := true, establishedInBiH := false, deductibleBusinessAbroad := true, suppliesInBiH := false,
    filed := true, calendarYear := true, vat := 9000 }

/-- An amount below 100 KM is admitted for no period, neither a year nor a shorter one. -/
theorem below_100_never_admitted (c : Claim) (h : c.vat < 10000) : ¬ amountAdmitted c := by
  intro ha
  cases ha with
  | inl ha => exact Nat.not_lt.mpr ha.2 h
  | inr ha => exact absurd (Nat.lt_trans ha.2 h) (by decide)

/-- Every claim that meets the law's conditions for less than 100 KM collides, whatever its period. -/
theorem collide_below_100 (c : Claim) (hl : lawConditions c) (h : c.vat < 10000) :
    Collide rulebookMinimum lawRefund c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hl.1, hl.2.1, hl.2.2.2.2.1, below_100_never_admitted c h⟩,
    Norm.applies_of_no_exceptions rfl hl, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem collide : Collide rulebookMinimum lawRefund witness :=
  collide_below_100 witness ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩ (by decide)

/-- The witness in words: a Slovenian company with no business in BiH, whose trade at home would carry a right to deduct
here, pays 90 KM of VAT on services bought in Sarajevo in 2026, nothing else that year, makes no supplies in BiH and files
its claim for the whole year. Law čl. 53 st. 1 and 2 give 'every' such business the refund. Rulebook čl. 94 st. 6 admits
no claim below 100 KM for a year, and st. 5 none up to 800 KM for a shorter period. The rulebook is a bylaw of the law and
neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookMinimum lawRefund :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a claim for an admitted amount meets no refusal here. -/
theorem no_collision_if_admitted (c : Claim) (h : amountAdmitted c) : ¬ Collide rulebookMinimum lawRefund c :=
  fun hc => hc.1.1.2.2.2 h

/-- Control: exactly 100 KM for a calendar year is admitted. -/
theorem admitted_at_100 : amountAdmitted { witness with vat := 10000 } := Or.inl ⟨rfl, by decide⟩

end BihLaw.Findings.Bih3216
