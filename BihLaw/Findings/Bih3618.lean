import BihLaw.Defeasible

/-!
# BIH-3618 (rejected): a mandate for the mandatary's own claim after the principal's bankruptcy (Brčko Zakon o obligacionim odnosima čl. 770 vs Zakon o stečaju čl. 134 st. 1)

Formalized in MH-2442 from the corpus text of the Zakon o obligacionim odnosima (ekavian, from a Serbian Government body, not a gazette page) and
Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25).

A company owes a supplier and gives it a mandate to sell goods of the company and keep the price up to the debt; then the company goes bankrupt. By čl. 770
'nalog ne prestaje … stečajem nalogodavca', by čl. 134 st. 1 a mandate on assets of the estate 'prestaje otvaranjem stečajnog postupka'. They collide (`collide`).

The conditions cross (`conditions_cross`). Čl. 770 asks for the purpose of the mandate and not what assets it concerns; čl. 134 st. 1 asks what assets it concerns
('koji se odnosi na imovinu koja ulazi u stečajnu masu') and not its purpose. Assets outside the estate exist: it holds the debtor's assets 'ako drugim propisima
nije predviđeno drugačije' (čl. 89 st. 1), and the debtor may be an individual. So *lex specialis* does not order the two, and the later bankruptcy law prevails
(`settled`): the mandate has ended. Its exceptions are its own: damage to avert until the trustee takes over (st. 2), a mandatary who does not know (st. 4).

The reading not taken is proved as a control: with the words on the estate read as a limit on the effect and not as a condition of the rule, čl. 770 is the special
and earlier rule and the conflict is genuine (`genuine_if_estate_limits_the_effect`).

That the SFRJ law applies in the District as its own law is an inference (`corpus/sources/brcko.md`). The rejection does not need it: if the law did not apply, there would be
no second norm.
-/

namespace BihLaw.Findings.Bih3618

open BihLaw

/-- A mandate ('nalog') whose principal is a debtor over whom bankruptcy proceedings are open. The other events of čl. 770 (death, loss of capacity, revocation,
the mandatary's bankruptcy) are different facts, on which čl. 134 says nothing. -/
structure Case where
  /-- 'dat da bi nalogoprimac mogao postići ispunjenje nekog svog potraživanja od nalogodavca'. -/
  forOwnClaim : Bool
  /-- 'odnosi se na imovinu koja ulazi u stečajnu masu'. -/
  onEstate : Bool
  /-- Going on averts damage ('radi otklanjanja štete'). -/
  avertsDamage : Bool
  /-- The trustee has taken the business over. -/
  takenOver : Bool
  /-- 'bez svoje krivice nije saznao za otvaranje stečajnog postupka'. -/
  unaware : Bool

def zoo (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o obligacionim odnosima"
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89", article }

def stecaj (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o stečaju"
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)", article }

/-- What the mandatary does. -/
inductive Act where
  /-- Carries the mandate out. -/
  | goOn
  | stop
  deriving DecidableEq, Repr

/-- Čl. 770: 'Kad je nalog dat da bi nalogoprimac mogao postići ispunjenje nekog svog potraživanja od nalogodavca, … nalog ne prestaje ni smrću, ni stečajem
nalogodavca ili nalogoprimca'. The mandate goes on, and with it the authority of čl. 749 st. 2. In force 1. 10. 1978 (čl. 1109). -/
def survives : Norm Case Act :=
  { source := zoo "čl. 770"
    enacted := 19781001
    scope := fun s => s.forOwnClaim = true
    deontic := .permission fun _ a => a = .goOn }

/-- Čl. 134 st. 1: 'Nalog o obavljanju poslova stečajnog dužnika koji se odnosi na imovinu koja ulazi u stečajnu masu prestaje otvaranjem stečajnog postupka.'
Exceptions: st. 2 ('radi otklanjanja štete, … sve dok stečajni upravnik ne preuzme obavljanje posla') and st. 4 ('bez svoje krivice nije saznao').
In force 29. 6. 2019 (16/19; no later amendment changes the result, since any date is after 1978). -/
def ends : Norm Case Act :=
  { source := stecaj "čl. 134 st. 1"
    enacted := 20190629
    scope := fun s => s.onEstate = true
    exceptions :=
      [{ source := stecaj "čl. 134 st. 2", holds := fun s => s.avertsDamage = true ∧ s.takenOver = false },
       { source := stecaj "čl. 134 st. 4", holds := fun s => s.unaware = true }]
    deontic := .duty fun _ a => a ≠ .goOn }

/-- The supplier who may sell the company's goods for its own claim, knows of the bankruptcy and averts no damage by selling. -/
def supplier : Case := { forOwnClaim := true, onEstate := true, avertsDamage := false, takenOver := true, unaware := false }

theorem ends_applies : ends.applies supplier := by
  refine ⟨rfl, fun e he => ?_⟩
  simp only [ends, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun h => Bool.noConfusion h.1
  · exact fun h => Bool.noConfusion h

theorem collide : Collide survives ends supplier :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, ends_applies, .goOn, rfl, fun h => h rfl⟩

/-- A mandate for the mandatary's claim on an asset outside the estate; a mandate on the estate in the principal's interest only. -/
theorem conditions_cross : ¬ MoreSpecific survives ends ∧ ¬ MoreSpecific ends survives :=
  ⟨not_moreSpecific_of (t := { supplier with onEstate := false }) rfl (fun h => Bool.noConfusion h),
    not_moreSpecific_of (t := { supplier with forOwnClaim := false }) rfl (fun h => Bool.noConfusion h)⟩

/-- *Lex posterior*: the mandate on assets of the estate has ended. -/
theorem settled : Settled ends survives := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict survives ends := fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## The reading not taken -/

/-- Čl. 134 st. 1 as a rule on every mandate of the debtor, the estate being only the limit of its effect. -/
def endsForEstate : Norm Case Act :=
  { ends with
    scope := fun _ => True
    deontic := .duty fun s a => s.onEstate = true → a ≠ .goOn }

/-- Control: compared so, čl. 770 is special and earlier, and the conflict is genuine. -/
theorem genuine_if_estate_limits_the_effect : GenuineConflict survives endsForEstate :=
  ⟨supplier,
    ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨trivial, ends_applies.2⟩, .goOn, rfl, fun h => h rfl rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, { supplier with forOwnClaim := false }, trivial, fun h => Bool.noConfusion h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih3618
