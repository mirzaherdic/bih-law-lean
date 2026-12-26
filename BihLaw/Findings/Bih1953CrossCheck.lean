import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1953, cross-check (MH-1752)

Second formalization, written without reading `BihLaw.Findings.Bih1953` or the finding's explanation (`docs/method/cross-check.md`), from the
claim in MH-1752 and the text in `corpus/fbih/zakon-o-drzavljanstvu-federacije-bosne-i-hercegovine/` (34/16).

**The texts.**

* Čl. 17: 'Državljanstvo Federacije ne može prestati ako bi lice koje je u pitanju time ostalo bez državljanstva, osim u slučajevima utvrđenim u
  članu 23. tačka a) ovog zakona.'
* Čl. 18 st. 1: 'Državljanin Federacije koji je napunio 18 godina, živi u inozemstvu i ima državljanstvo druge države ili mu je zagarantirano
  sticanje državljanstva druge države, ima pravo odreći se državljanstva Federacije.'
* Čl. 20: a citizen living in the Federation may be released who is 18 (a), is not prosecuted or has served the sentence (b), has paid what is due
  (c) and 'd) da je steklo ili mu je garantirano sticanje državljanstva druge države'.
* Čl. 19 and 22: the decision is annulled at the request of a person who did not acquire the citizenship of the state that gave the guarantee.
* Čl. 2 st. 2: with the citizenship of the Federation that of BiH ends too, unless the person acquires that of Republika Srpska.

**The collision.** Whoever has only a guarantee has no other citizenship yet. If citizenship ends now, the person is without one until the other
state grants its own, and for good if it does not. Čl. 18 and 20 allow the end, čl. 17 excludes it.

**Which conditions to compare.** This decides the finding.

* *The guarantee alone.* 'Ima državljanstvo druge države' and 'zagarantirano sticanje' are different facts, joined by 'ili', and only the second
  meets čl. 17. `docs/method/conflicts.md` compares such alternatives one by one. Then every case of the permission is a case of čl. 17 and
  not the reverse: the permission is the special rule (`settled`). The act fits this. Were čl. 17 to prevail, the words on the guarantee in
  čl. 18, 20 and 21 would never apply, and čl. 19 and 22 would have nothing to annul. Čl. 17 keeps its work where the permission prevails:
  a deprivation under čl. 23 tač. b to f, an agreement (čl. 24).
* *Both alternatives as one class.* The conditions cross and nothing settles the pair (`conflict_if_one_class`).
* *The closing words of čl. 17.* 'Osim u slučajevima utvrđenim u članu 23. tačka a)' names one exception, not čl. 18 or 20. If that is read as a
  clause that čl. 17 applies against every other article of the act, it points back at the special rule and the pair is again unsettled
  (`conflict_if_exception_exclusive`). The words say what čl. 17 excepts; they do not say 'bez obzira na' other articles. They are the
  doubt that is left.

Added after the comparison with the first module (the blind version is the commit 'Blind cross-check modules'). `noStatelessness` takes everyone with no
other citizenship now as left without one. The first module leaves out of čl. 17 whoever acquires the promised citizenship on the very day this
one ends (`no_collision_if_acquired_at_once` there). With that case under the permission and not under čl. 17, the guarantee alone is not
strictly narrower (`conflict_guarantee_alone` there), and `settled` here rests on leaving that case out. Which comparison is right is open:
the finding stays a candidate.
-/

namespace BihLaw.Findings.Bih1953CrossCheck

open BihLaw

/-- How citizenship would end (čl. 16, 23). -/
inductive Way where
  /-- čl. 18 -/
  | renunciation
  /-- čl. 20 -/
  | release
  /-- čl. 23 tač. a: acquired by fraud, false information or concealment -/
  | deprivationForFraud
  /-- čl. 23 tač. b to f -/
  | otherDeprivation
  /-- čl. 24 -/
  | agreement
  deriving DecidableEq

/-- A citizen of the Federation whose citizenship is to end. -/
structure Citizen where
  way : Way
  age : Nat
  livesAbroad : Bool
  livesInFederation : Bool
  /-- has the citizenship of another state -/
  foreign : Bool
  /-- another state has guaranteed its citizenship -/
  guaranteed : Bool
  /-- čl. 20 tač. b: no proceedings, or the sentence was served -/
  noPendingCriminalCase : Bool
  /-- čl. 20 tač. c -/
  obligationsPaid : Bool

/-- What happens to the citizenship now. -/
inductive Outcome where
  | ends
  | kept
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

