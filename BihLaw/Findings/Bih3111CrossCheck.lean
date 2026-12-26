import BihLaw.Defeasible

/-!
# BIH-3111, second formalization (MH-2386)

Written from the claim and the articles alone. Zakon o državljanstvu Republike Srpske čl. 20 tač. đ and čl. 23 st. 1
let a citizen who has only a guarantee of a foreign citizenship be released or renounce; čl. 18 says that citizenship
cannot end if the person would be left without one.
-/

namespace BihLaw.Findings.Bih3111CrossCheck

/-- How the citizenship would end (čl. 19). Withdrawal is split because čl. 18 excepts čl. 26 tač. a. -/
inductive Way where
  | release
  | renunciation
  | withdrawalForFraud
  | otherWithdrawal
  | agreement
  deriving Repr, DecidableEq

/-- Where the citizen lives. -/
inductive Home where
  | republikaSrpska
  | elsewhereInBiH
  | abroad
  deriving Repr, DecidableEq

/-- A citizen of Republika Srpska whose citizenship may end. -/
structure Situation where
  way : Way
  home : Home
  age : Nat
  /-- Full capacity by emancipation at 16 or later (čl. 20 tač. a). -/
  emancipated : Bool
  /-- The debts of čl. 20 tač. b, v and g are settled. -/
  obligationsSettled : Bool
  /-- No criminal proceedings in Republika Srpska, and any prison sentence there is served (čl. 20 tač. d). -/
  criminallyClear : Bool
  /-- Has the citizenship of another state ("stekao"). -/
  hasForeign : Bool
  /-- Another state has guaranteed its citizenship ("garantovano"). -/
  guaranteed : Bool
  /-- Acquires the citizenship of the Federation, and so keeps that of BiH (čl. 2 st. 2). -/
  acquiresFBiH : Bool
  deriving Repr, DecidableEq

/-- Whether the citizenship ends. -/
structure Outcome where
  ends : Bool
  deriving Repr, DecidableEq

/-- "Time ostalo bez državljanstva": losing the citizenship of Republika Srpska also ends that of BiH unless the person
acquires that of the Federation (čl. 2 st. 2), so only a foreign citizenship already held prevents it. A guarantee is
not yet a citizenship: čl. 21 and 25 deal with the person who "nije steklo državljanstvo države koja mu je izdala
garanciju". -/
def LeftStateless (s : Situation) : Prop := s.hasForeign = false ∧ s.acquiresFBiH = false

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- Čl. 20: "Državljaninu Republike Srpske koji živi na teritoriji Republike Srpske može biti odobren otpust … kojima
dokazuje: a) da je napunio 18 godina života ili da je navršenjem 16 godina života stekao poslovnu sposobnost
emancipacijom, b) … g) [obaveze], d) [krivični postupak] i đ) da je stekao ili mu je garantovano državljanstvo druge
države." No word on čl. 18. -/
def release : Norm Situation Outcome :=
  { source := src "čl. 20"
    enacted := 20140719
    scope := fun s => s.way = .release ∧ s.home = .republikaSrpska ∧
      (18 ≤ s.age ∨ (16 ≤ s.age ∧ s.emancipated = true)) ∧
      s.obligationsSettled = true ∧ s.criminallyClear = true ∧ (s.hasForeign = true ∨ s.guaranteed = true)
    deontic := .permission fun _ c => c.ends = true }

/-- Čl. 23 st. 1: "Državljanin koji je napunio 18 godina života, ima prebivalište u inostranstvu i stekao je ili mu je
garantovano državljanstvo druge države, ima pravo da se odrekne državljanstva Republike Srpske." -/
def renunciation : Norm Situation Outcome :=
  { source := src "čl. 23 st. 1"
    enacted := 20140719
    scope := fun s => s.way = .renunciation ∧ s.home = .abroad ∧ 18 ≤ s.age ∧
      (s.hasForeign = true ∨ s.guaranteed = true)
    deontic := .permission fun _ c => c.ends = true }

/-- The one exception čl. 18 names. -/
def fraud : Exception Situation :=
  { source := src "čl. 26 tač. a", holds := fun s => s.way = .withdrawalForFraud }

