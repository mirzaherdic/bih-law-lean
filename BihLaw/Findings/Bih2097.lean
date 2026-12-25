import BihLaw.Defeasible

/-!
# BIH-2097 (rejected): an adult who cannot look after his rights and also endangers them: legal capacity removed (FBiH Porodični zakon čl. 192 st. 1) vs limited (čl. 192 st. 2)

Porodični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda
FBiH)); the correction 41/05 was not read. Formalized in MH-1518.

* Čl. 192 st. 1: 'Punoljetnoj osobi koja zbog duševne bolesti, zaostalog duševnog razvoja ili prekomjernog uživanja alkohola ili opojnih droga,
  senilnosti ili drugih uzroka nije sposobna sama brinuti se o svojim pravima i interesima oduzima se poslovna sposobnost.'
* St. 2: 'Punoljetnoj osobi koja zbog uzroka iz stava 1. ovog člana neposredno ugrožava svoja prava i interese ili prava i interese drugih osoba
  ograničava se poslovna sposobnost.'
* Čl. 325 st. 1: in the proceeding the court finds 'da li postoje razlozi iz stava 1. član 192. ovog Zakona'.
* Čl. 333: 'Kada utvrdi da postoje razlozi za oduzimanje poslovne sposobnosti, sud će osobi o kojoj se vodi postupak oduzeti ili ograničiti poslovnu
  sposobnost.'

**Why nothing collides.** Capacity is removed or limited only by the court, in the proceeding of čl. 325–339. For that court čl. 333 says what follows when
the grounds for *removal* are found, and čl. 325 st. 1 says which they are: those of čl. 192 st. 1. It removes **or limits**. So čl. 192 st. 1 gives the ground, and
čl. 333 gives the court a choice of two measures on it. In a case that also meets st. 2 the court limits capacity and honours st. 1 (with čl. 333) and st. 2.

**The other reading.** If čl. 192 st. 1 is read without čl. 333, as a duty to remove, the two paragraphs collide and nothing orders them
(`genuine_if_333_left_out`). It is not taken: it leaves out words of the act written for this very finding of the court. To read čl. 333 as 'remove under
st. 1, limit under st. 2' changes its condition, which names the grounds for removal only.

**Modelling choices.** Situation: an adult with a cause of st. 1. Conduct: the court's measure. That inability and danger can exist together is assumed, in the finding's favour.
-/

namespace BihLaw.Findings.Bih2097

/-- An adult with one of the causes of čl. 192 st. 1. -/
structure Person where
  /-- 'nije sposobna sama brinuti se o svojim pravima i interesima' -/
  unable : Bool
  /-- 'neposredno ugrožava svoja prava i interese ili prava i interese drugih osoba' -/
  endangers : Bool
  deriving DecidableEq, Repr

/-- What the court decides. -/
inductive Measure where
  | remove
  | limit
  | none
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- Čl. 192 st. 1 as čl. 325 st. 1 and 333 carry it out (quoted above). Condition encoded: the person is unable to look after his rights, because of a listed
cause. Compliant: capacity is removed or limited. -/
def onGroundsOfRemoval : Norm Person Measure :=
  { source := src "čl. 192 st. 1, čl. 333"
    scope := fun p => p.unable = true
    deontic := .duty fun _ m => m = .remove ∨ m = .limit }

/-- Čl. 192 st. 2 (quoted above). Condition encoded: the person directly endangers rights or interests, because of the same causes. Compliant: capacity is limited. -/
def limitation : Norm Person Measure :=
  { source := src "čl. 192 st. 2"
    scope := fun p => p.endangers = true
    deontic := .duty fun _ m => m = .limit }

/-- Limiting capacity honours both, whoever the person is. -/
theorem no_collision (p : Person) : ¬ Collide onGroundsOfRemoval limitation p :=
  fun ⟨_, _, h⟩ => h .limit ⟨Or.inr rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict onGroundsOfRemoval limitation :=
  fun ⟨p, h, _⟩ => no_collision p h

/-! ## The reading not taken -/

/-- Čl. 192 st. 1 without čl. 333: capacity is removed. -/
def removalOnly : Norm Person Measure :=
  { onGroundsOfRemoval with source := src "čl. 192 st. 1", deontic := .duty fun _ m => m = .remove }

/-- With čl. 333 left out, a person who is unable and endangers rights would be under two duties that exclude each other, with crossing conditions. -/
theorem genuine_if_333_left_out : GenuineConflict removalOnly limitation :=
  ⟨⟨true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, fun _ h => Measure.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false⟩) rfl (fun k => Bool.noConfusion k))
      (not_moreSpecific_of (t := ⟨false, true⟩) rfl (fun k => Bool.noConfusion k))
      (fun _ k => k) (fun _ k => k) (fun _ k => k) (fun _ k => k)⟩

end BihLaw.Findings.Bih2097
