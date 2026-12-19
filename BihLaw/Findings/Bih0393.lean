import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0393 (rejected): a police officer who fails the re-evaluation of čl. 82 again, transfer (čl. 82 st. 1 tač. a) or termination (čl. 122 st. 1 tač. d)

Unsko-sanski kanton, Zakon o policijskim službenicima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona
27/24 – prečišćeni tekst):

* čl. 81 st. 1: "Policijski službenik ocjenjuje se sljedećim ocjenama: a) ne zadovoljava; …" (the only negative
  grade);
* čl. 82 st. 1: "U slučaju da je policijski službenik dobio ocjenu rada „ne zadovoljava“, bit će ponovo ocijenjen
  tri mjeseca nakon godišnje procjene rada. … Po isteku tog roka, ukoliko nije došlo do zadovoljavajućeg stepena
  poboljšanja u radu, može se poduzeti sljedeće: a) interni premještaj unutar policijskog organa u skladu sa činom
  policijskog službenika; b) prestanak radnog odnosa."
* čl. 122 st. 1: "Radni odnos policijskog službenika prestaje u sljedećim slučajevima: … d) kada dva puta uzastopno
  dobije negativnu ocjenu za rad prema članu 82.;"

**The reading taken.** The grade "prema članu 82" is the grade čl. 82 itself gives: the re-evaluation three months
after an annual "ne zadovoljava" ("bit će ponovo ocijenjen"), negative where "nije došlo do zadovoljavajućeg stepena
poboljšanja u radu". The annual grade is given under čl. 80–81. "Dva puta uzastopno" is then two such failed
re-evaluations in a row: two consecutive cycles of an annual "ne zadovoljava" followed by a failed re-evaluation.
Read so, čl. 82 st. 1 gives the director the choice of transfer or termination after the first failed cycle, and
čl. 122 st. 1 tač. d ends the employment after the second. Tač. d's conditions are strictly narrower than those of
čl. 82 st. 1 (every second consecutive failed cycle is a failed cycle, the first is not a second), in one act, rank
and legal order and with no clause on priority, so *lex specialis* settles the collision for tač. d (`settled`,
`not_genuine`).

**The other reading** counts the annual "ne zadovoljava" and the failed re-evaluation as the two consecutive
negative grades. Then tač. d governs every case of čl. 82 st. 1's options, the two collide whenever the director
would transfer, and no rule orders them (`genuine_if_one_cycle`). On that reading čl. 82 st. 1 tač. a, the transfer,
could never lawfully be chosen, and tač. b would repeat tač. d. It is stated, not taken: a reading that leaves a
provision of the same act with no case is the weaker one.
-/

namespace BihLaw.Findings.Bih0393

open BihLaw

/-- A police officer at the end of the three months after an annual evaluation (čl. 82 st. 1). -/
structure Officer where
  /-- graded "ne zadovoljava" at the annual evaluation (čl. 81 st. 1 tač. a, čl. 82 st. 1 sentence 1) -/
  annualNegative : Bool
  /-- at the re-evaluation three months later "došlo [je] do zadovoljavajućeg stepena poboljšanja u radu" -/
  improved : Bool
  /-- the immediately preceding cycle ended the same way: an annual "ne zadovoljava" and a failed re-evaluation -/
  previousCycleFailed : Bool

/-- What happens to the officer's employment. -/
structure Outcome where
  /-- the officer stays employed (an internal transfer, čl. 82 st. 1 tač. a, keeps the employment) -/
  employed : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article }

/-- čl. 82 st. 1 tač. a: "U slučaju da je policijski službenik dobio ocjenu rada „ne zadovoljava“ … Po isteku tog
roka, ukoliko nije došlo do zadovoljavajućeg stepena poboljšanja u radu, može se poduzeti sljedeće: a) interni
premještaj unutar policijskog organa …"

Conditions encoded: an annual "ne zadovoljava" and no satisfactory improvement at the re-evaluation. Allows: an
internal transfer, so the officer stays employed. -/
def transfer : Norm Officer Outcome :=
  { source := src "čl. 82 st. 1 tač. a",
    scope := fun o => o.annualNegative = true ∧ o.improved = false,
    deontic := .permission fun _ c => c.employed = true }

/-- čl. 122 st. 1 tač. d on the reading taken: "Radni odnos policijskog službenika prestaje … kada dva puta
uzastopno dobije negativnu ocjenu za rad prema članu 82."

Conditions encoded: this cycle failed (an annual "ne zadovoljava" and no improvement at the re-evaluation) and
the immediately preceding one failed too. Compliant: the employment ends. -/
def termination : Norm Officer Outcome :=
  { source := src "čl. 122 st. 1 tač. d",
    scope := fun o => o.annualNegative = true ∧ o.improved = false ∧ o.previousCycleFailed = true,
    deontic := .duty fun _ c => c.employed = false }

/-- A second consecutive failed cycle. -/
def secondFailure : Officer := { annualNegative := true, improved := false, previousCycleFailed := true }

/-- A first failed cycle. -/
def firstFailure : Officer := { annualNegative := true, improved := false, previousCycleFailed := false }

/-- The raw collision at a second consecutive failed cycle: čl. 82 allows the transfer, tač. d ends the
employment. -/
theorem collide : Collide transfer termination secondFailure :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨{ employed := true }, rfl, by decide⟩⟩

/-- Tač. d's conditions are strictly narrower: every second failed cycle is a failed cycle, the first is not a
second. -/
theorem termination_moreSpecific : MoreSpecific termination transfer :=
  ⟨fun _ ⟨ha, hi, _⟩ => ⟨ha, hi⟩, firstFailure, ⟨rfl, rfl⟩, fun ⟨_, _, h⟩ => Bool.noConfusion h⟩

/-- *Lex specialis* settles the pair for tač. d: one act, rank and legal order, no clause on priority. -/
theorem settled : Settled termination transfer :=
  settled_specialis_within_act rfl rfl rfl termination_moreSpecific
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection: no genuine conflict, on the reading taken. -/
theorem not_genuine : ¬ GenuineConflict transfer termination :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- The other reading of tač. d: the annual "ne zadovoljava" and the failed re-evaluation are the two
consecutive negative grades. -/
def terminationOneCycle : Norm Officer Outcome :=
  { termination with scope := fun o => o.annualNegative = true ∧ o.improved = false }

/-- Control: on the other reading the two have the same conditions and collide at the first failed cycle, with
no rule to order them. -/
theorem genuine_if_one_cycle : GenuineConflict transfer terminationOneCycle :=
  ⟨firstFailure,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨{ employed := true }, rfl, by decide⟩⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0393
