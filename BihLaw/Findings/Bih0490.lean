import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0490: the opening value of a pooled asset in use before 2017 when the depreciation group is formed: its book value on 1 January 2017 (RS Zakon o porezu na dobit čl. 61a) vs its undepreciated tax value wherever that differs (Pravilnik o amortizaciji stalnih sredstava u poreske svrhe čl. 7 st. 5)

Republika Srpska: Zakon o porezu na dobit (Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25; 94/15 with
the four amending laws applied in `corpus/`, not an official consolidation) and the Minister of Finance's Правилник о
амортизацији сталних средстава у пореске сврхе (Službeni glasnik Republike Srpske 96/17), adopted 'На основу члана 12а.
став 8. Закона о порезу на добит (… бр. 94/15 и 1/17)'. Formalized in MH-588.

Delegation. Law čl. 12a st. 9 (st. 8 as 1/17 numbered it; 58/19 čl. 4 inserted a new st. 4): 'Ministar donosi pravilnik
kojim se detaljnije propisuje poreski tretman amortizacije stalnih sredstava.' čl. 61 st. 1 tač. 2 lists the 'Pravilnik o
amortizaciji stalnih sredstava u poreske svrhe' among the rulebooks the Minister adopts.

Dates. Law čl. 12 (as replaced) and čl. 61a were written by 1/17 (čl. 5 and čl. 21), in force on 1 January 2017; the
edit list in `scripts/corpus/amendments/` has no later edit of čl. 12 or 61a (58/19 touches čl. 12a only). The rulebook
entered into force on the eighth day after its publication in 96/17 (čl. 11), in the autumn of 2017 (signed 13 October
2017); `corpus/` records no amending act, but RS has no free act lists, so a later amendment cannot be excluded. The
witness is the group formed on 1 January 2017 and depreciated in the taxpayer's balance for 2017, drawn up after the
rulebook entered into force, when both texts govern.

Law čl. 12 st. 3: depreciation 'primjenom degresivne metode na grupisana sredstva prema sljedećim amortizacionim stopama
na grupe sredstava: 1) kompjuteri, informacioni sistemi, softveri i serveri – 40% i 2) oprema i ostala sredstva – 20%.'
St. 4: 'Osnovicu za obračun amortizacije stalnih sredstava iz stava 3. ovog člana predstavlja neamortizovana vrijednost
grupe sredstava u poreskom periodu …'. čl. 61a: 'Osnovicu za obračun amortizacije stalnih sredstava iz člana 12. stav 3.
ovog zakona prilikom formiranja grupe sredstava čini njihova knjigovodstvena vrijednost na dan 1. januar 2017. godine.'
Rulebook čl. 7 st. 3: 'Стална средства из чл. 5. и 6. овог правилника која су стављена у употребу до 31. децембра 2016.
године сврставају се у одговарајућу групу по њиховој књиговодственој (садашњој) вриједности, утврђеној у складу са
прописима којима се уређују рачуноводство и ревизија на дан 1. јануар 2017. године.' St. 4: that book value does not
include amounts from revaluation ('усклађивања вриједности'). St. 5: 'Уколико се књиговодствена вриједност сталних
средстава из става 3. овог члана разликује од њихове неотписане вриједности у пореске сврхе, наведена средства се на
дан 1. јануар 2017. године сврставају у одговарајућу групу по њиховој неотписаној вриједности у пореске сврхе.'
(Rulebook čl. 5 and 6 are the assets of law čl. 12 st. 3 tač. 2 and 1.)

Modelling choices.
* Situation: an asset of the pooled kind (law čl. 12 st. 3; rulebook čl. 5, 6), put in use by 31 December 2016 and held
  on 1 January 2017 when the group is formed (law čl. 61a 'prilikom formiranja grupe sredstava'; rulebook čl. 7 st. 3);
  its book value on 1 January 2017 under the accounting rules and its undepreciated value for tax purposes, both in
  fening (`Qty .fening`). Conduct: the amount at which the asset enters the group.
