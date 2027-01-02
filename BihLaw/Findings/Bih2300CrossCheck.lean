import BihLaw.Defeasible

/-!
# BIH-2300, cross-check (MH-2146): the size of form 13 in the FBiH

Second formalization, written from the claim and the articles in `corpus/` alone.

The article on the formats of the forms and the mark printed on form 13 give that form two sizes of paper.
On every other form that carries a mark, the mark is the size the article gives: 'Format A-4' stands on books printed in A-4, 'Format A-3'
on the journal printed in A-3. So the mark is read as the size of the form, not of an opened spread of two pages.
It names no orientation; the model keeps orientation apart and asks nothing of it there.
-/

namespace BihLaw.Findings.Bih2300CrossCheck

open BihLaw

inductive Size where
  | a3 | a4 | a5
  deriving Repr, DecidableEq

inductive Orientation where
  | vertical | horizontal
  deriving Repr, DecidableEq

/-- The format a form is printed in. -/
structure Format where
  size : Size
  orientation : Orientation
  deriving Repr, DecidableEq

/-- A printing of a form. -/
structure Printing where
  /-- The form is one of those the rulebook provides ('obrasci predviđeni ovim pravilnikom'). -/
  ofRulebook : Bool
  /-- Its number ('obrazac broj'). -/
  form : Nat
  deriving Repr

/-- The rulebook; 96/19 was published on 20 December 2019 and is in force from the eighth day after that (čl. 100). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih
    rank := .bylaw
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 96/19, 91/23"
    article := article }

/-- Čl. 92 st. 1: 'Obrasci knjiga evidencija iz člana 6. ovog pravilnika, kao i drugi obrasci predviđeni ovim pravilnikom izrađuju se u sljedećim formatima, i to: … d) obrasci br. 7., 8., 9., 10., 13. i 16. u uspravnom formatu A-4'. St. 3: 'Pri štampanju obrazaca predviđenih ovim pravilnikom ne može se odstupiti od oblika, veličine, sadržine i kvaliteta papira, koji su njime propisani.'
The list names forms by number, one by one, so for form 13 it is the rule 'form 13 is made in …'.  -/
def article : Norm Printing Format :=
  { source := src "čl. 92 st. 1 tač. d"
    enacted := 20191228
    scope := fun s => s.ofRulebook = true ∧ s.form = 13
    deontic := .duty fun _ f => f = ⟨.a4, .vertical⟩ }

/-- Obrazac broj 13: 'Format A – 3', printed under the form's number. Čl. 92 st. 5: the forms 'nalaze se u prilogu ovog pravilnika i čine njegov sastavni dio', so the size on the form is one the rulebook prescribes, and st. 3 binds to it too. Čl. 56 st. 3: the look and content of the book of the use of the facsimile 'nalaze [se] na Obrascu broj 13'. -/
def mark : Norm Printing Format :=
  { source := src "Obrazac broj 13"
    enacted := 20191228
    scope := fun s => s.ofRulebook = true ∧ s.form = 13
    deontic := .duty fun _ f => f.size = .a3 }

/-- A printing of form 13. -/
def witness : Printing := { ofRulebook := true, form := 13 }

theorem collide : Collide article mark witness := by
  refine ⟨⟨⟨rfl, rfl⟩, by intro e he; cases he⟩, ⟨⟨rfl, rfl⟩, by intro e he; cases he⟩, ?_⟩
  rintro ⟨size, orientation⟩ ⟨ha, hm⟩
  cases size <;> simp_all [article, mark]

/-- **Conflict.** An office has form 13 printed. The article and the form, both parts of one rulebook, each fix its size, and
printing may depart from neither: no sheet is of both sizes. Both speak of the same form and no clause orders them. -/
theorem conflict : GenuineConflict article mark :=
  ⟨witness, collide, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Control: the list compared whole -/

/-- The article's item compared with all the forms it lists (forms 7, 8, 9, 10, 13 and 16). -/
def articleWhole : Norm Printing Format :=
  { article with scope := fun s => s.ofRulebook = true ∧ s.form ∈ ([7, 8, 9, 10, 13, 16] : List Nat) }

/-- If the list is one rule on a class of forms, the mark on form 13 is narrower and prevails. Not the reading taken: the list has
no general words, it names form 13 itself, and giving way to the mark would leave that number without any effect. -/
theorem settled_if_whole_list : Settled mark articleWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => ⟨h.1, by have h2 := h.2; simp [h2]⟩,
      ⟨{ ofRulebook := true, form := 7 }, ⟨rfl, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Control: the mark as an opened spread -/

/-- The mark read as the size of two facing pages, each half of an A-3 sheet. -/
def markSpread : Norm Printing Format :=
  { mark with deontic := .duty fun _ f => f.size = .a4 ∧ f.orientation = .vertical }

/-- On that reading nothing collides. The marks on the other books of the rulebook speak against it (module header). -/
theorem no_collision_if_spread : ∀ s, ¬ Collide article markSpread s :=
  fun _ h => h.2.2 ⟨.a4, .vertical⟩ ⟨by simp, rfl, rfl⟩

end BihLaw.Findings.Bih2300CrossCheck
