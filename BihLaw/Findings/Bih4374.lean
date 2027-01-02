import BihLaw.Defects

/-!
# BIH-4374: a fine for the director of a centre who places a person in a family 'koja, u smislu člana 40. ovoga zakona, nije podobna', an article deleted by 3/18

`dead_rule`. Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom ("the Law"): 10/05 (consolidated text), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26. Formalized in MH-3778.
The amending law 2/06 was not found: čl. 184 is read as the 10/05 text has it. The deletion was reread in 3/18.

* Čl. 184: 'Novčanom kaznom u iznosu od 300,00 do 2.000,00 KM kaznit će se direktor centra: … – ako smjesti lice u drugu porodicu koja, u smislu člana 40. ovoga zakona, nije podobna primiti ga na smještaj'.
* 3/18 čl. 1: 'Članovi: 38., 39., 40., 41., 42. i 44. brišu se.' In force since 25 April 2018 (applied from 23 March 2018). The articles were not renumbered, and no other article of the Law says which family is unsuitable.
* Fostering is now under the FBiH Zakon o hraniteljstvu (19/17). Its čl. 18 st. 1 lists the families that may not foster ('u kojoj su poremećeni porodični odnosi', an illness that may endanger the person placed, …). 3/18 does not refer to
  it; 9/22 čl. 5 refers only to the federal law on support to families with children.
* FBiH Zakon o prekršajima čl. 4: nobody is punished for a misdemeanour if the act was not laid down as one before it was done.

**The reading.** 'U smislu člana 40.' makes čl. 40 the measure of unsuitability: a family is unsuitable if a ground of that article applies to it. A deleted article has no grounds.

Not taken, and the item has cases on each: the grounds of federal čl. 18 in the place of čl. 40 (`live_if_federal_grounds`); 'nije podobna' in its ordinary meaning, without the reference (`live_if_ordinary_meaning`). Both widen a penal
provision beyond its words.

Modelling choices. A situation is a placement since 25 April 2018. A provision is the list of its grounds. Of federal čl. 18 st. 1 only items a and f are written out; they are enough for the control.
-/

namespace BihLaw.Findings.Bih4374

open BihLaw

/-- A placement since 25 April 2018. -/
structure Placement where
  /-- the one who placed the person is the director of a centre -/
  byDirector : Bool
  /-- into a family other than the person's own -/
  inOtherFamily : Bool
  /-- 'poremećeni porodični odnosi' (federal čl. 18 st. 1 a) -/
  disturbedRelations : Bool
  /-- an illness in the family that may endanger the person placed (federal čl. 18 st. 1 f) -/
  dangerousIllness : Bool
  /-- the family is unfit to take the person in, in the ordinary meaning of the word -/
  unfitInFact : Bool
  deriving DecidableEq, Repr

/-- A provision on suitability, as the list of grounds that make a family unsuitable. -/
abbrev Provision := List (Placement → Prop)

/-- 'u smislu člana …, nije podobna': a ground of the provision applies. -/
def UnsuitableWithin (p : Provision) (s : Placement) : Prop := ∃ g ∈ p, g s

/-- Čl. 40 since 3/18: '(brisano)'. -/
def article40 : Provision := []

/-- FBiH Zakon o hraniteljstvu čl. 18 st. 1, items a and f. -/
def federalArticle18 : Provision := [fun s => s.disturbedRelations = true, fun s => s.dangerousIllness = true]

/-- Čl. 184, sixth indent, with `U` for what makes the family unsuitable. Conditions: the director of a centre; placed a person in another family; the family is unsuitable. No exception is written elsewhere. Conduct: whether a fine is imposed. -/
def itemWith (U : Placement → Prop) : Norm Placement Bool :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
        gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
        article := "čl. 184" }
    scope := fun s => s.byDirector = true ∧ s.inOtherFamily = true ∧ U s
    deontic := .duty fun _ fined => fined = true }

/-- The item as written, with the provision it cites. -/
def item (p : Provision) : Norm Placement Bool := itemWith (UnsuitableWithin p)

/-- **The defect.** The deleted article names no ground, so no family is unsuitable within its meaning. -/
theorem defect : DeadRule (item article40) :=
  fun _ ⟨_, _, _, h, _⟩ => nomatch h

/-! ## Controls -/

/-- The director places a child in a family with disturbed relations, unfit to take it in. -/
def witness : Placement := ⟨true, true, true, false, true⟩

/-- With the grounds of federal čl. 18 in the place of čl. 40 the item has cases; so it would if the Law cited that article. -/
theorem live_if_federal_grounds : ¬ DeadRule (item federalArticle18) :=
  not_deadRule_of_scope (s := witness) ⟨rfl, rfl, _, List.mem_cons_self _ _, rfl⟩

/-- Without the reference, on the ordinary meaning of 'nije podobna', the item has cases. -/
theorem live_if_ordinary_meaning : ¬ DeadRule (itemWith fun s => s.unfitInFact = true) :=
  not_deadRule_of_scope (s := witness) ⟨rfl, rfl, rfl⟩

end BihLaw.Findings.Bih4374
