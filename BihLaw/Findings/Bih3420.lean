import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3420 (rejected): amending a customs declaration after release: not approved (state Zakon o carinskoj politici u BiH čl. 77 st. 2 tač. c) vs possible at the declarant's request (čl. 92 st. 1)

Decided in MH-2411: no genuine conflict. Službeni glasnik BiH 58/15, no amendments.

**The reading taken: two powers.** Čl. 77 st. 1 lets the authority *approve* the declarant's amendment ('može odobriti'), and st. 2 says when it 'neće odobriti':
it limits the power of st. 1. Čl. 92 st. 1 is a power of its own: after release the authority itself amends the declaration ('može … izmijeniti ili
dopuniti'), of its own motion or at the declarant's request.
* Čl. 92 st. 1 speaks only of the time after release and names the declarant's request. If čl. 77 st. 2 tač. c reached it, the words 'ili na zahtjev
  deklaranta' could never be followed for a request filed after release (`literal_leaves_no_use`).
* Where the law bans a result after release, whoever causes it, it says so: 'Carinska deklaracija ne može se poništiti poslije puštanja robe' (čl. 78 st. 3).
  Čl. 77 st. 2 says only that the authority will not approve.
* Čl. 92 is headed 'Naknadna provjera carinske deklaracije', and its st. 2 and 3 give the control and the measures that go with a later correction.
* This is an inference from the act's words, not a clause.

**The reading not taken.** Čl. 77 st. 2 bans every amendment at the declarant's request once the goods are released. The conditions then cross, nothing in
the act ranks the two, and the conflict is genuine (`conflict_literal`).
-/

namespace BihLaw.Findings.Bih3420

open BihLaw

/-- An accepted customs declaration whose data may be amended without making it refer to other goods (čl. 77 st. 1). -/
structure Case where
  /-- The declarant asks for the amendment ('na zahtjev deklaranta'); false: the authority acts of its own motion. -/
  requested : Bool
  /-- The request was filed after the authority said it intends to examine the goods (tač. a). -/
  filedAfterNotice : Bool
  /-- The request was filed after the authority found the data incorrect (tač. b). -/
  filedAfterFinding : Bool
  /-- The request was filed after the goods were released to the declarant (tač. c). -/
  filedAfterRelease : Bool
  /-- The goods have been released when the authority acts ('nakon što je roba puštena deklarantu'). -/
  released : Bool
  /-- A request filed after release is dealt with after release. -/
  coherent : filedAfterRelease = true → released = true

/-- What the authority does. -/
inductive Act where
  | leaves
  /-- It approves the declarant's amendment under čl. 77 st. 1. -/
  | approves
  /-- It amends the declaration itself under čl. 92 st. 1. -/
  | amends
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskoj politici u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 58/15", article := article }

/-- Čl. 92 st. 1: 'Carinski organ može, po službenoj dužnosti ili na zahtjev deklaranta, izmijeniti ili dopuniti carinsku deklaraciju nakon što je roba
puštena deklarantu.' Condition: the goods are released; both ways of starting are covered. -/
def mayAmend : Norm Case Act :=
  { source := src "čl. 92 st. 1"
    scope := fun c => c.released = true
    deontic := .permission fun _ a => a = .amends }

/-- The conditions of čl. 77 st. 2: a request, filed after one of the three moments of tač. a to c. -/
def TooLate (c : Case) : Prop :=
  c.requested = true ∧ (c.filedAfterNotice = true ∨ c.filedAfterFinding = true ∨ c.filedAfterRelease = true)

/-- Čl. 77 st. 2: 'Carinski organ neće odobriti izmjenu ili dopunu carinske deklaracije ako je zahtjev za izmjenu, odnosno dopunu podnesen nakon što
carinski organ: a) obavijesti deklaranta da namjerava pregledati robu, ili b) utvrdi da su podaci čija se izmjena traži netačni, ili c) pusti robu
deklarantu.' Read as the limit of st. 1: compliant is everything but the approval of st. 1. -/
def notApprove : Norm Case Act :=
  { source := src "čl. 77 st. 2"
    scope := TooLate
    deontic := .duty fun _ a => a ≠ .approves }

/-- The same paragraph read as a ban on every amendment at the declarant's request, under any article. -/
def noAmendmentAtAll : Norm Case Act := { notApprove with deontic := .duty fun _ a => a = .leaves }

/-- What čl. 92 allows is never what čl. 77 st. 2 forbids. -/
theorem not_genuine : ¬ GenuineConflict mayAmend notApprove := by
  intro ⟨_, ⟨_, _, a, ha, hn⟩, _⟩
  apply hn
  intro h
  have ha' : a = .amends := ha
  rw [h] at ha'
  cases ha'

/-- Goods released yesterday; the declarant then finds a wrong weight in the declaration and asks for a correction. -/
def witness : Case :=
  { requested := true, filedAfterNotice := false, filedAfterFinding := false, filedAfterRelease := true, released := true, coherent := fun _ => rfl }

/-- The authority corrects the released goods' declaration of its own motion. -/
def ownMotion : Case :=
  { requested := false, filedAfterNotice := false, filedAfterFinding := false, filedAfterRelease := false, released := true, coherent := fun _ => rfl }

/-- The request comes after the notice of an examination, before release. -/
def beforeRelease : Case :=
  { requested := true, filedAfterNotice := true, filedAfterFinding := false, filedAfterRelease := false, released := false, coherent := fun h => h }

/-- On the literal reading čl. 92 st. 1 collides in every case of a request filed after release. -/
theorem literal_leaves_no_use (c : Case) (hr : c.requested = true) (hf : c.filedAfterRelease = true) :
    Collide mayAmend noAmendmentAtAll c :=
  ⟨Norm.applies_of_no_exceptions rfl (c.coherent hf), Norm.applies_of_no_exceptions rfl ⟨hr, Or.inr (Or.inr hf)⟩,
    .amends, rfl, fun h => Act.noConfusion h⟩

/-- Control, the reading not taken: the conflict would be genuine. The conditions cross (`ownMotion`, `beforeRelease`), in one act without a clause on
priority. -/
theorem conflict_literal : GenuineConflict mayAmend noAmendmentAtAll :=
  ⟨witness, literal_leaves_no_use witness rfl rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ownMotion) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := beforeRelease) ⟨rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3420
