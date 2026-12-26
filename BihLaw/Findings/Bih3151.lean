import BihLaw.Defeasible

/-!
# BIH-3151: foreigner who cannot reasonably be asked for proof that no criminal proceedings are pending in the country of origin: the proof is obtained there without exception (RS evidence rulebook 86/14 čl. 4) vs the condition falls away (Zakon o državljanstvu RS čl. 11 st. 1 tač. e)

Formalized in MH-2174. Zakon o državljanstvu Republike Srpske (59/14); Правилник о начину прибављања доказа … (86/14).

* Law čl. 11 st. 1 tač. e: 'da se protiv njega ne vodi krivični postupak, **osim ako se dokaz o ispunjavanju ovog uslova ne može razumno zahtijevati**'.
* Rulebook čl. 4: '… а доказ о невођењу кривичног поступка прибавља се у земљи поријекла странца и у Босни и Херцеговини.' Čl. 7 st. 1: an applicant under čl. 16 of the
  law obtains the proofs of tač. d and e in BiH 'и нема обавезу да их прибавља у иностранству'. Čl. 9 st. 1: the guarantee is issued on a request 'са прописаним
  доказима'.

**The rulebook has one exception, and it is not the law's.** Čl. 7 st. 1 frees refugees and stateless persons from getting the proofs abroad; so everyone else has that
duty. The law's exception does not look at the status but at whether the proof can reasonably be asked for.

**The other reading.** The rulebook details the proof of tač. e and is to be read with its exception: where the proof cannot be asked for, čl. 4 has nothing to say. Then
nothing collides (`no_collision_if_exception_read_in`). The state rulebook 7/14 čl. 4 was read so in MH-1427, for its words 'u smislu odredaba' of the point with the
exception. The RS rulebook leaves those words out, and writes 'не може разумно захтијевати' where it means it (čl. 11 st. 2).

**Priority.** A bylaw against the law it executes (its preamble names čl. 11 st. 3, 12 st. 2, 16 and 28 st. 2): ranks differ, neither gives way in its
text. Those articles let the minister regulate 'pribavljanje dokaza' in detail, not change a condition.

Modelling choices.
* Conduct: whether the body goes on without the proof from the country of origin, taking tač. e as no obstacle.
* 'Ne može razumno zahtijevati' is an `OpenTerm`; the theorem takes as given that the ministry finds it so.
-/

namespace BihLaw.Findings.Bih3151

open BihLaw

structure Applicant where
  /-- the ground keeps tač. e among its conditions (čl. 11, 13, 16, 17, 28) -/
  conditionEApplies : Bool
  /-- applied under čl. 16 of the law (refugee, stateless person) -/
  underArticle16 : Bool
  /-- brought proof from the country of origin that no proceedings are pending there -/
  proofFromOrigin : Bool
  /-- brought the same proof from BiH -/
  proofFromBiH : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

/-- Law tač. e, its exception. -/
def cannotBeAsked : OpenTerm Applicant :=
  { term := "osim ako se dokaz o ispunjavanju ovog uslova ne može razumno zahtijevati"
    source := law "čl. 11 st. 1 tač. e"
    decidedBy := "the Ministry of Administration and Local Self-Government, which decides on the application (čl. 31 st. 1), under review by the court"
    why := "the law does not say when a proof cannot reasonably be asked for" }

/-- Law tač. e (quoted above). Conditions encoded: tač. e applies; the proof cannot reasonably be asked for. Allowed: the body goes on without it. -/
def fallsAway : Norm Applicant Bool :=
  { source := law "čl. 11 st. 1 tač. e"
    scope := fun s => s.conditionEApplies = true ∧ cannotBeAsked.Holds s
    deontic := .permission fun _ goesOn => goesOn = true }

/-- Rulebook čl. 4 (quoted above). Condition encoded: tač. e applies. Exception: čl. 7 st. 1. Compliant: the body goes on only with the proof from the
country of origin and the one from BiH. -/
def bothProofs : Norm Applicant Bool :=
  { source := rulebook "čl. 4"
    scope := fun s => s.conditionEApplies = true
    exceptions := [{ source := rulebook "čl. 7 st. 1", holds := fun s => s.underArticle16 = true }]
    deontic := .duty fun s goesOn => goesOn = true → s.proofFromOrigin = true ∧ s.proofFromBiH = true }

/-- A foreigner with permanent residence in Doboj, not a refugee, whose country of origin is at war and whose courts and consulates do not work. The proof from
BiH was brought. -/
def witness : Applicant := ⟨true, false, false, true⟩

/-- `witness`: the law drops the condition; the rulebook has the proof obtained in the country of origin. Taken as given: the proof cannot reasonably be asked
for. -/
theorem conflict (h : cannotBeAsked.Holds witness) : GenuineConflict fallsAway bothProofs := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩, ⟨rfl, ?_⟩, true, rfl, fun hd => Bool.noConfusion (hd rfl).1⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he hh
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h => cases h

/-- Rulebook čl. 4 read with the exception of tač. e. -/
def withLawsException : Norm Applicant Bool :=
  { bothProofs with exceptions := { source := law "čl. 11 st. 1 tač. e", holds := cannotBeAsked.Holds } :: bothProofs.exceptions }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_exception_read_in (s : Applicant) : ¬ Collide fallsAway withLawsException s := by
  intro h
  exact not_collide_of_defeated_right (b := withLawsException) ⟨_, List.Mem.head _, h.1.1.2⟩ h

end BihLaw.Findings.Bih3151
