import BihLaw.Defeasible

/-!
# BIH-2302, cross-check (MH-2146): the size of form 15 in Zapadnohercegovački kanton

Second formalization, written from the claim and the articles in `corpus/` alone.

The article on the formats of the forms and the mark printed on form 15 give that form two sizes of paper.
On every other form that carries a mark, the mark is the size the article gives: 'Format A-4' stands on books printed in A-4, 'Format A-3'
on the journal printed in A-3. So the mark is read as the size of the form, not of an opened spread of two pages.
It names no orientation; the model keeps orientation apart and asks nothing of it there.
-/

namespace BihLaw.Findings.Bih2302CrossCheck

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

/-- The rulebook; 1/21 was published on 15 January 2021 and the act is in force from the thirtieth day after that (čl. 109). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački"
    rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
    article := article }

/-- Čl. 98 st. 1: 'Obrasci predviđeni ovim pravilnikom izrađuju se u sljedećim formatima, i to: … d) obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu A-4', 'e) obrasci broj 11 i 15 u vodoravnom formatu A-5'. Čl. 99 st. 1: 'Pri tiskanju obrazaca predviđenih ovim pravilnikom ne može se odstupiti od oblika, veličine, sadržaja i kvalitete papira, koji su propisani ovim pravilnikom.'
The list names forms by number, one by one, so for form 15 it is the rule 'form 15 is made in …'. Form 15 stands in both items: either format is accepted here, the reading kindest to the article (asking for both at once would be a defect of the article alone). -/
def article : Norm Printing Format :=
  { source := src "čl. 98 st. 1 tač. d, e"
    enacted := 20210214
    scope := fun s => s.ofRulebook = true ∧ s.form = 15
    deontic := .duty fun _ f => f = ⟨.a4, .vertical⟩ ∨ f = ⟨.a5, .horizontal⟩ }

/-- Obrazac broj 15: 'Format A - 3', printed under the form's number. Čl. 100: the forms 'nalaze se u prilogu ovog pravilnika i čine njegov sastavni dio', so the size on the form is one the rulebook prescribes, and čl. 99 st. 1 binds to it too. Čl. 70 st. 7: the book of the use of the facsimile 'vodi se na obrascu broj 15'. -/
def mark : Norm Printing Format :=
  { source := src "Obrazac broj 15"
    enacted := 20210214
    scope := fun s => s.ofRulebook = true ∧ s.form = 15
    deontic := .duty fun _ f => f.size = .a3 }

/-- A printing of form 15. -/
def witness : Printing := { ofRulebook := true, form := 15 }

theorem collide : Collide article mark witness := by
  refine ⟨⟨⟨rfl, rfl⟩, by intro e he; cases he⟩, ⟨⟨rfl, rfl⟩, by intro e he; cases he⟩, ?_⟩
  rintro ⟨size, orientation⟩ ⟨ha, hm⟩
  cases size <;> simp_all [article, mark]

/-- **Conflict.** An office has form 15 printed. The article and the form, both parts of one rulebook, each fix its size, and
printing may depart from neither: no sheet is of both sizes. Both speak of the same form and no clause orders them. -/
theorem conflict : GenuineConflict article mark :=
  ⟨witness, collide, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Control: the list compared whole -/

/-- The article's item compared with all the forms it lists (items d and e: forms 5, 6, 9, 11, 13, 14 and 15). -/
def articleWhole : Norm Printing Format :=
  { article with scope := fun s => s.ofRulebook = true ∧ s.form ∈ ([5, 6, 9, 11, 13, 14, 15] : List Nat) }

/-- If the list is one rule on a class of forms, the mark on form 15 is narrower and prevails. Not the reading taken: the list has
no general words, it names form 15 itself, and giving way to the mark would leave that number without any effect. -/
theorem settled_if_whole_list : Settled mark articleWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => ⟨h.1, by have h2 := h.2; simp [h2]⟩,
      ⟨{ ofRulebook := true, form := 5 }, ⟨rfl, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Control: the mark as an opened spread -/

/-- The mark read as the size of two facing pages, each half of an A-3 sheet. -/
def markSpread : Norm Printing Format :=
  { mark with deontic := .duty fun _ f => f.size = .a4 ∧ f.orientation = .vertical }

/-- On that reading nothing collides. The marks on the other books of the rulebook speak against it (module header). -/
theorem no_collision_if_spread : ∀ s, ¬ Collide article markSpread s :=
  fun _ h => h.2.2 ⟨.a4, .vertical⟩ ⟨by simp, rfl, rfl⟩

end BihLaw.Findings.Bih2302CrossCheck
