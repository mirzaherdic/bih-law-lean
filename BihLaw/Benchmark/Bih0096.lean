import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0096

MH-384 (Lexifina 8d): a certified permission conflict encoded afresh from the corpus text into the
threshold grid's permission adapter with **bounds** (`PermOutcomes.bounds`), written before the existing
modules of BIH-0096 were opened. It is the first range read as a permission against a range duty (MH-378
used bounds only for a permission with an upper bound, BIH-0107).

Act read (`corpus/fbih/zakon-o-bankama`): Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25,
59/26; amendments applied by hand, `meta.json`).

čl. 243 st. 1: "Novčanom kaznom od 10.000,00 KM do 50.000,00 KM kaznit će se za prekršaj drugo pravno
lice ako: … d) stekne dionice banke na način suprotno odredbi člana 29. st. (1), (2) i (5) ovog zakona;"
St. 2: "Za prekršaje iz stava (1) ovog člana kaznit će se odgovorno lice iz pravnog lica novčanom kaznom
od 2.000,00 KM do 10.000,00 KM."

čl. 246 st. 1: "Za prekršaj kaznit će se dioničar banke koji je pravno lice ako stekne dionice banke ili
postupi suprotno odredbi člana 29. st. (1), (2) i (5) ovog zakona ili ako ne postupi po nalogu Agencije
iz člana 37. st. (1) i (2) ovog zakona novčanom kaznom od 10.000,00 KM do 50.000,00 KM." St. 2: "Za
prekršaj kaznit će se odgovorno lice pravnog lica koji počini prekršaj iz stava (1) ovoga člana novčanom
kaznom od 1.000,00 KM do 5.000,00 KM."

Kept explicit:
* situation: the responsible person of a legal person that acquired a bank's shares contrary to čl. 29
  st. (1), (2) or (5). Situation type restriction, the same for both norms: the offence is that
  acquisition (the order of čl. 37, in čl. 243 st. 1 tač. f and čl. 246 st. 1, is left out). The acquirer
  is then a shareholder of the bank ("dioničar banke", čl. 246 st. 1).
* "drugo pravno lice" (čl. 243 st. 1). Read here as a legal person other than the bank concerned: the
  same paragraph calls the custodian of čl. 25 st. (2) "drugo pravno lice (skrbnik)", and custodians can
  be banks ("banka skrbnik", AML law čl. 5 st. 1 tač. j). The other reading, a legal person that is not a
  bank (čl. 240 and 241 fine banks), makes čl. 243 the narrower provision; it is shown at the end, with a
  yes/no measure "the acquirer is itself a bank" that only that reading names.
* conduct: the fine imposed on the responsible person, in **fening** (2.000,00 KM = 200 000).
* outcomes: čl. 243 st. 2 as a duty `⟨200 000, some 1 000 000⟩`; čl. 246 st. 2 read two ways: as a duty
  `⟨100 000, some 500 000⟩` (a fine in that range is required), and as a **permission** of the same range
  (each fine in it may be imposed). "od … do …" is read inclusive at both ends.
* priority data: two provisions of one act (same `source.act`, no `posterior`), no `yields` or
  `overrides` (čl. 247 st. 2 keeps liability under other laws; it orders nothing within this law).
* exceptions read article by article: none. čl. 240–248 were read; no provision excepts a case from
  čl. 243 st. 2 or čl. 246 st. 2 (čl. 240 st. 3 doubles fines for repeat offences of banks only).

Results: as two duties the ranges are compatible (2.000–5.000 KM meets both): the grid answers `none`,
verified for every value (`duties_compatible`). With čl. 246 st. 2 read as a permission the grid finds
the pair at the only grid point (both orders): it allows 1.000 KM, which čl. 243 st. 2 does not make
lawful (`witness_fine`); carried to `GenuineConflictAt` (`genuine`, `unsettled_within_act`, equal
conditions). Under the other reading of "drugo pravno lice" the same entry is **settled** by specialis
(`settled_nonBank`), so the finding depends on that reading. Repaired control: čl. 246 st. 2 with čl.
243's range is verified clean for every value under the permission reading (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0096

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- The responsible person of a legal person that acquired a bank's shares contrary to čl. 29
(restriction in the header). -/
structure Offence where
  /-- 1 or more: the acquiring legal person is itself a bank (named only by the other reading). -/
  bank : Nat
  deriving DecidableEq, Repr

def flagUnit : String := "da (1) / ne (0)"
def acquirerBank : Measure := { name := "sticalac je banka", unit := flagUnit }

def offences : Reading Offence where
  measures := [acquirerBank]
  read s i := match i with
    | 0 => s.bank
    | _ => 0
  build x := ⟨x 0⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | n + 1, hi => simp at hi

