import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1331: the textbook the reviewers rank first must be the only one in use (Kanton Sarajevo Zakon o udžbenicima čl. 15 st. 1) vs a school may use only textbooks approved also on the Institute's proposal (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 30 st. 1)

Formalized in MH-997.

Modelling choices.
* Situation: one subject in one class of a primary or secondary school of the canton, both laws' subject. Conduct: which textbook
  the school uses in it, if any.
* The Ministry approves on the reviewers' opinions and marks (textbook law čl. 14 st. 1) and 'će odobriti … dva najbolje rangirana
  udžbenika' (čl. 15 st. 1): the ranking binds it. No article of that law names a proposal of the Institute, so a first-ranked
  textbook the Institute does not propose is approved as the law demands, without anybody's breach of it.
* `Reading`: 'i na prijedlog Instituta' (school law čl. 30 st. 1) is a condition a textbook must meet to be used (`.condition`, on
  which the theorem rests: the relative clause 'čiju je upotrebu odobrilo Ministarstvo … i na prijedlog Instituta' limits the
  textbooks a school may use), or an instruction for the Ministry's own work, or one the textbook law's procedure satisfies
  through 'u skladu sa zakonom' (`.internal`); then nothing collides (`no_collision_internal`).
* Čl. 15 st. 2 and 22 st. 7 (the second-ranked textbook comes into use) are exceptions of čl. 15 st. 1.
* Čl. 5 st. 3 (international programmes, religious education) is outside the ranking: no textbook is ranked there.
* Priority: every case of čl. 15 st. 1 is one of čl. 30 st. 1, which covers all textbooks and teaching aids in a school; the
  school law is the later act. Čl. 140 of the school law repeals only the former school laws.
-/

namespace BihLaw.Findings.Bih1331

/-- One subject in one class of a school. -/
structure Subject where
  /-- The Ministry approved the textbook the reviewers ranked first (textbook law čl. 14 st. 1, 15 st. 1). -/
  firstApproved : Bool
  /-- The Institute proposed that textbook (school law čl. 30 st. 1). -/
  firstProposed : Bool
  /-- Another textbook was approved, also on the Institute's proposal. -/
  otherProposed : Bool
  /-- The first-ranked textbook was withdrawn from use (textbook law čl. 15 st. 2, čl. 27). -/
  withdrawn : Bool
  /-- More than 40 % of the teachers declared it unsuitable (textbook law čl. 22 st. 7). -/
  unsuitable : Bool
  deriving Repr

/-- The textbook in use. -/
inductive InUse where
  | first
  | other
  | none
  deriving Repr, DecidableEq

/-- How 'i na prijedlog Instituta' is read. -/
inductive Reading where
  /-- A condition of lawful use in a school. -/
  | condition
  /-- A matter of the Ministry's own procedure; the school looks only to the approval. -/
  | internal
  deriving Repr, DecidableEq

def textbookSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o udžbenicima u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 31/19, 34/20, 33/21", article }

/-- Textbook law čl. 15 st. 1: 'Ministarstvo će odobriti za svaki predmet i za svaki razred dva najbolje rangirana udžbenika po
ostvarenim bodovima, uz obavezu da prvorangirani udžbenik isključivo bude u upotrebi.'

Conditions encoded: a first-ranked textbook approved for the subject and class. Exceptions: st. 2 (withdrawal) and čl. 22 st. 7
(more than 40 % of the teachers against it). Compliant: that textbook, and no other, is in use. -/
def firstRanked : Norm Subject InUse :=
  { source := textbookSrc "čl. 15 st. 1"
    enacted := 20190802
    scope := fun s => s.firstApproved = true
    exceptions := [
      { source := textbookSrc "čl. 15 st. 2", holds := fun s => s.withdrawn = true },
      { source := textbookSrc "čl. 22 st. 7", holds := fun s => s.unsuitable = true }]
    deontic := .duty fun _ u => u = .first }

/-- School law čl. 30 st. 1: 'U školi se mogu koristiti samo školski udžbenici i druga nastavna sredstva čiju je upotrebu odobrilo
Ministarstvo u skladu sa zakonom i standardima i normativima i na prijedlog Instituta.'

Conditions encoded: none beyond a school of the canton, which every situation here is. Compliant: a textbook in use is approved
and, on `.condition`, was proposed by the Institute. -/
def onlyProposed (r : Reading) : Norm Subject InUse :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 27/24", article := "čl. 30 st. 1" }
    enacted := 20240719
    scope := fun _ => True
    deontic := .duty fun s u =>
      (u = .first → s.firstApproved = true ∧ (r = .condition → s.firstProposed = true)) ∧
      (u = .other → s.otherProposed = true) }

/-- The reviewers rank a history textbook first and the Ministry approves it, as čl. 15 st. 1 tells it to; the Institute had
proposed another one. -/
def witness : Subject :=
  { firstApproved := true, firstProposed := false, otherProposed := true, withdrawn := false, unsuitable := false }

theorem firstRanked_applies : firstRanked.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [firstRanked, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact fun h => Bool.noConfusion h

/-- The textbook law's rule is the special one. -/
theorem special (r : Reading) : PrevailsBy .specialis firstRanked (onlyProposed r) :=
  ⟨rfl, rfl, fun _ _ => trivial, ⟨{ witness with firstApproved := false }, trivial, fun h => Bool.noConfusion h⟩⟩

/-- The school law is the later act. -/
theorem later (r : Reading) : PrevailsBy .posterior (onlyProposed r) firstRanked :=
  ⟨rfl, rfl, (by decide :
    "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo" ≠ "Zakon o udžbenicima u Kantonu Sarajevo"),
    (by decide : 0 < 20190802), (by decide : 20190802 < 20240719)⟩

/-- In the witness the school must use the first-ranked textbook and may not, since the Institute did not propose it; the other
textbook and none at all both break čl. 15 st. 1. The earlier special law and the later general one are not settled. -/
theorem conflict : GenuineConflict firstRanked (onlyProposed .condition) :=
  ⟨witness, ⟨firstRanked_applies, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion ((h2.1 h1).2 rfl)⟩,
    unsettled_specialis_posterior (special _) (later _)⟩

/-- On the other reading the first-ranked textbook meets both laws in every situation. -/
theorem no_collision_internal (s : Subject) : ¬ Collide firstRanked (onlyProposed .internal) s :=
  fun ⟨h, _, hc⟩ => hc .first ⟨rfl, fun _ => ⟨h.1, fun h => Reading.noConfusion h⟩, fun h => InUse.noConfusion h⟩

/-- Control: where the Institute proposed the first-ranked textbook, nothing collides. -/
theorem no_collision_proposed (r : Reading) (s : Subject) (hs : s.firstProposed = true) :
    ¬ Collide firstRanked (onlyProposed r) s :=
  fun ⟨h, _, hc⟩ => hc .first ⟨rfl, fun _ => ⟨h.1, fun _ => hs⟩, fun h => InUse.noConfusion h⟩

end BihLaw.Findings.Bih1331
