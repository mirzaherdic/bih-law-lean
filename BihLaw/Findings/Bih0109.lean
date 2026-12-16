import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0109: additional capital for a trading-book excess lasting up to ten days: 200 % of the requirement (Odluka o velikim izloženostima FBiH čl. 11 st. 2) vs the factors of Table 1, 200 % to 900 %, 'in the period of 10 days' (čl. 11 st. 3)

Odluka o velikim izloženostima of the Agencija za bankarstvo FBiH (Službene novine Federacije BiH 98/25,
under Zakon o bankama čl. 89 and 90; no amendment). Formalized in MH-330.

The decision: the limit of 25 % of Tier 1 capital (čl. 9 st. 1) 'mogu se prekoračiti samo u izuzetnim
slučajevima za izloženosti u knjizi trgovanja banke, ako su ispunjeni svi sljedeći uslovi: a) prekoračenje
… proizlazi u potpunosti iz knjige trgovanja; b) banka je dužna ispuniti dodatni kapitalni zahtjev … koji
se izračunava u skladu sa čl. 11. i 12. ove odluke' (čl. 9 st. 3). Čl. 11: the excess is made of the
trading-book items with the highest specific-risk requirement whose sum equals the excess (st. 1); 'Ako
prekoračenje nije trajalo duže od 10 dana, dodatni kapitalni zahtjev iznosi 200% iznosa zahtjeva iz stava
(1) ovog člana za navedene stavke' (st. 2); 'U periodu od 10 dana od nastanka prekoračenja, stavke koje
čine prekoračenje … raspoređuju se u odgovarajuće redove u koloni 1 iz Tabele 1., prema rastućem
redoslijedu kapitalnih zahtjeva za specifični rizik … Dodatni kapitalni zahtjev jednak je zbiru kapitalnih
zahtjeva za specifični rizik … za te stavke pomnožene sa odgovarajućim faktorom iz kolone 2 Tabele 1.'
(st. 3), Table 1: excess up to 40 % of Tier 1 – 200 %, 40–60 % – 300 %, 60–80 % – 400 %, 80–100 % – 500 %,
100–250 % – 600 %, over 250 % – 900 %.

Modelling choices.
* Situation: a bank in FBiH whose exposure to one person or group exceeds 25 % of Tier 1 because of its
  trading book, `days` after the excess arose. The specific-risk (and settlement) requirement of the excess
  items that fall in each row of Table 1, after the selection of st. 1 and the ordering of st. 3, is given
  as `k1` … `k6` (KM). How the items are selected and ordered is the same for both paragraphs and fixed by
  the portfolio; it is not modelled further.
* Conduct: the additional capital requirement the bank calculates (and so includes in its capital adequacy
  calculation and reports), in KM. Both paragraphs are rules of calculation addressed to the bank
  ('izračunava se', čl. 9 st. 3 tač. b; 'iznosi', 'jednak je'), so each is a duty that the amount be the
  one it gives. A factor of 200 % is 2 × the requirement, and so on.
* 'nije trajalo duže od 10 dana' (st. 2) and 'U periodu od 10 dana od nastanka prekoračenja' (st. 3) are
  both read as `days ≤ 10`; the excess comes wholly from the trading book (čl. 9 st. 3 tač. a) in both.
  The two norms then have the same conditions.
* Doubt left for the cross-check: the bank can hold own funds that cover the larger amount, which meets the
  capital ratios under either paragraph; the clash is in the calculation, on which the ratios, the report
  and the Agency's finding of a breach depend. Čl. 1 st. 1 calls the decision's rules 'minimalni zahtjevi';
  read as letting the bank calculate the larger amount, st. 3's amount would honour both. Unlike the
  Agency's credit risk decision (čl. 1 st. 2, see BIH-0110), this decision has no clause that the bank 'može
  primijeniti strožije zahtjeve'.
* Priority: one act, same conditions, no clause on priority: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0109

/-- A bank in FBiH with a trading-book excess over the 25 % limit, `days` after it arose; `k1` … `k6`:
the specific-risk requirement (KM) of the excess items in rows 1–6 of Table 1. -/
structure Case where
  /-- The excess comes wholly from the trading book (čl. 9 st. 3 tač. a). -/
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
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o velikim izloženostima",
    gazette := "Službene novine Federacije BiH 98/25", article }

/-- The conditions of both paragraphs: an excess wholly from the trading book that has not lasted
longer than ten days. -/
def withinTenDays (s : Case) : Prop := s.fromTradingBook = true ∧ s.days ≤ 10

/-- Čl. 11 st. 2 (with čl. 9 st. 3 tač. a–b, čl. 11 st. 1): "Ako prekoračenje nije trajalo duže od 10
dana, dodatni kapitalni zahtjev iznosi 200% iznosa zahtjeva iz stava (1) ovog člana za navedene stavke."

Conditions encoded: excess wholly from the trading book, not longer than 10 days. Compliant: the amount is
200 % of the requirement of all the excess items. -/
def flatRate : Norm Case Amount :=
  { source := odlukaSource "čl. 11 st. 2"
    scope := withinTenDays
    deontic := .duty fun s c => c = 2 * (s.k1 + s.k2 + s.k3 + s.k4 + s.k5 + s.k6) }

/-- Čl. 11 st. 3 (with čl. 9 st. 3 tač. a–b, čl. 11 st. 1): "U periodu od 10 dana od nastanka
prekoračenja, stavke koje čine prekoračenje … raspoređuju se u odgovarajuće redove u koloni 1 iz Tabele 1.
… Dodatni kapitalni zahtjev jednak je zbiru kapitalnih zahtjeva za specifični rizik … za te stavke
pomnožene sa odgovarajućim faktorom iz kolone 2 Tabele 1." (factors 200 %, 300 %, 400 %, 500 %, 600 %,
900 %).

Conditions encoded: excess wholly from the trading book, within 10 days of its arising. Compliant: the
amount is the sum of each row's requirement times its factor. -/
def tableRate : Norm Case Amount :=
  { source := odlukaSource "čl. 11 st. 3, Tabela 1"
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
requirement of 40 000 KM and those from 40 % to 50 % 10 000 KM. Under čl. 11 st. 2 (an excess that has
not lasted longer than ten days) the additional capital requirement is 200 % of 50 000 KM, 100 000 KM.
Under čl. 11 st. 3 (within ten days of the excess) the items are put in the rows of Table 1, 40 000 KM at
200 % and 10 000 KM at 300 %, 110 000 KM. No single amount is both. One act, the same conditions, no
clause on priority: the conflict is genuine. -/
theorem conflict : GenuineConflict flatRate tableRate :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h)
      (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0109
