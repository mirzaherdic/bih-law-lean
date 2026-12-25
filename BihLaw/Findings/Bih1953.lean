import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1953: a citizen with only a guarantee of a foreign citizenship may renounce or be released (FBiH Zakon o državljanstvu čl. 18 st. 1, čl. 20 tač. d) vs citizenship may not end if the person is left without one (čl. 17)

Formalized in MH-1406. Zakon o državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16).

* Čl. 17: 'Državljanstvo Federacije ne može prestati ako bi lice koje je u pitanju time ostalo bez državljanstva, osim u slučajevima utvrđenim u
  članu 23. tačka a) ovog zakona' (citizenship obtained by fraud).
* Čl. 18 st. 1: 'Državljanin Federacije koji je napunio 18 godina, živi u inozemstvu i ima državljanstvo druge države ili mu je zagarantirano sticanje
  državljanstva druge države, ima pravo odreći se državljanstva Federacije.' St. 4: it ends when the body finds these conditions met and
  serves the ruling.
* Čl. 20: 'Državljaninu Federacije koji živi na teritoriji Federacije može biti odobren otpust …: a) da ima 18 godina; b) da protiv tog lica nije pokrenut
  krivični postupak … ili da je osuđeno na kaznu zatvora u Federaciji i da je tu kaznu izdržalo; c) da je izmirilo sve doprinose, poreze …; d) da je steklo
  ili mu je garantirano sticanje državljanstva druge države.'
* Čl. 2 st. 2: with citizenship of the Federation that of BiH ends, 'osim ako ne steknu državljanstvo Republike Srpske'.

**'Time ostalo bez državljanstva'.** A person is left without citizenship if none is held once this one has ended. A guarantee promises a
citizenship, it is not one. Čl. 19 and 22 show that the law knows the case: they annul the ruling at the request of one who 'nije steklo
državljanstvo države koja mu je izdala garanciju', so of one whom it left with none. The witness is that person: the promised citizenship
never came. Reading čl. 17 as meaning only lasting statelessness therefore does not remove the collision (`conflict_lasting`).

**The state law does not settle it**: it has the same rules (22/16, čl. 17, čl. 19 st. 1, čl. 21 tač. d), with the same single exception.

**Priority.** One act. Čl. 17 names its exceptions and leaves čl. 18 and 20 out. The conditions cross: who holds another citizenship may
renounce and is outside čl. 17, which also protects children and those without a guarantee. The case of a guarantee taken alone is not
narrower either: where the foreign citizenship comes the day this one ends, čl. 17 is not touched (`conflict_guarantee_alone`,
`no_collision_if_acquired_at_once`).

Modelling choices.
* Conduct: whether citizenship of the Federation ends.
* The foreign citizenship a guarantee promises comes a number of days after the end, or never (`none`).
-/

namespace BihLaw.Findings.Bih1953

open BihLaw

structure Citizen where
  /-- has turned 18 -/
  adult : Bool
  /-- lives abroad (`false`: in the territory of the Federation) -/
  livesAbroad : Bool
  /-- already holds the citizenship of another state -/
  holdsForeign : Bool
  /-- another state guaranteed them its citizenship -/
  guaranteed : Bool
  /-- after how many days from the end of this citizenship they acquire the foreign one, if ever -/
  foreignAfter : Option Nat
  /-- acquires citizenship of Republika Srpska, so stays a citizen of BiH (čl. 2 st. 2) -/
  acquiresRS : Bool
  /-- obtained the citizenship by fraud or concealment (čl. 23 tač. a) -/
  byFraud : Bool
  /-- čl. 20 tač. b: no criminal proceedings, or the prison sentence was served -/
  noCriminalBar : Bool
  /-- čl. 20 tač. c: contributions, taxes and other dues paid -/
  duesPaid : Bool
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

/-- When this citizenship ends the person has no other. -/
def LeftWithout (s : Citizen) : Prop := s.holdsForeign = false ∧ s.acquiresRS = false ∧ s.foreignAfter ≠ some 0

/-- They have no other and never get the promised one. -/
def LeftWithoutForGood (s : Citizen) : Prop := s.holdsForeign = false ∧ s.acquiresRS = false ∧ s.foreignAfter = none

/-- Čl. 17 (quoted above), `without` saying what being left without citizenship means. Exception: čl. 23 tač. a. Compliant: citizenship does
not end. -/
def barWith (without : Citizen → Prop) : Norm Citizen Bool :=
  { source := law "čl. 17"
    scope := without
    exceptions := [{ source := law "čl. 23 tač. a", holds := fun s => s.byFraud = true }]
    deontic := .duty fun _ ends => ends = false }

def bar : Norm Citizen Bool := barWith LeftWithout

