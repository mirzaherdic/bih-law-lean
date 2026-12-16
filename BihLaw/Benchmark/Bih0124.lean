import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0124

MH-354 benchmark case 3 (a permission conflict at a threshold): cash payments under the Zakon o
sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24,
`corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti`), encoded
afresh into the threshold grid. Re-run in MH-369 through the permission adapter
(`BihLaw.Threshold.PermissionNorm`, `MixedThresholdNorm`), with the exceptions of čl. 41 st. 5 and
st. 8 that the MH-354 encoding had left out.

čl. 41 st. 1: "Pravno i fizičko lice koje nije obveznik iz člana 5. ovog zakona, a koje obavlja
registriranu djelatnost prodaje robe, nepokretnosti ili vršenja usluga u BiH ne smije od klijenta ili
trećeg lica primiti gotov novac za njihovo plaćanje ako prelazi iznos od 30.000 KM."

čl. 41 st. 5: "Kada kupoprodajni ugovor o prometu nekretnina uključuje transakciju ili transakcije
odnosno sredstva u novčanoj vrednosti od 30.000 KM ili više ili ekvivalent vrijednosti u stranoj
valuti, osim ako nije drugačije regulirano drugim zakonom, svaka transakcija mora biti izvršena putem
bankovnog naloga za plaćanje ili bankovnog transfera."

čl. 41 st. 8: "Vijeće ministara BiH, na prijedlog Ministarstva sigurnosti BiH, može … osim ograničenja
predviđenih ovim članom, uvesti dodatna ograničenja plaćanja gotovinom na identificiranim tržištima,
sektorima ili djelatnostima, …"

čl. 100 st. 4: "Kaznom iz stava (1) ovog člana kaznit će se pravno lice navedeno u članu 41. ovog
zakona koje dopusti plaćanje gotovinom u istom ili većem iznosu iz člana 41. st. (1), (2) i (4) ovog
zakona."

Kept explicit:
* scope: a legal person of čl. 41 st. 1 (not an obliged entity of čl. 5, registered to sell goods,
  real estate or services in BiH) receiving one cash payment; this is the situation type, the same for
  all three norms, so it changes no specialis relation. Linked transactions (st. 2) and loans (st. 4)
  are other situations of the same rule. The amount is a measure in fening.
