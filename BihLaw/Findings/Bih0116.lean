import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0116: additional capital for a trading-book excess lasting up to ten days: 200 % of the requirement (Odluka o velikim izloženostima RS čl. 8 st. 2) vs the factors of Table 1 'in the period of 10 days' (čl. 8 st. 3)

Одлука о великим изложеностима of the Агенција за банкарство Републике Српске (Službeni glasnik Republike
Srpske 106/25, with 103/26 applied in corpus/; 103/26 changed only st. 4 of čl. 6 and left čl. 8
alone). Formalized in MH-330. The FBiH decision has the same text (BIH-0109); the two are separate legal
orders and separate findings, not a divergence.

The decision: the limit of 25 % of Tier 1 capital (čl. 6 st. 1) 'могу се прекорачити само у изузетним
случајевима за изложености у књизи трговања банке, ако су испуњени сви сљедећи услови: 1) прекорачење …
произилази у потпуности из књиге трговања, 2) банка је дужна испунити додатни капитални захтјев …, који се
израчунава у складу са члановима 8. и 9. ове oдлуке' (čl. 6 st. 3). Čl. 8: the excess is made of the
trading-book items with the highest specific-risk requirement whose sum equals the excess (st. 1); 'Ако
прекорачење није трајало дуже од 10 дана, додатни капитални захтјев износи 200% износа захтјева из става
1. за наведене ставке' (st. 2); 'У периоду од 10 дана од настанка прекорачења, ставке које чине
прекорачење … распоређују се у одговарајуће редове у колони 1. Табеле 1. према растућем редослиједу
капиталних захтјева за специфични ризик … Додатни капитални захтјев једнак је збиру капиталних захтјева
за специфични ризик … за те ставке помножене са одговарајућим фактором из колоне 2. Tабеле 1.' (st. 3),
Table 1: excess up to 40 % of Tier 1 – 200 %, 40–60 % – 300 %, 60–80 % – 400 %, 80–100 % – 500 %, 100–250 %
– 600 %, over 250 % – 900 %.

Modelling choices.
* Situation: a bank with its seat in RS (čl. 1 st. 2) whose exposure to one person or group exceeds 25 % of
  Tier 1 because of its trading book, `days` after the excess arose. The specific-risk (and settlement)
  requirement of the excess items that fall in each row of Table 1, after the selection of st. 1 and the
  ordering of st. 3, is given as `k1` … `k6` (KM); the same for both paragraphs and not modelled further.
* Conduct: the additional capital requirement the bank calculates (and so includes in its capital adequacy
  calculation and reports), in KM. Both paragraphs are rules of calculation addressed to the bank
  ('израчунава се', čl. 6 st. 3 tač. 2; 'износи', 'једнак је'), so each is a duty that the amount be the
  one it gives. A factor of 200 % is 2 × the requirement, and so on.
* 'није трајало дуже од 10 дана' (st. 2) and 'У периоду од 10 дана од настанка прекорачења' (st. 3) are
  both read as `days ≤ 10`; the excess comes wholly from the trading book (čl. 6 st. 3 tač. 1) in both.
  The two norms then have the same conditions.
* Doubt left for the cross-check: the bank can hold own funds that cover the larger amount, which meets the
  capital ratios under either paragraph; the clash is in the calculation, on which the ratios, the report
  and the Agency's finding of a breach depend. Čl. 1 st. 1 calls the decision's rules 'минимални захтјеви';
  read as letting the bank calculate the larger amount, st. 3's amount would honour both. The decision has
  no clause that the bank may apply stricter requirements.
* Priority: one act, same conditions, no clause on priority: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0116

