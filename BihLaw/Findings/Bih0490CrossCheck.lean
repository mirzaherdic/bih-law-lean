import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0490, cross-check (MH-590)

Second formalization, written without reading `BihLaw.Findings.Bih0490` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dobit (Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25):

* čl. 12 st. 3: depreciation by the declining-balance method "na grupisana sredstva": 1) computers, information
  systems, software and servers, 40 %; 2) "oprema i ostala sredstva", 20 %. St. 4: the base is "neamortizovana
  vrijednost grupe sredstava", increased by the cost of assets acquired.
* čl. 12a st. 1: fixed assets are tangible and intangible assets (except goodwill) "čiji je vijek upotrebe duži
  od 12 mjeseci"; st. 9: the Minister issues a rulebook "kojim se detaljnije propisuje poreski tretman amortizacije".
* čl. 61a: "Osnovicu za obračun amortizacije stalnih sredstava iz člana 12. stav 3. ovog zakona prilikom
  formiranja grupe sredstava čini njihova knjigovodstvena vrijednost na dan 1. januar 2017. godine."

*Reading.* When the groups of čl. 12 st. 3 are formed (as at 1 January 2017), each asset then held enters its
group at its book value on that day. The text has no exception for assets whose tax value differs. Čl. 12a st. 9
lets the Minister regulate "detaljnije"; it is not a clause by which čl. 61a gives way to the rulebook.

**Bylaw.** Правилник о амортизацији сталних средстава у пореске сврхе (Službeni glasnik Republike Srpske 96/17;
adopted under čl. 12a st. 8 of the law as worded by 1/17, now st. 9), čl. 7:

* st. 3: "Стална средства из чл. 5. и 6. овог правилника која су стављена у употребу до 31. децембра 2016.
  године сврставају се у одговарајућу групу по њиховој књиговодственој (садашњој) вриједности, утврђеној у складу
  са прописима којима се уређују рачуноводство и ревизија на дан 1. јануар 2017. године."
* st. 4: that book value excludes amounts from value adjustments (revaluation).
* st. 5: "Уколико се књиговодствена вриједност сталних средстава из става 3. овог члана разликује од њихове
  неотписане вриједности у пореске сврхе, наведена средства се на дан 1. јануар 2017. године сврставају у
  одговарајућу групу по њиховој неотписаној вриједности у пореске сврхе."
* čl. 5 and 6: the assets of čl. 12 st. 3 tač. 2 and tač. 1 of the law.

*Reading.* St. 5 is the bylaw's own exception to st. 3: where book value (as st. 4 defines it) and undepreciated
tax value differ, the asset enters its group at the tax value. The witness has no revaluation, so st. 4 does not
touch it. (St. 4 is a second departure from čl. 61a, for revalued assets; not part of this claim.)

**Same time.** The law's čl. 61a is in force from 1/17; the rulebook from the eighth day after 96/17 (October
2017). The group's opening value as at 1. 1. 2017 is entered when the depreciation for 2017 is computed (form OA,
čl. 9, with the 2017 return), after both are in force; later years start from that balance (čl. 7 st. 11). The
situation's flag `computedWhileRulebookInForce` restricts both norms alike.

**Priority.** A law and its bylaw: `unsettled_of_rank_ne`.

**Conduct.** The value (in fening) at which the asset enters its group on 1. 1. 2017.
-/

namespace BihLaw.Findings.Bih0490CrossCheck

open BihLaw

structure Situation where
  /-- a fixed asset of a taxpayer (čl. 12a st. 1) of the kinds depreciated in groups (čl. 12 st. 3; Pravilnik
  čl. 5, 6) -/
  pooledFixedAsset : Bool
  /-- put into use by 31. 12. 2016 and held on 1. 1. 2017, when the groups are formed -/
  inUseBefore2017 : Bool
  /-- the depreciation computation that enters the asset is made while the rulebook is in force -/
  computedWhileRulebookInForce : Bool
  /-- its book value on 1. 1. 2017 under the accounting rules, in fening -/
  bookValue : Nat
  /-- the part of that book value that comes from value adjustments (Pravilnik čl. 7 st. 4), in fening -/
  revaluation : Nat
  /-- its undepreciated value for tax purposes, in fening -/
  taxValue : Nat
  deriving Repr, DecidableEq

