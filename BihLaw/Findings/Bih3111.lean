import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3111: a citizen with only a guarantee of a foreign citizenship may renounce or be released (Zakon o državljanstvu RS čl. 23 st. 1, čl. 20 tač. đ) vs citizenship cannot end if the person is left without one (čl. 18)

Formalized in MH-2162 after its twins BIH-1953 (FBiH) and BIH-2319 (state). Zakon o državljanstvu Republike Srpske (59/14).

* Čl. 18: 'Državljanstvo ne može prestati ako bi lice koje je u pitanju time ostalo bez državljanstva, osim u slučaju utvrđenom članom 26. tačka a)
  ovog zakona' (citizenship obtained by fraud).
* Čl. 23 st. 1: 'Državljanin koji je napunio 18 godina života, ima prebivalište u inostranstvu i stekao je ili mu je garantovano državljanstvo
  druge države, ima pravo da se odrekne državljanstva Republike Srpske.' St. 2: it ends when the body finds these conditions met and serves the ruling.
* Čl. 20: a citizen 'koji živi na teritoriji Republike Srpske može biti odobren otpust', who proves: a) 18 years, or legal capacity by emancipation at
  16; b) dues for which there is an enforceable title paid; v) social insurance and employment obligations met; g) obligations from marriage and
  parenthood met; d) no criminal proceedings in Republika Srpska, or the prison sentence served; đ) 'da je stekao ili mu je garantovano
  državljanstvo druge države'.
* Čl. 2 st. 2: with this citizenship that of BiH ends, 'osim ako ne steknu državljanstvo Federacije Bosne i Hercegovine'.

**'Time ostalo bez državljanstva'.** A guarantee promises a citizenship, it is not one. Čl. 21 and 25 show that the law knows the case: release and
renunciation can be annulled at the request of one who 'nije steklo državljanstvo države koja mu je izdala garanciju'. The witness is that person:
the promised citizenship never came. Reading čl. 18 as meaning only lasting statelessness does not remove the collision (`conflict_lasting`).

**Priority.** One act. Čl. 18 names its one exception and leaves čl. 20 and 23 out. The conditions cross: who holds another citizenship may
renounce and is outside čl. 18, which also protects children and those without a guarantee. The guarantee taken alone is not narrower
either: where the foreign citizenship comes the day this one ends, čl. 18 is not touched (`conflict_guarantee_alone`).

**The special-rule reading** (the cross-check of BIH-1953, MH-1752). If who has only a guarantee is taken always to be without citizenship when this one
ends, the guarantee is a special case of čl. 18 and prevails: no defect (`settled_if_guarantee_leaves_without`). Čl. 21 and 25 speak for it, the single
exception of čl. 18 against it. No clause of the act decides.

**Čl. 18 as a limit on the power** (docs/method/conflicts.md, "A ban on using a power the same act gives"). So read, nothing collides
(`not_genuine_if_limit`). The fourth condition of that rule is missing: no other ban of the act on ending citizenship shows that such bans reach
these grounds.

Modelling choices.
* Conduct: whether citizenship of Republika Srpska ends.
* The foreign citizenship a guarantee promises comes a number of days after the end, or never (`none`).
-/

namespace BihLaw.Findings.Bih3111

open BihLaw

structure Citizen where
  /-- has turned 18 -/
  adult : Bool
  /-- čl. 20 tač. a: legal capacity by emancipation at 16 (enough for release, not for renunciation) -/
  emancipated : Bool
  /-- has the residence abroad (`false`: lives in the territory of Republika Srpska) -/
  livesAbroad : Bool
  /-- already holds the citizenship of another state -/
  holdsForeign : Bool
  /-- another state guaranteed them its citizenship -/
  guaranteed : Bool
  /-- after how many days from the end of this citizenship they acquire the foreign one, if ever -/
  foreignAfter : Option Nat
  /-- acquires citizenship of the Federation, so stays a citizen of BiH (čl. 2 st. 2) -/
  acquiresFbih : Bool
  /-- obtained the citizenship by fraud or concealment (čl. 26 tač. a) -/
  byFraud : Bool
  /-- čl. 20 tač. d: no criminal proceedings in Republika Srpska, or the prison sentence was served -/
  noCriminalBar : Bool
  /-- čl. 20 tač. b: contributions, taxes and other dues with an enforceable title paid -/
  duesPaid : Bool
  /-- čl. 20 tač. v: social insurance and employment obligations met -/
  workDuesPaid : Bool
  /-- čl. 20 tač. g: obligations from marriage and parenthood met -/
  familyDuesPaid : Bool
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