* The witness has no revaluation amounts, so the law's book value and the rulebook's st. 3–4 book value are the same
  amount; rulebook st. 4 is not modelled (the finding's doubt: it can be read together with the law).
* Law čl. 61a fixes the amount: `exactly` the book value. Rulebook st. 5 fixes it where the two values differ: `exactly`
  the undepreciated tax value. Two different fixed amounts clash (`clash_exactly`).
* Law čl. 12a st. 9 ('detaljnije propisuje') is not read as letting the Minister replace the base the law itself sets;
  čl. 61a has no proviso, so `yields` stays unset.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0490

open BihLaw BihLaw.Patterns

/-- A fixed asset of a taxpayer when the depreciation groups are formed. -/
structure Asset where
  /-- An asset of the pooled kind: computers, information systems, software and servers, or equipment and other assets
  (law čl. 12 st. 3; rulebook čl. 5, 6). -/
  pooled : Bool
  /-- Put in use by 31 December 2016 and held on 1 January 2017, when the group is formed (law čl. 61a; rulebook čl. 7
  st. 3). -/
  heldAtFormation : Bool
  /-- Its book value on 1 January 2017 under the accounting rules, without revaluation amounts. -/
  bookValue : Qty .fening
  /-- Its undepreciated value for tax purposes on that day (rulebook čl. 7 st. 5). -/
  taxValue : Qty .fening

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о амортизацији сталних средстава у пореске сврхе",
    gazette := "Službeni glasnik Republike Srpske 96/17", article }

/-- Law čl. 61a: "Osnovicu za obračun amortizacije stalnih sredstava iz člana 12. stav 3. ovog zakona prilikom
formiranja grupe sredstava čini njihova knjigovodstvena vrijednost na dan 1. januar 2017. godine."

Conditions encoded: a pooled asset held when the group is formed. Compliant: it enters the group at its book value. -/
def bookBase : Norm Asset (Qty .fening) :=
  { source := lawSrc "čl. 61a"
    scope := fun a => a.pooled = true ∧ a.heldAtFormation = true
    deontic := exactly fun a => a.bookValue }

/-- Rulebook čl. 7 st. 5 (with st. 3): "Уколико се књиговодствена вриједност сталних средстава из става 3. овог члана
разликује од њихове неотписане вриједности у пореске сврхе, наведена средства се на дан 1. јануар 2017. године
сврставају у одговарајућу групу по њиховој неотписаној вриједности у пореске сврхе."

Conditions encoded: a pooled asset put in use by 31 December 2016 (and held on 1 January 2017) whose book value differs
from its undepreciated tax value. Compliant: it enters the group at the undepreciated tax value. -/
def taxBase : Norm Asset (Qty .fening) :=
  { source := rulebookSrc "čl. 7 st. 5"
    scope := fun a => a.pooled = true ∧ a.heldAtFormation = true ∧ a.bookValue ≠ a.taxValue
    deontic := exactly fun a => a.taxValue }

/-- Witness: a server bought in 2014, book value 4.000 KM, undepreciated tax value 3.430 KM on 1 January 2017. -/
def witness : Asset := { pooled := true, heldAtFormation := true, bookValue := km 4000, taxValue := km 3430 }

theorem collide_of (a : Asset) (hp : a.pooled = true) (hh : a.heldAtFormation = true) (hv : a.bookValue ≠ a.taxValue) :
    Collide taxBase bookBase a :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hp, hh, hv⟩, Norm.applies_of_no_exceptions rfl ⟨hp, hh⟩,
    clash_exactly (fun h => hv h.symm)⟩

theorem witness_values_differ : witness.bookValue ≠ witness.taxValue := by decide

theorem collide : Collide taxBase bookBase witness := collide_of witness rfl rfl witness_values_differ

/-- The witness in words: a company has a server bought in 2014. On 1 January 2017 its book value under the accounting
rules is 4.000 KM and its undepreciated value under the earlier tax depreciation rules 3.430 KM. Forming the 40 % group
of law čl. 12 st. 3 tač. 1 for its 2017 balance, it must enter the server at 4.000 KM under law čl. 61a and at 3.430 KM
under rulebook čl. 7 st. 5. One amount cannot be both. The rulebook is a bylaw of the law and neither yields, so no
reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict taxBase bookBase :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Exactly where the two values differ, the texts collide (for a pooled asset held when the group is formed). -/
theorem collide_iff (a : Asset) (hp : a.pooled = true) (hh : a.heldAtFormation = true) :
    Collide taxBase bookBase a ↔ a.bookValue ≠ a.taxValue :=
  ⟨fun ⟨⟨⟨_, _, hv⟩, _⟩, _⟩ => hv, collide_of a hp hh⟩

/-- Control: where book value and undepreciated tax value are equal, rulebook st. 5 does not apply; nothing collides. -/
theorem no_collision_equal_values (a : Asset) (h : a.bookValue = a.taxValue) : ¬ Collide taxBase bookBase a :=
  fun ⟨⟨⟨_, _, hv⟩, _⟩, _⟩ => hv h

/-- Control: an asset depreciated individually (law čl. 12 st. 1) is under neither text. -/
theorem no_collision_individual (a : Asset) (h : a.pooled = false) : ¬ Collide taxBase bookBase a := by
  intro ⟨⟨⟨hp, _⟩, _⟩, _⟩
  rw [h] at hp
  exact Bool.noConfusion hp

end BihLaw.Findings.Bih0490
