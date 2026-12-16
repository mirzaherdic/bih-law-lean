import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0107

MH-378 (Lexifina 8c), re-encoding 2 of 3: a certified permission conflict encoded afresh from the
corpus text into the threshold grid's permission adapter with **bounds** (`PermOutcomes.bounds`),
written before the existing modules of BIH-0107 were opened.

Acts read (`corpus/fbih/zakon-o-bankama`, `corpus/fbih/odluka-o-velikim-izlozenostima`): Zakon o
bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26) and the Banking Agency's Odluka o velikim
izloženostima (Službene novine Federacije BiH 98/25), adopted under čl. 89 and 90 of the law.

ZoB čl. 90 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene
tehnika smanjenja kreditnog rizika ne smije prelaziti 25% osnovnog kapitala banke."

ZoB čl. 90 st. 3: "Banka može u izuzetnom slučaju prekoračiti ograničenja iz stava (1) ovog člana za
izloženosti u knjizi trgovanja ako su ispunjeni sljedeći uslovi: …" (tač. a–d).

ZoB čl. 90 st. 7: "Agencija propisuje bliže uslove i način izračuna velike izloženosti kao i zbir
svih najvećih dozvolјenih izloženosti banke."

Odluka čl. 9 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene
tehnika smanjenja kreditnog rizika u skladu sa čl. od 13. do 16. ove odluke ne smije prelaziti 25%
njenog osnovnog kapitala." St. 3: the same trading-book exception as the law's st. 3. St. 4: "Zbir
izloženosti prema Vijeću ministara BiH, Vladi FBiH, Vladi RS-a i Vladi Brčko Distrikta ne smije
prelaziti 300% osnovnog kapitala banke."

Odluka čl. 14: "Izloženosti koje su izuzete od primjene člana 9. stava (1) ove odluke su: … b) stavke
imovine koje predstavljaju potraživanja od Vlade FBiH, Vlade Republike Srpske, Vlade Distrikta Brčko,
kojima se u skladu sa članom 55. Odluke o izračunavanju kapitala banke, dodjeljuje ponder rizika 0%;"

Kept explicit:
* scope: an FBiH bank (Odluka čl. 1 st. 2) and its exposure, after credit risk mitigation, to one
  person (a government is one person here). Situation type restrictions, the same for every norm:
  the exposure falls under no other point of Odluka čl. 14 (a, c–i: central governments and banks,
  international organisations, guarantees, collateral, unused credit lines …), and the bank has no
  other exposure in the čl. 9 st. 4 aggregate (so the aggregate equals this exposure). Both are left
  out because the grid takes only constant outcomes: with other exposures in the aggregate, the
  room under 300 % is computed (300 % minus the others).
* conduct: the exposure the bank holds, as a share of its Tier 1 capital (osnovni kapital) in basis
  points **rounded up**. For "ne smije prelaziti" against whole basis points this is exact: a share
  above 25 % rounds up to more than 2 500, and a share of at most 25 % to at most 2 500.
* two yes/no measures (0 = no, 1 = yes): the exposure is a 0 %-weighted claim on the FBiH, RS or
  Brčko Government (Odluka čl. 14 tač. b; whether čl. 55 of the capital decision gives it 0 % is the
  flag, that decision is not encoded); and the excess comes wholly from the trading book with the
  conditions of čl. 90 st. 3 met (law) / čl. 9 st. 3 (Odluka).
* norms: the law's limit (a duty, `⟨0, some 2500⟩`), with st. 3 as an `Exception`; the Odluka's own
  limit (čl. 9 st. 1, same bound), with čl. 14 tač. b and čl. 9 st. 3 as `Exception`s; čl. 14 tač. b
  as a **permission**, read with čl. 9 st. 4: it lifts the 25 % limit, and what the Odluka then still
  allows is up to 300 % (`⟨0, some 30000⟩`); and čl. 9 st. 4 itself (a duty, `⟨0, some 30000⟩`).
* exceptions read article by article: in the law, only čl. 90 st. 3 carves cases out of st. 1
  (searched for "čl. 90", "izuze", "velik… izlo", "Vlad", "ponder": čl. 28 st. 1 tač. e, 89, 91, 92,
  162 refer to the limit without exempting anything). čl. 90 st. 7 lets the Agency prescribe "bliže
  uslove i način izračuna" and the sum of the largest exposures; it is not a clause by which st. 1
  yields to the Agency's exemptions, so no `yields` is set (the finding's reading).