/-- Čl. 18 st. 1 (quoted above), with `ground` for its last condition. Conditions encoded: adult; lives abroad; the ground. -/
def renounceWith (ground : Citizen → Prop) : Norm Citizen Bool :=
  { source := law "čl. 18 st. 1"
    scope := fun s => s.adult = true ∧ s.livesAbroad = true ∧ ground s
    deontic := .permission fun _ ends => ends = true }

def renounce : Norm Citizen Bool := renounceWith fun s => s.holdsForeign = true ∨ s.guaranteed = true

/-- Čl. 20 (quoted above). Conditions encoded: lives in the Federation; tač. a to d. -/
def release : Norm Citizen Bool :=
  { source := law "čl. 20 tač. d"
    scope := fun s => s.livesAbroad = false ∧ s.adult = true ∧ s.noCriminalBar = true ∧ s.duesPaid = true ∧
      (s.holdsForeign = true ∨ s.guaranteed = true)
    deontic := .permission fun _ ends => ends = true }

/-- A man in Vienna, 30, with only a guarantee of Austrian citizenship, which he then never gets. -/
def vienna : Citizen := ⟨true, true, false, true, none, false, false, true, true⟩

/-- The same man living in Tuzla. -/
def tuzla : Citizen := { vienna with livesAbroad := false }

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

/-- One act, crossing conditions: `inA` falls only under the permission, `inB` only under čl. 17. -/
theorem unsettled {p : Norm Citizen Bool} {without : Citizen → Prop} {inA inB : Citizen}
    (hact : p.source.act = (barWith without).source.act)
    (hy : ∀ src, ¬ p.yields src) (ho : ∀ src, ¬ p.overrides src)
    (ha : p.scope inA) (ha' : ¬ without inA) (hb : without inB) (hb' : ¬ p.scope inB) :
    ¬ Settled p (barWith without) ∧ ¬ Settled (barWith without) p :=
  unsettled_within_act_of_incomparable hact (not_moreSpecific_of ha ha') (not_moreSpecific_of hb hb')
    hy (fun _ h => h) ho (fun _ h => h)

/-- Witness: `vienna`. Čl. 18 gives him the right to end his citizenship; čl. 17 forbids it to end, since he has no other. -/
theorem conflict : GenuineConflict renounce bar :=
  ⟨vienna,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩, bar_applies ⟨rfl, rfl, by decide⟩ rfl, true, rfl, by decide⟩,
    unsettled (inA := atOnce) (inB := child) rfl (fun _ h => h) (fun _ h => h) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => h.2.2 rfl)
      ⟨rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1)⟩

/-- The same for release of those who live in the Federation. -/
theorem conflict_release : GenuineConflict release bar :=
  ⟨tuzla,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inr rfl⟩, bar_applies ⟨rfl, rfl, by decide⟩ rfl, true, rfl, by decide⟩,
    unsettled (inA := { tuzla with foreignAfter := some 0 }) (inB := child) rfl (fun _ h => h) (fun _ h => h)
      ⟨rfl, rfl, rfl, rfl, Or.inr rfl⟩ (fun h => h.2.2 rfl) ⟨rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1)⟩

/-- The case of a guarantee taken as a rule of its own is still not narrower than čl. 17. -/
theorem conflict_guarantee_alone : GenuineConflict (renounceWith fun s => s.guaranteed = true) bar :=
  ⟨vienna,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, bar_applies ⟨rfl, rfl, by decide⟩ rfl, true, rfl, by decide⟩,
    unsettled (inA := atOnce) (inB := child) rfl (fun _ h => h) (fun _ h => h) ⟨rfl, rfl, rfl⟩ (fun h => h.2.2 rfl)
      ⟨rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1)⟩

/-- With čl. 17 read as barring only lasting statelessness, the witness is still barred. -/
theorem conflict_lasting : GenuineConflict renounce (barWith LeftWithoutForGood) :=
  ⟨vienna,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩, bar_applies ⟨rfl, rfl, rfl⟩ rfl, true, rfl, by decide⟩,
    unsettled (inA := atOnce) (inB := child) rfl (fun _ h => h) (fun _ h => h) ⟨rfl, rfl, Or.inr rfl⟩
      (fun h => Option.noConfusion h.2.2) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1)⟩

/-- Control: where the foreign citizenship comes the day this one ends, čl. 17 does not apply. -/
theorem no_collision_if_acquired_at_once (s : Citizen) (h : s.foreignAfter = some 0) : ¬ Collide renounce bar s :=
  fun ⟨_, hb, _⟩ => hb.1.2.2 h

/-- Control: nor where the person already holds another citizenship. -/
theorem no_collision_if_holds_foreign (s : Citizen) (h : s.holdsForeign = true) : ¬ Collide renounce bar s :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

end BihLaw.Findings.Bih1953