def zob (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- Conduct: the fine in fening. -/
abbrev O := PermOutcomes.bounds

def range243 : Bound := ⟨200000, some 1000000⟩
def range246 : Bound := ⟨100000, some 500000⟩

/-- čl. 243 st. 2 (with st. 1 tač. d): a fine of 2.000–10.000 KM. -/
def fine243 : ThresholdNorm Offence Nat Bound O.toOutcomes offences where
  norm := { source := zob "čl. 243 st. 2", scope := fun _ => True,
            deontic := .duty fun _ c => range243.Allows c }
  when := .always
  out := range243
  applies_iff _ := ⟨fun _ => trivial, fun _ => ⟨trivial, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- čl. 246 st. 2 (with st. 1) read as a duty: a fine of 1.000–5.000 KM is required. -/
def fine246 : ThresholdNorm Offence Nat Bound O.toOutcomes offences where
  norm := { source := zob "čl. 246 st. 2", scope := fun _ => True,
            deontic := .duty fun _ c => range246.Allows c }
  when := .always
  out := range246
  applies_iff _ := ⟨fun _ => trivial, fun _ => ⟨trivial, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- čl. 246 st. 2 read as a permission: any fine of 1.000–5.000 KM may be imposed. -/
def may246 : PermissionNorm Offence Nat Bound O offences where
  norm := { source := zob "čl. 246 st. 2", scope := fun _ => True,
            deontic := .permission fun _ c => range246.Allows c }
  when := .always
  out := range246
  applies_iff _ := ⟨fun _ => trivial, fun _ => ⟨trivial, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-! ## Reading 1: two range duties -/

def dutyNorms : List (MixedThresholdNorm Offence Nat Bound O offences) := [fine243.toMixed, fine246.toMixed]

theorem duties_search : checkOverlaps (mixedSchedule O offences dutyNorms) = .none := by decide

/-- **Verified: compatible.** Read as two duties, the ranges never collide (a fine of 2.000–5.000 KM
honours both). -/
theorem duties_compatible : ∀ a ∈ dutyNorms, ∀ b ∈ dutyNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision duties_search

/-! ## Reading 2: čl. 246's range as a permission -/

def norms : List (MixedThresholdNorm Offence Nat Bound O offences) := [fine243.toMixed, may246.toMixed]

theorem search : checkOverlaps (mixedSchedule O offences norms) =
    .found [([0], "čl. 243 st. 2", "čl. 246 st. 2"), ([0], "čl. 246 st. 2", "čl. 243 st. 2")] := by
  decide

def point : Offence := offences.build (Logic.vecFun [0])

/-- **The grid entry is a collision**, carried by the library. -/
theorem collide : Collide fine243.norm may246.norm point := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search (List.Mem.head _)
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- What the collision is: the permission allows a fine of 1.000 KM, below čl. 243's minimum. -/
theorem witness_fine : range246.Allows 100000 ∧ ¬ range243.Allows 100000 := by
  simp only [range246, range243, Bound.Allows, Option.some.injEq, forall_eq']
  omega

/-- One act, the same conditions (both cover every such offence), no clause on priority. -/
theorem unsettled : ¬ Settled fine243.norm may246.norm ∧ ¬ Settled may246.norm fine243.norm :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    (fun _ h => h)

/-- **Genuine at the grid point.** -/
theorem genuine : GenuineConflictAt fine243.norm may246.norm point :=
  BihLaw.Search.Candidate.genuine ⟨point, collide⟩ unsettled.1 unsettled.2

theorem conflict : GenuineConflict fine243.norm may246.norm := ⟨point, genuine⟩

/-! ## The other reading of "drugo pravno lice": a legal person that is not a bank -/

/-- čl. 243 st. 2 under the other reading: only where the acquirer is not a bank. -/
def fine243NonBank : ThresholdNorm Offence Nat Bound O.toOutcomes offences where
  norm := { source := zob "čl. 243 st. 2", scope := fun s => s.bank = 0,
            deontic := .duty fun _ c => range243.Allows c }
  when := .not (.atom (.cmp 0 .ge 1 flagUnit))
  out := range243
  applies_iff s := by
    simp only [Norm.applies, List.not_mem_nil, false_implies, implies_true, and_true,
      Condition.Holds, Atom.Holds, Cmp.Holds, offences]
    omega
  deontic_eq := rfl

def nonBankNorms : List (MixedThresholdNorm Offence Nat Bound O offences) :=
  [fine243NonBank.toMixed, may246.toMixed]

/-- The grid still finds the pair where the acquirer is not a bank. -/
theorem nonBank_search : checkOverlaps (mixedSchedule O offences nonBankNorms) =
    .found [([0], "čl. 243 st. 2", "čl. 246 st. 2"), ([0], "čl. 246 st. 2", "čl. 243 st. 2")] := by
  decide

/-- But čl. 243 is then strictly narrower within the same act: *lex specialis* settles the pair. -/
theorem settled_nonBank : Settled fine243NonBank.norm may246.norm :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨⟨1⟩, trivial, fun h => nomatch h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_nonBank : ¬ GenuineConflict fine243NonBank.norm may246.norm :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_nonBank)

/-! ## Repaired control -/

/-- čl. 246 st. 2 with čl. 243's range, still read as a permission. -/
def may246Repaired : PermissionNorm Offence Nat Bound O offences where
  norm := { source := zob "čl. 246 st. 2 (repaired)", scope := fun _ => True,
            deontic := .permission fun _ c => range243.Allows c }
  when := .always
  out := range243
  applies_iff _ := ⟨fun _ => trivial, fun _ => ⟨trivial, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def repairedNorms : List (MixedThresholdNorm Offence Nat Bound O offences) :=
  [fine243.toMixed, may246Repaired.toMixed]

theorem repaired_check : checkOverlaps (mixedSchedule O offences repairedNorms) = .none := by decide

/-- The repaired pair: no collision in any situation, for any fine. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

end BihLaw.Benchmark.Bih0096
