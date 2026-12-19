import BihLaw.Defects

/-!
# BIH-0612: income tax of a person domiciled outside the Federation whose income is paid from abroad: the payment order takes "šifra općine isplatioca" (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u FBiH tač. 3.3.10, second sentence), and a payer abroad has no code

The Federal Ministry of Finance's Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji
Bosne i Hercegovine (Službene novine Federacije BiH 54/20 … 84/26, the Tax Administration's unofficial consolidation
to 84/26 in `corpus/`, MH-688, MH-691; tač. 1, 3.3 and 12.2 are word for word 54/20, and no amending act names them,
`meta.json`), read with the Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13)
and the Pravilnik o primjeni Zakona o porezu na dohodak (48/21 … 62/26). The rulebook's entries are its points:
`čl. 3.3 st. 10` is tačka 3.3.10. Formalized in MH-694.

**The duty.** Tač. 3.3.10: "Prihodi iz tačke 3.3.2. ovog pravilnika uplaćuju se u korist računa javnih prihoda
kantonalnog budžeta, a u platni nalog se unosi šifra općine prema prebivalištu/boravištu fizičkog lica. Izuzetno, kod
uplate poreza na dohodak fizičkih lica koji imaju prebivalište izvan teritorije Federacije u platni nalog se unosi
šifra općine isplatioca." The revenues of tač. 3.3.2 are the kinds of income tax, among them "1. Porez na dohodak od
nesamostalne djelatnosti 716111" and "7. Porez na dohodak po konačnom obračunu 716117". The second sentence opens with
"Izuzetno" and covers every payment of income tax of a natural person domiciled outside the Federation: for them it
replaces the code of the first sentence by the code of the payer's municipality.

**What paying makes possible.** "Sastavni dio ovog pravilnika jesu šifre općina i organizacioni kodovi federalnih
budžetskih korisnika." (tač. 1.4); "Svi obveznici uplate javnih prihoda u Federaciji dužni su ispuniti nalog za
plaćanje u skladu sa odredbama ovog pravilnika." (tač. 10.1); field 6: "Podnosilac platnog naloga upisuje jedan od
brojeva računa javnih prihoda koji su sastavni dio ovog pravilnika", field 14: "Prilikom uplate pojedinih vrsta javnih
prihoda, lice upisuje šifre općina koje su sastavni dio ovog pravilnika." (tač. 10.2). A payment from abroad is no way
out: it "sadrži sve elemente za uplatu javnih prihoda, a koji su sadržani i na platnom nalogu u zemlji" (tač. 10.4.1),
among them "polje 14 (Općina), 3 cifre" (tač. 10.4.2), and "Banke ne mogu prihvatati uplate iz inostranstva ukoliko
nisu sva polja platnog naloga popunjena." (tač. 10.4.4). The codes (tač. 12.2, "Šifre općina") are 79, each listed
under one of the ten cantons ("UNSKO-SANSKI KANTON … KANTON 10"): every code names a municipality or city of the
Federation.

**The situation the law creates.** Zakon o porezu na dohodak čl. 2 st. 3: "Rezidentom Federacije, u smislu ovog
Zakona, smatra se fizičko lice koje: … 2) na teritoriji Federacije neprekidno ili sa prekidima boravi 183 ili više dana
u bilo kojem poreznom periodu"; čl. 2 st. 1: "Obveznik poreza na dohodak je … 1) rezident koji ostvaruje dohodak na
teritoriji Federacije i izvan teritorije Federacije"; čl. 27 st. 10: "Porezni obveznik koji dohodak od nesamostalne
djelatnosti ostvaruje neposredno iz inozemstva dužan je na taj dohodak sam obračunati akontaciju poreza od nesamostalne
djelatnosti na način iz st. od (1) do (6) ovog člana i uplatiti je u roku od pet dana od dana kada je primio dohodak."
The Pravilnik o primjeni Zakona o porezu na dohodak repeats it (čl. 28 st. 5: "Porezni obveznici koji ostvaruju dohodak
od nesamostalne djelatnosti iz inostranstva dužni su, shodno članu 27. stav (10) Zakona, obračunati i uplatiti
akontaciju …") and for a taxpayer without a domicile in the Federation points to the employer's seat (čl. 28 st. 4:
"Ukoliko porezni obveznik nema prebivalište u Federaciji, uplata akontacije poreza na dohodak od nesamostalne
djelatnosti vrši se prema sjedištu poslodavca."), which for an employer abroad is abroad too.

**Why no conduct complies.** For a taxpayer domiciled outside the Federation whose income is paid by an employer
seated abroad, the code the point asks for, that of the payer's municipality, names a place outside the Federation;
every code of tač. 12.2 names a municipality of the Federation, and field 14 takes no other.

**The reading.** `Reading.text`: the second sentence governs every payment of income tax of a person domiciled outside
the Federation, as it says. `Reading.residenceFallback`: it governs only where the payer has a municipality in the
Federation, the first sentence's "boravište" taking the other cases; the point is then meetable
(`residenceFallback_meetable`). The finding rests on the first reading: "Izuzetno" takes these persons out of the first
sentence, and nothing in the point brings them back.

Modelling choices.
* **A place** is a municipality of the Federation by its code of tač. 12.2 (`Place.fbih`) or a place outside the
  Federation (`Place.rsBd`, `Place.abroad`), as in BIH-0608.
* **The conduct** is a payment order: the canton whose budget's public revenue account it names (tač. 3.3.10, ten
  cantonal budgets, tač. 12.1) and the code in field 14. Account numbers are not modelled.
