import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1513 (rejected): a cantonal inspector's decision in Zapadnohercegovački kanton says that an appeal does not suspend it (Zakon o inspekcijama čl. 142 st. 2 tač. e) vs an appeal suspends execution unless a law provides otherwise (čl. 152 st. 3)

Rejected in MH-1062. Zakon o inspekcijama Županije Zapadnohercegovačke, Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25
applied in `corpus/`, no official consolidation).

Čl. 142 st. 2: 'Rješenje mora biti u pisanom obliku i obvezno sadrži:' … tač. e: 'u dispozitivu se navodi i rok do kojeg se određena upravna
mjera mora izvršiti, nalog da je subjekt nadzora obvezan županijskog inspektora obavijestiti o izvršenoj upravnoj mjeri i da izjavljena
žalba na rješenje ne odlaže njegovo izvršenje;' tač. i: 'kad žalba ne odlaže izvršenje rješenja u obrazloženju rješenja navodi se i propis
kojim je to određeno;'. Čl. 152 st. 3: 'Žalba na rješenje županijskog inspektora o upravnim mjerama odgađa izvršenje rješenja ako ovim ili
posebnim zakonom nije drugačije određeno.'

Tač. e is a rule on what the decision says; čl. 152 st. 3 on what the appeal does. They can clash only if the sentence in the operative
part has effect, i.e. if tač. e has the appeal not suspend. The act can then be read in two ways, and neither leaves a genuine conflict:
* `everyDecision`: tač. e, whose words have no condition, takes the suspensive effect from every decision on measures. Then this law
  itself ('ovim … zakonom') provides otherwise, and čl. 152 st. 3 gives way in its own words (`settled`). The same clause settled BIH-0455
  (FBiH Zakon o inspekcijama čl. 136 st. 2).
* `whereExcluded`: the sentence belongs in the decision only where an appeal does not suspend, as tač. i ('kad žalba ne odlaže') says for
  the statement of reasons. This is the better reading: on the first, čl. 152 st. 3 would never apply and čl. 141 st. 7, 141a st. 4,
  146 st. 8, 147 st. 2, 148 st. 4 and 149 st. 2 would be needless. Then the two rules never meet (`no_collision_whereExcluded`).
If tač. e governs the text alone, without effect, an inspector who writes the sentence in every decision writes something untrue where the
appeal suspends; that is a drafting defect of tač. e, but čl. 152 st. 3 does not say what a decision must contain, so one conduct still
meets both.
-/

namespace BihLaw.Findings.Bih1513

/-- How čl. 142 st. 2 tač. e is read (see above). -/
inductive Reading where
  | everyDecision
  | whereExcluded
  deriving DecidableEq, Repr

/-- An appeal lodged in time against a decision ('rješenje') of a cantonal inspector. -/
structure Appeal where
  /-- The decision orders administrative measures (čl. 142 st. 1). -/
  onMeasures : Bool
  /-- Another provision excludes the suspensive effect, e.g. čl. 141 st. 7, 141a st. 4 or a special law. -/
  excludedElsewhere : Bool
  deriving Repr

/-- What the appeal does to the execution of the decision. -/
inductive Effect where
  | suspends
  | doesNotSuspend
  deriving DecidableEq, Repr

def act : String := "Zakon o inspekcijama Županije Zapadnohercegovačke"

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := act,
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

/-- Čl. 142 st. 2 tač. e (quoted above), its sentence given effect. Conditions: an appeal against a decision on measures; on the second
reading, one whose suspensive effect another provision excludes. Compliant: the appeal does not suspend. -/
def sentenceInDecision (r : Reading) : Norm Appeal Effect :=
  { source := src "čl. 142 st. 2 tač. e"
    scope := fun a => a.onMeasures = true ∧ (r = .whereExcluded → a.excludedElsewhere = true)
    deontic := .duty fun _ e => e = .doesNotSuspend }

/-- The provisions that exclude the suspensive effect, e.g. čl. 141a st. 4: 'Žalba na rješenje iz stavka (1) ovog članka ne odgađa
izvršenje rješenja.' -/
def excluded : Exception Appeal :=
  { source := src "čl. 141 st. 7, čl. 141a st. 4"
    holds := fun a => a.excludedElsewhere = true }

/-- Čl. 152 st. 3 (quoted above). Conditions: an appeal against a decision on measures. Compliant: the appeal suspends. It yields to its
own act: 'ako ovim ili posebnim zakonom nije drugačije određeno'. -/
def appealSuspends : Norm Appeal Effect :=
  { source := src "čl. 152 st. 3"
    scope := fun a => a.onMeasures = true
    exceptions := [excluded]
    yields := fun s => s.act = act
    deontic := .duty fun _ e => e = .suspends }

/-- An appeal against an order to remedy a minor defect; no other provision excludes the suspensive effect. -/
def witness : Appeal := { onMeasures := true, excludedElsewhere := false }

/-- On the first reading the rules do collide … -/
theorem collide : Collide (sentenceInDecision .everyDecision) appealSuspends witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Reading.noConfusion h⟩, ⟨rfl, ?_⟩,
    fun _ ⟨h1, h2⟩ => Effect.noConfusion (h1.symm.trans h2)⟩
  intro e he
  simp only [appealSuspends, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h

/-- … but čl. 152 st. 3 yields to the other provision of its own act, and nothing points back: settled. -/
theorem settled : Settled (sentenceInDecision .everyDecision) appealSuspends := by
  refine ⟨⟨.express, rfl, .inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    obtain ⟨t, ht, hn⟩ := hp.2.2.2
    exact hn ht.1
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- On the second reading the two rules never govern one appeal. -/
theorem no_collision_whereExcluded (a : Appeal) : ¬ Collide (sentenceInDecision .whereExcluded) appealSuspends a := fun h =>
  not_collide_of_defeated_right ⟨excluded, List.mem_singleton_self _, h.1.1.2 rfl⟩ h

/-- No genuine conflict on either reading. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict (sentenceInDecision r) appealSuspends := by
  intro ⟨a, h⟩
  cases r with
  | everyDecision => exact not_genuine_of_settled (.inl settled) h
  | whereExcluded => exact no_collision_whereExcluded a h.1

end BihLaw.Findings.Bih1513
