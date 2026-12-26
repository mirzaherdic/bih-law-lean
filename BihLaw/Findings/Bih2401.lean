import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2401: fine of the VAT rulebook for a taxable person who is a natural person: up to 10.000 KM (čl. 132 st. 1) vs at most 3.000 KM (Zakon o PDV čl. 70 st. 3)

Formalized in MH-1811. State law. "Pravilnik": Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (93/05 to 45/26); "ZPDV": Zakon o porezu na
dodatu vrijednost (9/05 to 20/25); "ZP": Zakon o prekršajima (41/07 to 65/20).

* Pravilnik čl. 132 st. 1: 'Poreski obveznik koji prekrši obavezu prema članu 128. stavovi 2 i 3, i članu 129. ovog pravilnika, podliježe novčanoj kazni u
  iznosu od 1.000,00 do 10.000,00 KM.' St. 2 fines the 'odgovorna osoba u pravnom subjektu' 500 to 5.000 KM.
* ZPDV čl. 12 st. 1: 'Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost.'
* ZPDV čl. 70 st. 3: 'UIO može propisima izdatim u skladu s ovim zakonom propisati da svako fizičko lice koje krši odredbe propisa podliježe novčanoj kazni
  do 3.000 KM, da odgovorno lice u pravnom licu podliježe novčanoj kazni do 5.000 KM i da svako pravno lice podliježe novčanoj kazni do 10.000 KM.'
* ZP čl. 19 st. 5: 'Za prekršaj, koji počini pojedinac obavljajući samostalnu poslovnu djelatnost, … drugim propisom [može se propisati] novčana kazna u
  najvećem iznosu od 6.000,00 KM.'

**A sole trader is a 'fizičko lice'** in ZPDV čl. 70 st. 3: it knows three offenders (natural person, responsible person in a legal person, legal person), and
'svako' leaves out no natural person. ZP čl. 19 has a fourth class for the individual in independent business, with 6.000 KM. The witness, a fine of
8.000 KM, is above both ceilings, so nothing turns on the choice (`conflict_zp`).

**The ceiling binds the fine.** Čl. 70 st. 3 gives the Authority a power within three limits. A fine that only the rulebook lays down cannot go above the
limit of the power it rests on, whoever imposes it.

**ZP čl. 19 st. 6** lets tax fines be a multiple or a percentage of the tax, or of the value of the goods, up to 200.000 KM. A range in KM is neither, and it
does not touch ZPDV čl. 70 st. 3.

**'Stavovi 2 i 3, i članu 129'** can list alternatives or ask for all the breaches. The witness commits them all: a debtor under the special scheme who also
buys from another debtor.

**Priority.** The rulebook is the lower act: *lex superior* names the law (`law_superior`), which does not settle (`unsettled_of_rank_ne`).

**The other reading.** Čl. 132 st. 1 could be read down to legal persons, since its amounts are the law's for them and st. 2 speaks of a 'pravni subjekat'.
Then nothing collides (`no_collision_legal`). Its words do not say so.
-/

namespace BihLaw.Findings.Bih2401

open BihLaw BihLaw.Patterns

/-- Who the taxable person is. -/
inductive Person where
  /-- A natural person who independently carries on an economic activity (ZPDV čl. 12 st. 1). -/
  | soleTrader
  | legalPerson
  deriving DecidableEq, Repr

/-- A taxable person before whoever fixes the fine under the rulebook. -/
structure Case where
  person : Person
  /-- Pravilnik čl. 128 st. 2: the debtor's steps to settle the debt. -/
  breach128_2 : Bool
  /-- Pravilnik čl. 128 st. 3: the clause on the debtor's invoices. -/
  breach128_3 : Bool
  /-- Pravilnik čl. 129: the buyer pays the VAT to the Authority and sends the list. -/
  breach129 : Bool
  deriving DecidableEq, Repr

def zpdvSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article := "čl. 70 st. 3" }

/-- Pravilnik čl. 132 st. 1 with ZPDV čl. 12 st. 1 (quoted above). Conditions: a taxable person of any kind that breached one of the duties. Allowed: a fine of
1.000 to 10.000 KM. -/
def rulebookFine : Norm Case (Qty .fening) :=
  { source := { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
                gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
                article := "čl. 132 st. 1" }
    enacted := 20060107
    scope := fun c => c.breach128_2 = true ∨ c.breach128_3 = true ∨ c.breach129 = true
    deontic := .permission fun _ f => km 1000 ≤ f ∧ f ≤ km 10000 }

/-- ZPDV čl. 70 st. 3, first limb (quoted above). Conditions: a natural person who breached the Authority's regulation. Compliant: at most 3.000 KM. -/
def lawCeiling : Norm Case (Qty .fening) :=
  { source := zpdvSource
    enacted := 20050311
    scope := fun c => c.person = .soleTrader ∧ (c.breach128_2 = true ∨ c.breach128_3 = true ∨ c.breach129 = true)
    deontic := .duty fun _ f => f ≤ km 3000 }

/-- ZP čl. 19 st. 5, second limb (quoted above). Conditions: an individual in independent business; a fine laid down by a regulation other than a law, as every
fine of this rulebook is. Compliant: at most 6.000 KM. -/
def zpCeiling : Norm Case (Qty .fening) :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima", gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20",
                article := "čl. 19 st. 5" }
    enacted := 20070612
    scope := fun c => c.person = .soleTrader ∧ (c.breach128_2 = true ∨ c.breach128_3 = true ∨ c.breach129 = true)
    deontic := .duty fun _ f => f ≤ km 6000 }

/-- A sole trader under the special scheme for debtors who also buys from another such debtor, and breaches every duty named. -/
def witness : Case := { person := .soleTrader, breach128_2 := true, breach128_3 := true, breach129 := true }

/-- For every natural person the rulebook lets fine, a fine of 8.000 KM is allowed by it and above the law's ceiling. -/
theorem collide_every (c : Case) (hp : c.person = .soleTrader) (h : rulebookFine.scope c) : Collide rulebookFine lawCeiling c :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨hp, h⟩, km 8000, ⟨by decide, by decide⟩,
    show ¬ (km 8000 ≤ km 3000) by decide⟩

/-- A sole trader registered for VAT keeps none of the duties of čl. 128 and 129. The rulebook allows a fine of 8.000 KM, as for every taxable person; the law
on which the rulebook rests allows at most 3.000 KM for any natural person. -/
theorem conflict : GenuineConflict rulebookFine lawCeiling :=
  ⟨witness, collide_every witness rfl (Or.inl rfl), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same fine is above the ceiling of ZP čl. 19 st. 5 for a sole trader. -/
theorem conflict_zp : GenuineConflict rulebookFine zpCeiling :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, km 8000, ⟨by decide, by decide⟩,
    show ¬ (km 8000 ≤ km 6000) by decide⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law as the norm to apply. -/
theorem law_superior : PrevailsBy .superior lawCeiling rulebookFine :=
  ⟨Or.inl ⟨rfl, show Rank.Above .law .bylaw by decide⟩, fun h => h⟩

/-- Control: for a legal person the limb on natural persons says nothing, and its own ceiling is the rulebook's 10.000 KM. -/
theorem no_collision_legal (c : Case) (h : c.person = .legalPerson) : ¬ Collide rulebookFine lawCeiling c :=
  fun hc => Person.noConfusion (h.symm.trans hc.2.1.1.1)

end BihLaw.Findings.Bih2401
