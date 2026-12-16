import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0124: cash payments: forbidden only above 30 000 KM (AML law čl. 41 st. 1–2) vs fined when 'in the same or a higher amount' (AML law čl. 100 st. 4)

Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24, no
amendment). Formalized in MH-330.

The law: 'Pravno i fizičko lice koje nije obveznik iz člana 5. ovog zakona, a koje obavlja registriranu
djelatnost prodaje robe, nepokretnosti ili vršenja usluga u BiH ne smije od klijenta ili trećeg lica
primiti gotov novac za njihovo plaćanje ako prelazi iznos od 30.000 KM' (čl. 41 st. 1); 'Ograničenje
plaćanja gotovinom navedeno u stavu (1) ovog člana primjenjuje se i kada se plaćanje obavlja u nekoliko
povezanih transakcija gotovinom i njena ukupna vrijednost prelazi 30.000 KM' (st. 2); 'Lica iz stava (1)
ovog člana … primit će plaćanje navedeno u st. (1) i (2) ovog člana od kupaca na svoj transakcijski račun'
(st. 3). The penalty: 'Kaznom iz stava (1) ovog člana kaznit će se pravno lice navedeno u članu 41. ovog
zakona koje dopusti plaćanje gotovinom u istom ili većem iznosu iz člana 41. st. (1), (2) i (4) ovog
zakona' (čl. 100 st. 4; the fine of st. 1 is 5 000 to 20 000 KM).

Modelling choices.
* Situation: a seller of goods, real estate or services in BiH, paid in cash, one payment or several linked
  ones (`cashTotal`, KM). Loans (čl. 41 st. 4) and the traders in vessels, vehicles and aircraft (st. 7) are
  left out; they change nothing in the witness.
* Conduct: whether the seller receives (lets the client make) the payment in cash. 'primiti gotov novac za
  njihovo plaćanje' (čl. 41) and 'dopusti plaćanje gotovinom' (čl. 100) are read as the same act of the
  seller.
* Čl. 41 st. 1–2 as a permission: the article draws the line at an amount that 'prelazi' 30 000 KM; at or
  below it the law forbids nothing, and the duty to take the payment on the transaction account (st. 3)
  attaches only to the payments of st. 1 and 2. The choice of 'prelazi' is the law's own: where it means
  30 000 KM and more it says so ('u iznosu 30.000 KM ili više', čl. 12 st. 1 tač. b; 'iznosi ili prelazi',
  čl. 43 st. 1; '30.000 KM ili više', čl. 41 st. 5). Its conditions: a person (legal or natural) that is not
  an obliged entity of čl. 5, carrying on a registered activity of selling goods, real estate or services
  in BiH, and a payment (or linked payments) not over 30 000 KM.
* Čl. 100 st. 4 as a duty (a fine for the conduct is its prohibition): a legal person addressed by čl. 41
  (not an obliged entity, with such a registered activity), and a cash payment of 30 000 KM or more.
* Exceptions (added in the cross-check, MH-331): čl. 41 st. 5 (a real-estate sale contract of 30 000 KM
  or more is paid by bank transfer only, so 30 000 KM in cash is unlawful there under čl. 41 too) and st. 8
  (a cash restriction the Council of Ministers adds) take cases out of the permission. The witness is a
  service with neither.