/-- The conditions of čl. 18 st. 1 and of čl. 20 other than the one on a foreign citizenship. -/
def Otherwise (c : Citizen) : Prop :=
  18 ≤ c.age ∧
    ((c.way = .renunciation ∧ c.livesAbroad = true) ∨
      (c.way = .release ∧ c.livesInFederation = true ∧ c.noPendingCriminalCase = true ∧ c.obligationsPaid = true))

/-- čl. 18 st. 1 and čl. 20, the alternative of the guarantee alone. -/
def guaranteeOnly : Norm Citizen Outcome :=
  { source := src "čl. 18 st. 1, čl. 20 tač. d"
    scope := fun c => Otherwise c ∧ c.guaranteed = true ∧ c.foreign = false
    deontic := .permission fun _ o => o = .ends }

/-- čl. 18 st. 1 and čl. 20, both alternatives. -/
def wholeClass : Norm Citizen Outcome :=
  { source := src "čl. 18 st. 1, čl. 20 tač. d"
    scope := fun c => Otherwise c ∧ (c.foreign = true ∨ c.guaranteed = true)
    deontic := .permission fun _ o => o = .ends }

/-- The exception čl. 17 names. -/
def fraud : Exception Citizen :=
  { source := src "čl. 23 tač. a", holds := fun c => c.way = .deprivationForFraud }

/-- čl. 17. Condition: the person would be left without a citizenship, i.e. has no other now. -/
def noStatelessness : Norm Citizen Outcome :=
  { source := src "čl. 17"
    scope := fun c => c.foreign = false
    exceptions := [fraud]
    deontic := .duty fun _ o => o = .kept }

/-- An adult living abroad with a guarantee and no foreign citizenship yet, who renounces. -/
def renouncing : Citizen := ⟨.renunciation, 30, true, false, false, true, true, true⟩

/-- The same in the Federation, asking for release. -/
def released : Citizen := ⟨.release, 30, false, true, false, true, true, true⟩

theorem not_fraud {c : Citizen} (h : c.way ≠ .deprivationForFraud) : ∀ e ∈ noStatelessness.exceptions, ¬ e.holds c := by
  intro e he hh
  cases List.mem_singleton.mp he
  exact h hh

/-- The two articles do meet: the literal collision, for renunciation and for release. -/
theorem collide : Collide guaranteeOnly noStatelessness renouncing ∧ Collide guaranteeOnly noStatelessness released :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, Or.inl ⟨rfl, rfl⟩⟩, rfl, rfl⟩, ⟨rfl, not_fraud (by decide)⟩, .ends, rfl, by intro h; cases h⟩,
   ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, Or.inr ⟨rfl, rfl, rfl, rfl⟩⟩, rfl, rfl⟩, ⟨rfl, not_fraud (by decide)⟩, .ends, rfl,
      by intro h; cases h⟩⟩

theorem guaranteeOnly_narrower : MoreSpecific guaranteeOnly noStatelessness :=
  ⟨fun _ h => h.2.2, ⟨.otherDeprivation, 30, true, false, false, false, true, true⟩, rfl, by intro h; cases h.2.1⟩

/-- The guarantee is the special case of čl. 17 and the act's special rule for it prevails. -/
theorem settled : Settled guaranteeOnly noStatelessness :=
  settled_specialis_within_act rfl rfl rfl guaranteeOnly_narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict guaranteeOnly noStatelessness :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The reading not taken: with both alternatives as one class the conditions cross. -/
theorem conflict_if_one_class : GenuineConflict wholeClass noStatelessness :=
  ⟨renouncing,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, Or.inl ⟨rfl, rfl⟩⟩, Or.inr rfl⟩, ⟨rfl, not_fraud (by decide)⟩, .ends, rfl,
      by intro h; cases h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.renunciation, 30, true, false, true, false, true, true⟩) ⟨⟨by decide, Or.inl ⟨rfl, rfl⟩⟩, Or.inl rfl⟩
        (by intro h; cases h))
      (not_moreSpecific_of (t := ⟨.renunciation, 30, true, false, false, false, true, true⟩) rfl
        (by intro h; rcases h.2 with h | h <;> cases h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 17 if its one named exception were a clause of priority over the rest of the act. -/
def exclusive : Norm Citizen Outcome :=
  { noStatelessness with overrides := fun s => s.act = "Zakon o državljanstvu Federacije Bosne i Hercegovine" }

/-- On that reading the special rule and the clause point opposite ways. -/
theorem conflict_if_exception_exclusive : GenuineConflict guaranteeOnly exclusive :=
  ⟨renouncing, collide.1, fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩),
    fun h => h.2 .specialis ⟨rfl, rfl, guaranteeOnly_narrower⟩⟩

end BihLaw.Findings.Bih1953CrossCheck
