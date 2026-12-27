import BihLaw.Findings.Bih3940

/-!
# BIH-3942 (rejected): a prisoner transferred against their will has no appeal and no administrative dispute (RS law on the execution of sanctions čl. 149 st. 2, 6 st. 3) vs the right to an appeal or another legal remedy (Ustav Republike Srpske čl. 16 st. 2, 113 st. 2)

Decided in MH-2635.

**The law**: čl. 149 st. 2 'Protiv rješenja iz stava 1. ovog člana nije dozvoljena žalba.' Čl. 6 st. 3 'Protiv pojedinačnih akata, kojima se po odredbama ovog zakona rješava o pravima i obavezama lica prema kojima se izvršava sankcija, ne može se voditi upravni
spor.' They exclude two remedies by name and no other.

**The Constitution**: čl. 16 st. 2 'Svakome je zajamčeno pravo na žalbu ili drugo pravno sredstvo protiv odluke kojom se rješava o njegovom pravu ili na zakonom zasnovanom interesu.' Čl. 113 st. 2 'Zakonom se, izuzetno, može isključiti žalba, ako je na
drugi način obezbijeđena zaštita prava i zakonitosti.'

**The two remedies left**:
* the request to a court, Zakon o upravnim sporovima (109/05, 63/11) čl. 53: 'Fizičko lice čija su prava ili osnovne slobode zajemčene Ustavom Republike Srpske povrijeđena konačnim pojedinačinim aktom organa, ima pravo da zahtijeva zaštitu tih prava i
  sloboda kod suda, u skladu sa ovim zakonom, ako nije osigurana druga pravna zaštita.' The district court decides (čl. 54). It is a procedure of its own (part VII), made for the case that no other protection exists. It covers only rights the Constitution guarantees.
* the complaint, čl. 100 st. 1 and 2 of the law on sanctions: to the director 'u vezi sa ostvarivanjem svojih prava i zakonom zaštićenih interesa koji se tiču izvršenja kazne zatvora', and by one who 'nije zadovoljan odlukom' to the Ministry or the ombudsman. Čl. 101 has
  every complaint examined for breaches of the Constitution, the law and other rules. It covers every right and lawful interest, in nearly the words of čl. 16 st. 2.

**Readings** (`Reading`): `.both` counts each as 'drugo pravno sredstvo', since čl. 16 st. 2 sets no condition on the body, its independence or its powers. `.courtOnly` does not count the complaint: then nothing collides where a constitutional right is
affected, but a transfer that touches only an interest under the law would (`conflict_if_complaint_does_not_count`). `.neither` is the claim as it was filed (`conflict_if_neither`).
-/

namespace BihLaw.Findings.Bih3942

open Bih3756 (ustavSource unsettled)
open Bih3940 (sanctionsSource)

structure Transfer where
  /-- the minister ruled on the transfer to another prison (čl. 149 st. 1) -/
  ruling : Bool
  /-- the ruling decides on a right or a lawful interest of the prisoner (Constitution čl. 16 st. 2) -/
  rightOrInterest : Bool
  /-- the prisoner claims the breach of a right the Constitution guarantees, such as family life (its čl. 13) -/
  constitutionalRight : Bool
  deriving Repr

/-- Which of the prisoner's remedies are taken up and decided. -/
structure Conduct where
  appeal : Bool
  dispute : Bool
  courtRequest : Bool
  complaint : Bool
  deriving Repr

inductive Reading where
  | both
  | courtOnly
  | neither
  deriving Repr, DecidableEq

/-- What counts as an appeal or another legal remedy, on each reading. The court request is open only for constitutional rights. -/
def Reading.remedy : Reading → Transfer → Conduct → Prop
  | .both, s, c => c.appeal = true ∨ c.dispute = true ∨ (c.courtRequest = true ∧ s.constitutionalRight = true) ∨ c.complaint = true
  | .courtOnly, s, c => c.appeal = true ∨ c.dispute = true ∨ (c.courtRequest = true ∧ s.constitutionalRight = true)
  | .neither, _, c => c.appeal = true ∨ c.dispute = true

/-- Čl. 149 st. 2 with čl. 6 st. 3 (quoted above): no appeal and no administrative dispute against the ruling. -/
def excluded : Norm Transfer Conduct :=
  { source := sanctionsSource "čl. 149 st. 2, čl. 6 st. 3"
    scope := fun s => s.ruling = true
    deontic := .duty fun _ c => c.appeal = false ∧ c.dispute = false }

/-- Constitution čl. 16 st. 2 with čl. 113 st. 2 (quoted above): some remedy against a decision on a right or a lawful interest. -/
def remedyRight (r : Reading) : Norm Transfer Conduct :=
  { source := ustavSource "čl. 16 st. 2"
    scope := fun s => s.rightOrInterest = true
    deontic := .duty r.remedy }

/-- The authorities honour both by rejecting the appeal and the suit and deciding the complaint: no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict excluded (remedyRight .both) := by
  rintro ⟨s, ⟨_, _, h⟩, _⟩
  exact h ⟨false, false, false, true⟩ ⟨⟨rfl, rfl⟩, .inr (.inr (.inr rfl))⟩

/-- Where a constitutional right is affected, the request to the court is enough without the complaint. -/
theorem no_collision_by_court_request (s : Transfer) (hc : s.constitutionalRight = true) : ¬ Collide excluded (remedyRight .courtOnly) s := by
  rintro ⟨_, _, h⟩
  exact h ⟨false, false, true, false⟩ ⟨⟨rfl, rfl⟩, .inr (.inr ⟨rfl, hc⟩)⟩

/-! ## Controls: the readings not taken -/

/-- If the complaint is no remedy, a transfer that touches only an interest under the law collides. -/
theorem conflict_if_complaint_does_not_count : GenuineConflict excluded (remedyRight .courtOnly) := by
  refine ⟨⟨true, true, false⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled rfl rfl id id⟩
  rintro c ⟨⟨ha, hd⟩, h | h | h⟩
  · rw [ha] at h; exact Bool.noConfusion h
  · rw [hd] at h; exact Bool.noConfusion h
  · exact Bool.noConfusion h.2

/-- The claim as filed: with neither remedy counted, every such ruling collides. -/
theorem conflict_if_neither : GenuineConflict excluded (remedyRight .neither) := by
  refine ⟨⟨true, true, true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled rfl rfl id id⟩
  rintro c ⟨⟨ha, hd⟩, h | h⟩
  · rw [ha] at h; exact Bool.noConfusion h
  · rw [hd] at h; exact Bool.noConfusion h

end BihLaw.Findings.Bih3942
