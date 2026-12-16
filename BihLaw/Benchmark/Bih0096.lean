import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0096

MH-384 (Lexifina 8d): a certified permission conflict encoded afresh from the corpus text into the
threshold grid's permission adapter with **bounds** (`PermOutcomes.bounds`). It is the first range read as
a permission against a range duty (MH-378 used bounds only for a permission with an upper bound, BIH-0107).

The fresh encoding was committed (96c5aa3) before the existing modules were opened. It restricted the
situation type to acquisitions, which made both articles cover the same cases; under the reading of
"drugo pravno lice" the existing modules take (not a bank) čl. 243 then looked strictly narrower and lex
specialis settled the pair. That was an artefact of the restriction: in full the two articles' conditions
cross (an indirect acquirer is no "dioničar banke"; a sale without notice, čl. 29 st. 5, is no
acquisition). This version, revised after the comparison (`documentation/benchmark/mh-369b.md`, "MH-384"),
keeps those two cases as yes/no measures, and both readings of "drugo pravno lice" give a genuine conflict.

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

čl. 29 st. 1 requires prior consent for acquiring a qualifying holding "pojedinačno ili zajednički,
neposredno ili posredno"; st. 5 requires prior notice of a decision to sell, "direktnoj ili indirektnoj",
or otherwise reduce a holding.

Kept explicit:
* situation: the responsible person of a legal person that breached čl. 29 st. (1), (2) or (5) as to a
  bank's shares. Three yes/no measures: the legal person is itself a bank; it acquired **indirectly**,
  through a company it controls, so it is not itself a shareholder of the bank ("dioničar banke", čl. 246
  st. 1); the breach is a **sale** or reduction without prior notice (st. 5), not an acquisition (čl. 243
  st. 1 tač. d: "stekne"; čl. 246 st. 1: "stekne … ili postupi suprotno"). Situation type restriction, the
  same for every norm: the orders of čl. 37 (čl. 243 st. 1 tač. f, čl. 246 st. 1) and the other points of
  čl. 243 st. 1 are left out.
* "drugo pravno lice" (čl. 243 st. 1), two readings. A: a legal person other than the bank concerned (the
  fresh encoding's; the same paragraph calls the custodian of čl. 25 st. 2 "drugo pravno lice (skrbnik)",
  and custodians can be banks, "banka skrbnik", AML law čl. 5 st. 1 tač. j). B: a legal person that is not
  a bank (the existing modules'; tač. a and b, using the word "banka" and taking deposits, can only be
  committed by a non-bank, and čl. 240–241 fine banks). B is the stronger reading.
* conduct: the fine imposed on the responsible person, in **fening** (2.000,00 KM = 200 000).
* outcomes: čl. 243 st. 2 as a duty `⟨200 000, some 1 000 000⟩`; čl. 246 st. 2 read two ways: as a duty
  `⟨100 000, some 500 000⟩` (a fine in that range is required), and as a **permission** of the same range
  (each fine in it may be imposed). "od … do …" is read inclusive at both ends. The other direction
  (čl. 243's range as a permission against čl. 246's as a duty) is checked too.
* priority data: two provisions of one act (same `source.act`, no `posterior`), no `yields` or
  `overrides` (čl. 247 st. 2 keeps liability under other laws; it orders nothing within this law).
* exceptions read article by article: none. čl. 240–248 were read; no provision excepts a case from
  čl. 243 st. 2 or čl. 246 st. 2 (čl. 240 st. 3 doubles fines for repeat offences of banks only).