/-- Čl. 18: "Državljanstvo ne može prestati ako bi lice koje je u pitanju time ostalo bez državljanstva, osim u slučaju
utvrđenom članom 26. tačka a) ovog zakona." It covers every way of čl. 19. -/
def noStatelessness : Norm Situation Outcome :=
  { source := src "čl. 18"
    enacted := 20140719
    scope := LeftStateless
    exceptions := [fraud]
    deontic := .duty fun _ c => c.ends = false }

/-- An adult living in Banja Luka, all obligations settled, with a guarantee of a foreign citizenship and no other. -/
def releaseWitness : Situation :=
  { way := .release, home := .republikaSrpska, age := 30, emancipated := false, obligationsSettled := true
    criminallyClear := true, hasForeign := false, guaranteed := true, acquiresFBiH := false }

/-- The same person living abroad, who renounces. -/
def renunciationWitness : Situation := { releaseWitness with way := .renunciation, home := .abroad }

/-- The same person after acquiring the foreign citizenship: allowed to leave, outside čl. 18. -/
def acquired (s : Situation) : Situation := { s with hasForeign := true }

/-- Withdrawal from a person with no other citizenship: under čl. 18 only. -/
def withdrawn : Situation := { releaseWitness with way := .otherWithdrawal }

theorem ban_applies {s : Situation} (h : LeftStateless s) (hw : s.way ≠ .withdrawalForFraud) :
    noStatelessness.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [noStatelessness, List.mem_singleton] at he
  subst he
  exact hw

/-- **BIH-3111, release**, with čl. 20 read whole. The witness has only a guarantee: čl. 20 tač. đ allows the release,
čl. 18 forbids that the citizenship ends. The conditions cross, so *lex specialis* does not order them. -/
theorem conflict : GenuineConflict release noStatelessness := by
  refine ⟨releaseWitness, ⟨Norm.applies_of_no_exceptions rfl (by simp [release, releaseWitness]),
    ban_applies ⟨rfl, rfl⟩ (by decide), ⟨true⟩, rfl, by simp [noStatelessness]⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := acquired releaseWitness) (by simp [release, acquired, releaseWitness])
      (by simp [noStatelessness, LeftStateless, acquired]))
    (not_moreSpecific_of (t := withdrawn) (by simp [noStatelessness, LeftStateless, withdrawn, releaseWitness])
      (by simp [release, withdrawn]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-3111, renunciation**, with čl. 23 st. 1 read whole. -/
theorem conflict_renunciation : GenuineConflict renunciation noStatelessness := by
  refine ⟨renunciationWitness, ⟨Norm.applies_of_no_exceptions rfl
      (by simp [renunciation, renunciationWitness, releaseWitness]),
    ban_applies ⟨rfl, rfl⟩ (by decide), ⟨true⟩, rfl, by simp [noStatelessness]⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := acquired renunciationWitness)
      (by simp [renunciation, acquired, renunciationWitness, releaseWitness])
      (by simp [noStatelessness, LeftStateless, acquired]))
    (not_moreSpecific_of (t := withdrawn) (by simp [noStatelessness, LeftStateless, withdrawn, releaseWitness])
      (by simp [renunciation, withdrawn]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The other reading: the guarantee as a rule of its own

"Stekao ili mu je garantovano" are two different facts. The second speaks of the person who does not have the other
citizenship yet, so of the very person čl. 18 protects; under čl. 18 it would allow nothing, and čl. 21 and 25 (annulment
for the person who then did not acquire the citizenship) would have no case. -/

/-- The guarantee limb of čl. 20 tač. đ alone: guaranteed and no citizenship yet. -/
def releaseOnGuarantee : Norm Situation Outcome :=
  { release with scope := fun s => release.scope s ∧ s.guaranteed = true ∧ LeftStateless s }

/-- The guarantee limb of čl. 23 st. 1 alone. -/
def renunciationOnGuarantee : Norm Situation Outcome :=
  { renunciation with scope := fun s => renunciation.scope s ∧ s.guaranteed = true ∧ LeftStateless s }

/-- Control: compared limb by limb, the guarantee rule is strictly narrower than čl. 18 and prevails. -/
theorem settled_if_limb : Settled releaseOnGuarantee noStatelessness :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2, withdrawn, ⟨rfl, rfl⟩, fun h => nomatch h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the same for renunciation. -/
theorem settled_if_limb_renunciation : Settled renunciationOnGuarantee noStatelessness :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2, withdrawn, ⟨rfl, rfl⟩, fun h => nomatch h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3111CrossCheck
