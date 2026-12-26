import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2463: late and careless work by staff of the Indirect Taxation Authority: a light breach (rulebook čl. 19 tač. a) vs a serious one (Zakon o Upravi za indirektno oporezivanje čl. 58 st. 2 tač. b)

Formalized in MH-1851. P = the rulebook (Službeni glasnik BiH 6/20), ZU = the law on the Authority (89/05).

* P čl. 19: 'Lakšom povredom službene dužnosti smatra se: a) neblagovremeno i neuredno izvršavanje povjerenih poslova koje može imati lakše
  posljedice u vršenju službene dužnosti'.
* ZU čl. 58 st. 2: 'Teže povrede službene dužnosti su: … b) neizvršavanje ili nesavjesno, nepravovremeno i nemarno vršenje povjerenih poslova'.

Readings.
* **The overlap.** ZU asks for three things together ('i'): unconscientious, late and negligent. P asks for late and untidy work that can have slight
  consequences. Neither excludes the other, so the scope of each keeps its own words and the witness meets all of them. Late, untidy work that is not
  also unconscientious and negligent is outside the law (`no_collision_conscientious`), and there the rulebook stands.
* **Delegation.** ZU čl. 58 st. 1 and čl. 57 st. 4 leave to the rulebook the light breaches and the 'oblici' (forms) of the serious ones 'iz člana 58. stav
  (2)'. Neither lets it move to the light ones conduct that st. 2 itself names as serious; this is no `yields` clause.
* **P čl. 21** repeats the law's words as a serious breach (tač. i: 'ostali oblici'). A body could read čl. 19 tač. a as meant only for work below that
  level (`residual`), and nothing would collide (`no_collision_if_residual`). The text draws its line by the consequences instead.
* The words of degree are open terms: the theorem says there is a conflict if the body finds them met.
-/

namespace BihLaw.Findings.Bih2463

open BihLaw

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 6/20", article }

def authorityLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 89/05", article }

/-- The way an employee, by their own fault (P čl. 16 st. 1, ZU čl. 57 st. 1), performed the work entrusted to them. -/
structure Work where
  /-- the entrusted work was done, though badly -/
  done : Bool
  /-- 'neblagovremeno', 'nepravovremeno' -/
  late : Bool
  /-- 'neuredno' -/
  untidy : Bool

/-- The class of the breach. It decides who imposes the measure (ZU čl. 61 st. 1, 2) and which one (ZU čl. 60). -/
inductive Class where
  | light | serious
  deriving DecidableEq

def slight : OpenTerm Work :=
  { term := "može imati lakše posljedice"
    source := rulebook "čl. 19 tač. a"
    decidedBy := "the body conducting the disciplinary procedure, on appeal the second-instance commission"
    why := "the rulebook gives no measure of slight consequences" }

def unconscientious : OpenTerm Work :=
  { term := "nesavjesno"
    source := authorityLaw "čl. 58 st. 2 tač. b"
    decidedBy := "the body conducting the disciplinary procedure, on appeal the second-instance commission"
    why := "the law does not say when work is unconscientious" }

def negligent : OpenTerm Work :=
  { term := "nemarno"
    source := authorityLaw "čl. 58 st. 2 tač. b"
    decidedBy := "the body conducting the disciplinary procedure, on appeal the second-instance commission"
    why := "the law does not say when work is negligent" }

/-- P čl. 19 tač. a (quoted above). Conditions: entrusted work done; late; untidy; able to have slight consequences. `residual`: the reading not
taken, on which work that is unconscientious and negligent is left to P čl. 21. -/
def lightBreach (residual : Bool) : Norm Work Class :=
  { source := rulebook "čl. 19 tač. a"
    enacted := 20200205
    scope := fun w => w.done = true ∧ w.late = true ∧ w.untidy = true ∧ slight.Holds w ∧
      (residual = true → ¬ (unconscientious.Holds w ∧ negligent.Holds w))
    deontic := .duty fun _ c => c = .light }

/-- ZU čl. 58 st. 2 tač. b (quoted above). Conditions: the entrusted work not done; or done unconscientiously, late and negligently. No condition on the
consequences. -/
def seriousBreach : Norm Work Class :=
  { source := authorityLaw "čl. 58 st. 2 tač. b"
    enacted := 20051224
    scope := fun w => w.done = false ∨ (unconscientious.Holds w ∧ w.late = true ∧ negligent.Holds w)
    deontic := .duty fun _ c => c = .serious }

def witness : Work := ⟨true, true, true⟩

/-- Witness: an official leaves entrusted files lying without care, handles them weeks late and in disorder, and only slight consequences can follow. If
the body finds the work unconscientious and negligent and its consequences slight, the rulebook calls the breach light and the law serious. One
breach has one class. A bylaw against its law. -/
theorem conflict (h : Determined [slight, unconscientious, negligent] witness) : GenuineConflict (lightBreach false) seriousBreach := by
  have h1 : slight.Holds witness := h _ (by simp)
  have h2 : unconscientious.Holds witness := h _ (by simp)
  have h3 : negligent.Holds witness := h _ (by simp)
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h1, fun e => Bool.noConfusion e⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr ⟨h2, rfl, h3⟩), fun _ hc => Class.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: work that is not unconscientious is outside the law's tač. b. -/
theorem no_collision_conscientious (w : Work) (h : ¬ unconscientious.Holds w) : ¬ Collide (lightBreach false) seriousBreach w := by
  intro hc
  cases hc.2.1.1 with
  | inl hd => exact Bool.noConfusion (hd.symm.trans hc.1.1.1)
  | inr hs => exact h hs.1

/-- On the residual reading of čl. 19 tač. a the two never govern the same work. -/
theorem no_collision_if_residual (w : Work) : ¬ Collide (lightBreach true) seriousBreach w := by
  intro hc
  cases hc.2.1.1 with
  | inl hd => exact Bool.noConfusion (hd.symm.trans hc.1.1.1)
  | inr hs => exact hc.1.1.2.2.2.2 rfl ⟨hs.1, hs.2.2⟩

end BihLaw.Findings.Bih2463