/-- A bank with its seat in RS with a trading-book excess over the 25 % limit, `days` after it arose;
`k1` … `k6`: the specific-risk requirement (KM) of the excess items in rows 1–6 of Table 1. -/
structure Case where
  /-- The excess comes wholly from the trading book (čl. 6 st. 3 tač. 1). -/
  fromTradingBook : Bool
  /-- Days since the excess arose. -/
  days : Nat
  k1 : Nat
  k2 : Nat
  k3 : Nat
  k4 : Nat
  k5 : Nat
  k6 : Nat
  deriving Repr

/-- Conduct: the additional capital requirement the bank calculates, in KM. -/
abbrev Amount := Nat

def odlukaSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о великим изложеностима",
    gazette := "Službeni glasnik Republike Srpske 106/25, 103/26", article }

/-- The conditions of both paragraphs: an excess wholly from the trading book that has not lasted
longer than ten days. -/
def withinTenDays (s : Case) : Prop := s.fromTradingBook = true ∧ s.days ≤ 10

/-- Čl. 8 st. 2 (with čl. 6 st. 3 tač. 1–2, čl. 8 st. 1): "Ако прекорачење није трајало дуже од 10 дана,
додатни капитални захтјев износи 200% износа захтјева из става 1. за наведене ставке."

Conditions encoded: excess wholly from the trading book, not longer than 10 days. Compliant: the amount is
200 % of the requirement of all the excess items. -/
def flatRate : Norm Case Amount :=
  { source := odlukaSource "čl. 8 st. 2"
    scope := withinTenDays
    deontic := .duty fun s c => c = 2 * (s.k1 + s.k2 + s.k3 + s.k4 + s.k5 + s.k6) }

/-- Čl. 8 st. 3 (with čl. 6 st. 3 tač. 1–2, čl. 8 st. 1): "У периоду од 10 дана од настанка
прекорачења, ставке које чине прекорачење … распоређују се у одговарајуће редове у колони 1. Табеле 1. …
Додатни капитални захтјев једнак је збиру капиталних захтјева за специфични ризик … за те ставке
помножене са одговарајућим фактором из колоне 2. Tабеле 1." (factors 200 %, 300 %, 400 %, 500 %, 600 %,
900 %).

Conditions encoded: excess wholly from the trading book, within 10 days of its arising. Compliant: the
amount is the sum of each row's requirement times its factor. -/
def tableRate : Norm Case Amount :=
  { source := odlukaSource "čl. 8 st. 3, Табела 1"
    scope := withinTenDays
    deontic := .duty fun s c =>
      c = 2 * s.k1 + 3 * s.k2 + 4 * s.k3 + 5 * s.k4 + 6 * s.k5 + 9 * s.k6 }

/-- Witness: on day 5 of an excess of 50 % of Tier 1 from the trading book; the excess items up to 40 %
of Tier 1 carry a specific-risk requirement of 40 000 KM, those from 40 % to 50 % 10 000 KM. -/
def witness : Case :=
  { fromTradingBook := true, days := 5, k1 := 40000, k2 := 10000, k3 := 0, k4 := 0, k5 := 0, k6 := 0 }

theorem collide : Collide flatRate tableRate witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    fun c h => by
      have h1 : c = 100000 := h.1
      have h2 : c = 110000 := h.2
      exact absurd (h1.symm.trans h2) (by decide)⟩

/-- The witness in words: five days after a bank's trading-book exposure to one client exceeded the
25 % limit by 50 % of Tier 1 capital, the excess items up to 40 % of Tier 1 carry a specific-risk
requirement of 40 000 KM and those from 40 % to 50 % 10 000 KM. Under čl. 8 st. 2 (an excess that has
not lasted longer than ten days) the additional capital requirement is 200 % of 50 000 KM, 100 000 KM.
Under čl. 8 st. 3 (within ten days of the excess) the items are put in the rows of Table 1, 40 000 KM at
200 % and 10 000 KM at 300 %, 110 000 KM. No single amount is both. One act, the same conditions, no
clause on priority: the conflict is genuine. -/
theorem conflict : GenuineConflict flatRate tableRate :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h)
      (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0116
