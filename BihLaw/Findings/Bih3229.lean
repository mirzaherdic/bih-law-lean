import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3229: hotel accommodation on a business trip: no deduction of input tax (Zakon o PDV čl. 32 st. 6 tač. 2) vs deduction, the ban covering only accommodation for business entertainment (Pravilnik o primjeni Zakona o PDV čl. 63 st. 9)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025 in `corpus/`). Pravilnik o primjeni Zakona o porezu
na dodatu vrijednost (Službeni glasnik BiH 93/05 with thirteen amending rulebooks to 45/26 applied in `corpus/`).
Formalized in MH-2213.

The reading the result rests on. Law čl. 32 st. 6 tač. 2 bars deduction on 'izdatke za poslovne zabave i smještaj'.
* Taken here: two kinds of expense, business entertainment and accommodation. 'Smještaj' stands beside 'poslovne zabave'
  as a second object of 'za', with no word that ties it to the first ('smještaj' is masculine singular, so 'poslovne' does
  not qualify it); hospitality has its own point (tač. 4, 'reprezentaciju'); and where the paragraph wants to spare
  business use it says so (tač. 1, 'osim ako … koristi isključivo za obavljanje svoje poslovne djelatnosti').
* Not taken: one kind, entertainment with the accommodation that goes with it. Then the rulebook only explains the law
  and nothing collides (`no_conflict_if_one_expense`). For it: the point joins the two in one number, and the Authority that
  applies the law reads it so in čl. 63 st. 9.

Delegation: law čl. 70 st. 2 lets the Authority issue rules to carry out the law; čl. 32 gives it no power to narrow a
ban. Rulebook čl. 63 st. 1 tač. c keeps the law's bans, but st. 9 says how far this one goes. No clause makes either
norm yield.
-/

namespace BihLaw.Findings.Bih3229

/-- What an expense is for. -/
inductive Purpose where
  /-- Business entertainment itself ('poslovne zabave'). -/
  | entertainment
  /-- Accommodation of people at a business entertainment. -/
  | accommodationForEntertainment
  /-- Any other accommodation, as of staff on a business trip. -/
  | otherAccommodation
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- One expense of a taxpayer. -/
structure Expense where
  purpose : Purpose
  /-- Used for supplies that are subject to VAT (law čl. 32 st. 2; rulebook čl. 63 st. 1 tač. d). -/
  forTaxedSupplies : Bool
  /-- Bought from another taxpayer, with an invoice that shows the VAT (law čl. 32 st. 7 tač. 1; rulebook čl. 63 st. 1 tač. a, b). -/
  invoiced : Bool
  /-- Barred by another point of law čl. 32 st. 6: vehicles, housing and leisure property, hospitality, pay in kind. -/
  otherBar : Bool
  deriving Repr

/-- The taxpayer's return. -/
structure Return where
  /-- It deducts the input tax on the expense. -/
  deducts : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 32 st. 6: "Obveznik ne može ostvariti pravo na odbitak ulaznog poreza na: … 2. izdatke za poslovne zabave i
smještaj;"

Conditions encoded: the expense is for business entertainment or for accommodation, of whatever kind (the reading of the
module's header). Compliant: the input tax is not deducted. -/
def accommodationBan : Norm Expense Return :=
  { source := lawSrc "čl. 32 st. 6 tač. 2"
    scope := fun e => e.purpose = .entertainment ∨ e.purpose = .accommodationForEntertainment ∨
      e.purpose = .otherAccommodation
    deontic := .duty fun _ r => r.deducts = false }

/-- Rulebook čl. 63 st. 9: "Smještaj u smislu člana 32. stav 6. tačka 2. Zakona, odnosi se samo na smještaj za poslovne
zabave." With st. 1: "Porezni obveznici koji obavljaju oporezive isporuke dobara i usluga imaju pravo na odbitak ulaznog
poreza ako su ispunjeni sljedeći uvjeti: …"

Conditions encoded: accommodation not for business entertainment; the conditions of st. 1: a) and b) an invoice with VAT
from another taxpayer, c) no other bar of law čl. 32, d) business purposes, for taxed supplies. Allowed: the deduction. -/
def otherAccommodationDeductible : Norm Expense Return :=
  { source := rulebookSrc "čl. 63 st. 9, st. 1"
    scope := fun e => e.purpose = .otherAccommodation ∧ e.forTaxedSupplies = true ∧ e.invoiced = true ∧
      e.otherBar = false
    deontic := .permission fun _ r => r.deducts = true }

/-- Witness: an engineer's hotel nights at a building site. -/
def witness : Expense :=
  { purpose := .otherAccommodation, forTaxedSupplies := true, invoiced := true, otherBar := false }

/-- Every expense the rulebook's rule covers collides. -/
theorem collide_of_covered (e : Expense) (h : otherAccommodationDeductible.scope e) :
    Collide accommodationBan otherAccommodationDeductible e :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr h.1)), Norm.applies_of_no_exceptions rfl h,
    ⟨true⟩, rfl, fun h => Bool.noConfusion (h : true = false)⟩

theorem collide : Collide accommodationBan otherAccommodationDeductible witness :=
  collide_of_covered witness ⟨rfl, rfl, rfl, rfl⟩

/-- The witness in words: a construction firm, all of whose supplies are taxed, sends an engineer for two nights to a
building site in another town. The hotel, a VAT taxpayer, invoices the firm 200,00 KM plus 34,00 KM of VAT. There is no
entertainment, no guest and no private use. Law čl. 32 st. 6 tač. 2: the expense is for accommodation, so the 34,00 KM may
not be deducted. Rulebook čl. 63 st. 9: accommodation there means only accommodation for business entertainment, so they
may. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the
law). -/
theorem conflict : GenuineConflict accommodationBan otherAccommodationDeductible :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The law's point on the reading not taken: entertainment and the accommodation that goes with it. -/
def entertainmentOnlyBan : Norm Expense Return :=
  { accommodationBan with
    scope := fun e => e.purpose = .entertainment ∨ e.purpose = .accommodationForEntertainment }

/-- Control: on that reading the rulebook only explains the law, and nothing collides. -/
theorem no_conflict_if_one_expense : ¬ GenuineConflict entertainmentOnlyBan otherAccommodationDeductible := by
  intro ⟨e, ⟨ha, hb, _⟩, _⟩
  have h : e.purpose = .otherAccommodation := hb.1.1
  rcases ha.1 with h1 | h1 <;> rw [h] at h1 <;> cases h1

/-- Control: accommodation at a business entertainment is barred by both. -/
theorem no_collision_for_entertainment (e : Expense) (h : e.purpose = .accommodationForEntertainment) :
    ¬ Collide accommodationBan otherAccommodationDeductible e := by
  intro ⟨_, hb, _⟩
  have h1 : e.purpose = .otherAccommodation := hb.1.1
  rw [h] at h1
  cases h1

end BihLaw.Findings.Bih3229
