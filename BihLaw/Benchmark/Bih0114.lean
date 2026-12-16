import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0114

MH-397 (Lexifina 8h), re-encoding 2 of 3: a certified permission conflict on **the large exposure limit**,
encoded afresh from the corpus text into the threshold grid's permission adapter with **bounds**
(`PermOutcomes.bounds`), as `Bih0107.lean` did for the FBiH pair, written before the existing modules of
BIH-0114 were opened.

Acts read (`corpus/rs/zakon-o-bankama-republike-srpske`, `corpus/rs/odluka-o-velikim-izlozenostima`): Zakon
o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25), čl. 1,
106–110 and the transitional provisions čl. 292a, 293; the Banking Agency's Odluka o velikim izloženostima
(Službeni glasnik Republike Srpske 106/25, in force 13. 12. 2025; amended by 103/26, published 3. 11. 2026),
čl. 1, 2, 5–7, 11, 12, 21, 22, adopted under čl. 109 of the law.

ZB RS čl. 107 st. 1: "Zabranjeno je da izloženost banke prema jednom licu ili grupi povezanih lica nakon
primjene tehnike smanjenja kreditnog rizika prelazi 25% njenog osnovnog kapitala." St. 2: "Najveći dopušteni
iznos kreditnih potraživanja koji nije obezbijeđen kolateralom u skladu sa propisima Agencije prema jednom
licu ili grupi povezanih lica može biti najviše do 15% osnovnog kapitala banke." Čl. 109 st. 1: "Banka može,
u izuzetnom slučaju, u knjizi trgovanja prekoračiti izloženost iz člana 107. ovog zakona ako su ispunjeni
slјedeći uslovi: …" (tač. 1–4: the excess wholly from the trading book, an added capital requirement, 500 %
within ten days, 600 % together after ten days). St. 5: "Agencija donosi akt kojim propisuje postupak i način
obračuna velike izloženosti, kao i propisuje najveći dozvolјeni zbir svih velikih izloženosti banke."

Odluka čl. 6 st. 1: "Изложеност банке према једном лицу или групи повезаних лица након примјене техника
смањења кредитног ризика у складу са чл. 10–13. ове oдлуке не смије прелазити 25% њеног основног капитала."
St. 3: the same trading-book exception. St. 4: "Збир изложености према Савјету министара Босне и
Херцеговине, Влади Републике Српске, Влади Федерације Босне и Херцеговине и Влади Брчко Дистрикта Босне и
Херцеговине не смије прелазити 350% основног капитала банке." Čl. 11: "Сљедеће изложености изузете су од
примјене члана 6. став 1. ове oдлуке: 1) ставке имовине које представљају потраживања од централне владе,
централне банке, регионалне владе или локалних власти и субјеката јавног сектора којима се у складу са
чл. 54-56. Одлуке о израчунавању капитала банака … додјељује пондер ризика 0%, … 4) остале изложености
према лицима из т. 1. и 2. овог става или за које гарантују та лица, …".

Validity: the Odluka 106/25 entered into force on 13. 12. 2025 and applies "у складу са примјеном члана
292а. Закона о банкама" (čl. 22 st. 1), a day the corpus does not fix (`meta.json`: unknown). 103/26 replaced
"300%" in čl. 6 st. 4 by "350%" from its entry into force on 11. 11. 2026 (its čl. 3; only its čl. 1 st. 1 and
čl. 2, on groups of connected persons, wait until 31. 12. 2026). So the aggregate cap is 300 % before
11. 11. 2026 and 350 % from that day; both are encoded, on a yes/no measure.

Kept explicit:
* scope: an RS bank (Odluka čl. 1 st. 2) and its exposure, after credit risk mitigation, to one person.
  Situation type restrictions, the same for every norm: the day is one on which the Odluka 106/25 applies
  (čl. 22 st. 1); the exposure falls under no point of Odluka čl. 11 other than 1 and 4; the bank has no other
  exposure in the čl. 6 st. 4 aggregate (so the aggregate equals this exposure: with others the room under
  the cap is computed, as for BIH-0107); a tač. 4 exposure is guaranteed by, or held against, a person of
  tač. 1 or 2 that is none of the four of čl. 6 st. 4 (a municipality, the central bank, a public-sector
  entity, an international organisation), so no substitution by the guarantor (čl. 12 st. 3) brings it into
  the aggregate; the Agency has allowed no period for alignment (čl. 7 st. 1, an individual decision).
