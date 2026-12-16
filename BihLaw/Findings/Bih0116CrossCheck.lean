import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0116, cross-check (MH-331)

Second formalization, written without reading `BihLaw.Findings.Bih0116` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/odluka-o-velikim-izlozenostima/` (Službeni glasnik Republike Srpske 106/25 with the amending
decision 103/26 applied; 103/26 amends čl. 2, čl. 6 st. 4 (300 % to 350 %) and čl. 21 and inserts
čl. 3a–3c, and leaves čl. 8 as adopted).

**The provisions.** Одлука о великим изложеностима of the Агенција за банкарство Републике Српске,
binding "Све банке са сједиштем у Републици Српској, којима је Агенција … издала дозволу за рад"
(čl. 1 st. 2):

* čl. 6 st. 1: an exposure to one person or group "не смије прелазити 25% њеног основног капитала".
  čl. 6 st. 3: the limit may be exceeded "само у изузетним случајевима за изложености у књизи трговања
  банке, ако су испуњени сви сљедећи услови: 1) прекорачење … произилази у потпуности из књиге трговања,
  2) банка је дужна испунити додатни капитални захтјев …, који се израчунава у складу са члановима 8. и
  9. ове oдлуке; 3) ако је од прекорачења … прошло 10 или мање од 10 дана, изложеност у књизи трговања …
  не смије прелазити 500% основног капитала банке, 4) …".
* čl. 8 st. 1: the excess is computed by choosing the trading-book items to that person or group "које
  носе највећи захтјев за специфични ризик" (Glava IX of the capital decision, with the settlement/delivery
  risk requirement of Glava VII) "чији је збир једнак прекорачењу".
* čl. 8 st. 2: "Ако прекорачење није трајало дуже од 10 дана, додатни капитални захтјев износи 200%
  износа захтјева из става 1. за наведене ставке."
* čl. 8 st. 3: "У периоду од 10 дана од настанка прекорачења, ставке које чине прекорачење, одабране у
  складу са ставом 1. овог члана, распоређују се у одговарајуће редове у колони 1. Табеле 1. према
  растућем редослиједу капиталних захтјева за специфични ризик … Додатни капитални захтјев једнак је
  збиру капиталних захтјева за специфични ризик … за те ставке помножене са одговарајућим фактором из
  колоне 2. Tабеле 1." Table 1: "До 40%" 200 %, "Од 40% до 60%" 300 %, "Од 60% до 80%" 400 %, "Од 80% до
  100%" 500 %, "Од 100% до 250%" 600 %, "Више од 250%" 900 %.
* čl. 22 st. 1: in force on the eighth day after publication (5. 12. 2025), so 13. 12. 2025, "a
  примјењује се у складу са примјеном члана 292а. Закона о банкама Републике Српске" (the nine months
  banks have to adjust to the law as amended by 45/25). The situation type carries whether the decision
  applies yet; both norms require it alike.

**The collision.** Both paragraphs govern an excess that has lasted ten days or less: st. 2 ("није
трајало дуже од 10 дана") and st. 3 ("У периоду од 10 дана од настанка прекорачења"). Up to 40 % of
Tier 1 capital they agree (the 200 % row); above 40 % items in higher rows get a factor above 200 %, so
the two amounts differ and no additional capital requirement meets both.

**Priority.** Two paragraphs of one article, the same conditions, no clause on which prevails:
genuine (`unsettled_within_act`).

**Readings.**

* "У периоду од 10 дана од настанка прекорачења" is read as printed: within the ten days from the
  excess's arising, day 10 included. The rule it follows (CRR art. 397 st. 3, "as from 10 days after
  the excess has occurred") points the other way; that is a purposive correction the text does not make.
* The items are those selected under st. 1 (their sum equals the excess). An item's share of the excess
  is the part `lo`–`hi` it fills, in % of Tier 1 capital, the items placed in ascending order of their
  requirement from 0 up to the excess; an item lies in the row whose interval contains its whole share.
  Where an item straddles two rows the table gives no factor and st. 3 is read as silent, so no collision
  is invented there.
* čl. 6 st. 3 tač. 1 (wholly from the trading book) and tač. 3 (exposure at most 500 % within the ten
  days) are put in both norms alike: the witness is a lawful excess.
-/

namespace BihLaw.Findings.Bih0116CrossCheck

open BihLaw

/-- A trading-book item selected under čl. 8 st. 1. -/
structure Item where
  /-- its capital requirement for specific risk (and settlement/delivery risk), in KM -/
  req : Nat
  /-- the part of the excess it fills, from `lo` to `hi`, in % of Tier 1 capital -/
  lo : Nat
  hi : Nat
  deriving Repr, DecidableEq

/-- A bank's excess over the 25 % limit to one person or group. -/
structure Situation where
  /-- a bank with its seat in RS and the Agency's licence (čl. 1 st. 2) -/
  rsBank : Bool
  /-- the decision applies, as ZB RS čl. 292a provides (decision čl. 22 st. 1) -/
  applied : Bool
  /-- the excess arises wholly from the trading book (čl. 6 st. 3 tač. 1) -/
  tradingBookOnly : Bool
  /-- the excess over the limit of čl. 6 st. 1, in % of Tier 1 capital -/
  excessPct : Nat
  /-- days since the excess arose -/
  days : Nat
  /-- the items selected under čl. 8 st. 1, in ascending order of `req` -/
  items : List Item
  deriving Repr, DecidableEq

/-- The additional capital requirement the bank holds, in KM. -/
abbrev Conduct := Nat

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о великим изложеностима",
    gazette := "Službeni glasnik Republike Srpske 106/25, 103/26", article }

/-- Table 1, column 2 for an item filling the excess from `lo` to `hi` (column 1); `none` where the
item straddles two rows. -/
def tableFactor (lo hi : Nat) : Option Nat :=
  if hi ≤ 40 then some 200
  else if 40 ≤ lo ∧ hi ≤ 60 then some 300
  else if 60 ≤ lo ∧ hi ≤ 80 then some 400
  else if 80 ≤ lo ∧ hi ≤ 100 then some 500
  else if 100 ≤ lo ∧ hi ≤ 250 then some 600
  else if 250 ≤ lo then some 900
  else none

/-- čl. 8 st. 3: the items placed in the rows of Table 1 in ascending order of their requirement,
filling the excess from `pos` up to `target`, each requirement times its factor (in % of KM, i.e.
100 × KM). `none` where the items do not fill the excess so or an item straddles two rows. -/
def allocate (target : Nat) : Nat → Nat → List Item → Option Nat
  | pos, _, [] => if pos = target then some 0 else none
  | pos, prev, i :: is =>
    if i.lo = pos ∧ prev ≤ i.req ∧ i.lo < i.hi then
      match tableFactor i.lo i.hi, allocate target i.hi i.req is with
      | some f, some t => some (i.req * f + t)
      | _, _ => none
    else none

/-- The sum of the items' requirements. -/
def reqSum : List Item → Nat
  | [] => 0
  | i :: is => i.req + reqSum is

/-- The conditions both paragraphs share: an RS bank, the decision applied (čl. 22 st. 1), an excess
wholly from the trading book (čl. 6 st. 3 tač. 1), within 500 % (tač. 3), that has lasted ten days or
less. -/
def withinTenDays (s : Situation) : Prop :=
  s.rsBank = true ∧ s.applied = true ∧ s.tradingBookOnly = true ∧ 0 < s.excessPct ∧ 25 + s.excessPct ≤ 500 ∧
    s.days ≤ 10

/-- čl. 8 st. 2: "Ако прекорачење није трајало дуже од 10 дана, додатни капитални захтјев износи
200% износа захтјева из става 1. за наведене ставке." Conditions: `withinTenDays`.
Duty: the additional requirement is 200 % of the items' requirements. -/
def flat200 : Norm Situation Conduct :=
  { source := src "čl. 8 st. 2",
    enacted := 20251213,
    scope := withinTenDays,
    deontic := .duty fun s c => 100 * c = 200 * reqSum s.items }

/-- čl. 8 st. 3: "У периоду од 10 дана од настанка прекорачења, ставке … распоређују се у
одговарајуће редове у колони 1. Табеле 1. … Додатни капитални захтјев једнак је збиру капиталних
захтјева за специфични ризик … за те ставке помножене са одговарајућим фактором из колоне 2. Tабеле 1."
Conditions: `withinTenDays`. Duty: the additional requirement is the sum of the requirements times
their Table 1 factors (where the table gives one). -/
def table1 : Norm Situation Conduct :=
  { source := src "čl. 8 st. 3",
    enacted := 20251213,
    scope := withinTenDays,
    deontic := .duty fun s c => ∀ t, allocate s.excessPct 0 0 s.items = some t → 100 * c = t }

/-- The witness: an excess of 50 % of Tier 1 capital (exposure 75 %), wholly from the trading book,
on its fifth day; the item with the smaller requirement (10 000 KM) fills the first 40 %, the other
(20 000 KM) the rest. Amounts in thousands of KM. -/
def witness : Situation :=
  { rsBank := true, applied := true, tradingBookOnly := true, excessPct := 50, days := 5,
    items := [⟨10, 0, 40⟩, ⟨20, 40, 50⟩] }

theorem inScope : withinTenDays witness := ⟨rfl, rfl, rfl, by decide, by decide, by decide⟩

theorem collide : Collide flat200 table1 witness := by
  refine ⟨⟨inScope, fun e he => by cases he⟩, ⟨inScope, fun e he => by cases he⟩, ?_⟩
  intro c ⟨h2, h3⟩
  have h : allocate witness.excessPct 0 0 witness.items = some 8000 := by decide
  have h3' : 100 * c = 8000 := h3 8000 h
  have h2' : 100 * c = 200 * 30 := h2
  rw [h2'] at h3'
  exact absurd h3' (by decide)

theorem unsettled : ¬ Settled flat200 table1 ∧ ¬ Settled table1 flat200 :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Once the decision applies, an RS bank's trading-book exposure to one client exceeds the 25 % limit by 50 % of its Tier 1
capital and has done so for five days. Two items fill the excess: one with a specific-risk
requirement of 10 000 KM fills the first 40 %, one with 20 000 KM the remaining 10 %. Under čl. 8
st. 2 (excess not lasting more than ten days) the additional capital requirement is 200 % of 30 000 KM,
60 000 KM. Under čl. 8 st. 3 (within ten days of the excess) it is 200 % of 10 000 KM plus 300 % of
20 000 KM, 80 000 KM. No amount is both. -/
theorem conflict : GenuineConflict flat200 table1 :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0116CrossCheck
