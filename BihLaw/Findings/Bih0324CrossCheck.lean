import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0324, cross-check (MH-526)

Second formalization, written without reading `BihLaw.Findings.Bih0324` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09):

* čl. 33 st. 1: "Period na koji se bira akademsko osoblje na univerzitetu je: … viši asistent na period
  od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa; lektor na
  period od pet godina bez mogućnosti reizbora; …". A prohibition: a lektor may not be re-elected, a viši
  asistent only with a third-cycle degree.
* čl. 27 st. 2: lektor and viši asistent are titles the university awards.
* čl. 63 st. 1: RS laws in the field are to be harmonized with the act.
* čl. 65: not for theological faculties, schools and academies (an exception).

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 89: "Period na koji se bira akademsko osoblje u saradničko zvanje je: … 4) viši asistent – na period
  od pet godina, sa mogućnošću jednog ponovnog izbora, 5) lektor – na period od pet godina, sa mogućnošću
  jednog ponovnog izbora." A permission of one re-election, with no degree condition.
* čl. 79 st. 8: "Saradnička zvanja na univerzitetu su: asistent, umjetnički saradnik, viši asistent, viši
  umjetnički saradnik i lektor, …".
* čl. 81 st. 1 tač. 5 and 6: a second-cycle degree (or magistar nauka) suffices to be elected viši asistent
  or lektor; no doctorate is required for re-election anywhere in the act.
* čl. 150 st. 1: not for theological institutions.

**Conduct.** Whether the person is re-elected to the same title.
-/

namespace BihLaw.Findings.Bih0324CrossCheck

open BihLaw

inductive Title where
  | lektor
  | visiAsistent
  | other
  deriving Repr, DecidableEq

/-- A decision on re-electing a member of a university's academic staff to the same title after the
election period. -/
structure Situation where
  /-- a higher-education institution in BiH (Okvirni zakon čl. 10 st. 1) -/
  higherEducationInstitution : Bool
  /-- a university -/
  university : Bool
  /-- an RS institution under the RS law (čl. 1) -/
  inRS : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65, RS čl. 150) -/
  theological : Bool
  /-- the title held -/
  title : Title
  /-- the person holds a third-cycle (doctoral) degree -/
  thirdCycleDegree : Bool
  /-- re-elections to this title the person has already had -/
  priorReelections : Nat
  /-- the decision is on re-election to the same title -/
  reelectionDecision : Bool
  deriving Repr, DecidableEq

structure Conduct where
  reelect : Bool
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoRS (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def stateTheological : Exception Situation :=
  { source := ozvo "čl. 65", holds := fun s => s.theological = true }

def rsTheological : Exception Situation :=
  { source := zvoRS "čl. 150 st. 1", holds := fun s => s.theological = true }

/-- Okvirni zakon čl. 33 st. 1, alineje 2 and 3: a lektor "bez mogućnosti reizbora"; a viši asistent
"s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa". Conditions: a
higher-education institution that is a university ("na univerzitetu"), a decision on re-election of a
lektor or viši asistent. Exception: čl. 65. -/
def stateReelection : Norm Situation Conduct :=
  { source := ozvo "čl. 33 st. 1",
    scope := fun s => s.higherEducationInstitution = true ∧ s.university = true ∧
      s.reelectionDecision = true ∧ (s.title = .lektor ∨ s.title = .visiAsistent),
    exceptions := [stateTheological],
    deontic := .duty fun s c =>
      (s.title = .lektor → c.reelect = false) ∧
      (s.title = .visiAsistent → c.reelect = true → s.thirdCycleDegree = true) }

/-- RS čl. 89 tač. 4 and 5: a viši asistent and a lektor are elected for five years "sa mogućnošću jednog
ponovnog izbora". Conditions: an RS university (čl. 79 st. 8), a decision on re-election of a lektor or
viši asistent who has not yet been re-elected. Exception: čl. 150 st. 1. -/
def rsReelection : Norm Situation Conduct :=
  { source := zvoRS "čl. 89 tač. 4, 5",
    scope := fun s => s.inRS = true ∧ s.university = true ∧ s.reelectionDecision = true ∧
      (s.title = .lektor ∨ s.title = .visiAsistent) ∧ s.priorReelections = 0,
    exceptions := [rsTheological],
    deontic := .permission fun _ c => c.reelect = true }

/-- A lektor of an RS university, not yet re-elected, whose five-year period ends. -/
def witness : Situation :=
  { higherEducationInstitution := true, university := true, inRS := true, theological := false,
    title := .lektor, thirdCycleDegree := false, priorReelections := 0, reelectionDecision := true }

/-- A viši asistent of an RS university without a third-cycle degree, not yet re-elected. -/
def witnessSeniorAssistant : Situation :=
  { witness with title := .visiAsistent }

theorem rs_applies (s : Situation) (h1 : s.inRS = true) (h2 : s.university = true)
    (h3 : s.reelectionDecision = true) (h4 : s.title = .lektor ∨ s.title = .visiAsistent)
    (h5 : s.priorReelections = 0) (h6 : s.theological = false) : rsReelection.applies s := by
  refine ⟨⟨h1, h2, h3, h4, h5⟩, ?_⟩
  intro e he
  simp only [rsReelection, List.mem_singleton] at he
  subst he
  simp [rsTheological, h6]

theorem state_applies (s : Situation) (h1 : s.higherEducationInstitution = true)
    (h2 : s.university = true) (h3 : s.reelectionDecision = true)
    (h4 : s.title = .lektor ∨ s.title = .visiAsistent) (h6 : s.theological = false) :
    stateReelection.applies s := by
  refine ⟨⟨h1, h2, h3, h4⟩, ?_⟩
  intro e he
  simp only [stateReelection, List.mem_singleton] at he
  subst he
  simp [stateTheological, h6]

/-- Re-electing the lektor is allowed by RS čl. 89 tač. 5 and forbidden by Okvirni zakon čl. 33 st. 1. -/
theorem clash_lektor : Deontic.Clash rsReelection.deontic stateReelection.deontic witness :=
  ⟨⟨true⟩, rfl, fun h => Bool.noConfusion (h.1 rfl)⟩

/-- Re-electing the viši asistent without a doctorate: allowed (RS čl. 89 tač. 4), forbidden (Okvirni zakon
čl. 33 st. 1). -/
theorem clash_seniorAssistant :
    Deontic.Clash rsReelection.deontic stateReelection.deontic witnessSeniorAssistant :=
  ⟨⟨true⟩, rfl, fun h => Bool.noConfusion (h.2 rfl rfl)⟩

/-- The witness: a lektor of a (non-theological) RS university at the end of the first five-year period.
The RS law allows one re-election; the Okvirni zakon allows none. Different legal orders, neither
yielding: genuine. -/
theorem conflict : GenuineConflict rsReelection stateReelection :=
  ⟨witness,
    ⟨rs_applies witness rfl rfl rfl (Or.inl rfl) rfl rfl,
      state_applies witness rfl rfl rfl (Or.inl rfl) rfl, clash_lektor⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a viši asistent without a third-cycle degree. -/
theorem conflict_seniorAssistant : GenuineConflictAt rsReelection stateReelection witnessSeniorAssistant :=
  ⟨⟨rs_applies _ rfl rfl rfl (Or.inr rfl) rfl rfl,
      state_applies _ rfl rfl rfl (Or.inr rfl) rfl, clash_seniorAssistant⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0324CrossCheck
