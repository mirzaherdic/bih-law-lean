import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0500: stock held at first registration: a proportional deduction on all goods in stock the day before (Zakon o PDV čl. 37 st. 1) vs only on goods supplied or imported no more than one year before registration (Pravilnik o primjeni Zakona o PDV čl. 77 st. 4 tač. b)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025 in `corpus/`). Pravilnik o primjeni Zakona o porezu
na dodatu vrijednost (Službeni glasnik BiH 93/05 with thirteen amending rulebooks to 45/26 applied in `corpus/`).
Formalized in MH-591.

Delegation, read first. Law čl. 37 st. 2: 'Proporcionalni odbitak ulaznog poreza određuje UIO na osnovu računovodstvenih
podataka koje obveznik dostavi i podataka o zalihama robe drugih poreskih obveznika koji obavljaju sličnu djelatnost.'
St. 3: 'Obveznik iz stava 1. ovog člana može odbiti ulazni porez srazmjerno prometu dobara i usluga koje izvrši, ali
nema pravo na povrat PDV-a po tom osnovu.' Čl. 70 st. 2: 'UIO donosi propise za provođenje ovog zakona …'. St. 2 is read
as letting the UIO determine the **amount** of the proportional deduction from the accounting data and comparable
stocks, not as letting it take goods the stock holds out of the right st. 1 grants: st. 2 names the data the amount is
computed from, and nothing in it concerns the age of the goods. The law itself sets the one limit by date: čl. 81
('Član 37. ovog zakona ne primjenjuje se na dobra na zalihama, koja su nabavljena prije 1.1.2006. godine.'), encoded as
an exception. Neither st. 2 nor čl. 70 is a clause st. 1 yields to (`yields` unset). The other reading (st. 2 lets the
UIO set the deductible amount at zero for older stock) is stated in `explanation`; on it the rulebook would determine
the amount rather than exclude goods, which is not what its words do ('PDV se može odbiti … pod uslovom').

Dates. Law čl. 37 and čl. 81 are the text of 9/05 as amended by 35/05 čl. 3, which moved čl. 81's date to 1.1.2006 (the
amending laws 35/05, 100/08, 33/17, 46/23, 80/23 and 20/25 were read in MH-591 in the Authority's copies: none other
touches čl. 37 or 81). Rulebook čl. 77 is the text of 6/07 čl. 11 (which replaced the whole article), untouched since.
Both govern in 2026, the year of the witness.

The norms.
* Law čl. 37 st. 1: 'Svako lice koje se registrira kao PDV obveznik ima pravo na proporcionalni odbitak ulaznog poreza
  na dobra koja ima na zalihama na dan prije nego što se prvi put registrira kao PDV obveznik.' Input tax is the VAT
  charged to the person on a supply or paid on import (čl. 32 st. 1).
* Rulebook čl. 77 st. 4: 'PDV se može odbiti u skladu sa stavom (1) ovog člana pod uslovom da su dobra na zalihi:
  (a) bila isporučena od strane registriranog PDV obveznika licu koje postaje registrirani PDV obveznik ili uvezena od
  strane lica koje postaje registrirani PDV obveznik, (b) bila isporučena ili uvezena, ali ne više od 1 (jedne) godine
  prije nego što je lice postalo registrirani PDV obveznik.' Read *a contrario* ('pod uslovom'): goods supplied more
  than one year before registration give no deduction.

Modelling choices.
* Situation: a person registering for VAT for the first time; goods it holds in stock on the day before registration,
  supplied to it by a registered taxpayer with VAT charged (so input tax, and the rulebook's condition (a) met); the
  date of the supply and of registration as `YYYYMMDD` keys (compared as dates: `Date.lt_iff_lex`); whether the goods
  were acquired before 1.1.2006. 'Ne više od 1 (jedne) godine prije' is read as on or after the same calendar day one
  year before registration (`key - 10000`; 29 February aside, which the witness avoids). Conduct: whether the person
  deducts the input tax on those goods (proportionally, as st. 3 and rulebook st. 2 allow).
* The law is a permission (a right to deduct); the rulebook's a contrario reading is a prohibition (a duty not to
  deduct). The kind is `permission_conflict`.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0500

open BihLaw

/-- Goods in stock of a person registering for VAT. Dates as `YYYYMMDD`. -/
structure Stock where
  /-- The person registers as a VAT taxpayer for the first time (law čl. 37 st. 1). -/
  firstRegistration : Bool
  /-- It holds the goods in stock on the day before registration (law čl. 37 st. 1). -/
  heldDayBefore : Bool
  /-- The goods were supplied by a registered VAT taxpayer, VAT charged (law čl. 32 st. 1; rulebook čl. 77 st. 4 (a)). -/
  vatChargedByRegisteredSupplier : Bool
  /-- The day the goods were supplied, `YYYYMMDD`. -/
  supplied : Nat
  /-- The day of registration, `YYYYMMDD`. -/
  registered : Nat
  /-- The goods were acquired before 1.1.2006 (law čl. 81). -/
  acquiredBefore2006 : Bool
  deriving Repr

