import BihLaw.Defeasible

/-!
# BIH-2752 (rejected): who deletes a legal associate from the register: the regional bar association (FBiH Zakon o advokaturi čl. 42 st. 3 with st. 6) or the Bar Association (čl. 73 st. 2)

Formalized in MH-1978 from the Parliament's text of the law as adopted (1/25; the gazette page was not read).

* Čl. 42 st. 3: 'Nadležna regionalna komora je dužna da u roku od 15 dana od dana nastupanja nekog od razloga za prestanak prava na obavljanje advokature iz stava (1) ovog člana provede brisanje iz Imenika advokata …'
  St. 6: 'Odredbe st. (1) do (4) ovog člana shodno se primjenjuju i na advokatske stručne saradnike i advokatske pripravnike.'
* Čl. 73 st. 1 lists the grounds on which associates are deleted; st. 2: 'Rješenje o brisanju iz stava (1) ovog člana donosi nadležni organ Advokatske komore.'
* Čl. 43 st. 1: 'O prestanku prava na obavljanje advokatske djelatnosti odluku donosi nadležni organ regionalne komore, a verificira je Advokatska komora …', carried over to associates 'shodno' by čl. 75. Čl. 99 st. 1 tač. d: the regional
  association 'donosi odluke o sticanju i prestanku prava na obavljanje … djelatnosti advokatskog stručnog saradnika'.
* Čl. 103 st. 1: both associations keep the registers of associates.

**The reading taken.** Two grounds, each enough by itself:
1. Čl. 42 st. 3 orders the deletion to be carried out ('provede brisanje'); čl. 73 st. 2 says who decides on it ('rješenje … donosi'). The act keeps the two apart for lawyers as well: čl. 43 st. 1 has a rule of its own on the decision. The Bar
   Association decides and the regional one carries it out (`no_collision`, `not_genuine`).
2. 'Shodno' takes over čl. 42 only where the chapter on associates has no rule of its own, and on the body that decides it has one (`not_genuine_if_one_act`; so BIH-2267).
Both are inferences: no clause says so.

The regional association's power to *decide* (čl. 43 st. 1 with čl. 75, čl. 99 st. 1 tač. d) covers everybody in the registers, so čl. 73 st. 2 is the narrower rule and prevails (`settled_over_regional_decision`; also `BihLaw.Discovery.FbihZadv73`).

**The reading not taken**: deciding and deleting are one act of one body, and 'shodno' changes nothing. Then the grounds of čl. 42 and čl. 73 cross and the conflict would be genuine (`conflict_if_one_act_and_taken_whole`).

Not decided here: whether fifteen days are enough beside an appeal that delays the decision (BIH-2754).
-/

namespace BihLaw.Findings.Bih2752

open BihLaw

/-- Whose entry in a register ends. -/
inductive Status where
  | lawyer
  | associate
  | trainee
  deriving DecidableEq, Repr

/-- The ground, by the lists in which it stands. -/
inductive Ground where
  /-- in čl. 42 st. 1 and čl. 73 st. 1: a prison sentence of more than six months begins (tač. i; tač. k), death, own request and others -/
  | both
  /-- in čl. 42 st. 1 only: the Federation's citizenship lost (tač. a), dues not paid (tač. lj) -/
  | only42
  /-- in čl. 73 st. 1 only: the employment contract ended (tač. a), entered as a lawyer (tač. b) -/
  | only73
  deriving DecidableEq, Repr

structure Case where
  status : Status
  ground : Ground
  deriving DecidableEq, Repr

inductive Body where
  /-- regionalna komora -/
  | regional
  /-- Advokatska komora -/
  | central
  deriving DecidableEq, Repr

