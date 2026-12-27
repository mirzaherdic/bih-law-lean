import BihLaw.Findings.Bih3591

/-!
# BIH-3595 (rejected): resident employed by a UN agency or the OHR: no contributions on income exempt from income tax (RS Zakon o doprinosima čl. 21 st. 1) vs a base of at least the average gross wage (čl. 13 st. 2)

Decided in MH-2441. Source: `BihLaw/Findings/Bih3591.lean`.

* čl. 21 st. 1: 'Doprinosi se ne plaćaju na prihode koji ne predstavljaju dohodak ili koji su oslobođeni plaćanja poreza na dohodak u smislu zakona kojim se uređuje porez na dohodak.'
* Zakon o porezu na dohodak čl. 9 st. 2: 'Rezidenti Republike Srpske koji su zaposleni kod Organizacije ujedinjenih nacija i njenih specijalizovanih agencija i OHR-a oslobođeni su od
  plaćanja poreza na dohodak.'
* čl. 13 st. 2: the base of the persons of čl. 3 st. 1 tač. 4 'iznosi najmanje prosječnu bruto platu …'.

**Čl. 21 st. 1 is an exception to the duty to pay, on whatever base.**
1. It stands under 'Oslobađanje od plaćanja', and an exemption supposes a duty it lifts.
2. It must reach the special bases to have any use. The general base of čl. 10 st. 1 is only income 'na koji se plaća porez na dohodak', so exempt income is outside it already.
3. Čl. 3 st. 1 tač. 4 and čl. 13 st. 2 keep their use: employees of foreign companies, of diplomatic missions and of other international organizations. The income tax law frees those only if they are not
   residents (čl. 9 st. 1 tač. 4).
That pensions, exempt from income tax, still bear a contribution (čl. 16 st. 2, 22 st. 2 tač. 2) is no counter-example: rules for that one income, narrower than čl. 21 st. 1.
An inference from the act's structure: `conflict_if_no_exception` is the reading not taken. It leaves the worker without contributions; whether that is wise is not a question of conflict.
-/

namespace BihLaw.Findings.Bih3595

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih3591

/-- The employers of čl. 3 st. 1 tač. 4, and a resident one. -/
inductive Payer where
  /-- 'Organizacija ujedinjenih nacija i njene specijalizovane agencije', 'OHR' -/
  | unOrOhr
  | otherInternational
  | foreignMission
  | foreignCompany
  | resident
  deriving DecidableEq, Repr

/-- A resident of RS employed in RS, and the income from that work. -/
structure Employee where
  payer : Payer
  treatyOtherwise : Bool
  /-- the income is exempt from income tax on another ground (Zakon o porezu na dohodak čl. 8) or is no 'dohodak' -/
  otherwiseExempt : Bool
  average : Nat
  deriving Repr

/-- Čl. 21 st. 1 with čl. 9 st. 2 of the income tax law (quoted above). -/
def exempt (e : Employee) : Prop := e.payer = .unOrOhr ∨ e.otherwiseExempt = true

/-- Čl. 21 st. 1: no contributions are paid. The conduct is the base on which they are paid, 0 for none. -/
def cl21 : Norm Employee Base :=
  { source := zd "čl. 21 st. 1", scope := exempt, deontic := .permission fun _ b => b = 0 }

/-- Čl. 13 st. 2 with čl. 3 st. 1 tač. 4, alone. Conditions: employed in RS by a non-resident, an international organization or a mission; no treaty that rules otherwise. -/
def cl13Literal : Norm Employee Base :=
  { source := zd "čl. 13 st. 2", scope := fun e => e.payer ≠ .resident ∧ e.treatyOtherwise = false
    deontic := .duty fun e b => e.average ≤ b }

/-- Čl. 21 st. 1 as an exception of the duty. -/
def exemption : Exception Employee := { source := zd "čl. 21 st. 1", holds := exempt }

def cl13 : Norm Employee Base := { cl13Literal with exceptions := [exemption] }

/-- Where the exemption holds the duty is lifted: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict cl21 cl13 :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 exemption (List.mem_cons_self ..) hc.1.1

/-- Čl. 13 st. 2 keeps its use: it governs the employee of a foreign company. -/
theorem still_governs : cl13.applies { payer := .foreignCompany, treatyOtherwise := false, otherwiseExempt := false, average := 200000 } := by
  refine ⟨⟨fun h => Payer.noConfusion h, rfl⟩, ?_⟩
  intro e he
  rcases List.mem_singleton.1 he with rfl
  rintro (h | h)
  · exact Payer.noConfusion h
  · exact Bool.noConfusion h

def unEmployee : Employee := { payer := .unOrOhr, treatyOtherwise := false, otherwiseExempt := false, average := 200000 }

/-- Control, the reading not taken: were čl. 21 st. 1 no exception of čl. 13 st. 2, the two would collide and nothing would order them. -/
theorem conflict_if_no_exception : GenuineConflict cl21 cl13Literal :=
  genuine_of_one_act (s := unEmployee) (t₁ := { unEmployee with treatyOtherwise := true }) (t₂ := { unEmployee with payer := .foreignCompany })
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨fun h => Payer.noConfusion h, rfl⟩,
      0, rfl, (by decide : ¬ (200000 : Nat) ≤ 0)⟩ rfl
    (Or.inl rfl) (fun h => Bool.noConfusion h.2) ⟨fun h => Payer.noConfusion h, rfl⟩
    (fun h => h.elim (fun e => Payer.noConfusion e) (fun e => Bool.noConfusion e))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3595