/-- When this citizenship ends the person has no other. -/
def LeftWithout (s : Citizen) : Prop := s.holdsForeign = false ∧ s.acquiresFbih = false ∧ s.foreignAfter ≠ some 0

/-- They have no other and never get the promised one. -/
def LeftWithoutForGood (s : Citizen) : Prop := s.holdsForeign = false ∧ s.acquiresFbih = false ∧ s.foreignAfter = none

/-- Čl. 18 (quoted above), `without` saying what being left without citizenship means. Exception: čl. 26 tač. a. Compliant: citizenship does
not end. -/
def barWith (without : Citizen → Prop) : Norm Citizen Bool :=
  { source := law "čl. 18"
    scope := without
    exceptions := [{ source := law "čl. 26 tač. a", holds := fun s => s.byFraud = true }]
    deontic := .duty fun _ ends => ends = false }

def bar : Norm Citizen Bool := barWith LeftWithout

/-- Čl. 23 st. 1 (quoted above), with `ground` for its last condition. Conditions encoded: adult; lives abroad; the ground. -/
def renounceWith (ground : Citizen → Prop) : Norm Citizen Bool :=
  { source := law "čl. 23 st. 1"
    scope := fun s => s.adult = true ∧ s.livesAbroad = true ∧ ground s
    deontic := .permission fun _ ends => ends = true }

def renounce : Norm Citizen Bool := renounceWith fun s => s.holdsForeign = true ∨ s.guaranteed = true

/-- Čl. 20 (quoted above). Conditions encoded: lives in Republika Srpska; tač. a to đ. -/
def release : Norm Citizen Bool :=
  { source := law "čl. 20 tač. đ"
    scope := fun s => s.livesAbroad = false ∧ (s.adult = true ∨ s.emancipated = true) ∧ s.duesPaid = true ∧ s.workDuesPaid = true ∧
      s.familyDuesPaid = true ∧ s.noCriminalBar = true ∧
      (s.holdsForeign = true ∨ s.guaranteed = true)
    deontic := .permission fun _ ends => ends = true }

/-- A man in Vienna, 30, with only a guarantee of Austrian citizenship, which he then never gets. -/
def vienna : Citizen := ⟨true, false, true, false, true, none, false, false, true, true, true, true⟩

/-- The same man living in Banja Luka. -/
def banjaLuka : Citizen := { vienna with livesAbroad := false }

/-- A guaranteed citizenship that comes the day this one ends. -/
def atOnce : Citizen := { vienna with foreignAfter := some 0 }

/-- A child without any promise of another citizenship. -/
def child : Citizen := { vienna with adult := false, guaranteed := false }

theorem bar_applies {without : Citizen → Prop} {s : Citizen} (h : without s) (hf : s.byFraud = false) :
    (barWith without).applies s := by
  refine ⟨h, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion (hf.symm.trans hh)
  | tail _ h' => cases h'

/-- One act, crossing conditions: `inA` falls only under the permission, `inB` only under čl. 18. -/
theorem unsettled {p : Norm Citizen Bool} {without : Citizen → Prop} {inA inB : Citizen}
    (hact : p.source.act = (barWith without).source.act)
    (hy : ∀ src, ¬ p.yields src) (ho : ∀ src, ¬ p.overrides src)
    (ha : p.scope inA) (ha' : ¬ without inA) (hb : without inB) (hb' : ¬ p.scope inB) :
    ¬ Settled p (barWith without) ∧ ¬ Settled (barWith without) p :=
  unsettled_within_act_of_incomparable hact (not_moreSpecific_of ha ha') (not_moreSpecific_of hb hb')
    hy (fun _ h => h) ho (fun _ h => h)

