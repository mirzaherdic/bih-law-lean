import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0057

MH-354 benchmark case 2 (incompatible numerical constraints): severance under the RS Zakon o radu
(Službeni glasnik Republike Srpske 1/16 … 59/26, `corpus/rs/zakon-o-radu`), čl. 194 st. 2 and 3,
encoded afresh into the threshold grid.

čl. 194 st. 2: "… a iznosi najmanje u visini jedne trećine neto prosječne mjesečne plate radnika
isplaćene u posljednja tri mjeseca prije prestanka ugovora o radu, za svaku navršenu godinu rada kod
poslodavca."

čl. 194 st. 3: "Otpremnina iz stava 2 ovog člana ne može biti veća od šest prosječnih mjesečnih plata
isplaćenih radniku u posljednja tri mjeseca prije prestanka ugovora o radu."

Kept explicit:
* scope (st. 1): a worker on an indefinite contract dismissed by the employer after at least two
  years of continuous work, not on the grounds of čl. 179 st. 1 t. 2 and 5, st. 2 and 3; no agreement
  on another compensation (st. 4, an exception). Both paragraphs govern the same severance ("iz
  stava 2"), so both rules take the same situations.
* outcome unit: one third of the average net monthly pay of the last three months.

Results:
* **direct encoding: unsupported.** St. 2's floor is computed from the case (years × one third of
  the net pay); the grid refuses it (`computedOutcome`) and gives no result. Under the reading that
  st. 3 counts gross pay, its cap (six gross pays) is a ratio of two measures, also refused.
* **workaround (net reading only):** one rule per number of completed years (2 to 24) turns the
  computed floor into fixed `Bound`s; the grid then finds the clash from 19 years on (19 thirds above
  a cap of 18 thirds), the known defect.
* **no certificate from the workaround:** each per-year rule is strictly narrower than st. 3, so
  *lex specialis* would "settle" every clash. The restriction is an artefact of the encoding
  (`docs/method.md`: a restriction added to one norm only to keep the model small can make it look
  special), so the per-year rules are not the article's norm and the adapter's genuine-conflict
  bridge cannot be used on them. The existing hand proofs stand.
-/

namespace BihLaw.Benchmark.Bih0057

open BihLaw.Threshold

def years : Measure := { name := "navršene godine rada kod poslodavca", unit := "godina" }

def ge (k : Nat) : Condition := .atom (.cmp 0 .ge k "godina")
def eq (k : Nat) : Condition := .atom (.cmp 0 .eq k "godina")

/-- The direct encoding: the floor of st. 2 is computed from the case. -/
def direct : Schedule Bound :=
  { measures := [years], clash := Outcomes.bounds.clash,
    rules := [⟨"čl. 194 st. 2", ge 2, .computed "godine × trećina neto plate"⟩,
              ⟨"čl. 194 st. 3", ge 2, .fixed { hi := some 18 }⟩] }

theorem direct_unsupported : checkOverlaps direct =
    .unsupported [.computedOutcome "čl. 194 st. 2" "godine × trećina neto plate"] := by decide

/-- St. 3 read as six gross pays: in thirds of the net pay, a ratio the grid does not take. -/
theorem gross_unsupported : checkOverlaps
    { direct with rules := [⟨"čl. 194 st. 3 (bruto)", ge 2, .computed "18 × bruto/neto"⟩] } =
    .unsupported [.computedOutcome "čl. 194 st. 3 (bruto)" "18 × bruto/neto"] := by decide

/-- The workaround: st. 2 split into one rule per number of years, `y` thirds at least. -/
def perYear : Schedule Bound :=
  { measures := [years], clash := Outcomes.bounds.clash,
    rules := ⟨"čl. 194 st. 3", ge 2, .fixed { hi := some 18 }⟩ ::
      (List.range' 2 23).map fun y => ⟨"čl. 194 st. 2", eq y, .fixed { lo := y }⟩ }

set_option maxRecDepth 4000 in
/-- The clash is found from 19 completed years on (19 to 24 in the years encoded). -/
theorem perYear_search : checkOverlaps perYear =
    .found [([19], "čl. 194 st. 3", "čl. 194 st. 2"), ([19], "čl. 194 st. 2", "čl. 194 st. 3"),
            ([20], "čl. 194 st. 3", "čl. 194 st. 2"), ([20], "čl. 194 st. 2", "čl. 194 st. 3"),
            ([21], "čl. 194 st. 3", "čl. 194 st. 2"), ([21], "čl. 194 st. 2", "čl. 194 st. 3"),
            ([22], "čl. 194 st. 3", "čl. 194 st. 2"), ([22], "čl. 194 st. 2", "čl. 194 st. 3"),
            ([23], "čl. 194 st. 3", "čl. 194 st. 2"), ([23], "čl. 194 st. 2", "čl. 194 st. 3"),
            ([24], "čl. 194 st. 3", "čl. 194 st. 2"), ([24], "čl. 194 st. 2", "čl. 194 st. 3")] := by
  decide

set_option maxRecDepth 4000 in
/-- Repaired control: a cap of eight pays (24 thirds) meets every floor up to 24 years. -/
theorem perYear_repaired : checkOverlaps
    { perYear with rules := ⟨"čl. 194 st. 3 (repaired)", ge 2, .fixed { hi := some 24 }⟩ ::
        perYear.rules.drop 1 } = .none := by
  decide

end BihLaw.Benchmark.Bih0057
