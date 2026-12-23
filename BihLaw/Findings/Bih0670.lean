import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0670: the senate of the University of Tuzla also represents its other employees (Zakon o Univerzitetu u Tuzli čl. 28 st. 1) vs a senate of academic staff and students (Zakon o visokom obrazovanju čl. 62 st. 1): settled by an express clause of 16/22

Rejected in MH-735.

Zakon o Univerzitetu u Tuzli (Službene novine Tuzlanskog kantona 9/08, 8/10, 7/11, 13/24), čl. 28 st. 1: 'Senat je najviše
izborno akademsko tijelo koje se bira u skladu sa statutom, na način kojim se osigurava zastupljenost svih naučno-nastavnih
jedinica Univerziteta i različitih područja nauke i umjetnosti, kao i ostalih zaposlenih na Univerzitetu.'

Zakon o visokom obrazovanju (Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje,
5/22, 11/22, 16/22, 5/25, 14/25), čl. 62 st. 1, as 16/22 čl. 14 worded it: 'Senat visokoškolske ustanove je najviši
akademski organ …, koje čine predstavnici akademskog osoblja i studenata, …'.

The amending law 16/22 has its own final articles, which are not part of the consolidated text (corpus/notes/canton-tuzlanski.md,
MH-735). Its čl. 22 st. 3: 'Nakon stupanja na snagu ovog zakona, konstituisanje novog saziva senata visokoškolske ustanove
moguće je vršiti isključivo u skladu sa ovim zakonom i statutom visokoškolske ustanove usklađenim sa ovim zakonom.' The
University of Tuzla is a 'visokoškolska ustanova' (ZVO čl. 16 st. 1), so no rule of another law on the composition of its
senate applies to a senate constituted since: an `Exception` of the University law's norm.

Modelling choices.
* Situation: a higher education institution of the canton constitutes a new senate after 16/22 entered into force (the day
  after its publication of 8 September 2022: čl. 27). Senates then in office are left to 16/22 čl. 25.
* Conduct: whether the senate has a seat for a representative of the employees outside the academic staff.
* `genuine_without_clause` proves what the clause changes: without it the earlier special law and the later general one
  would leave the pair unsettled.
-/

namespace BihLaw.Findings.Bih0670

/-- The institution that constitutes a new senate. -/
inductive Institution where
  | universityOfTuzla
  | other
  deriving Repr, DecidableEq

def zvoSource (gazette article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o visokom obrazovanju", gazette := gazette, article := article }

/-- 16/22 čl. 22 st. 3: 'konstituisanje novog saziva senata visokoškolske ustanove moguće je vršiti isključivo u skladu sa
ovim zakonom'. It holds for every institution. -/
def exclusiveClause : Exception Institution :=
  { source := zvoSource "Službene novine Tuzlanskog kantona 16/22" "čl. 22 st. 3 (Zakon o izmjenama i dopunama)"
    holds := fun _ => True }

/-- University law čl. 28 st. 1. Conditions encoded: the University of Tuzla. Compliant: the other employees are
represented. The exceptions are a parameter, to show what the clause of 16/22 changes. -/
def universityLaw (exceptions : List (Exception Institution)) : Norm Institution Bool :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law,
        act := "Zakon o Univerzitetu u Tuzli",
        gazette := "Službene novine Tuzlanskog kantona 9/08, 8/10, 7/11, 13/24",
        article := "čl. 28 st. 1" }
    enacted := 20081004
    scope := fun i => i = .universityOfTuzla
    exceptions := exceptions
    deontic := .duty fun _ seat => seat = true }

/-- ZVO čl. 62 st. 1 as 16/22 worded it. Conditions encoded: none beyond the situation type. Compliant: no seat for
employees outside the academic staff. `enacted` is the entry into force of 16/22, which wrote the words. -/
def higherEducationLaw : Norm Institution Bool :=
  { source := zvoSource "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25" "čl. 62 st. 1"
    enacted := 20220909
    scope := fun _ => True
    deontic := .duty fun _ seat => seat = false }

/-- The clause of 16/22 disapplies the University law's rule wherever it would govern. -/
theorem defeated (i : Institution) : (universityLaw [exclusiveClause]).Defeated i :=
  ⟨exclusiveClause, List.mem_singleton.mpr rfl, trivial⟩

/-- So the two are in no genuine conflict: the senate is constituted under the ZVO. -/
theorem not_genuine : ¬ GenuineConflict (universityLaw [exclusiveClause]) higherEducationLaw :=
  fun ⟨i, h⟩ => not_genuine_of_defeated (.inl (defeated i)) h

/-- Without the clause the pair would be a genuine conflict: *specialis* for the University law, *posterior* for the ZVO. -/
theorem genuine_without_clause : GenuineConflict (universityLaw []) higherEducationLaw :=
  ⟨.universityOfTuzla,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      fun _ h => Bool.noConfusion ((show true = _ from h.1.symm).trans h.2)⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, .other, trivial, fun h => Institution.noConfusion h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0670