* Priority: one act; the permission covers natural persons and smaller amounts, the penalty larger
  amounts, so the conditions cross; no clause on priority: `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0124

/-- A seller paid in cash. -/
structure Case where
  /-- The seller is an obliged entity of čl. 5. -/
  obligedEntity : Bool
  /-- The seller carries on a registered activity of selling goods, real estate or services in BiH. -/
  registeredSale : Bool
  /-- The seller is a legal person. -/
  legalPerson : Bool
  /-- The cash payment, or the total of linked cash payments, in KM. -/
  cashTotal : Nat
  /-- A contract for the sale of real estate with transactions of 30 000 KM or more (čl. 41 st. 5;
  added in the cross-check, MH-331). -/
  realEstateContract : Bool := false
  /-- The Council of Ministers has added a cash restriction covering this market, sector or activity
  (čl. 41 st. 8; added in the cross-check, MH-331). -/
  addedRestriction : Bool := false
  deriving Repr

/-- Conduct: the seller receives the payment in cash. -/
abbrev ReceivesCash := Bool

def zakonSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

/-- Čl. 41 st. 5: "Kada kupoprodajni ugovor o prometu nekretnina uključuje transakciju ili transakcije
odnosno sredstva u novčanoj vrednosti od 30.000 KM ili više …, osim ako nije drugačije regulirano drugim
zakonom, svaka transakcija mora biti izvršena putem bankovnog naloga za plaćanje ili bankovnog transfera."
Added in the cross-check (MH-331): there 30 000 KM in cash is not lawful under čl. 41 either. -/
def realEstateTransfer : Exception Case :=
  { source := zakonSource "čl. 41 st. 5", holds := fun s => s.realEstateContract = true }

/-- Čl. 41 st. 8: the Council of Ministers "može … uvesti dodatna ograničenja plaćanja gotovinom na
identificiranim tržištima, sektorima ili djelatnostima". Added in the cross-check (MH-331). -/
def addedLimit : Exception Case :=
  { source := zakonSource "čl. 41 st. 8", holds := fun s => s.addedRestriction = true }

/-- Čl. 41 st. 1: "Pravno i fizičko lice koje nije obveznik iz člana 5. ovog zakona, a koje obavlja
registriranu djelatnost prodaje robe, nepokretnosti ili vršenja usluga u BiH ne smije od klijenta ili
trećeg lica primiti gotov novac za njihovo plaćanje ako prelazi iznos od 30.000 KM."; st. 2: the same
"kada se plaćanje obavlja u nekoliko povezanih transakcija gotovinom i njena ukupna vrijednost prelazi
30.000 KM".

Conditions encoded: not an obliged entity, a registered activity of selling goods, real estate or services
in BiH, and a cash payment (or linked payments) not over 30 000 KM. Allows: receiving it in cash.
Exceptions: čl. 41 st. 5 and st. 8. -/
def cashUpToLimit : Norm Case ReceivesCash :=
  { source := zakonSource "čl. 41 st. 1–2"
    scope := fun s => s.obligedEntity = false ∧ s.registeredSale = true ∧ s.cashTotal ≤ 30000
    exceptions := [realEstateTransfer, addedLimit]
    deontic := .permission fun _ c => c = true }

/-- Čl. 100 st. 4: "Kaznom iz stava (1) ovog člana kaznit će se pravno lice navedeno u članu 41. ovog
zakona koje dopusti plaćanje gotovinom u istom ili većem iznosu iz člana 41. st. (1), (2) i (4) ovog
zakona."

Conditions encoded: a legal person addressed by čl. 41 (not an obliged entity, a registered activity of
selling goods, real estate or services in BiH), and a cash payment (or linked payments) of 30 000 KM or
more. Compliant: not receiving it in cash. -/
def finedFromLimit : Norm Case ReceivesCash :=
  { source := zakonSource "čl. 100 st. 4"
    scope := fun s => s.legalPerson = true ∧ s.obligedEntity = false ∧ s.registeredSale = true ∧
      30000 ≤ s.cashTotal
    deontic := .duty fun _ c => c = false }

/-- Witness: a car-repair company, not an obliged entity, is paid exactly 30 000 KM in cash for a
repair. -/
def witness : Case := { obligedEntity := false, registeredSale := true, legalPerson := true, cashTotal := 30000 }

theorem collide : Collide cashUpToLimit finedFromLimit witness :=
  ⟨⟨⟨rfl, rfl, by decide⟩, by
      intro e he
      simp only [cashUpToLimit, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl <;> simp [realEstateTransfer, addedLimit, witness]⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    ⟨true, rfl, by decide⟩⟩

/-- A natural person paid 30 000 KM falls under the permission and not the penalty. -/
def naturalPerson : Case := { obligedEntity := false, registeredSale := true, legalPerson := false, cashTotal := 30000 }

/-- A company paid 40 000 KM falls under the penalty and not the permission. -/
def aboveLimit : Case := { obligedEntity := false, registeredSale := true, legalPerson := true, cashTotal := 40000 }

/-- The witness in words: a car-repair company (a legal person with a registered activity of providing
services in BiH, not an obliged entity of čl. 5) accepts exactly 30 000 KM in cash for a repair. Čl. 41
st. 1–2 forbid receiving cash only where the payment 'prelazi' 30 000 KM, so the payment is lawful and
need not go through the transaction account (st. 3); čl. 100 st. 4 fines a legal person that allows cash
payment 'u istom ili većem iznosu', 5 000 to 20 000 KM. One act; the conditions cross (the permission
also covers natural persons and smaller sums, the penalty larger sums), and no clause on priority: the
conflict is genuine. -/
theorem conflict : GenuineConflict cashUpToLimit finedFromLimit :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := naturalPerson) ⟨rfl, rfl, by decide⟩ (fun h => nomatch h.1))
      (not_moreSpecific_of (t := aboveLimit) ⟨rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0124
