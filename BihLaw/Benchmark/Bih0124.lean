import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0124

MH-354 benchmark case 3 (a permission conflict at a threshold): cash payments under the Zakon o
sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24,
`corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti`), encoded
afresh into the threshold grid.

čl. 41 st. 1: "Pravno i fizičko lice koje nije obveznik iz člana 5. ovog zakona, a koje obavlja
registriranu djelatnost prodaje robe, nepokretnosti ili vršenja usluga u BiH ne smije od klijenta ili
trećeg lica primiti gotov novac za njihovo plaćanje ako prelazi iznos od 30.000 KM."

čl. 100 st. 4: "Kaznom iz stava (1) ovog člana kaznit će se pravno lice navedeno u članu 41. ovog
zakona koje dopusti plaćanje gotovinom u istom ili većem iznosu iz člana 41. st. (1), (2) i (4) ovog
zakona."

Kept explicit:
* scope: a legal person of čl. 41 st. 1 (not an obliged entity of čl. 5, registered to sell goods,
  real estate or services in BiH) receiving one cash payment; the measure is the amount in fening.
  Linked transactions (st. 2) and loans (st. 4) are other situations of the same rule.
* not encoded (found on comparison, after this module was committed): čl. 41 st. 5 (a real-estate
  sale of 30.000 KM or more must be paid by bank transfer) and st. 8 (further cash limits the Council
  of Ministers may set) take cases out of the *a contrario* permission; the first module keeps them
  as exceptions. They do not touch the point found (a payment for a service), but a corpus run would
  have to add them, and the grid has no place for a yes/no condition such as "real-estate sale" other
  than as a 0/1 measure.
* the **permission** is a reading: čl. 41 st. 1 only forbids amounts that "prelazi" 30.000 KM; that
  it allows receiving 30.000 KM is read *a contrario* (as the finding does). The grid cannot check
  that reading; it is written here as a third rule so that it can be searched.

Results: the grid finds the point 30.000,00 KM where the *a contrario* permission and the penalty
clause give opposite answers, and nothing between the prohibition and the penalty. The threshold
adapter (`ThresholdNorm`) only takes norms whose deontic is a **duty**, so the grid point cannot be
carried to a `PermissionConflict`/`GenuineConflictAt` by the library: the search discovers the
known defect, but no certificate comes out of it (the existing modules prove it by hand).
-/

namespace BihLaw.Benchmark.Bih0124

open BihLaw.Threshold

/-- What a rule says of receiving the payment in cash. -/
inductive Status where
  | allowed
  | forbidden
  deriving DecidableEq, Repr

def amount : Measure := { name := "iznos gotovinskog plaćanja", unit := "fening" }

def le (k : Nat) : Condition := .atom (.cmp 0 .le k "fening")
def gt (k : Nat) : Condition := .atom (.cmp 0 .gt k "fening")
def ge (k : Nat) : Condition := .atom (.cmp 0 .ge k "fening")

def withReading : Schedule Status :=
  { measures := [amount], clash := (Outcomes.exact Status).clash,
    rules := [⟨"čl. 41 st. 1 (a contrario)", le 3000000, .fixed .allowed⟩,
              ⟨"čl. 41 st. 1", gt 3000000, .fixed .forbidden⟩,
              ⟨"čl. 100 st. 4", ge 3000000, .fixed .forbidden⟩] }

theorem search : checkOverlaps withReading =
    .found [([3000000], "čl. 41 st. 1 (a contrario)", "čl. 100 st. 4"),
            ([3000000], "čl. 100 st. 4", "čl. 41 st. 1 (a contrario)")] := by decide

/-- Without the *a contrario* reading the text's two prohibitions never clash: the defect lives in
the reading, which the grid takes as input. -/
theorem textOnly : checkOverlaps
    { withReading with rules := withReading.rules.drop 1 } = .none := by decide

/-- Repaired control: the penalty clause written "u većem iznosu" (above 30.000 KM). -/
theorem repaired : checkOverlaps
    { withReading with rules := [⟨"čl. 41 st. 1 (a contrario)", le 3000000, .fixed .allowed⟩,
        ⟨"čl. 41 st. 1", gt 3000000, .fixed .forbidden⟩,
        ⟨"čl. 100 st. 4 (repaired)", gt 3000000, .fixed .forbidden⟩] } = .none := by decide

end BihLaw.Benchmark.Bih0124
