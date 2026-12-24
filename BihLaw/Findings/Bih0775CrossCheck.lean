import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0775, cross-check (MH-1132)

Second formalization, written without reading `BihLaw.Findings.Bih0775` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**State.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):

* čl. 14 st. 1: the governing board is that of a "licencirane javne visokoškolske ustanove".
* čl. 15 st. 1: "Upravni odbor ima između sedam i jedanaest članova od kojih najmanje jednu trećinu imenuje osnivač,
  a ostale imenuje senat te visokoškolske ustanove u skladu sa statutom."; st. 2: "Senat univerziteta imenuje i
  razrješava članove upravnog odbora na mandat od četiri godine, u javnoj i transparentnoj proceduri javnog
  konkursa."
* čl. 63: cantonal laws are aligned with the act; only what it does not regulate is left to them. čl. 65: the act
  does not concern theological faculties, schools and academies.

**Canton.** Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu (4/12):

* čl. 44 st. 2: at least a third of the members is appointed by the founder, "a ostale članove imenuje senat";
  čl. 45 st. 1: "Konačno imenovanje članova upravnog odbora … vrši osnivač/i svojom odlukom."
* čl. 45 st. 2: "Osnivač/i može razriješiti člana upravnog odbora i prije isteka vremena na koje je imenovan: a) ako
  se utvrdi da je odgovoran za neuspješan ili nezakonit rad visokoškolske ustanove; b) ako se utvrdi da ima lične ili
  druge interese koji su u suprotnosti s interesima …; c) ako svojim radom povrijedi ugled …; d) ako ne ispunjava
  dužnost člana upravnog odbora; e) na zahtjev senata; f) na njegov lični zahtjev i g) u drugim slučajevima
  utvrđenim zakonom i statutom." čl. 136: theological institutions are outside.

**Readings.**

* State st. 2 is read with st. 1: the senate dismisses the members the senate appoints. Read by its words alone
  ('članove upravnog odbora') it would cover the founder's too; the narrower duty is enough.
* 'Imenuje i razrješava' gives the dismissal to the senate, not to the senate among others.
* 'Člana upravnog odbora' in the canton is any member, the senate's included: čl. 45 st. 1, just before it, speaks
  of all members under čl. 44 st. 2, and ground e) would hardly be needed for the founder's own appointees.
* Grounds a) to d) need an assessment the founder makes. The situation records which ground is present; the witness
  uses f), the member's own request, which needs none, so the theorem rests on no open term.
-/

namespace BihLaw.Findings.Bih0775CrossCheck

open BihLaw

/-- The body that appointed the member, or that dismisses the member. -/
inductive Body where
  | senate | founder
  deriving Repr, DecidableEq

/-- The grounds of čl. 45 st. 2 of the cantonal act, tač. a) to g). -/
inductive Ground where
  | unsuccessfulOrUnlawfulWork
  | conflictOfInterest
  | reputationHarmed
  | dutyNotPerformed
  | senateRequest
  | ownRequest
  | otherByLawAndStatute
  deriving Repr, DecidableEq

/-- The dismissal of a member of the governing board of an institution in Hercegovačko-neretvanski kanton. -/
structure Dismissal where
  /-- a licensed public institution -/
  licensedPublic : Bool
  /-- a university, not a "visoka škola" -/
  university : Bool
  /-- a "teološki fakultet, visoka teološka škola ili akademija" -/
  theological : Bool
  appointedBy : Body
  /-- "prije isteka vremena na koje je imenovan" -/
  beforeTermEnds : Bool
  /-- the ground present, if any -/
  ground : Option Ground

def state (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/12", article }

/-- State čl. 15 st. 2 with st. 1 and čl. 14 st. 1: a member the senate of a licensed public university appointed is
dismissed by the senate. The conduct is the body that decides the dismissal. -/
def senateDismisses : Norm Dismissal Body :=
  { source := state "čl. 15 st. 2"
    scope := fun d => d.licensedPublic = true ∧ d.university = true ∧ d.appointedBy = .senate
    exceptions := [{ source := state "čl. 65", holds := fun d => d.theological = true }]
    deontic := .duty fun _ b => b = .senate }

/-- Canton čl. 45 st. 2: the founder may dismiss a member, whoever appointed the member, before the term ends, on one
of the grounds a) to g). -/
def founderMayDismiss : Norm Dismissal Body :=
  { source := hnk "čl. 45 st. 2"
    scope := fun d => d.beforeTermEnds = true ∧ d.ground.isSome = true
    exceptions := [{ source := hnk "čl. 136", holds := fun d => d.theological = true }]
    deontic := .permission fun _ b => b = .founder }

/-- A member the senate of a public university appointed asks to be dismissed two years into the term. -/
def witness : Dismissal :=
  { licensedPublic := true, university := true, theological := false, appointedBy := .senate,
    beforeTermEnds := true, ground := some .ownRequest }

/-- The two provisions collide on every senate-appointed member of a licensed public university, before the end of
the term, whatever the ground. -/
theorem collide (d : Dismissal) (hp : d.licensedPublic = true) (hu : d.university = true)
    (ht : d.theological = false) (ha : d.appointedBy = .senate) (hb : d.beforeTermEnds = true)
    (hg : d.ground.isSome = true) : Collide founderMayDismiss senateDismisses d := by
  refine ⟨⟨⟨hb, hg⟩, ?_⟩, ⟨⟨hp, hu, ha⟩, ?_⟩, .founder, rfl, ?_⟩
  · simp [founderMayDismiss, ht]
  · simp [senateDismisses, ht]
  · intro h; cases h

/-- The founder grants the request of a member the senate appointed: the cantonal act allows it (tač. f), the state
act gives that dismissal to the senate. Two legal orders, no clause giving way. -/
theorem conflict : GenuineConflict founderMayDismiss senateDismisses :=
  ⟨witness, collide witness rfl rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (by simp [founderMayDismiss, senateDismisses, state, hnk]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0775CrossCheck
