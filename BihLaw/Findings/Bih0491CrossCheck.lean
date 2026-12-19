import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0491, cross-check (MH-603)

Second formalization, written without reading `BihLaw.Findings.Bih0491` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dobit (Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25); čl. 12 as
replaced by 1/17 čl. 5, not amended since:

* čl. 12 st. 3: depreciation "priznaju se na godišnjem nivou … primjenom degresivne metode na grupisana sredstva",
  40 % for computers, information systems, software and servers, 20 % for "oprema i ostala sredstva".
* čl. 12 st. 4 tač. 1: "Osnovicu za obračun amortizacije stalnih sredstava iz stava 3. ovog člana predstavlja
  neamortizovana vrijednost grupe sredstava u poreskom periodu, pri čemu se vrijednost grupe sredstava: 1) uvećava za
  nabavnu vrijednost sredstva, …".
* čl. 12a st. 1: fixed assets are assets "čiji je vijek upotrebe duži od 12 mjeseci"; st. 2, 3 and 5 exclude land and
  the like, assets not owned (save finance lease) and assets not used in the business. St. 9: "Ministar donosi
  pravilnik kojim se detaljnije propisuje poreski tretman amortizacije stalnih sredstava."

Reading: the group value of the tax period in which the asset is acquired is increased by the asset's acquisition
value, the whole of it; the law names no proration.

**Bylaw.** Правилник о амортизацији сталних средстава у пореске сврхе (Službeni glasnik Republike Srpske 96/17),
made under the law's delegation (its preamble cites čl. 12a st. 8 of 94/15, 1/17, now st. 9); čl. 1: it regulates
"методе и начин признавања расхода амортизације". Čl. 5 and 6: the degressive groups (20 %, 40 %).

* čl. 7 st. 7: "Стална средства која су набављена у току пореског периода, односно код којих је улагање извршено у
  току пореског периода сврставају се у одговарајућу групу, почевши од првог дана у сљедећем мјесецу, у износу
  набавне вриједности, односно висини улагања која одговара сразмјерно броју мјесеци употребе у том пореском
  периоду."
* čl. 7 st. 8: "Преостали износ набавне вриједности сталних средстава из става 7. овог члана сврстава се у
  одговарајућу групу средстава у сљедећем пореском периоду."

So for an asset bought during the period only the share months-of-use / 12 enters the group this period, the rest
next period. Months of use run from the first day of the month after acquisition, so they are at most 11.

**Conduct.** The amount by which the asset raises the group value of the period of acquisition (fening).

