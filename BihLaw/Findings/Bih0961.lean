import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0961: the special supplement of a Kanton 10 police officer: 30 % for every officer (čl. 10 st. 1) and set by the minister depending on the risk, responsibility, complexity or conditions of the post (čl. 10 st. 3)

Zakon o plaćama i naknadama policijskih službenika Kantona 10 (Narodne novine Hercegbosanske županije 8/22, 1/24; the
amendments applied in `corpus/`). Formalized in MH-901.

* Čl. 10 st. 1 (as 1/24 čl. 6 worded it): "Zbog prirode poslova koje obavljaju, njihove složenosti, rizika, odgovornosti,
  ovlaštenja koja primjenjuju i poslova za čije se obavljanje izdaju posebna sigurnosna ovlaštenja policijski službenik ima
  pravo na poseban (trajni) dodatak na plaću od 30% na neto plaću policijskog službenika, bez minulog rada iz članka 6.
  stavak (1) Zakona."
* Čl. 10 st. 3 (8/22, unchanged): "Dodatak iz stavka (1) ovog članka utvrđuje ministar unutarnjih poslova … na prijedlog
  policijskog komesara zavisno od rizika, odgovornosti, složenosti ili posebnih radnih uvjeta na određenim radnim mjestima."

**How it came about.** In 8/22 st. 1 read "Policijski službenik ima pravo na poseban dodatak na plaću do 30% od osnovne plaće"
(p. 759 of the gazette): a ceiling, below which the minister graded by the criteria of st. 3. 1/24 turned the ceiling into the
fixed share and left st. 3 as it was.