structure Conduct where
  /-- the value at which the asset enters its group on 1. 1. 2017, in fening -/
  entryValue : Nat
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о амортизацији сталних средстава у пореске сврхе",
    gazette := "Službeni glasnik Republike Srpske 96/17", article }

/-- Pravilnik čl. 7 st. 3–4: the book value without value adjustments. -/
def Situation.bookValueNet (s : Situation) : Nat := s.bookValue - s.revaluation

/-- Zakon čl. 61a: "Osnovicu za obračun amortizacije stalnih sredstava iz člana 12. stav 3. ovog zakona
prilikom formiranja grupe sredstava čini njihova knjigovodstvena vrijednost na dan 1. januar 2017. godine."
Conditions: a pooled fixed asset held when the groups are formed. Duty: it enters at its book value. -/
def lawBookValue : Norm Situation Conduct :=
  { source := zakon "čl. 61a",
    scope := fun s => s.pooledFixedAsset = true ∧ s.inUseBefore2017 = true ∧
      s.computedWhileRulebookInForce = true,
    deontic := .duty fun s c => c.entryValue = s.bookValue }

/-- Pravilnik čl. 7 st. 5 (with st. 3): "Уколико се књиговодствена вриједност сталних средстава из става 3.
овог члана разликује од њихове неотписане вриједности у пореске сврхе, наведена средства се на дан 1. јануар 2017.
године сврставају у одговарајућу групу по њиховој неотписаној вриједности у пореске сврхе." Conditions: an asset
of čl. 5 or 6 put into use by 31. 12. 2016 whose book value (st. 3–4) differs from its tax value. Duty: it enters
at its tax value. -/
def bylawTaxValue : Norm Situation Conduct :=
  { source := pravilnik "čl. 7 st. 5",
    scope := fun s => s.pooledFixedAsset = true ∧ s.inUseBefore2017 = true ∧
      s.computedWhileRulebookInForce = true ∧ s.bookValueNet ≠ s.taxValue,
    deontic := .duty fun s c => c.entryValue = s.taxValue }

/-- Equipment bought in 2014, with book value 6.000,00 KM on 1. 1. 2017 (no revaluation) and undepreciated tax
value 4.000,00 KM (tax depreciation having run faster than book depreciation), entered in the 2017 computation. -/
def witness : Situation :=
  { pooledFixedAsset := true, inUseBefore2017 := true, computedWhileRulebookInForce := true,
    bookValue := 600000, revaluation := 0, taxValue := 400000 }

theorem law_applies : lawBookValue.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem bylaw_applies : bylawTaxValue.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩

theorem clash : Deontic.Clash lawBookValue.deontic bylawTaxValue.deontic witness := by
  intro c ⟨h1, h2⟩
  simp only [witness] at h1 h2
  omega

theorem unsettled : ¬ Settled lawBookValue bylawTaxValue ∧ ¬ Settled bylawTaxValue lawBookValue :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- An item of equipment in use before 2017 with book value 6.000 KM and tax value 4.000 KM on 1. 1. 2017: the
law enters it in its group at 6.000 KM (čl. 61a), the rulebook at 4.000 KM (čl. 7 st. 5). No value honours both.
A law and its bylaw, neither yielding: genuine (the bylaw is unlawful where it collides). -/
theorem conflict : GenuineConflict lawBookValue bylawTaxValue :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- Where book and tax value agree, st. 5 does not apply: no collision. -/
theorem no_collision_equal_values :
    ¬ Collide lawBookValue bylawTaxValue { witness with taxValue := 600000 } := by
  intro ⟨_, ⟨⟨_, _, _, h⟩, _⟩, _⟩
  exact h rfl

/-- Assets acquired from 2017 on are outside both (they enter at cost, čl. 12 st. 4 tač. 1, Pravilnik čl. 7
st. 2 and 7). -/
theorem no_collision_acquired_later :
    ¬ Collide lawBookValue bylawTaxValue { witness with inUseBefore2017 := false } := by
  intro ⟨⟨⟨_, h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0490CrossCheck