Results: as two duties the ranges are compatible (2.000–5.000 KM meets both): the grid answers `none`,
verified for every value (`duties_compatible`). With čl. 246 st. 2 read as a permission the grid finds the
pair at the grid point "direct acquisition by a non-bank", both orders (under reading A no rule names
the bank measure, so the grid has only its value 0 and stands for banks too): it allows 1.000 KM, which čl. 243 st. 2 does not make lawful (`witness_fine`).
Carried to `GenuineConflictAt` under both readings (`genuine`, `genuine_nonBank`: one act, crossing
conditions, `unsettled_within_act_of_incomparable`). The other direction finds 8.000 KM
(`reverse_search`). Repaired control: čl. 246 st. 2 with čl. 243's range is verified clean for every
value under the permission reading (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0096

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- The responsible person of a legal person that breached čl. 29 (restriction in the header). -/
structure Offence where
  /-- 1 or more: the legal person is itself a bank. -/
  bank : Nat
  /-- 1 or more: it acquired indirectly, through a company it controls (not itself a shareholder). -/
  indirect : Nat
  /-- 1 or more: the breach is a sale or reduction without prior notice (čl. 29 st. 5). -/
  sale : Nat
  deriving DecidableEq, Repr

def flagUnit : String := "da (1) / ne (0)"
def acquirerBank : Measure := { name := "pravno lice je banka", unit := flagUnit }
def indirectAcq : Measure := { name := "posredno sticanje (nije dioničar banke)", unit := flagUnit }
def saleSt5 : Measure := { name := "prodaja bez prethodnog obavještenja (čl. 29 st. 5)", unit := flagUnit }

def offences : Reading Offence where
  measures := [acquirerBank, indirectAcq, saleSt5]
  read s i := match i with
    | 0 => s.bank
    | 1 => s.indirect
    | 2 => s.sale
    | _ => 0
  build x := ⟨x 0, x 1, x 2⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | 2, _ => rfl
    | n + 3, hi => simp at hi; omega

/-- The yes/no measure `i` says yes. -/
def yes (i : Nat) : Condition := .atom (.cmp i .ge 1 flagUnit)

def zob (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- Conduct: the fine in fening. -/
abbrev O := PermOutcomes.bounds

def range243 : Bound := ⟨200000, some 1000000⟩
def range246 : Bound := ⟨100000, some 500000⟩

/-- čl. 243 st. 1 tač. d, reading A: an acquisition (not a sale), by any legal person other than the
bank concerned. -/
def scope243 (s : Offence) : Prop := s.sale = 0
/-- čl. 243 st. 1 tač. d, reading B: an acquisition by a legal person that is not a bank. -/
def scope243B (s : Offence) : Prop := s.bank = 0 ∧ s.sale = 0
/-- čl. 246 st. 1: a shareholder of the bank ("dioničar banke"), so not an indirect acquirer; acquisition
or sale. -/
def scope246 (s : Offence) : Prop := s.indirect = 0

def when243 : Condition := .not (yes 2)
def when243B : Condition := .and (.not (yes 0)) (.not (yes 2))
def when246 : Condition := .not (yes 1)

theorem iff243 (s : Offence) : scope243 s ↔ when243.Holds (offences.read s) := by
  simp only [scope243, when243, yes, Condition.Holds, Atom.Holds, Cmp.Holds, offences]; omega
theorem iff243B (s : Offence) : scope243B s ↔ when243B.Holds (offences.read s) := by
  simp only [scope243B, when243B, yes, Condition.Holds, Atom.Holds, Cmp.Holds, offences]; omega
theorem iff246 (s : Offence) : scope246 s ↔ when246.Holds (offences.read s) := by
  simp only [scope246, when246, yes, Condition.Holds, Atom.Holds, Cmp.Holds, offences]; omega

/-- A norm with no exceptions applies where its scope holds. -/
theorem applies_plain {n : Norm Offence Nat} (hn : n.exceptions = []) (s : Offence) :
    n.applies s ↔ n.scope s :=
  ⟨fun h => h.1, fun h => Norm.applies_of_no_exceptions hn h⟩

/-- čl. 243 st. 2 as a duty (reading A): a fine of 2.000–10.000 KM. -/
def fine243 : ThresholdNorm Offence Nat Bound O.toOutcomes offences where
  norm := { source := zob "čl. 243 st. 2", scope := scope243, deontic := .duty fun _ c => range243.Allows c }
  when := when243
  out := range243
  applies_iff s := (applies_plain rfl s).trans (iff243 s)
  deontic_eq := rfl

/-- čl. 243 st. 2 as a duty (reading B). -/
def fine243B : ThresholdNorm Offence Nat Bound O.toOutcomes offences where
  norm := { source := zob "čl. 243 st. 2", scope := scope243B,
            deontic := .duty fun _ c => range243.Allows c }
  when := when243B
  out := range243
  applies_iff s := (applies_plain rfl s).trans (iff243B s)
  deontic_eq := rfl

/-- čl. 243 st. 2 as a permission (reading B): any fine of 2.000–10.000 KM may be imposed. -/
def may243B : PermissionNorm Offence Nat Bound O offences where
  norm := { source := zob "čl. 243 st. 2", scope := scope243B,
            deontic := .permission fun _ c => range243.Allows c }
  when := when243B
  out := range243
  applies_iff s := (applies_plain rfl s).trans (iff243B s)
  deontic_eq := rfl

/-- čl. 246 st. 2 as a duty: a fine of 1.000–5.000 KM is required. -/
def fine246 : ThresholdNorm Offence Nat Bound O.toOutcomes offences where
  norm := { source := zob "čl. 246 st. 2", scope := scope246, deontic := .duty fun _ c => range246.Allows c }
  when := when246
  out := range246
  applies_iff s := (applies_plain rfl s).trans (iff246 s)
  deontic_eq := rfl

/-- čl. 246 st. 2 as a permission: any fine of 1.000–5.000 KM may be imposed. -/
def may246 : PermissionNorm Offence Nat Bound O offences where
  norm := { source := zob "čl. 246 st. 2", scope := scope246,
            deontic := .permission fun _ c => range246.Allows c }
  when := when246
  out := range246
  applies_iff s := (applies_plain rfl s).trans (iff246 s)
  deontic_eq := rfl

/-! ## Reading 1: two range duties -/

def dutyNorms : List (MixedThresholdNorm Offence Nat Bound O offences) :=
  [fine243.toMixed, fine243B.toMixed, fine246.toMixed]

theorem duties_search : checkOverlaps (mixedSchedule O offences dutyNorms) = .none := by decide

/-- **Verified: compatible.** Read as duties, the ranges never collide (a fine of 2.000–5.000 KM honours
both), under either reading of "drugo pravno lice". -/
theorem duties_compatible : ∀ a ∈ dutyNorms, ∀ b ∈ dutyNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision duties_search

/-! ## Reading 2: čl. 246's range as a permission -/

def norms : List (MixedThresholdNorm Offence Nat Bound O offences) := [fine243.toMixed, may246.toMixed]

theorem search : checkOverlaps (mixedSchedule O offences norms) =
    .found [([0, 0, 0], "čl. 243 st. 2", "čl. 246 st. 2"), ([0, 0, 0], "čl. 246 st. 2", "čl. 243 st. 2")] := by
  decide

/-- The grid point: a non-bank's direct acquisition contrary to čl. 29. -/
def point : Offence := offences.build (Logic.vecFun [0, 0, 0])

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

/-- An indirect acquisition falls under čl. 243 only; a sale without notice under čl. 246 only. -/
def indirectCase : Offence := ⟨0, 1, 0⟩
def saleCase : Offence := ⟨0, 0, 1⟩

/-- One act, crossing conditions, no clause on priority. -/
theorem unsettled : ¬ Settled fine243.norm may246.norm ∧ ¬ Settled may246.norm fine243.norm :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := indirectCase) (show indirectCase.sale = 0 from rfl)
      (fun h => nomatch (h : indirectCase.indirect = 0)))
    (not_moreSpecific_of (t := saleCase) (show saleCase.indirect = 0 from rfl)
      (fun h => nomatch (h : saleCase.sale = 0)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **Genuine at the grid point** (reading A). -/
theorem genuine : GenuineConflictAt fine243.norm may246.norm point :=
  BihLaw.Search.Candidate.genuine ⟨point, collide⟩ unsettled.1 unsettled.2

theorem conflict : GenuineConflict fine243.norm may246.norm := ⟨point, genuine⟩

/-! ## Reading B of "drugo pravno lice": a legal person that is not a bank -/

def nonBankNorms : List (MixedThresholdNorm Offence Nat Bound O offences) :=
  [fine243B.toMixed, may246.toMixed]

theorem nonBank_search : checkOverlaps (mixedSchedule O offences nonBankNorms) =
    .found [([0, 0, 0], "čl. 243 st. 2", "čl. 246 st. 2"), ([0, 0, 0], "čl. 246 st. 2", "čl. 243 st. 2")] := by
  decide

theorem collide_nonBank : Collide fine243B.norm may246.norm point := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found nonBank_search (List.Mem.head _)
  simp only [nonBankNorms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- The conditions still cross (a bank's direct acquisition and a sale fall under čl. 246 only, an
indirect acquisition by a non-bank under čl. 243 only): no specialis. -/
theorem unsettled_nonBank :
    ¬ Settled fine243B.norm may246.norm ∧ ¬ Settled may246.norm fine243B.norm :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := indirectCase) (show indirectCase.bank = 0 ∧ indirectCase.sale = 0 from ⟨rfl, rfl⟩)
      (fun h => nomatch (h : indirectCase.indirect = 0)))
    (not_moreSpecific_of (t := saleCase) (show saleCase.indirect = 0 from rfl)
      (fun h => nomatch (h.2 : saleCase.sale = 0)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem genuine_nonBank : GenuineConflictAt fine243B.norm may246.norm point :=
  BihLaw.Search.Candidate.genuine ⟨point, collide_nonBank⟩ unsettled_nonBank.1 unsettled_nonBank.2

/-! ## The other direction: čl. 243's range as a permission against čl. 246's as a duty -/

def reverseNorms : List (MixedThresholdNorm Offence Nat Bound O offences) :=
  [may243B.toMixed, fine246.toMixed]

/-- The permission of čl. 243 allows 8.000 KM, above čl. 246's maximum. -/
theorem reverse_search : checkOverlaps (mixedSchedule O offences reverseNorms) =
    .found [([0, 0, 0], "čl. 243 st. 2", "čl. 246 st. 2"), ([0, 0, 0], "čl. 246 st. 2", "čl. 243 st. 2")] := by
  decide

theorem reverse_fine : range243.Allows 800000 ∧ ¬ range246.Allows 800000 := by
  simp only [range246, range243, Bound.Allows, Option.some.injEq, forall_eq']
  omega

/-! ## Repaired control -/

/-- čl. 246 st. 2 with čl. 243's range, still read as a permission. -/
def may246Repaired : PermissionNorm Offence Nat Bound O offences where
  norm := { source := zob "čl. 246 st. 2 (repaired)", scope := scope246,
            deontic := .permission fun _ c => range243.Allows c }
  when := when246
  out := range243
  applies_iff s := (applies_plain rfl s).trans (iff246 s)
  deontic_eq := rfl

def repairedNorms : List (MixedThresholdNorm Offence Nat Bound O offences) :=
  [fine243.toMixed, fine243B.toMixed, may246Repaired.toMixed]

theorem repaired_check : checkOverlaps (mixedSchedule O offences repairedNorms) = .none := by decide

/-- The repaired list: no collision in any situation, for any fine. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

end BihLaw.Benchmark.Bih0096
