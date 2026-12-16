import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0109, cross-check (MH-331)

Second formalization, written without reading `BihLaw.Findings.Bih0109` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/odluka-o-velikim-izlozenostima/` (Službene novine Federacije BiH 98/25, no amendment).

**The provisions.** Odluka o velikim izloženostima of the Agencija za bankarstvo FBiH, binding banks
with their seat in FBiH that hold the Agency's licence (čl. 1 st. 2):

* čl. 9 st. 1: an exposure to one person or group of connected persons "ne smije prelaziti 25% njenog
  osnovnog kapitala". čl. 9 st. 3: the limit may be exceeded "samo u izuzetnim slučajevima za
  izloženosti u knjizi trgovanja banke, ako su ispunjeni svi sljedeći uslovi: a) prekoračenje … proizlazi
  u potpunosti iz knjige trgovanja; b) banka je dužna ispuniti dodatni kapitalni zahtjev … koji se
  izračunava u skladu sa čl. 11. i 12. ove odluke; c) ako je od prekoračenja … prošlo 10 ili manje dana,
  izloženost u knjizi trgovanja … ne smije prelaziti 500% osnovnog kapitala banke; d) …".
* čl. 11 st. 1: the excess is computed by choosing the trading-book items to that person or group "koja
  nose najveći zahtjev za specifični rizik" (with the settlement/delivery risk requirement) "čiji je
  zbir jednak prekoračenju".
* čl. 11 st. 2: "Ako prekoračenje nije trajalo duže od 10 dana, dodatni kapitalni zahtjev iznosi 200%
  iznosa zahtjeva iz stava (1) ovog člana za navedene stavke."
* čl. 11 st. 3: "U periodu od 10 dana od nastanka prekoračenja, stavke koje čine prekoračenje, odabrane
  u skladu sa stavom (1) ovog člana, raspoređuju se u odgovarajuće redove u koloni 1 iz Tabele 1., prema
  rastućem redoslijedu kapitalnih zahtjeva za specifični rizik … Dodatni kapitalni zahtjev jednak je
  zbiru kapitalnih zahtjeva za specifični rizik … za te stavke pomnožene sa odgovarajućim faktorom iz
  kolone 2 Tabele 1." Table 1: excess (in % of Tier 1 capital) "Do 40%" 200 %, "Od 40% do 60%" 300 %,
  "Od 60% do 80%" 400 %, "Od 80% do 100%" 500 %, "Od 100% do 250%" 600 %, "Više od 250%" 900 %.
* čl. 27: in force on the eighth day after publication (24. 12. 2025), so 1. 1. 2026.

**The collision.** Both paragraphs govern an excess that has lasted ten days or less: st. 2 ("nije
trajalo duže od 10 dana") and st. 3 ("U periodu od 10 dana od nastanka prekoračenja"). For an excess
of up to 40 % of Tier 1 capital they agree (every item falls in the 200 % row); above 40 % the items in
the higher rows get a factor above 200 %, so the two amounts differ and no single additional capital
requirement meets both.

**Priority.** Two paragraphs of one article, the same conditions, no clause on which prevails:
genuine (`unsettled_within_act`).

**Readings.**

* "U periodu od 10 dana od nastanka prekoračenja" is read as printed: within the ten days from the
  excess's arising, day 10 included (the same days as "nije trajalo duže od 10 dana"). The rule it
  follows (CRR art. 397 st. 3, "as from 10 days after the excess has occurred") points the other way;
  that is a purposive correction the text does not make.
* The items are those selected under st. 1 (their sum equals the excess). An item's share of the
  excess is the part `lo`–`hi` of the excess it fills, in % of Tier 1 capital, the items placed in
  ascending order of their specific-risk requirement from 0 up to the excess. An item lies in the row
  whose interval contains its whole share ("Do 40%" for a share ending at 40, "Od 40% do 60%" for one
  from 40 to 60). Where an item straddles two rows the table gives no factor; st. 3 is then read as
  silent (any amount complies), so no collision is invented there.
* The conditions of čl. 9 st. 3 tač. a (wholly from the trading book) and tač. c (exposure at most
  500 % within the ten days) are put in both norms alike: the witness is a lawful excess.
-/

namespace BihLaw.Findings.Bih0109CrossCheck

open BihLaw

/-- A trading-book item selected under čl. 11 st. 1. -/
structure Item where
  /-- its capital requirement for specific risk (and settlement/delivery risk), in KM -/
  req : Nat
  /-- the part of the excess it fills, from `lo` to `hi`, in % of Tier 1 capital -/
  lo : Nat
  hi : Nat
  deriving Repr, DecidableEq

/-- A bank's excess over the 25 % limit to one person or group. -/
structure Situation where
  /-- a bank with its seat in FBiH and the Agency's licence (čl. 1 st. 2) -/
  fbihBank : Bool
  /-- the excess arises wholly from the trading book (čl. 9 st. 3 tač. a) -/
  tradingBookOnly : Bool
  /-- the excess over the limit of čl. 9 st. 1, in % of Tier 1 capital -/
  excessPct : Nat
  /-- days since the excess arose -/
  days : Nat
  /-- the items selected under čl. 11 st. 1, in ascending order of `req` -/
  items : List Item
  deriving Repr, DecidableEq

/-- The additional capital requirement the bank holds, in KM. -/
abbrev Conduct := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o velikim izloženostima",
    gazette := "Službene novine Federacije BiH 98/25", article }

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

/-- čl. 11 st. 3: the items placed in the rows of Table 1 in ascending order of their requirement,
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

/-- The conditions both paragraphs share: an FBiH bank, an excess wholly from the trading book
(čl. 9 st. 3 tač. a), within 500 % (tač. c), that has lasted ten days or less. -/
def withinTenDays (s : Situation) : Prop :=
  s.fbihBank = true ∧ s.tradingBookOnly = true ∧ 0 < s.excessPct ∧ 25 + s.excessPct ≤ 500 ∧
    s.days ≤ 10

/-- čl. 11 st. 2: "Ako prekoračenje nije trajalo duže od 10 dana, dodatni kapitalni zahtjev iznosi
200% iznosa zahtjeva iz stava (1) ovog člana za navedene stavke." Conditions: `withinTenDays`.
Duty: the additional requirement is 200 % of the items' requirements. -/
def flat200 : Norm Situation Conduct :=
  { source := src "čl. 11 st. 2",
    enacted := 20260101,
    scope := withinTenDays,
    deontic := .duty fun s c => 100 * c = 200 * reqSum s.items }

/-- čl. 11 st. 3: "U periodu od 10 dana od nastanka prekoračenja, stavke … raspoređuju se u
odgovarajuće redove u koloni 1 iz Tabele 1. … Dodatni kapitalni zahtjev jednak je zbiru kapitalnih
zahtjeva za specifični rizik … za te stavke pomnožene sa odgovarajućim faktorom iz kolone 2 Tabele 1."
Conditions: `withinTenDays`. Duty: the additional requirement is the sum of the requirements times
their Table 1 factors (where the table gives one). -/
def table1 : Norm Situation Conduct :=
  { source := src "čl. 11 st. 3",
    enacted := 20260101,
    scope := withinTenDays,
    deontic := .duty fun s c => ∀ t, allocate s.excessPct 0 0 s.items = some t → 100 * c = t }

/-- The witness: an excess of 50 % of Tier 1 capital (exposure 75 %), wholly from the trading book,
on its fifth day; the item with the smaller requirement (10 000 KM) fills the first 40 %, the other
(20 000 KM) the rest. Amounts in thousands of KM. -/
def witness : Situation :=
  { fbihBank := true, tradingBookOnly := true, excessPct := 50, days := 5,
    items := [⟨10, 0, 40⟩, ⟨20, 40, 50⟩] }

theorem inScope : withinTenDays witness := ⟨rfl, rfl, by decide, by decide, by decide⟩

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

/-- An FBiH bank's trading-book exposure to one client exceeds the 25 % limit by 50 % of its Tier 1
capital and has done so for five days. Two items fill the excess: one with a specific-risk
requirement of 10 000 KM fills the first 40 %, one with 20 000 KM the remaining 10 %. Under čl. 11
st. 2 (excess not lasting more than ten days) the additional capital requirement is 200 % of 30 000 KM,
60 000 KM. Under čl. 11 st. 3 (within ten days of the excess) it is 200 % of 10 000 KM plus 300 % of
20 000 KM, 80 000 KM. No amount is both. -/
theorem conflict : GenuineConflict flat200 table1 :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0109CrossCheck