* **Complying**: the order uses an account and a code of the rulebook (fields 6 and 14, tač. 10.1), and its code is
  the payer's municipality's (tač. 3.3.10, second sentence).
-/

namespace BihLaw.Findings.Bih0612

open BihLaw

/-- The municipality codes of tač. 12.2, canton by canton: Unsko-sanski (8), Posavski (3), Tuzlanski (13),
Zeničko-dobojski (12), Bosansko-podrinjski (3), Srednjobosanski (12), Hercegovačko-neretvanski (9),
Zapadno-hercegovački (4), Kanton Sarajevo (9), Kanton 10 (6). -/
def codes : List Nat :=
  [3, 8, 11, 19, 48, 76, 97, 124,
   68, 66, 12,
   1, 35, 36, 44, 47, 56, 57, 85, 94, 106, 128, 138, 142,
   16, 43, 60, 67, 90, 96, 98, 102, 103, 105, 132, 25,
   33, 134, 136,
   17, 18, 26, 50, 30, 34, 42, 46, 51, 65, 91, 100,
   21, 23, 180, 41, 49, 107, 73, 207, 86,
   54, 37, 59, 70,
   38, 40, 77, 78, 79, 80, 108, 109, 93,
   55, 28, 52, 32, 13, 27]

theorem codes_length : codes.length = 79 := by decide

/-- A place: of a domicile, a residence, or a payer's seat. -/
inductive Place where
  /-- a municipality or city of the Federation, by its code of tač. 12.2 -/
  | fbih (code : Nat)
  /-- a place in the Republika Srpska or Brčko District -/
  | rsBd (id : Nat)
  /-- a place outside Bosnia and Herzegovina -/
  | abroad (id : Nat)
  deriving DecidableEq

/-- A municipality of the Federation: a code of tač. 12.2. -/
def Place.InFbih (p : Place) : Prop := ∃ c, p = .fbih c ∧ c ∈ codes

/-- A payment order of income tax: the canton whose budget's public revenue account it names and the code in field 14. -/
structure PaymentOrder where
  canton : Nat
  code : Nat

/-- What a payment order of income tax can be (tač. 10.1, 10.2 fields 6 and 14, 3.3.10): an account of a cantonal
budget of the rulebook and a code of tač. 12.2. -/
def PaymentOrder.Allowed (o : PaymentOrder) : Prop :=
  1 ≤ o.canton ∧ o.canton ≤ 10 ∧ o.code ∈ codes

/-- The order's code names the place `p` (every code names a municipality of the Federation). -/
def PaymentOrder.ByPlace (o : PaymentOrder) (p : Place) : Prop := Place.fbih o.code = p

/-- No payment order names a place outside the Federation. -/
theorem not_byPlace_of_not_fbih {p : Place} (hp : ∀ c, p ≠ .fbih c) (o : PaymentOrder) : ¬ o.ByPlace p :=
  fun h => hp o.code h.symm

/-- A place of the Federation can always be named: an order to canton 1's budget with its code. -/
theorem meetable_of_inFbih {p : Place} (h : p.InFbih) : ∃ o : PaymentOrder, o.Allowed ∧ o.ByPlace p := by
  obtain ⟨c, hc, hmem⟩ := h
  exact ⟨⟨1, c⟩, ⟨Nat.le_refl 1, (by decide : (1 : Nat) ≤ 10), hmem⟩, hc.symm⟩