Ranks differ and neither text yields (the delegation of čl. 12a st. 9 is to regulate "detaljnije", not a clause by
which čl. 12 st. 4 gives way): `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0491CrossCheck

open BihLaw BihLaw.Patterns

/-- A fixed asset acquired by an RS profit-tax payer. -/
structure Situation where
  /-- the acquirer is a taxpayer of the RS profit tax -/
  taxpayer : Bool
  /-- a fixed asset: useful life over 12 months (law čl. 12a st. 1) -/
  fixedAsset : Bool
  /-- depreciable for tax: not land, forest, investment property, monuments or art; owned or under finance lease;
  used in the business (čl. 12a st. 2, 3, 5) -/
  depreciable : Bool
  /-- in a degressive group: computers etc. (40 %) or equipment and other assets (20 %) (law čl. 12 st. 3;
  Pravilnik čl. 5, 6) -/
  degressiveGroup : Bool
  /-- acquired during the tax period (Pravilnik čl. 7 st. 7) -/
  acquiredInPeriod : Bool
  /-- the acquisition value (law čl. 12 st. 4 tač. 1; Pravilnik čl. 7 st. 7) -/
  acquisitionValue : Qty .fening
  /-- months of use in the period, counted from the first day of the following month (Pravilnik čl. 7 st. 7) -/
  monthsOfUse : Nat
  deriving Repr, DecidableEq

structure Conduct where
  /-- the increase of the group value of the period of acquisition for this asset -/
  groupIncrease : Qty .fening
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о амортизацији сталних средстава у пореске сврхе",
    gazette := "Službeni glasnik Republike Srpske 96/17", article }

/-- The conditions both articles share: a degressive-group fixed asset of a taxpayer, depreciable for tax, acquired
during the period. -/
abbrev common (s : Situation) : Prop :=
  s.taxpayer = true ∧ s.fixedAsset = true ∧ s.depreciable = true ∧ s.degressiveGroup = true ∧
    s.acquiredInPeriod = true

/-- Law čl. 12 st. 4 tač. 1: the base is "neamortizovana vrijednost grupe sredstava u poreskom periodu, pri čemu se
vrijednost grupe sredstava: 1) uvećava za nabavnu vrijednost sredstva". Duty: raise the group value of the period by
the whole acquisition value. -/
def lawDuty : Norm Situation Conduct :=
  { source := zakon "čl. 12 st. 4 tač. 1",
    scope := common,
    deontic := .duty fun s c => c.groupIncrease = s.acquisitionValue }

/-- Pravilnik čl. 7 st. 7 and 8: an asset bought during the period enters its group "у износу набавне вриједности …
која одговара сразмјерно броју мјесеци употребе у том пореском периоду", the remainder "у сљедећем пореском
периоду". Duty: raise the group value of the period by acquisition value × months of use / 12 (stated without
division: 12 · increase = value · months). -/
def bylawDuty : Norm Situation Conduct :=
  { source := pravilnik "čl. 7 st. 7",
    scope := common,
    deontic := .duty fun s c => 12 * c.groupIncrease.val = s.acquisitionValue.val * s.monthsOfUse }

/-- A company subject to the RS profit tax buys a machine (equipment, 20 % group) for 12.000,00 KM in June and uses
it from then on: months of use in the year, from 1 July, are 6. -/
def witness : Situation :=
  { taxpayer := true, fixedAsset := true, depreciable := true, degressiveGroup := true, acquiredInPeriod := true,
    acquisitionValue := km 12000, monthsOfUse := 6 }

theorem law_applies : lawDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem bylaw_applies : bylawDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem clash : Deontic.Clash lawDuty.deontic bylawDuty.deontic witness := by
  intro c ⟨hl, hb⟩
  have hl' : c.groupIncrease = km 12000 := hl
  have hb' : 12 * c.groupIncrease.val = (km 12000).val * 6 := hb
  rw [hl'] at hb'
  exact absurd hb' (by decide)

theorem unsettled : ¬ Settled lawDuty bylawDuty ∧ ¬ Settled bylawDuty lawDuty :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the law raises this year's group value by the machine's 12.000,00 KM; the rulebook raises it by
6.000,00 KM (6 of 12 months) and puts the other 6.000,00 KM into next year's group. Bylaw against its law, neither
yielding: genuine. -/
theorem conflict : GenuineConflict lawDuty bylawDuty :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩, unsettled⟩

/-- The collision holds for every asset of positive value with fewer than 12 months of use, i.e. for every asset the
rulebook's st. 7 reaches (use starts on the first day of the next month). -/
theorem clash_of_lt (s : Situation) (hv : 0 < s.acquisitionValue.val) (hm : s.monthsOfUse < 12) :
    Deontic.Clash lawDuty.deontic bylawDuty.deontic s := by
  intro c ⟨hl, hb⟩
  have hl' : c.groupIncrease = s.acquisitionValue := hl
  have hb' : 12 * c.groupIncrease.val = s.acquisitionValue.val * s.monthsOfUse := hb
  rw [hl'] at hb'
  have : s.acquisitionValue.val * s.monthsOfUse < s.acquisitionValue.val * 12 :=
    Nat.mul_lt_mul_of_pos_left hm hv
  omega

/-- Control: an asset of a proportional group (buildings, intangibles; law čl. 12 st. 1) is outside both. -/
theorem proportional_outside : ¬ lawDuty.applies { witness with degressiveGroup := false } :=
  fun ⟨⟨_, _, _, h, _⟩, _⟩ => nomatch h

end BihLaw.Findings.Bih0491CrossCheck
