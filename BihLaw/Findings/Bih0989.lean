import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0989: the governing board of a public research institute in Zeničko-dobojski kanton: five representatives of the staff (čl. 27 st. 1) and three members from the founder's ranks with two researchers (čl. 27 st. 2)

Zakon o naučnoistraživačkoj djelatnosti (Službene novine Zeničko-dobojskog kantona 11/17, 16/22; the amendments applied in
`corpus/`). Formalized in MH-907.

* Čl. 27 st. 1: "Upravni odbor naučnoistraživačkog instituta kao javne ustanove ima pet članova i čine ga predstavnici
  akademskog i neakademskog osoblja."
* Čl. 27 st. 2: "Upravni odbor naučnoistraživačkog instituta kao javne ustanove imenuje Vlada Kantona a čine ga tri člana iz
  reda osnivača koji se biraju u skladu sa Zakonom o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i
  Hercegovine … i dva člana, koje predlaže naučno vijeće, iz reda istraživača zaposlenih u institutu."

**Both govern.** Each paragraph is about the board "naučnoistraživačkog instituta kao javne ustanove", and each says who makes it
up ("čine ga"). St. 3 leaves the composition of a private institute's board to its statute, and čl. 25 st. 4 the organs of
an institute that is a unit of a higher education institution to the higher education law; neither is a public institution in
the sense of st. 1 and 2.

**Reading of st. 1.** "čine ga predstavnici …" says of the whole board what st. 2 says of it with the same words: its members
are representatives of the academic and non-academic staff. It has no "i", "pored" or "između ostalih" that would leave room for
members of another kind. Of the representatives only the least is asked here: that each is one of the staff. How they are chosen
st. 1 does not say.

**Persons in both groups.** The act does not say that a person of the founder's ranks cannot also belong to the staff. Where
three such persons exist, one board could meet both paragraphs, and that is proved (`meetable_if_overlap`). So the collision is
claimed only where nobody of the founder's ranks belongs to the staff (`collide_without_overlap`), which is the ordinary
case of an institute founded by the Assembly of the canton (čl. 19 st. 3).

**Priority.** One article, the same boards in both paragraphs, no clause that orders them: unsettled. St. 2 is more detailed, but
its conditions are not narrower, so it is no special rule.
-/

namespace BihLaw.Findings.Bih0989

open BihLaw

/-- A research institute whose board is appointed. Persons are numbers. -/
structure Institute where
  /-- founded as a public institution ("kao javne ustanove") -/
  isPublic : Bool
  /-- the academic staff ("akademsko osoblje") -/
  academic : Nat → Prop
  /-- the non-academic staff ("neakademsko osoblje") -/
  nonAcademic : Nat → Prop
  /-- the persons of the founder's ranks ("iz reda osnivača") -/
  founderRank : Nat → Prop
  /-- the researchers employed in the institute ("istraživača zaposlenih u institutu") -/
  researcher : Nat → Prop

/-- How the board is appointed. -/
structure Board where
  members : List Nat
  byGovernment : Bool
  /-- the founder's members were chosen under the FBiH appointments law -/
  openProcedure : Bool
  /-- the persons the scientific council proposed -/
  councilProposed : List Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o naučnoistraživačkoj djelatnosti",
    gazette := "Službene novine Zeničko-dobojskog kantona 11/17, 16/22", article }

/-- What čl. 27 st. 1 requires: five members, each of the academic or the non-academic staff, and each of the two represented. -/
def OfStaff (s : Institute) (c : Board) : Prop :=
  c.members.length = 5 ∧ (∀ p ∈ c.members, s.academic p ∨ s.nonAcademic p) ∧
  (∃ p ∈ c.members, s.academic p) ∧ (∃ p ∈ c.members, s.nonAcademic p)

/-- What čl. 27 st. 2 requires: the Government appoints three members of the founder's ranks, chosen under the appointments law, and
two researchers of the institute whom the scientific council proposed. -/
def OfFounderAndResearchers (s : Institute) (c : Board) : Prop :=
  c.byGovernment = true ∧ c.openProcedure = true ∧
  ∃ f r : List Nat, c.members = f ++ r ∧ f.length = 3 ∧ r.length = 2 ∧ (∀ p ∈ f, s.founderRank p) ∧
    (∀ p ∈ r, s.researcher p ∧ p ∈ c.councilProposed)