**Both govern.** St. 3 speaks of the supplement "iz stavka (1)", the same one, for the same officers. The further supplements of
st. 2 (Special Police, explosives protection) and st. 4 (single posts, special circumstances) come on top ("Uz dodatak iz
stavka (1)") and are not modelled. The minister is fined for a supplement not set "u skladu sa člankom 10." (čl. 33 tač. b).

**Reading of st. 3** (`Reading`). The words "utvrđuje … zavisno od …" make the result depend on the criteria: either the
amount (`amount`), or which posts carry the supplement (`posts`, supported by st. 5: "Radna mjesta iz stavka (1). i (3). ovog
članka moraju biti definirana Pravilnikom"). On both the two paragraphs collide (`conflict_on_each`). Only if the minister's
decision merely confirms 30 % for all (`confirmation`) can both be honoured (`apart_if_confirmation`); then the criteria decide
nothing, and "zavisno od" has no meaning.

**Priority.** One article: neither paragraph has cases the other lacks, and no clause orders them. That st. 1's words are later
does not order them: provisions of one act are not ordered by *posterior* (`docs/method/formalizing.md`), and the
legislature that rewrote st. 1 and 2 left st. 3 standing.
-/

namespace BihLaw.Findings.Bih0961

open BihLaw

/-- A post by the criteria of čl. 10 st. 3, as the minister grades them on the commissioner's proposal. -/
structure Post where
  risk : Nat
  responsibility : Nat
  complexity : Nat
  conditions : Nat

/-- `p` is graded above `q` on every criterion, so that it does not matter how the criteria are weighed. -/
def Post.above (p q : Post) : Prop :=
  q.risk < p.risk ∧ q.responsibility < p.responsibility ∧ q.complexity < p.complexity ∧ q.conditions < p.conditions

/-- Two police officers at two posts, whose supplements under st. 1 the minister sets. -/
structure Setting where
  first : Post
  second : Post
  /-- the least demanding post the minister holds to warrant the supplement (used by the reading `posts` only) -/
  bar : Post

/-- The supplement of st. 1 set for each officer, in per cent; 0 is none. -/
structure Supplements where
  first : Nat
  second : Nat

/-- What depends on the criteria in st. 3. -/
inductive Reading where
  /-- the amount: a post graded higher on every criterion carries more -/
  | amount
  /-- the posts: a post graded below the bar on every criterion carries none -/
  | posts
  /-- nothing: the decision confirms what st. 1 gives (not taken) -/
  | confirmation
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 8/22, 1/24", article }

/-- Čl. 10 st. 1 (quoted above). Condition: a police officer; both are. Compliant: 30 % for each. -/
def flat : Norm Setting Supplements :=
  { source := src "čl. 10 st. 1",
    enacted := 20240131,
    scope := fun _ => True,
    deontic := .duty fun _ c => c.first = 30 ∧ c.second = 30 }

/-- Čl. 10 st. 3 (quoted above). Condition: the supplement of st. 1 is being set; it is. That the posts differ is not a
condition of the paragraph: where they do not, `amount` asks nothing. -/
def graded (r : Reading) : Norm Setting Supplements :=
  { source := src "čl. 10 st. 3",
    enacted := 20220722,
    scope := fun _ => True,
    deontic := .duty fun s c => match r with
      | .amount => (s.first.above s.second → c.second < c.first) ∧ (s.second.above s.first → c.first < c.second)
      | .posts => (s.bar.above s.first → c.first = 0) ∧ (s.bar.above s.second → c.second = 0)
      | .confirmation => True }

/-- An officer at a post of high and one at a post of low risk, responsibility, complexity and strain; the second lies below
what the minister holds to warrant the supplement. -/
def witness : Setting := { first := ⟨3, 3, 3, 3⟩, second := ⟨1, 1, 1, 1⟩, bar := ⟨2, 2, 2, 2⟩ }

theorem unsettled (r : Reading) : ¬ Settled flat (graded r) ∧ ¬ Settled (graded r) flat :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On each reading that lets the criteria decide something, the paragraphs collide. -/
theorem conflict_on_each (r : Reading) (hr : r ≠ .confirmation) : GenuineConflict flat (graded r) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩, unsettled r⟩
  intro c ⟨⟨h1, h2⟩, h⟩
  cases r with
  | amount =>
    have h3 : c.second < c.first := h.1 (by unfold Post.above; decide)
    omega
  | posts =>
    have h3 : c.second = 0 := h.2 (by unfold Post.above; decide)
    omega
  | confirmation => exact hr rfl

/-- The witness in words: two police officers outside st. 2 and 4, one at a post graded high and one at a post graded low on
all four criteria of st. 3. By st. 1 the minister owes both 30 %. By st. 3 he sets that same supplement depending on those
criteria, so the two do not carry the same share. No setting of the two supplements honours both paragraphs, and nothing in the
act orders them. -/
theorem conflict : GenuineConflict flat (graded .amount) := conflict_on_each .amount (by decide)

/-- The reading not taken: if st. 3 only has the minister confirm the 30 %, both can be honoured. -/
theorem apart_if_confirmation (s : Setting) : ¬ Collide flat (graded .confirmation) s :=
  fun h => h.2.2 ⟨30, 30⟩ ⟨⟨rfl, rfl⟩, trivial⟩

/-- St. 1 as 8/22 had it, a ceiling: "do 30% od osnovne plaće". -/
def ceiling : Norm Setting Supplements :=
  { flat with enacted := 20220722, deontic := .duty fun _ c => c.first ≤ 30 ∧ c.second ≤ 30 }

/-- Control: before 1/24 the minister could honour both paragraphs in the witness, on either reading. -/
theorem apart_before_2024 (r : Reading) : ¬ Collide ceiling (graded r) witness := by
  intro h
  refine h.2.2 ⟨30, 0⟩ ⟨⟨by decide, by decide⟩, ?_⟩
  cases r with
  | amount => exact ⟨fun _ => by decide, fun h => absurd h.1 (by decide)⟩
  | posts => exact ⟨fun h => absurd h.1 (by decide), fun _ => rfl⟩
  | confirmation => trivial

end BihLaw.Findings.Bih0961