* conduct: the exposure as a share of Tier 1 capital (osnovni kapital) in basis points **rounded up**: exact
  for "prelazi 25%" and "najviše do 15%" on whole basis points (as `Bih0107.lean`).
* measures: the kind of exposure (a category: 1 a 0 %-weighted claim on the Council of Ministers or the RS,
  FBiH or Brčko Government, tač. 1 and in the čl. 6 st. 4 aggregate; 2 a tač. 4 exposure outside the
  aggregate; any other value neither); whether the exposure is a credit claim not secured by collateral (0/1,
  law čl. 107 st. 2: the exposure is then that amount); whether the excess comes wholly from the trading book
  with the conditions of law čl. 109 st. 1 / Odluka čl. 6 st. 3 met (0/1); whether the day is before
  11. 11. 2026 (0/1, the 300 % text).
* norms: law čl. 107 st. 1 (a duty, `⟨0, some 2500⟩`) with čl. 109 st. 1 as an `Exception`; law čl. 107 st. 2
  (a duty, `⟨0, some 1500⟩`, for unsecured credit claims; čl. 109 st. 1 speaks of the st. 1 limit in its
  conditions and is not applied to st. 2); Odluka čl. 6 st. 1 (same bound as the law's st. 1) with čl. 11
  tač. 1, tač. 4 and čl. 6 st. 3 as `Exception`s; čl. 11 tač. 1 as a **permission** read with čl. 6 st. 4:
  what the Odluka then still allows is up to 350 % (`⟨0, some 35000⟩`; 300 % before 11. 11. 2026); čl. 11
  tač. 4 as a **permission** with no bound (`⟨0, none⟩`: the exempt exposure is under no limit of the Odluka
  outside the aggregate); čl. 6 st. 4 itself (a duty, 350 % or 300 %).
* left outside: the 500 % and 600 % caps of the trading-book excess (law čl. 109 st. 1 tač. 3–4, Odluka čl. 6
  st. 3 tač. 3–4) apply only within that exception, which the collision points exclude; the 600 % is an
  aggregate over all excesses (computed).
* exceptions read article by article: in the law only čl. 109 st. 1 carves cases out of čl. 107 (searched
  "107", "izuze", "velik", "Vlad"; čl. 106 defines exposure and large exposure, čl. 108 requires the board's
  consent, čl. 110 is about persons in a special relationship); čl. 109 st. 5 lets the Agency prescribe the
  method and the sum of large exposures, not exemptions from čl. 107 st. 1, so no `yields` is set; čl. 292a
  (nine months to align) is the Odluka's day of application, a restriction. In the Odluka: čl. 6 st. 3 and
  čl. 11 for its own limit; čl. 1 st. 3 is a gap rule (law and other bylaws for what the Odluka does not
  define), no clause by which the law's limit yields; čl. 7 st. 1 a restriction.
* priority data: law against bylaw.

Results: 32 entries over 32 grid points (both orders): the law's 25 % limit against čl. 11 tač. 1 (350 % from
11. 11. 2026, 300 % before) and tač. 4 wherever there is no trading-book excess (8 points); the law's 15 % limit
against the same three permissions wherever the exposure is an unsecured credit claim, with or without a
trading-book excess (čl. 109 st. 1 is not read as an exception of st. 2; 8 points). Nothing between the
Odluka's own norms (its 25 % limit, exemptions and aggregate are compatible), and nothing for an exposure of
neither kind. Four entries are carried by `collide_of_found` to `GenuineConflictAt` (law against bylaw,
`unsettled_of_rank_ne`): `genuine_government` (a 0 %-weighted claim on the RS Government from 11. 11. 2026),
`genuine_government300` (before), `genuine_guaranteed` (a tač. 4 exposure), `genuine_unsecured` (against the
15 % limit). With a trading-book excess the law's 25 % limit is defeated (`exception_tradingBook`). Repaired
control: Odluka čl. 11 without tač. 1 and 4 (those exposures under čl. 6 st. 1) is verified clean for every
value (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0114

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- An RS bank's exposure to one person (restrictions in the header). Yes/no fields are 0 (no) or 1 and more
(yes). -/
structure Exposure where
  /-- 1: a 0 %-weighted claim on the Council of Ministers or the RS, FBiH or Brčko Government (Odluka čl. 11
  tač. 1, in the čl. 6 st. 4 aggregate); 2: a tač. 4 exposure outside the aggregate; other: neither. -/
  kind : Nat
  /-- A credit claim not secured by collateral (law čl. 107 st. 2). -/
  unsecured : Nat
  /-- The excess comes wholly from the trading book, conditions of law čl. 109 st. 1 met. -/
  trading : Nat
  /-- The day is before 11. 11. 2026 (Odluka čl. 6 st. 4 with 300 %, before 103/26). -/
  before103 : Nat
  deriving DecidableEq, Repr

def flag : String := "da/ne (0/1)"
def category : String := "vrsta (1 potraživanje od vlade iz čl. 6 st. 4, 2 izloženost iz čl. 11 tač. 4, ostalo)"

def exposures : Reading Exposure where
  measures := [{ name := "vrsta izloženosti (čl. 11 tač. 1 i 4 Odluke)", unit := category },
               { name := "kreditno potraživanje neobezbijeđeno kolateralom (čl. 107 st. 2)", unit := flag },
               { name := "prekoračenje iz knjige trgovanja (čl. 109 st. 1)", unit := flag },
               { name := "prije 11. 11. 2026 (čl. 6 st. 4: 300 %)", unit := flag }]
  read s i := match i with
    | 0 => s.kind
    | 1 => s.unsecured
    | 2 => s.trading
    | 3 => s.before103
    | _ => 0
  build x := ⟨x 0, x 1, x 2, x 3⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | 2, _ => rfl
    | 3, _ => rfl
    | n + 4, hi => simp at hi; omega

def isKind (k : Nat) : Condition := .atom (.cmp 0 .eq k category)
def yes (i : Nat) : Condition := .atom (.cmp i .ge 1 flag)

def zb (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

def odluka (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Odluka o velikim izloženostima",
    gazette := "Službeni glasnik Republike Srpske 106/25, 103/26", article }

/-- Conduct: the exposure in basis points of Tier 1 capital, rounded up. -/
abbrev O := PermOutcomes.bounds

def limit25 : Bound := ⟨0, some 2500⟩
def limit15 : Bound := ⟨0, some 1500⟩
def limit350 : Bound := ⟨0, some 35000⟩
def limit300 : Bound := ⟨0, some 30000⟩
def unbounded : Bound := ⟨0, none⟩

/-- A norm of either act on the grid: its own conditions `c` (= `p`), its exceptions as a condition `e`
(= `q`), its stance and bound. -/
def mk (src : Source) (st : Stance) (out : Bound) (p : Exposure → Prop) (excs : List (Exception Exposure))
    (c e : Condition) (hp : ∀ s, p s ↔ c.Holds (exposures.read s))
    (he : ∀ s, (∀ x ∈ excs, ¬ x.holds s) ↔ ¬ e.Holds (exposures.read s)) :
    MixedThresholdNorm Exposure Nat Bound O exposures where
  norm := { source := src, scope := p, exceptions := excs, deontic := st.deontic fun _ c => out.Allows c }
  when := .and c (.not e)
  stance := st
  out := out
  applies_iff s := by
    show (p s ∧ ∀ x ∈ excs, ¬ x.holds s) ↔ (c.Holds (exposures.read s) ∧ ¬ e.Holds (exposures.read s))
    rw [hp, he]
  deontic_eq := rfl

theorem exc_none (s : Exposure) : (∀ x ∈ ([] : List (Exception Exposure)), ¬ x.holds s) ↔
    ¬ (Condition.not .always).Holds (exposures.read s) := by
  simp only [List.not_mem_nil, false_implies, implies_true, Condition.Holds]
  exact ⟨fun _ h => h trivial, fun _ => trivial⟩

/-- ZB RS čl. 109 st. 1 (quoted in the header): the trading-book excess. -/
def lawTrading : Exception Exposure := { source := zb "čl. 109 st. 1", holds := fun s => 1 ≤ s.trading }
/-- Odluka čl. 6 st. 3: the same trading-book exception for the Odluka's own limit. -/
def odlukaTrading : Exception Exposure := { source := odluka "čl. 6 st. 3", holds := fun s => 1 ≤ s.trading }
/-- Odluka čl. 11 tač. 1: the government claims (here: those in the čl. 6 st. 4 aggregate). -/
def exempt1 : Exception Exposure := { source := odluka "čl. 11 tač. 1", holds := fun s => s.kind = 1 }
/-- Odluka čl. 11 tač. 4: other exposures to, or guaranteed by, the persons of tač. 1 and 2. -/
def exempt4 : Exception Exposure := { source := odluka "čl. 11 tač. 4", holds := fun s => s.kind = 2 }

theorem exc_law (s : Exposure) : (∀ x ∈ [lawTrading], ¬ x.holds s) ↔ ¬ (yes 2).Holds (exposures.read s) := by
  simp only [List.mem_singleton, forall_eq, lawTrading, yes, Condition.Holds, Atom.Holds, Cmp.Holds, exposures]

theorem exc_odluka (s : Exposure) : (∀ x ∈ [exempt1, exempt4, odlukaTrading], ¬ x.holds s) ↔
    ¬ (Condition.or (isKind 1) (.or (isKind 2) (yes 2))).Holds (exposures.read s) := by
  simp only [List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq,
    exempt1, exempt4, odlukaTrading, isKind, yes, Condition.Holds, Atom.Holds, Cmp.Holds, exposures, not_or]

/-- ZB RS čl. 107 st. 1: at most 25 % of Tier 1, unless čl. 109 st. 1 applies. -/
def law25 := mk (zb "čl. 107 st. 1") .duty limit25 (fun _ => True) [lawTrading] .always (yes 2)
  (fun _ => Iff.rfl) exc_law
/-- ZB RS čl. 107 st. 2: unsecured credit claims at most 15 % of Tier 1. -/
def law15 := mk (zb "čl. 107 st. 2") .duty limit15 (fun s => 1 ≤ s.unsecured) [] (yes 1) (.not .always)
  (fun _ => Iff.rfl) exc_none
/-- Odluka čl. 6 st. 1: at most 25 % of Tier 1, unless čl. 11 tač. 1 or 4 or čl. 6 st. 3 applies. -/
def odluka25 := mk (odluka "čl. 6 st. 1") .duty limit25 (fun _ => True) [exempt1, exempt4, odlukaTrading]
  .always (.or (isKind 1) (.or (isKind 2) (yes 2))) (fun _ => Iff.rfl) exc_odluka
/-- Odluka čl. 11 tač. 1 read with čl. 6 st. 4 (from 11. 11. 2026): exempt from 25 %, allowed up to 350 %. -/
def exemptGov := mk (odluka "čl. 11 tač. 1") .permission limit350 (fun s => s.kind = 1 ∧ ¬ 1 ≤ s.before103) []
  (.and (isKind 1) (.not (yes 3))) (.not .always) (fun _ => Iff.rfl) exc_none
/-- The same before 11. 11. 2026: allowed up to 300 %. -/
def exemptGov300 := mk (odluka "čl. 11 tač. 1 (300 %)") .permission limit300
  (fun s => s.kind = 1 ∧ 1 ≤ s.before103) [] (.and (isKind 1) (yes 3)) (.not .always) (fun _ => Iff.rfl) exc_none
/-- Odluka čl. 11 tač. 4: exempt from 25 %, under no other limit of the Odluka (outside the aggregate). -/
def exemptGuaranteed := mk (odluka "čl. 11 tač. 4") .permission unbounded (fun s => s.kind = 2) [] (isKind 2)
  (.not .always) (fun _ => Iff.rfl) exc_none
/-- Odluka čl. 6 st. 4 (103/26, from 11. 11. 2026): the aggregate, here this exposure, at most 350 %. -/
def aggregate := mk (odluka "čl. 6 st. 4") .duty limit350 (fun s => s.kind = 1 ∧ ¬ 1 ≤ s.before103) []
  (.and (isKind 1) (.not (yes 3))) (.not .always) (fun _ => Iff.rfl) exc_none
/-- Odluka čl. 6 st. 4 before 103/26: at most 300 %. -/
def aggregate300 := mk (odluka "čl. 6 st. 4 (300 %)") .duty limit300 (fun s => s.kind = 1 ∧ 1 ≤ s.before103) []
  (.and (isKind 1) (yes 3)) (.not .always) (fun _ => Iff.rfl) exc_none

def norms : List (MixedThresholdNorm Exposure Nat Bound O exposures) :=
  [law25, law15, odluka25, exemptGov, exemptGov300, exemptGuaranteed, aggregate, aggregate300]

theorem search : checkOverlaps (mixedSchedule O exposures norms) =
    .found [([1, 0, 0, 0], "čl. 107 st. 1", "čl. 11 tač. 1"),
            ([1, 0, 0, 0], "čl. 11 tač. 1", "čl. 107 st. 1"),
            ([1, 0, 0, 1], "čl. 107 st. 1", "čl. 11 tač. 1 (300 %)"),
            ([1, 0, 0, 1], "čl. 11 tač. 1 (300 %)", "čl. 107 st. 1"),
            ([1, 1, 0, 0], "čl. 107 st. 1", "čl. 11 tač. 1"),
            ([1, 1, 0, 0], "čl. 107 st. 2", "čl. 11 tač. 1"),
            ([1, 1, 0, 0], "čl. 11 tač. 1", "čl. 107 st. 1"),
            ([1, 1, 0, 0], "čl. 11 tač. 1", "čl. 107 st. 2"),
            ([1, 1, 0, 1], "čl. 107 st. 1", "čl. 11 tač. 1 (300 %)"),
            ([1, 1, 0, 1], "čl. 107 st. 2", "čl. 11 tač. 1 (300 %)"),
            ([1, 1, 0, 1], "čl. 11 tač. 1 (300 %)", "čl. 107 st. 1"),
            ([1, 1, 0, 1], "čl. 11 tač. 1 (300 %)", "čl. 107 st. 2"),
            ([1, 1, 1, 0], "čl. 107 st. 2", "čl. 11 tač. 1"),
            ([1, 1, 1, 0], "čl. 11 tač. 1", "čl. 107 st. 2"),
            ([1, 1, 1, 1], "čl. 107 st. 2", "čl. 11 tač. 1 (300 %)"),
            ([1, 1, 1, 1], "čl. 11 tač. 1 (300 %)", "čl. 107 st. 2"),
            ([2, 0, 0, 0], "čl. 107 st. 1", "čl. 11 tač. 4"),
            ([2, 0, 0, 0], "čl. 11 tač. 4", "čl. 107 st. 1"),
            ([2, 0, 0, 1], "čl. 107 st. 1", "čl. 11 tač. 4"),
            ([2, 0, 0, 1], "čl. 11 tač. 4", "čl. 107 st. 1"),
            ([2, 1, 0, 0], "čl. 107 st. 1", "čl. 11 tač. 4"),
            ([2, 1, 0, 0], "čl. 107 st. 2", "čl. 11 tač. 4"),
            ([2, 1, 0, 0], "čl. 11 tač. 4", "čl. 107 st. 1"),
            ([2, 1, 0, 0], "čl. 11 tač. 4", "čl. 107 st. 2"),
            ([2, 1, 0, 1], "čl. 107 st. 1", "čl. 11 tač. 4"),
            ([2, 1, 0, 1], "čl. 107 st. 2", "čl. 11 tač. 4"),
            ([2, 1, 0, 1], "čl. 11 tač. 4", "čl. 107 st. 1"),
            ([2, 1, 0, 1], "čl. 11 tač. 4", "čl. 107 st. 2"),
            ([2, 1, 1, 0], "čl. 107 st. 2", "čl. 11 tač. 4"),
            ([2, 1, 1, 0], "čl. 11 tač. 4", "čl. 107 st. 2"),
            ([2, 1, 1, 1], "čl. 107 st. 2", "čl. 11 tač. 4"),
            ([2, 1, 1, 1], "čl. 11 tač. 4", "čl. 107 st. 2")] := by decide

/-! ### Certificates -/

/-- A 0 %-weighted claim on a government of čl. 6 st. 4, from 11. 11. 2026: **the grid entry is a collision**, carried by the library. -/
theorem collide_government : Collide law25.norm exemptGov.norm (exposures.build (Logic.vecFun [1, 0, 0, 0])) := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search
    (List.Mem.head _)
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    rcases hb with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- The same before 11. 11. 2026 (the 300 % text). -/
theorem collide_government300 : Collide law25.norm exemptGov300.norm (exposures.build (Logic.vecFun [1, 0, 0, 1])) := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    rcases hb with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- A tač. 4 exposure outside the aggregate. -/
theorem collide_guaranteed : Collide law25.norm exemptGuaranteed.norm (exposures.build (Logic.vecFun [2, 0, 0, 0])) := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))))))))))))))))
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    rcases hb with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- An unsecured government claim against the 15 % limit of the law. -/
theorem collide_unsecured : Collide law15.norm exemptGov.norm (exposures.build (Logic.vecFun [1, 1, 0, 0])) := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _))))))
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    rcases hb with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- What the collisions are: the permissions allow 350 % (35 000 basis points), 300 % and any share, the law at
most 25 % (and 15 % unsecured). -/
theorem witness_conduct : limit350.Allows 35000 ∧ limit300.Allows 30000 ∧ unbounded.Allows 100000 ∧
    ¬ limit25.Allows 30000 ∧ ¬ limit25.Allows 100000 ∧ ¬ limit15.Allows 30000 := by
  simp [limit350, limit300, unbounded, limit25, limit15, Bound.Allows]