/-- Čl. 27 st. 1 (quoted above). Condition: an institute that is a public institution. -/
def staffBoard : Norm Institute Board :=
  { source := src "čl. 27 st. 1"
    scope := fun s => s.isPublic = true
    deontic := .duty OfStaff }

/-- Čl. 27 st. 2 (quoted above). Condition: an institute that is a public institution. -/
def founderBoard : Norm Institute Board :=
  { source := src "čl. 27 st. 2"
    scope := fun s => s.isPublic = true
    deontic := .duty OfFounderAndResearchers }

/-- Neither paragraph gives way to the other. -/
theorem unsettled : ¬ Settled staffBoard founderBoard ∧ ¬ Settled founderBoard staffBoard :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In every public institute in which nobody of the founder's ranks belongs to the staff, no board meets both paragraphs. -/
theorem collide_without_overlap (s : Institute) (hp : s.isPublic = true)
    (h : ∀ p, s.founderRank p → ¬ (s.academic p ∨ s.nonAcademic p)) : Collide staffBoard founderBoard s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl hp, ?_⟩
  intro c ⟨⟨_, hall, _, _⟩, _, _, f, r, hm, hf, _, hfounder, _⟩
  cases f with
  | nil => cases hf
  | cons p t =>
    have hin : p ∈ c.members := by rw [hm]; exact List.mem_append_left _ (List.mem_cons_self ..)
    exact h p (hfounder p (List.mem_cons_self ..)) (hall p hin)

/-- An institute founded by the Assembly: persons 0 to 9 are of the founder's ranks, 10 to 19 are academic staff (all
researchers), 20 to 29 are non-academic staff. -/
def witness : Institute :=
  { isPublic := true
    academic := fun p => 10 ≤ p ∧ p < 20
    nonAcademic := fun p => 20 ≤ p ∧ p < 30
    founderRank := fun p => p < 10
    researcher := fun p => 10 ≤ p ∧ p < 20 }

/-- The witness in words: the Government appoints the board of a public research institute founded by the Assembly of the canton,
in which no one of the founder's ranks works. By st. 1 all five members are representatives of the academic and non-academic
staff; by st. 2 three of the five are of the founder's ranks. A member of the founder's ranks is not of the staff, so no board of
five honours both, and nothing in the act orders the two paragraphs. -/
theorem conflict : GenuineConflict staffBoard founderBoard :=
  ⟨witness, collide_without_overlap witness rfl (by intro p h1 h2; simp only [witness] at h1 h2; omega), unsettled⟩

/-- Control: each paragraph alone can be met in the witness. -/
theorem each_meetable : (∃ c, OfStaff witness c) ∧ ∃ c, OfFounderAndResearchers witness c := by
  refine ⟨⟨⟨[10, 11, 12, 20, 21], true, true, []⟩, rfl, ?_, ⟨10, ?_, ?_⟩, ⟨20, ?_, ?_⟩⟩,
    ⟨[0, 1, 2, 10, 11], true, true, [10, 11]⟩, rfl, rfl, [0, 1, 2], [10, 11], rfl, rfl, rfl, ?_, ?_⟩ <;> simp [witness]

/-- The limit of the finding: where three persons of the founder's ranks also belong to the staff, one of them to the non-academic
staff, a board with them and two academic researchers meets both paragraphs. -/
theorem meetable_if_overlap (s : Institute) (a b d x y : Nat)
    (ha : s.founderRank a ∧ s.nonAcademic a) (hb : s.founderRank b ∧ s.nonAcademic b)
    (hd : s.founderRank d ∧ s.nonAcademic d) (hx : s.researcher x ∧ s.academic x) (hy : s.researcher y ∧ s.academic y) :
    ¬ Collide staffBoard founderBoard s := by
  intro h
  refine h.2.2 ⟨[a, b, d, x, y], true, true, [x, y]⟩ ⟨⟨rfl, ?_, ⟨x, ?_, hx.2⟩, ⟨a, ?_, ha.2⟩⟩, rfl, rfl,
    [a, b, d], [x, y], rfl, rfl, rfl, ?_, ?_⟩ <;> simp [ha, hb, hd, hx, hy]

end BihLaw.Findings.Bih0989