/-- How the deletion is handled. -/
structure Conduct where
  /-- who adopts the 'rješenje o brisanju' -/
  decides : Body
  /-- who carries the deletion out in the register -/
  carriesOut : Body
  /-- days from the day the ground arose to the deletion -/
  days : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- Čl. 42 st. 3 with st. 6 (quoted above). Condition: a ground of čl. 42 st. 1, for a lawyer, associate or trainee. Compliant: the regional association carries the deletion out within 15 days. (The liquidator it also appoints concerns a lawyer's office.) -/
def regionalCarriesOut : Norm Case Conduct :=
  { source := src "čl. 42 st. 3"
    scope := fun s => s.ground ≠ .only73
    deontic := .duty fun _ c => c.carriesOut = .regional ∧ c.days ≤ 15 }

/-- Čl. 73 st. 2 (quoted above). Condition: an associate, a ground of čl. 73 st. 1. Compliant: a body of the Bar Association decides. -/
def centralDecides : Norm Case Conduct :=
  { source := src "čl. 73 st. 2"
    scope := fun s => s.status = .associate ∧ s.ground ≠ .only42
    deontic := .duty fun _ c => c.decides = .central }

/-- The Bar Association decides, and the regional one deletes within the 15 days: both are honoured in every case. -/
theorem no_collision (s : Case) : ¬ Collide regionalCarriesOut centralDecides s :=
  fun ⟨_, _, h⟩ => h ⟨.central, .regional, 15⟩ ⟨⟨rfl, Nat.le_refl 15⟩, rfl⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict regionalCarriesOut centralDecides :=
  fun ⟨s, h, _⟩ => no_collision s h

/-! ## The regional association's power to decide -/

/-- Čl. 43 st. 1 with čl. 75 and 78, and čl. 99 st. 1 tač. d (quoted above). Condition: the end of the right of anybody in the registers. Compliant: the regional association decides. -/
def regionalDecides : Norm Case Conduct :=
  { source := src "čl. 99 st. 1 tač. d"
    scope := fun _ => True
    deontic := .duty fun _ c => c.decides = .regional }

/-- An associate begins to serve a prison sentence of a year. -/
def witness : Case := { status := .associate, ground := .both }

/-- Here the two rules name different deciding bodies, and čl. 73 st. 2, the narrower one, prevails. -/
theorem settled_over_regional_decision :
    Collide centralDecides regionalDecides witness ∧ Settled centralDecides regionalDecides :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl trivial,
      fun _ h => Body.noConfusion (h.1.symm.trans h.2)⟩,
    settled_specialis_within_act rfl rfl rfl
      ⟨fun _ _ => trivial, { witness with status := .lawyer }, trivial, fun h => Status.noConfusion h.1⟩
      (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Deciding and deleting as one act -/

/-- Čl. 42 st. 3 if the body that deletes is also the one that decides. -/
def regionalDoesBoth : Norm Case Conduct :=
  { regionalCarriesOut with
    deontic := .duty fun _ c => c.decides = .regional ∧ c.carriesOut = .regional ∧ c.days ≤ 15 }

/-- 'Shodno' (čl. 42 st. 6): not taken over where čl. 73 has its own rule for the associate. -/
def ownRule : Exception Case :=
  { source := src "čl. 42 st. 6 with čl. 73 st. 2"
    holds := fun s => s.status = .associate ∧ s.ground ≠ .only42 }

/-- Even if it is one act, 'shodno' leaves the associate's case to čl. 73. -/
theorem not_genuine_if_one_act :
    ¬ GenuineConflict { regionalDoesBoth with exceptions := [ownRule] } centralDecides :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨ownRule, List.Mem.head _, h.1.2.1.1⟩) h

/-- The exception leaves čl. 42 st. 3 a use for associates: the grounds čl. 73 does not list. -/
theorem shodno_keeps_cases :
    Norm.applies { regionalDoesBoth with exceptions := [ownRule] } { status := .associate, ground := .only42 } := by
  refine ⟨fun h => Ground.noConfusion h, fun e he h => ?_⟩
  cases he with
  | head => exact h.2 rfl
  | tail _ h' => cases h'

/-- Control, the reading not taken: one act of one body, čl. 42 st. 3 taken over whole. No conduct honours both, and neither rule is narrower. -/
theorem conflict_if_one_act_and_taken_whole : GenuineConflict regionalDoesBoth centralDecides :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (fun h => Ground.noConfusion h), Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      fun _ h => Body.noConfusion (h.1.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with ground := .only42 }) (fun h => Ground.noConfusion h) (fun h => h.2 rfl))
      (not_moreSpecific_of (t := { witness with ground := .only73 }) ⟨rfl, by decide⟩ (fun h => h rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2752