* conduct: whether the seller receives the payment in cash ('primiti gotov novac', čl. 41; 'dopusti
  plaćanje gotovinom', čl. 100 st. 4, read as the same act of the seller).
* the **permission** is a reading: čl. 41 st. 1 only forbids amounts that "prelazi" 30.000 KM; that
  it allows receiving 30.000 KM or less is read *a contrario*. Its citation says so
  ("čl. 41 st. 1 (a contrario)"), so every search report shows the reading.
* exceptions of the permission, each an `Exception` with its source (not folded into `scope`):
  čl. 41 st. 5 (the payment belongs to a real-estate sale contract with transactions of 30.000 KM or
  more: bank transfer only) and st. 8 (a further cash restriction of the Council of Ministers covers
  the seller's market, sector or activity). The grid has only measures, so each is a yes/no
  **measure** (0 = no, 1 or more = yes), and the permission's `when` excludes both; `applies_iff`
  proves that `when` is exactly the permission's conditions minus its exceptions. Whether st. 5 also
  catches a single payment below 30.000 KM of a larger contract is what "contract with transactions
  of 30.000 KM or more" means here: the flag is about the contract, not the payment.
* not encoded: the "osim ako nije drugačije regulirano drugim zakonom" of st. 5 (no such law read);
  a decision of the Council of Ministers under st. 8 (none in the corpus; the flag stands for one).

Results (MH-369): the grid finds the point 30.000,00 KM with neither exception, where the *a
contrario* permission and the penalty clause collide, and nothing between the prohibition and the
penalty. The grid entry is carried to `Collide` by the library (`collide_of_found`) and then to
`GenuineConflictAt` (`genuine`: one act, crossing scopes, `unsettled_within_act_of_incomparable`).
With either exception the point is no conflict (`exception_*`). Without the exceptions the search
answer is the same (`withoutExceptions`), yet the permission then also collides in a real-estate sale
where st. 5 already forbids the cash (`withoutExceptions_realEstate`): the grid cannot reveal a
missing exception. Controls: without the *a contrario* reading nothing
clashes (`textOnly`), and the penalty written "u većem iznosu" is verified clean (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0124

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- One cash payment to a seller of čl. 41 st. 1 that is a legal person. -/
structure Payment where
  /-- The cash payment, in fening. -/
  amount : Nat
  /-- 1 or more: the payment belongs to a real-estate sale contract with transactions of 30.000 KM
  or more (čl. 41 st. 5); 0: it does not. -/
  realEstateContract : Nat
  /-- 1 or more: a further cash restriction of the Council of Ministers covers the seller's market,
  sector or activity (čl. 41 st. 8); 0: none does. -/
  addedRestriction : Nat
  deriving DecidableEq, Repr

def amount : Measure := { name := "iznos gotovinskog plaćanja", unit := "fening" }
def flagUnit : String := "da (1) / ne (0)"
def realEstate : Measure := { name := "kupoprodajni ugovor o prometu nekretnina (čl. 41 st. 5)", unit := flagUnit }
def restriction : Measure := { name := "dodatno ograničenje Vijeća ministara (čl. 41 st. 8)", unit := flagUnit }

def payments : Reading Payment where
  measures := [amount, realEstate, restriction]
  read s i := match i with
    | 0 => s.amount
    | 1 => s.realEstateContract
    | 2 => s.addedRestriction
    | _ => 0
  build x := ⟨x 0, x 1, x 2⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | 2, _ => rfl
    | n + 3, hi => simp at hi; omega

def le (k : Nat) : Condition := .atom (.cmp 0 .le k "fening")
def gt (k : Nat) : Condition := .atom (.cmp 0 .gt k "fening")
def ge (k : Nat) : Condition := .atom (.cmp 0 .ge k "fening")
/-- The yes/no measure `i` says yes. -/
def yes (i : Nat) : Condition := .atom (.cmp i .ge 1 flagUnit)

def zakonSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

abbrev O := PermOutcomes.exact Bool

/-- Čl. 41 st. 5 (quoted in the header): a real-estate sale contract of 30.000 KM or more is paid by
bank transfer only. -/
def realEstateTransfer : Exception Payment :=
  { source := zakonSource "čl. 41 st. 5", holds := fun s => 1 ≤ s.realEstateContract }

/-- Čl. 41 st. 8 (quoted in the header): a further cash restriction of the Council of Ministers. -/
def addedLimit : Exception Payment :=
  { source := zakonSource "čl. 41 st. 8", holds := fun s => 1 ≤ s.addedRestriction }

/-- Čl. 41 st. 1 read *a contrario*: a payment of 30.000 KM or less may be received in cash, unless
st. 5 or st. 8 says otherwise. Allows: receiving it in cash (`true`). -/
def permission : PermissionNorm Payment Bool Bool O payments where
  norm := { source := zakonSource "čl. 41 st. 1 (a contrario)",
            scope := fun s => s.amount ≤ 3000000,
            exceptions := [realEstateTransfer, addedLimit],
            deontic := .permission fun _ c => c = true }
  when := .and (le 3000000) (.and (.not (yes 1)) (.not (yes 2)))
  out := true
  applies_iff s := by
    simp only [Norm.applies, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false,
      forall_eq_or_imp, forall_eq, realEstateTransfer, addedLimit, Condition.Holds, Atom.Holds,
      Cmp.Holds, le, yes, payments]
  deontic_eq := rfl

/-- Čl. 41 st. 1: a payment above 30.000 KM may not be received in cash. Compliant: not receiving it
(`false`). -/
def prohibition : ThresholdNorm Payment Bool Bool O.toOutcomes payments where
  norm := { source := zakonSource "čl. 41 st. 1", scope := fun s => 3000000 < s.amount,
            deontic := .duty fun _ c => c = false }
  when := gt 3000000
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- Čl. 100 st. 4: a legal person of čl. 41 that lets a cash payment of 30.000 KM or more be made is
fined; read as the prohibition of receiving it. Compliant: not receiving it (`false`). -/
def penalty : ThresholdNorm Payment Bool Bool O.toOutcomes payments where
  norm := { source := zakonSource "čl. 100 st. 4", scope := fun s => 3000000 ≤ s.amount,
            deontic := .duty fun _ c => c = false }
  when := ge 3000000
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def norms : List (MixedThresholdNorm Payment Bool Bool O payments) :=
  [permission.toMixed, prohibition.toMixed, penalty.toMixed]

theorem search : checkOverlaps (mixedSchedule O payments norms) =
    .found [([3000000, 0, 0], "čl. 41 st. 1 (a contrario)", "čl. 100 st. 4"),
            ([3000000, 0, 0], "čl. 100 st. 4", "čl. 41 st. 1 (a contrario)")] := by decide

/-- The grid point as a situation: 30.000,00 KM, neither exception. -/
def point : Payment := payments.build (Logic.vecFun [3000000, 0, 0])

/-- **The grid entry is a collision**, carried by the library (`collide_of_found`): the entry names the
permission and the penalty, and only they carry those citations. -/
theorem collide : Collide permission.norm penalty.norm point := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search (List.Mem.head _)
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- Neither norm is settled over the other. One act, rank and legal order; the conditions cross (the permission
covers smaller payments, the penalty larger ones), and neither norm has a clause on priority, so
neither is settled over the other (`unsettled_within_act_of_incomparable`). -/
theorem unsettled : ¬ Settled permission.norm penalty.norm ∧ ¬ Settled penalty.norm permission.norm :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := (⟨0, 0, 0⟩ : Payment)) (show 0 ≤ 3000000 by decide)
      (show ¬ 3000000 ≤ 0 by decide))
    (not_moreSpecific_of (t := (⟨3000001, 0, 0⟩ : Payment)) (show 3000000 ≤ 3000001 by decide)
      (show ¬ 3000001 ≤ 3000000 by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **Genuine at the grid point**: the search's collision with `¬ Settled` both ways. -/
theorem genuine : GenuineConflictAt permission.norm penalty.norm point :=
  BihLaw.Search.Candidate.genuine ⟨point, collide⟩ unsettled.1 unsettled.2

theorem conflict : GenuineConflict permission.norm penalty.norm := ⟨point, genuine⟩

/-- With the real-estate exception of čl. 41 st. 5, the same amount is no collision: the permission is
defeated. -/
theorem exception_realEstate : ¬ GenuineConflictAt permission.norm penalty.norm ⟨3000000, 1, 0⟩ :=
  not_genuine_of_defeated (.inl ⟨realEstateTransfer, List.Mem.head _, Nat.le_refl 1⟩)

/-- With a further restriction under čl. 41 st. 8, likewise. -/
theorem exception_addedRestriction :
    ¬ GenuineConflictAt permission.norm penalty.norm ⟨3000000, 0, 1⟩ :=
  not_genuine_of_defeated (.inl ⟨addedLimit, List.Mem.tail _ (List.Mem.head _), Nat.le_refl 1⟩)

/-- The permission as MH-354 encoded it, without its exceptions. -/
def permissionNoExceptions : PermissionNorm Payment Bool Bool O payments where
  norm := { permission.norm with exceptions := [] }
  when := le 3000000
  out := true
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- The MH-354 omission, measured: the search answer is the **same** entry (no threshold names the
yes/no measures, so the grid has only their value 0) … -/
theorem withoutExceptions : checkOverlaps (mixedSchedule O payments
    [permissionNoExceptions.toMixed, prohibition.toMixed, penalty.toMixed]) =
    .found [([3000000, 0, 0], "čl. 41 st. 1 (a contrario)", "čl. 100 st. 4"),
            ([3000000, 0, 0], "čl. 100 st. 4", "čl. 41 st. 1 (a contrario)")] := by decide

/-- … but the norm it certifies also collides with the penalty in a real-estate sale, where čl. 41
st. 5 already makes 30.000 KM in cash unlawful: a candidate the law does not support. The grid cannot
reveal a missing exception; reading the article can. -/
theorem withoutExceptions_realEstate :
    Collide permissionNoExceptions.norm penalty.norm ⟨3000000, 1, 0⟩ :=
  (MixedThresholdNorm.collide_iff permissionNoExceptions.toMixed penalty.toMixed _).2
    ⟨by decide, by decide, rfl⟩

/-- Without the *a contrario* reading the text's two prohibitions never clash, verified for every value:
the defect lives in the reading. -/
theorem textOnly_check : checkOverlaps (mixedSchedule O payments (norms.drop 1)) = .none := by decide

theorem textOnly : ∀ a ∈ norms.drop 1, ∀ b ∈ norms.drop 1, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision textOnly_check

/-- Repaired control: the penalty written "u većem iznosu" (above 30.000 KM). -/
def penaltyRepaired : ThresholdNorm Payment Bool Bool O.toOutcomes payments where
  norm := { source := zakonSource "čl. 100 st. 4 (repaired)", scope := fun s => 3000000 < s.amount,
            deontic := .duty fun _ c => c = false }
  when := gt 3000000
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def repairedNorms : List (MixedThresholdNorm Payment Bool Bool O payments) :=
  [permission.toMixed, prohibition.toMixed, penaltyRepaired.toMixed]

theorem repaired_check : checkOverlaps (mixedSchedule O payments repairedNorms) = .none := by decide

/-- The repaired schedule: no two of the norms collide in any situation, for any amount. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

end BihLaw.Benchmark.Bih0124