/-- Law against bylaw, neither yielding: never settled (`unsettled_of_rank_ne`). -/
theorem unsettled (n : MixedThresholdNorm Exposure Nat Bound O exposures) (hr : n.norm.source.rank = .bylaw)
    (hy : ¬ n.norm.yields law25.norm.source) (hy' : ¬ n.norm.yields law15.norm.source) :
    (¬ Settled law25.norm n.norm ∧ ¬ Settled n.norm law25.norm) ∧
      (¬ Settled law15.norm n.norm ∧ ¬ Settled n.norm law15.norm) :=
  ⟨unsettled_of_rank_ne (by rw [hr]; decide) (fun h => h) hy,
   unsettled_of_rank_ne (by rw [hr]; decide) (fun h => h) hy'⟩

/-- **Genuine at the grid points.** -/
theorem genuine_government :
    GenuineConflictAt law25.norm exemptGov.norm (exposures.build (Logic.vecFun [1, 0, 0, 0])) :=
  BihLaw.Search.Candidate.genuine ⟨_, collide_government⟩ (unsettled exemptGov rfl id id).1.1
    (unsettled exemptGov rfl id id).1.2

theorem genuine_government300 :
    GenuineConflictAt law25.norm exemptGov300.norm (exposures.build (Logic.vecFun [1, 0, 0, 1])) :=
  BihLaw.Search.Candidate.genuine ⟨_, collide_government300⟩ (unsettled exemptGov300 rfl id id).1.1
    (unsettled exemptGov300 rfl id id).1.2

theorem genuine_guaranteed :
    GenuineConflictAt law25.norm exemptGuaranteed.norm (exposures.build (Logic.vecFun [2, 0, 0, 0])) :=
  BihLaw.Search.Candidate.genuine ⟨_, collide_guaranteed⟩ (unsettled exemptGuaranteed rfl id id).1.1
    (unsettled exemptGuaranteed rfl id id).1.2

theorem genuine_unsecured :
    GenuineConflictAt law15.norm exemptGov.norm (exposures.build (Logic.vecFun [1, 1, 0, 0])) :=
  BihLaw.Search.Candidate.genuine ⟨_, collide_unsecured⟩ (unsettled exemptGov rfl id id).2.1
    (unsettled exemptGov rfl id id).2.2

theorem conflict : GenuineConflict law25.norm exemptGov.norm := ⟨_, genuine_government⟩

/-- With a trading-book excess under čl. 109 st. 1 the law's 25 % limit is defeated: no conflict there. -/
theorem exception_tradingBook : ¬ GenuineConflictAt law25.norm exemptGov.norm ⟨1, 0, 1, 0⟩ :=
  not_genuine_of_defeated (.inl ⟨lawTrading, List.Mem.head _, Nat.le_refl 1⟩)

/-! ### Repaired control: Odluka čl. 11 without tač. 1 and 4, so those exposures fall under čl. 6 st. 1 (its
only remaining exception is the trading book). -/

theorem exc_odlukaR (s : Exposure) : (∀ x ∈ [odlukaTrading], ¬ x.holds s) ↔
    ¬ (yes 2).Holds (exposures.read s) := by
  simp only [List.mem_singleton, forall_eq, odlukaTrading, yes, Condition.Holds, Atom.Holds, Cmp.Holds, exposures]

def odluka25R := mk (odluka "čl. 6 st. 1 (repaired)") .duty limit25 (fun _ => True) [odlukaTrading] .always
  (yes 2) (fun _ => Iff.rfl) exc_odlukaR

def repairedNorms : List (MixedThresholdNorm Exposure Nat Bound O exposures) :=
  [law25, law15, odluka25R, aggregate, aggregate300]

theorem repaired_check : checkOverlaps (mixedSchedule O exposures repairedNorms) = .none := by decide

/-- The repaired schedule: no two of the norms collide in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

end BihLaw.Benchmark.Bih0114