Results: the grid finds the law's 25 % limit against čl. 14 tač. b at the point "government claim,
no trading-book excess" (both orders), and nothing else: the Odluka is consistent with itself (its
25 % limit and the 300 % aggregate are compatible bounds) and with the law everywhere but there.
The entry is carried by `collide_of_found` to `GenuineConflictAt` (`genuine`: law against bylaw,
`unsettled_of_rank_ne`). With a trading-book excess the law's limit is defeated
(`exception_tradingBook`). Repaired control: čl. 14 without tač. b (the claims under čl. 9 st. 1) is
verified clean for every value (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0107

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- An FBiH bank's exposure to one person (restrictions in the header). -/
structure Exposure where
  /-- 1 or more: a 0 %-weighted claim on the FBiH, RS or Brčko Government (Odluka čl. 14 tač. b). -/
  entityGovernment : Nat
  /-- 1 or more: the excess comes wholly from the trading book, conditions of čl. 90 st. 3 met. -/
  tradingBook : Nat
  deriving DecidableEq, Repr

def flagUnit : String := "da (1) / ne (0)"
def government : Measure :=
  { name := "potraživanje od Vlade FBiH, RS ili Brčko Distrikta s ponderom 0 % (čl. 14 tač. b)", unit := flagUnit }
def trading : Measure := { name := "prekoračenje iz knjige trgovanja (čl. 90 st. 3)", unit := flagUnit }

def exposures : Reading Exposure where
  measures := [government, trading]
  read s i := match i with
    | 0 => s.entityGovernment
    | 1 => s.tradingBook
    | _ => 0
  build x := ⟨x 0, x 1⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | n + 2, hi => simp at hi; omega

/-- The yes/no measure `i` says yes. -/
def yes (i : Nat) : Condition := .atom (.cmp i .ge 1 flagUnit)

def zob (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odluka (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o velikim izloženostima",
    gazette := "Službene novine Federacije BiH 98/25", article }

/-- Conduct: the exposure in basis points of Tier 1 capital, rounded up. -/
abbrev O := PermOutcomes.bounds

/-- 25 % and 300 % of Tier 1 capital, in basis points. -/
def limit25 : Bound := ⟨0, some 2500⟩
def limit300 : Bound := ⟨0, some 30000⟩

/-- ZoB čl. 90 st. 3 (quoted in the header): the trading-book excess. -/
def lawTradingBook : Exception Exposure := { source := zob "čl. 90 st. 3", holds := fun s => 1 ≤ s.tradingBook }

/-- Odluka čl. 9 st. 3: the same trading-book exception for the Odluka's own limit. -/
def bylawTradingBook : Exception Exposure :=
  { source := odluka "čl. 9 st. 3", holds := fun s => 1 ≤ s.tradingBook }

/-- Odluka čl. 14 tač. b: government claims exempt from čl. 9 st. 1. -/
def governmentExempt : Exception Exposure :=
  { source := odluka "čl. 14 tač. b", holds := fun s => 1 ≤ s.entityGovernment }

/-- ZoB čl. 90 st. 1: at most 25 % of Tier 1, unless st. 3 applies. -/
def lawLimit : ThresholdNorm Exposure Nat Bound O.toOutcomes exposures where
  norm := { source := zob "čl. 90 st. 1", scope := fun _ => True, exceptions := [lawTradingBook],
            deontic := .duty fun _ c => limit25.Allows c }
  when := .not (yes 1)
  out := limit25
  applies_iff s := by
    simp only [Norm.applies, List.mem_singleton, forall_eq, lawTradingBook, Condition.Holds,
      Atom.Holds, Cmp.Holds, yes, exposures, true_and]
  deontic_eq := rfl

/-- Odluka čl. 9 st. 1: at most 25 % of Tier 1, unless čl. 14 tač. b or čl. 9 st. 3 applies. -/
def bylawLimit : ThresholdNorm Exposure Nat Bound O.toOutcomes exposures where
  norm := { source := odluka "čl. 9 st. 1", scope := fun _ => True,
            exceptions := [governmentExempt, bylawTradingBook],
            deontic := .duty fun _ c => limit25.Allows c }
  when := .and (.not (yes 0)) (.not (yes 1))
  out := limit25
  applies_iff s := by
    simp only [Norm.applies, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false,
      forall_eq_or_imp, forall_eq, governmentExempt, bylawTradingBook, Condition.Holds, Atom.Holds,
      Cmp.Holds, yes, exposures, true_and]
  deontic_eq := rfl

/-- Odluka čl. 14 tač. b read with čl. 9 st. 4: a 0 %-weighted claim on an entity government is
exempt from the 25 % limit; what the Odluka then allows is an exposure up to 300 % of Tier 1. -/
def exemption : PermissionNorm Exposure Nat Bound O exposures where
  norm := { source := odluka "čl. 14 tač. b", scope := fun s => 1 ≤ s.entityGovernment,
            deontic := .permission fun _ c => limit300.Allows c }
  when := yes 0
  out := limit300
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- Odluka čl. 9 st. 4: the exposures to the Council of Ministers and the three governments together
at most 300 % of Tier 1 (here: this exposure alone, by the situation type). -/
def aggregate : ThresholdNorm Exposure Nat Bound O.toOutcomes exposures where
  norm := { source := odluka "čl. 9 st. 4", scope := fun s => 1 ≤ s.entityGovernment,
            deontic := .duty fun _ c => limit300.Allows c }
  when := yes 0
  out := limit300
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def norms : List (MixedThresholdNorm Exposure Nat Bound O exposures) :=
  [lawLimit.toMixed, bylawLimit.toMixed, exemption.toMixed, aggregate.toMixed]

theorem search : checkOverlaps (mixedSchedule O exposures norms) =
    .found [([1, 0], "čl. 90 st. 1", "čl. 14 tač. b"),
            ([1, 0], "čl. 14 tač. b", "čl. 90 st. 1")] := by decide

/-- The grid point as a situation: a 0 %-weighted claim on an entity government, no trading-book
excess. -/
def point : Exposure := exposures.build (Logic.vecFun [1, 0])

/-- **The grid entry is a collision**, carried by the library. -/
theorem collide : Collide lawLimit.norm exemption.norm point := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search (List.Mem.head _)
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- What the collision is: the permission allows 300 % of Tier 1 (30 000 basis points), the law at
most 25 %. -/
theorem witness_conduct : limit300.Allows 30000 ∧ ¬ limit25.Allows 30000 := by
  simp only [limit300, limit25, Bound.Allows, Option.some.injEq, forall_eq']
  omega

/-- Law against bylaw, neither yielding: never settled (`unsettled_of_rank_ne`). -/
theorem unsettled : ¬ Settled lawLimit.norm exemption.norm ∧ ¬ Settled exemption.norm lawLimit.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **Genuine at the grid point.** -/
theorem genuine : GenuineConflictAt lawLimit.norm exemption.norm point :=
  BihLaw.Search.Candidate.genuine ⟨point, collide⟩ unsettled.1 unsettled.2

theorem conflict : GenuineConflict lawLimit.norm exemption.norm := ⟨point, genuine⟩

/-- With a trading-book excess under čl. 90 st. 3 the law's limit is defeated: no conflict there. -/
theorem exception_tradingBook : ¬ GenuineConflictAt lawLimit.norm exemption.norm ⟨1, 1⟩ :=
  not_genuine_of_defeated (.inl ⟨lawTradingBook, List.Mem.head _, Nat.le_refl 1⟩)

/-- Repaired control: čl. 14 without tač. b, so the government claims fall under čl. 9 st. 1 (its
only remaining exception is the trading book). -/
def bylawLimitRepaired : ThresholdNorm Exposure Nat Bound O.toOutcomes exposures where
  norm := { source := odluka "čl. 9 st. 1 (repaired)", scope := fun _ => True,
            exceptions := [bylawTradingBook], deontic := .duty fun _ c => limit25.Allows c }
  when := .not (yes 1)
  out := limit25
  applies_iff s := by
    simp only [Norm.applies, List.mem_singleton, forall_eq, bylawTradingBook, Condition.Holds,
      Atom.Holds, Cmp.Holds, yes, exposures, true_and]
  deontic_eq := rfl

def repairedNorms : List (MixedThresholdNorm Exposure Nat Bound O exposures) :=
  [lawLimit.toMixed, bylawLimitRepaired.toMixed, aggregate.toMixed]

theorem repaired_check : checkOverlaps (mixedSchedule O exposures repairedNorms) = .none := by decide

/-- The repaired schedule: no two of the norms collide in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

end BihLaw.Benchmark.Bih0107