/-- Witness: `vienna`. Čl. 23 gives him the right to end his citizenship; čl. 18 forbids it to end, since he has no other. -/
theorem conflict : GenuineConflict renounce bar :=
  ⟨vienna,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩, bar_applies ⟨rfl, rfl, by decide⟩ rfl, true, rfl, by decide⟩,
    unsettled (inA := atOnce) (inB := child) rfl (fun _ h => h) (fun _ h => h) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => h.2.2 rfl)
      ⟨rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1)⟩

/-- The same for release of those who live in Republika Srpska. -/
theorem conflict_release : GenuineConflict release bar :=
  ⟨banjaLuka,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl, rfl, rfl, Or.inr rfl⟩, bar_applies ⟨rfl, rfl, by decide⟩ rfl, true, rfl, by decide⟩,
    unsettled (inA := { banjaLuka with foreignAfter := some 0 }) (inB := child) rfl (fun _ h => h) (fun _ h => h)
      ⟨rfl, Or.inl rfl, rfl, rfl, rfl, rfl, Or.inr rfl⟩ (fun h => h.2.2 rfl) ⟨rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1)⟩

/-- The case of a guarantee taken as a rule of its own is still not narrower than čl. 18. -/
theorem conflict_guarantee_alone : GenuineConflict (renounceWith fun s => s.guaranteed = true) bar :=
  ⟨vienna,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, bar_applies ⟨rfl, rfl, by decide⟩ rfl, true, rfl, by decide⟩,
    unsettled (inA := atOnce) (inB := child) rfl (fun _ h => h) (fun _ h => h) ⟨rfl, rfl, rfl⟩ (fun h => h.2.2 rfl)
      ⟨rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1)⟩

/-- With čl. 18 read as barring only lasting statelessness, the witness is still barred. -/
theorem conflict_lasting : GenuineConflict renounce (barWith LeftWithoutForGood) :=
  ⟨vienna,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩, bar_applies ⟨rfl, rfl, rfl⟩ rfl, true, rfl, by decide⟩,
    unsettled (inA := atOnce) (inB := child) rfl (fun _ h => h) (fun _ h => h) ⟨rfl, rfl, Or.inr rfl⟩
      (fun h => Option.noConfusion h.2.2) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1)⟩

/-- Control: where the foreign citizenship comes the day this one ends, čl. 18 does not apply. -/
theorem no_collision_if_acquired_at_once (s : Citizen) (h : s.foreignAfter = some 0) : ¬ Collide renounce bar s :=
  fun ⟨_, hb, _⟩ => hb.1.2.2 h

/-- Control: nor where the person already holds another citizenship. -/
theorem no_collision_if_holds_foreign (s : Citizen) (h : s.holdsForeign = true) : ¬ Collide renounce bar s :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- Čl. 18 as a limit on a power to end citizenship: the cases it governs are taken out of the permission. -/
def limited (p : Norm Citizen Bool) : Norm Citizen Bool :=
  { p with exceptions := [{ source := law "čl. 18", holds := bar.applies }] }

/-- Control: on that reading neither renunciation nor release collides with čl. 18. -/
theorem not_genuine_if_limit (p : Norm Citizen Bool) : ¬ GenuineConflict (limited p) bar :=
  fun ⟨_, ⟨hp, hb, _⟩, _⟩ => hp.2 _ (List.Mem.head _) hb

/-- Control: with the guarantee compared alone, and taken always to leave the person without citizenship, čl. 23 is the narrower rule and
prevails. -/
theorem settled_if_guarantee_leaves_without : Settled (renounceWith fun s => s.guaranteed = true ∧ LeftWithout s) bar :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2.2, child, ⟨rfl, rfl, by decide⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3111