/-- What the person does. -/
structure Conduct where
  /-- It deducts the input tax on the goods. -/
  deducts : Bool
  deriving DecidableEq, Repr

/-- Rulebook čl. 77 st. 4 (b): "ne više od 1 (jedne) godine prije nego što je lice postalo registrirani PDV obveznik". -/
def withinOneYear (s : Stock) : Prop := s.registered - 10000 ≤ s.supplied

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 81: "Član 37. ovog zakona ne primjenjuje se na dobra na zalihama, koja su nabavljena prije 1.1.2006.
godine." -/
def before2006 : Exception Stock :=
  { source := lawSrc "čl. 81", holds := fun s => s.acquiredBefore2006 = true }

/-- Law čl. 37 st. 1: "Svako lice koje se registrira kao PDV obveznik ima pravo na proporcionalni odbitak ulaznog
poreza na dobra koja ima na zalihama na dan prije nego što se prvi put registrira kao PDV obveznik."

Conditions encoded: first registration, goods in stock the day before, input tax on them (VAT charged by a registered
supplier). Exception: čl. 81. Allowed: the deduction. -/
def lawDeduction : Norm Stock Conduct :=
  { source := lawSrc "čl. 37 st. 1"
    scope := fun s => s.firstRegistration = true ∧ s.heldDayBefore = true ∧ s.vatChargedByRegisteredSupplier = true
    exceptions := [before2006]
    deontic := .permission fun _ k => k.deducts = true }

/-- Rulebook čl. 77 st. 4 (a contrario): "PDV se može odbiti u skladu sa stavom (1) ovog člana pod uslovom da su dobra
na zalihi: … (b) bila isporučena ili uvezena, ali ne više od 1 (jedne) godine prije nego što je lice postalo registrirani
PDV obveznik."

Conditions encoded: first registration, goods in stock the day before, supplied more than one year before
registration. Compliant: no deduction. -/
def rulebookLimit : Norm Stock Conduct :=
  { source := rulebookSrc "čl. 77 st. 4"
    scope := fun s => s.firstRegistration = true ∧ s.heldDayBefore = true ∧ ¬ withinOneYear s
    deontic := .duty fun _ k => k.deducts = false }

/-- Witness: goods bought on 15 June 2024 with VAT invoiced, registration on 1 March 2026. -/
def witness : Stock :=
  { firstRegistration := true, heldDayBefore := true, vatChargedByRegisteredSupplier := true,
    supplied := 20240615, registered := 20260301, acquiredBefore2006 := false }

theorem collide_of (s : Stock) (hr : s.firstRegistration = true) (hh : s.heldDayBefore = true)
    (hv : s.vatChargedByRegisteredSupplier = true) (ha : s.acquiredBefore2006 = false) (hy : ¬ withinOneYear s) :
    Collide rulebookLimit lawDeduction s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hh, hy⟩,
    ⟨⟨hr, hh, hv⟩, by
      intro e he
      simp only [lawDeduction, List.mem_singleton] at he
      subst he
      simp [before2006, ha]⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem collide : Collide rulebookLimit lawDeduction witness :=
  collide_of witness rfl rfl rfl rfl (by simp [withinOneYear, witness])

/-- The witness in words: a trader registers for VAT for the first time on 1 March 2026.
On 28 February 2026 it holds goods it bought on 15 June 2024 from a registered supplier that charged VAT on the
invoice; it sells them after registering. Law čl. 37 st. 1 gives it a proportional deduction of the input tax on all
goods in stock the day before registration (čl. 81 removes only goods acquired before 1.1.2006). Rulebook čl. 77 st. 4
(b) allows the deduction only for goods supplied no more than one year before registration, so these goods give none.
The rulebook forbids what the law allows. It is a bylaw of the law and neither yields, so no reconciling rule decides
(*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookLimit lawDeduction :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: goods supplied within the year before registration are outside the rulebook's limit; nothing collides. -/
theorem no_collision_within_year (s : Stock) (h : withinOneYear s) : ¬ Collide rulebookLimit lawDeduction s :=
  fun ⟨⟨⟨_, _, hy⟩, _⟩, _, _⟩ => hy h

/-- Control: goods acquired before 1.1.2006 are outside law čl. 37 (čl. 81); nothing collides. -/
theorem no_collision_before_2006 (s : Stock) (h : s.acquiredBefore2006 = true) :
    ¬ Collide rulebookLimit lawDeduction s :=
  fun ⟨_, ⟨_, hall⟩, _⟩ => hall before2006 (List.mem_singleton.mpr rfl) h

end BihLaw.Findings.Bih0500
