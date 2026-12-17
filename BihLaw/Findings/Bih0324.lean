import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0324: re-election of a lector and a senior assistant at a university in Republika Srpska: lector without re-election, senior assistant re-elected only after reaching the third cycle (Okvirni zakon o visokom obrazovanju čl. 33 st. 1) vs both may be re-elected once, with no third-cycle condition (RS Zakon o visokom obrazovanju čl. 89 tač. 4 and 5)

Formalized in MH-519.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 33 st. 1: 'Period na
koji se bira akademsko osoblje na univerzitetu je: … viši asistent na period od pet godina s mogućnošću ponovnog izbora
isključivo ako postigne stepen trećeg ciklusa; … lektor na period od pet godina bez mogućnosti reizbora;'. Text: 59/07
with 59/09 applied by hand (59/09 changed only čl. 6 and čl. 61).

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24), čl. 89: 'Period na koji se bira
akademsko osoblje u saradničko zvanje je: … 4) viši asistent – na period od pet godina, sa mogućnošću jednog ponovnog
izbora, 5) lektor – na period od pet godina, sa mogućnošću jednog ponovnog izbora.' čl. 79 st. 8: 'Saradnička zvanja na
univerzitetu su: asistent, umjetnički saradnik, viši asistent, viši umjetnički saradnik i lektor …'. The minimum
conditions for a senior assistant (čl. 81 st. 1 tač. 5) ask for the second cycle or a master's degree, not the third
cycle. Transitional čl. 138 st. 1 keeps titles elected under the earlier law until their terms end; it does not govern
re-election.

Modelling choices.
* Situation: a member of the academic staff of a university in Republika Srpska whose term in a title ends and who
  stands for election to the same title: the title (`Title`), the number of earlier elections to it (`elections`) and
  whether he has reached the third cycle (`thirdCycle`).
* Conduct: whether the senate re-elects him to the same title (`Bool`).
* The RS norms are permissions ('sa mogućnošću jednog ponovnog izbora'): they allow a second election to the title. The
  framework's 'bez mogućnosti reizbora' is a prohibition, and 'isključivo ako postigne stepen trećeg ciklusa' allows a
  re-election only in that case, so without the third cycle it forbids it (the word 'isključivo' says so; no reading
  a contrario of a bare permission is needed).
* Reading: čl. 33 st. 1 fixes the terms and re-election rules itself; it does not leave them to RS law as a minimum
  (čl. 63 st. 2 leaves to RS law only what the framework does not regulate). A reading of 'bez mogućnosti reizbora' and
  'isključivo ako' as mere guarantees removes the collision.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the entities in higher education at all is a
  constitutional question this module does not decide; no clause of either act orders the norms, so no reconciling
  priority rule applies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0324

/-- Titles the two articles name for a university's associates. -/
inductive Title where
  | lector
  | seniorAssistant
  deriving Repr, DecidableEq

/-- A member of the academic staff of a university in Republika Srpska whose term ends and who stands for election to
the same title. -/
structure Candidate where
  /-- The title he holds and stands for again. -/
  title : Title
  /-- How many times he has been elected to that title so far. -/
  elections : Nat
  /-- He has reached the degree of the third cycle ('postigne stepen trećeg ciklusa'). -/
  thirdCycle : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
    article := article }

/-- Framework čl. 33 st. 1, indent 3: 'lektor na period od pet godina bez mogućnosti reizbora'.

Conditions encoded: a lector at a university who has been elected to the title before. Compliant: he is not
re-elected. -/
def frameworkLector : Norm Candidate Bool :=
  (fixes (frameworkSource "čl. 33 st. 1")
    (fun s => s.title = .lector ∧ 1 ≤ s.elections) false).toNorm

/-- Framework čl. 33 st. 1, indent 2: 'viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo
ako postigne stepen trećeg ciklusa'.

Conditions encoded: a senior assistant at a university who has been elected to the title before and has not reached
the third cycle. Compliant: he is not re-elected. -/
def frameworkSeniorAssistant : Norm Candidate Bool :=
  (fixes (frameworkSource "čl. 33 st. 1")
    (fun s => s.title = .seniorAssistant ∧ 1 ≤ s.elections ∧ s.thirdCycle = false) false).toNorm

/-- RS čl. 89 tač. 5: 'lektor – na period od pet godina, sa mogućnošću jednog ponovnog izbora'.

Conditions encoded: a lector elected to the title once. Allowed: re-election. -/
def rsLector : Norm Candidate Bool :=
  ({ source := rsSource "čl. 89 tač. 5"
     applies := fun s => s.title = .lector ∧ s.elections = 1
     allows := fun _ c => c = true } : Permission Candidate Bool).toNorm

/-- RS čl. 89 tač. 4: 'viši asistent – na period od pet godina, sa mogućnošću jednog ponovnog izbora'.

Conditions encoded: a senior assistant elected to the title once (no third-cycle condition). Allowed: re-election. -/
def rsSeniorAssistant : Norm Candidate Bool :=
  ({ source := rsSource "čl. 89 tač. 4"
     applies := fun s => s.title = .seniorAssistant ∧ s.elections = 1
     allows := fun _ c => c = true } : Permission Candidate Bool).toNorm

/-- Witness: a lector of foreign language at a faculty of a university in Republika Srpska, elected for five years,
whose term ends; he applies in the competition for the same title. -/
def witnessLector : Candidate := { title := .lector, elections := 1, thirdCycle := false }

/-- Witness: a senior assistant with a master's degree (the second cycle, RS čl. 81 st. 1 tač. 5), elected for five
years, who has not obtained a doctorate when the term ends and applies for the same title. -/
def witnessSeniorAssistant : Candidate := { title := .seniorAssistant, elections := 1, thirdCycle := false }

/-- In the lector witness both norms govern: the RS law allows his one re-election, the framework forbids any
re-election of a lector. The re-election the RS law allows is conduct the framework makes unlawful. Different legal
orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkLector rsLector :=
  ⟨witnessLector, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- In the senior-assistant witness both norms govern: the RS law allows his one re-election without a doctorate, the
framework allows a senior assistant's re-election only once he reaches the third cycle. Genuine as above. -/
theorem conflict_seniorAssistant : GenuineConflict frameworkSeniorAssistant rsSeniorAssistant :=
  ⟨witnessSeniorAssistant,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a senior assistant who has reached the third cycle is outside the framework's prohibition, so his RS
re-election collides with nothing in it. -/
theorem no_collision_with_doctorate :
    ¬ Collide frameworkSeniorAssistant rsSeniorAssistant
      { title := .seniorAssistant, elections := 1, thirdCycle := true } := by
  intro ⟨⟨⟨_, _, h⟩, _⟩, _⟩
  cases h

end BihLaw.Findings.Bih0324
