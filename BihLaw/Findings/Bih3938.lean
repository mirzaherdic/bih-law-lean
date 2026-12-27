import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3938 (rejected): conditional release refused, sentence of exactly two years: two waiting times, both kept by waiting six months (RS law on the execution of sanctions čl. 188 st. 2)

Decided in MH-2634. Text: 63/18 with 55/23 and 29/26 applied in this project; no official consolidated text exists.

Čl. 188 st. 2: 'U slučaju odbijanja prijedloga ili molbe za uslovni otpust, novi prijedlog ili molba ne može se podnijeti prije isteka četiri mjeseca, ako je riječ o kazni zatvora do dvije godine,
odnosno šest mjeseci, ako je riječ o kazni zatvora od dvije godine i više, računajući od dana konačnosti rješenja.'

Why nothing collides. Both rules are bans with a shortest waiting time: 'ne može se podnijeti prije isteka'. Two floors never clash: a request filed after six months keeps both, also where the sentence is
exactly two years and both rules name it. The four-month rule does not say that the request may be filed after four months. The right to file stands in čl. 186 st. 1 ('po molbi zatvorenika'), without a time,
and čl. 188 st. 2 only limits it; two limits on one right add up. The opposite is an inference (a time before which one may not act implies that one may act after it), and here no words support it:
čl. 142 writes 'mogu se odobriti nakon', this paragraph only 'ne može'. It is proved as a control (`conflict_if_right_after_four_months`).
What remains is a drafting fault: at two years it is unclear which waiting time was meant, and the longer one is safe.
-/

namespace BihLaw.Findings.Bih3938

open BihLaw BihLaw.Patterns

/-- A prisoner whose conditional release was refused with final effect. -/
structure Refusal where
  /-- The prison sentence. -/
  sentence : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

def upToTwo : Band .month := { upper := .atMost (years 2) }
def twoAndMore : Band .month := { lower := .atLeast (years 2) }

/-- 'Ne može se podnijeti prije isteka četiri mjeseca, ako je riječ o kazni zatvora do dvije godine'. Conduct: the months from the finality of the refusal to the new request. -/
def waitFour : Norm Refusal (Qty .month) :=
  { source := src "čl. 188 st. 2"
    scope := fun r => upToTwo.Contains r.sentence
    deontic := atLeast fun _ => ⟨4⟩ }

/-- 'Odnosno šest mjeseci, ako je riječ o kazni zatvora od dvije godine i više'. -/
def waitSix : Norm Refusal (Qty .month) :=
  { source := src "čl. 188 st. 2"
    scope := fun r => twoAndMore.Contains r.sentence
    deontic := atLeast fun _ => ⟨6⟩ }

def witness : Refusal := { sentence := years 2 }

/-- Both rules do govern a sentence of exactly two years. -/
theorem both_apply : waitFour.applies witness ∧ waitSix.applies witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show upToTwo.Contains (years 2) by decide),
    Norm.applies_of_no_exceptions rfl (show twoAndMore.Contains (years 2) by decide)⟩

/-- The finding fails: whoever waits six months keeps both bans, whatever the sentence. -/
theorem not_genuine : ¬ GenuineConflict waitFour waitSix :=
  not_genuine_of_no_clash fun s => not_clash_atLeast_atLeast _ _ s

/-- The reading not taken: the first rule also lets the request be filed once four months are over. -/
def mayAfterFour : Norm Refusal (Qty .month) :=
  { source := src "čl. 188 st. 2 (a contrario)"
    scope := fun r => upToTwo.Contains r.sentence
    deontic := .permission fun _ c => (⟨4⟩ : Qty .month) ≤ c }

/-- Control: on that reading a request after five months is allowed by one rule and too early under the other. -/
theorem conflict_if_right_after_four_months : GenuineConflict mayAfterFour waitSix :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl (show upToTwo.Contains (years 2) by decide), both_apply.2,
      ⟨5⟩, (by decide : (⟨4⟩ : Qty .month) ≤ ⟨5⟩), (by decide : ¬ (⟨6⟩ : Qty .month) ≤ ⟨5⟩)⟩ rfl
    (t₁ := { sentence := years 1 }) (t₂ := { sentence := years 3 })
    (show upToTwo.Contains (years 1) by decide) (show ¬ twoAndMore.Contains (years 1) by decide)
    (show twoAndMore.Contains (years 3) by decide) (show ¬ upToTwo.Contains (years 3) by decide)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3938
