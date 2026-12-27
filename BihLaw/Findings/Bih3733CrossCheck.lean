import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3733, cross-check (MH-2556)

Second formalization, written without reading `BihLaw.Findings.Bih3733` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and `corpus/rs/zakon-o-zastiti-na-radu/`.

* čl. 43 st. 3: "Ako se u postupku periodičnog ljekarskog pregleda utvrdi da zaposleni ne ispunjava posebne zdravstvene uslove
  za obavljanje poslova na radnom mjestu sa povećanim rizikom, poslodavac je dužan da ga premjesti na drugo radno mjesto koje
  odgovara njegovim zdravstvenim sposobnostima." (Fined: čl. 64 st. 1 tač. u.)
* čl. 47 st. 1: the employer must secure the povjerenik the conditions for the office, "te da ga tokom obavljanja dužnosti ne može
  rasporediti na drugo radno mjesto ili drugom poslodavcu, otkazati mu ugovor o radu, smanjiti mu platu ili ga na drugi način
  dovesti u nepovoljniji položaj, ukoliko je povjerenik postupao u skladu sa svojim ovlašćenjima."
* čl. 45: the povjerenik is elected by the workers or named by the union, with the same rights (st. 4).

Neither article mentions the other, and čl. 47 has no exception for health or for the worker's consent.
-/

namespace BihLaw.Findings.Bih3733CrossCheck

open BihLaw

/-- One worker of an employer. -/
structure Situation where
  /-- works at a post of increased risk (čl. 2 tač. lj) -/
  povecanRizik : Bool
  /-- a periodic medical examination found that the worker does not meet the special health conditions of the post -/
  periodicniPregledNesposoban : Bool
  /-- holds the office of povjerenik, elected or named (čl. 45) -/
  povjerenik : Bool
  /-- acted within the powers of the office (čl. 47 st. 1 'ukoliko je … postupao u skladu sa svojim ovlašćenjima') -/
  uSkladuSaOvlascenjima : Bool

/-- What the employer does with the worker's post. -/
inductive Mjera where
  | ostavlja
  /-- moves the worker to another post; `odgovara`: one that fits their health; `nepovoljnije`: in a worse position -/
  | premjesta (odgovara nepovoljnije : Bool)
  | drugomPoslodavcu
  | otkazuje
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Zakon o zaštiti na radu"
    gazette := "Službeni glasnik Republike Srpske 1/08, 13/10"
    article := article }

/-- čl. 43 st. 3. Conditions: a post of increased risk; unfit by a periodic examination. The worker is moved to a post that fits
their health. -/
def mustMove : Norm Situation Mjera :=
  { source := src "čl. 43 st. 3"
    enacted := 20080112
    scope := fun s => s.povecanRizik = true ∧ s.periodicniPregledNesposoban = true
    deontic := .duty fun _ c => ∃ n, c = .premjesta true n }

/-- čl. 47 st. 1. Conditions: in office as povjerenik; acted within the powers. No other post, no other employer, no dismissal. -/
def mayNotMove : Norm Situation Mjera :=
  { source := src "čl. 47 st. 1"
    enacted := 20080112
    scope := fun s => s.povjerenik = true ∧ s.uSkladuSaOvlascenjima = true
    deontic := .duty fun _ c => c = .ostavlja }

/-- A povjerenik in office, acting within the powers, works at a post of increased risk and a periodic examination finds them unfit. -/
def witness : Situation :=
  { povecanRizik := true, periodicniPregledNesposoban := true, povjerenik := true, uSkladuSaOvlascenjima := true }

theorem clash (s : Situation) : Deontic.Clash mustMove.deontic mayNotMove.deontic s := by
  intro c ⟨h1, h2⟩
  obtain ⟨n, h1⟩ := h1
  have h2' : c = .ostavlja := h2
  rw [h1] at h2'
  cases h2'

/-- One act; the conditions cross (unfit workers without the office, holders of the office who are fit); no clause on priority. -/
theorem unsettled : ¬ Settled mustMove mayNotMove ∧ ¬ Settled mayNotMove mustMove := by
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact not_moreSpecific_of (t := { witness with povjerenik := false }) ⟨rfl, rfl⟩ (by simp [mayNotMove])
  · exact not_moreSpecific_of (t := { witness with periodicniPregledNesposoban := false }) ⟨rfl, rfl⟩ (by simp [mustMove])

/-- **The conflict.** For the povjerenik in `witness` čl. 43 st. 3 orders a move to another post and čl. 47 st. 1 forbids it. Leaving
them breaks the first, any move the second. -/
theorem conflict : GenuineConflict mustMove mayNotMove :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash witness⟩,
    unsettled⟩

/-- čl. 47 st. 1 read as a ban on a worse position only ('ili ga na drugi način dovesti u nepovoljniji položaj'). -/
def onlyWorse : Norm Situation Mjera :=
  { mayNotMove with deontic := .duty fun _ c => c = .ostavlja ∨ ∃ o, c = .premjesta o false }

/-- Control: on that reading a move to a fitting post that is no worse honours both. The text lists 'rasporediti na drugo radno
mjesto' on its own, without that condition, so the module does not follow it. -/
theorem no_collision_if_only_worse (s : Situation) : ¬ Collide mustMove onlyWorse s :=
  fun h => h.2.2 (.premjesta true false) ⟨⟨false, rfl⟩, Or.inr ⟨true, rfl⟩⟩

end BihLaw.Findings.Bih3733CrossCheck