/-- One payment of income tax by a natural person, with the facts tač. 3.3.10 and the Zakon o porezu na dohodak test. -/
structure Payment where
  /-- The payment is of a revenue of tač. 3.3.2 (income tax, 716111 … 716117). -/
  incomeTax : Bool
  /-- The taxpayer's prebivalište. -/
  domicile : Place
  /-- The seat of the payer of the income ("isplatilac"). -/
  payerSeat : Place
  /-- Days stayed on the territory of the Federation in the tax period (Zakon o porezu na dohodak čl. 2 st. 3 tač. 2). -/
  daysInFbih : Nat
  /-- The income is salary received directly from abroad, without a resident employer (čl. 27 st. 10, čl. 36 st. 3). -/
  directFromAbroad : Bool

/-- Which payments the second sentence of tač. 3.3.10 governs. -/
inductive Reading where
  /-- as written: every payment of income tax of a person domiciled outside the Federation -/
  | text
  /-- only where the payer has a municipality in the Federation; the first sentence's "boravište" takes the rest -/
  | residenceFallback
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26",
    article }

/-- Tač. 3.3.10, second sentence: "Izuzetno, kod uplate poreza na dohodak fizičkih lica koji imaju prebivalište izvan
teritorije Federacije u platni nalog se unosi šifra općine isplatioca."

Conditions encoded: a payment of income tax (a revenue of tač. 3.3.2) of a natural person whose prebivalište is not a
municipality of the Federation; on `Reading.residenceFallback` also a payer seated in the Federation. No exception is
written. Complying: an order the rulebook allows (fields 6 and 14) whose code names the payer's municipality. -/
def payerCodeAt (r : Reading) : Norm Payment PaymentOrder :=
  { source := src "čl. 3.3 st. 10",
    scope := fun s => s.incomeTax = true ∧ ¬ s.domicile.InFbih ∧
      (r = .residenceFallback → s.payerSeat.InFbih),
    deontic := .duty fun s o => o.Allowed ∧ o.ByPlace s.payerSeat }

/-- The point on the reading the finding rests on. -/
def payerCode : Norm Payment PaymentOrder := payerCodeAt .text

/-- Čl. 2 st. 3 of the Zakon o porezu na dohodak: a resident under tač. 1 or 2 (tač. 3 also needs a prebivalište in the
Federation, so it adds no case). -/
def resident (s : Payment) : Prop :=
  s.domicile.InFbih ∨ 183 ≤ s.daysInFbih

/-- The witness: a citizen of Bosnia and Herzegovina domiciled in Germany who stays 200 days of the tax period in the
Federation (a resident under čl. 2 st. 3 tač. 2, so a taxpayer under čl. 2 st. 1 tač. 1) and works there for an
employer seated in Germany, which pays the salary directly; under čl. 27 st. 10 the person computes and pays the
advance (716111) within five days. -/
def witness : Payment :=
  { incomeTax := true, domicile := .abroad 1, payerSeat := .abroad 2, daysInFbih := 200, directFromAbroad := true }

/-- The witness is a resident taxpayer receiving the salary directly from abroad, so the person owes and pays the tax
(čl. 2 st. 1 tač. 1, st. 3 tač. 2; čl. 27 st. 10). -/
theorem witness_pays : resident witness ∧ witness.directFromAbroad = true :=
  ⟨Or.inr (by decide), rfl⟩

/-- The witness's domicile is not a municipality of the Federation. -/
theorem witness_domicile : ¬ witness.domicile.InFbih := fun ⟨_, h, _⟩ => Place.noConfusion h

/-- The witness in words: the second sentence of tač. 3.3.10 governs the payment (income tax of a person domiciled
outside the Federation) and asks for the code of the payer's municipality; the payer is seated in Germany, and every
code of tač. 12.2 names a municipality of the Federation, so no order the rulebook allows carries it. -/
theorem defect : ImpossibleDuty payerCode := by
  refine (impossibleDuty_iff (n := payerCode) rfl).2
    ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, witness_domicile, fun h => nomatch h⟩, ?_⟩
  intro o ⟨_, hb⟩
  exact not_byPlace_of_not_fbih (fun c h => Place.noConfusion h) o hb

/-- Read as governing only payers seated in the Federation, the point can be met in every situation it governs. -/
theorem residenceFallback_meetable : ¬ ImpossibleDuty (payerCodeAt .residenceFallback) :=
  not_impossibleDuty_of_meetable (n := payerCodeAt .residenceFallback) rfl fun _ ⟨⟨_, _, hp⟩, _⟩ =>
    meetable_of_inFbih (hp rfl)

end BihLaw.Findings.Bih0612
