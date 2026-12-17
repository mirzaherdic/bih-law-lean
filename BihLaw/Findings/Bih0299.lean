import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0299: class size in a private school for children with developmental disabilities: at least 15 pupils in every class of a private school (RS Zakon o osnovnom vaspitanju i obrazovanju čl. 48 st. 10) vs six to ten pupils in a class of a school for children with developmental disabilities (čl. 99 st. 1, st. 2 as its exception)

Zakon o osnovnom vaspitanju i obrazovanju (Republika Srpska; Službeni glasnik Republike Srpske 81/22, 59/26; 59/26
applied by hand in `corpus/`, not an official consolidated text; 59/26 does not touch čl. 17, 20, 48, 49 or 99).
Formalized in MH-147.

čl. 48 st. 1: 'Nastavni proces se realizuje u redovnom, kombinovanim i posebnim odjeljenjima u osnovnim školama i u
odjeljenjima u školama za djecu sa smetnjama u razvoju.'
čl. 48 st. 10: 'U privatnim školama odjeljenje ima minimalno 15 učenika.'
čl. 48 st. 11: 'U slučajevima iz st. 3, 4, 5, 6, 7. i 8. ovog člana, osnivač privatne škole svojim aktom propisuje broj
učenika.' (st. 3, 4, 8: pupils with developmental disabilities included in a regular or combined class; st. 5–7:
combined classes of two, three, four or five grades.)
čl. 99 st. 1: 'U posebnom odjeljenju i odjeljenju u osnovnim školama za djecu sa smetnjama u razvoju iz člana 95.
tačka 2) ovog zakona, može da bude od šest do deset učenika u zavisnosti od vrste i stepena smetnji koje učenik ima.'
čl. 99 st. 2: 'Izuzetno od stava 1. ovog člana, odjeljenje u koje su uključeni učenici sa višestrukim smetnjama u
razvoju i kombinovano odjeljenje može imati od tri do šest učenika …'
čl. 17 st. 1: 'Škola može biti osnovana kao javna ili kao privatna ustanova.' čl. 17 st. 3, čl. 23 st. 1: a legal or
natural person may found a private school. čl. 20 st. 1: '… može se osnovati osnovna škola za djecu sa smetnjama u
razvoju sa najmanje devet odjeljenja.' (no founder named, no exclusion of private founders).

Modelling choices.
* Situation: one class (odjeljenje) of a primary school, with the facts the two provisions test: the school is
  private; the class is a special class of an ordinary school ('posebno odjeljenje'); the class is in a primary school
  for children with developmental disabilities; it is combined from several grades; it is a regular or combined class
  into which pupils with developmental disabilities are included (st. 3, 4, 8 of čl. 48); it includes pupils with
  multiple developmental disabilities (čl. 99 st. 2).
* Conduct: the number of pupils the class is formed with.
* čl. 48 st. 11 is written as the exception to st. 10 (the cases of st. 3–8: included pupils, combined classes);
  čl. 99 st. 2 ('Izuzetno od stava 1.') as the exception to čl. 99 st. 1. The witness has neither.
* čl. 99 st. 1 'može da bude od šest do deset' is read as the range a class of this kind is formed in (`special`, a
  duty, as the finding's kind says). Read as a mere permission of six to ten (`specialPermission`) it collides too
  (`conflict_permission_reading`): a class of ten is allowed by čl. 99 st. 1 and forbidden by čl. 48 st. 10.
* The reference 'iz člana 95. tačka 2)' in čl. 99 st. 1 points to an article with no points (the pupils with
  developmental disabilities are listed in čl. 94 tač. 2, as čl. 20 st. 1 cites); it names the kind of pupils, not a
  further condition on the class, and is not modelled.
* No priority clause; one act, so no posterior. Specialis does not decide: the conditions cross (a regular class of a
  private school falls under čl. 48 st. 10 only, a class of a public school for children with disabilities under čl.
  99 st. 1 only).
-/

namespace BihLaw.Findings.Bih0299

/-- One class of a primary school. -/
structure Klass where
  /-- The school is a private institution (čl. 17 st. 1, 3; čl. 48 st. 10 'U privatnim školama'). -/
  privateSchool : Bool
  /-- A special class of an ordinary primary school ('posebno odjeljenje', čl. 48 st. 1, čl. 49). -/
  specialClass : Bool
  /-- A class of a primary school for children with developmental disabilities (čl. 20 st. 1; čl. 99 st. 1
  'odjeljenju u osnovnim školama za djecu sa smetnjama u razvoju'). -/
  specialSchool : Bool
  /-- The class is combined from several grades (čl. 48 st. 5–7; čl. 99 st. 2 'kombinovano odjeljenje'). -/
  combined : Bool
  /-- A regular or combined class of an ordinary school into which pupils with developmental disabilities are
  included (čl. 48 st. 3, 4, 8). -/
  includedDisabled : Bool
  /-- The class includes pupils with multiple developmental disabilities (čl. 99 st. 2 'odjeljenje u koje su
  uključeni učenici sa višestrukim smetnjama u razvoju'). -/
  multipleDisabilities : Bool
  deriving Repr

def act : String := "Zakon o osnovnom vaspitanju i obrazovanju"

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act,
    gazette := "Službeni glasnik Republike Srpske 81/22, 59/26", article }

/-- čl. 48 st. 11: "U slučajevima iz st. 3, 4, 5, 6, 7. i 8. ovog člana, osnivač privatne škole svojim aktom
propisuje broj učenika." The cases: pupils with disabilities included in a regular or combined class (st. 3, 4, 8)
and combined classes (st. 5–7). -/
def founderSetsNumber : Exception Klass :=
  { source := src "čl. 48 st. 11", holds := fun k => k.combined = true ∨ k.includedDisabled = true }

/-- čl. 48 st. 10: "U privatnim školama odjeljenje ima minimalno 15 učenika."

Conditions encoded: a class of a private school. Exception: the cases of st. 3–8 (st. 11). Compliant: at least 15
pupils. -/
def privateMinimum : Norm Klass Nat :=
  { source := src "čl. 48 st. 10"
    scope := fun k => k.privateSchool = true
    exceptions := [founderSetsNumber]
    deontic := .duty fun _ n => 15 ≤ n }

/-- čl. 99 st. 2: "Izuzetno od stava 1. ovog člana, odjeljenje u koje su uključeni učenici sa višestrukim smetnjama
u razvoju i kombinovano odjeljenje može imati od tri do šest učenika …" -/
def multipleOrCombined : Exception Klass :=
  { source := src "čl. 99 st. 2", holds := fun k => k.multipleDisabilities = true ∨ k.combined = true }

/-- čl. 99 st. 1: "U posebnom odjeljenju i odjeljenju u osnovnim školama za djecu sa smetnjama u razvoju … može da
bude od šest do deset učenika …"

Conditions encoded: a special class, or a class of a school for children with developmental disabilities. Exception:
st. 2. Compliant: six to ten pupils (the range read as binding). -/
def special : Norm Klass Nat :=
  { source := src "čl. 99 st. 1"
    scope := fun k => k.specialClass = true ∨ k.specialSchool = true
    exceptions := [multipleOrCombined]
    deontic := .duty fun _ n => 6 ≤ n ∧ n ≤ 10 }

/-- čl. 99 st. 1 read as a permission only: such a class may have six to ten pupils. -/
def specialPermission : Norm Klass Nat :=
  { special with deontic := .permission fun _ n => 6 ≤ n ∧ n ≤ 10 }

/-- Witness: a legal person founds, with the Government's consent (čl. 17 st. 3, čl. 23 st. 2), a private primary
school for children with hearing impairment (čl. 20 st. 1); a first-grade class, one grade only, no pupil with
multiple disabilities. -/
def witness : Klass :=
  { privateSchool := true, specialClass := false, specialSchool := true, combined := false,
    includedDisabled := false, multipleDisabilities := false }

theorem privateMinimum_applies : privateMinimum.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [privateMinimum, List.mem_cons, List.mem_nil_iff, or_false] at he
  subst he; simp [founderSetsNumber, witness]

theorem special_applies : special.applies witness := by
  refine ⟨Or.inr rfl, ?_⟩
  intro e he
  simp only [special, List.mem_cons, List.mem_nil_iff, or_false] at he
  subst he; simp [multipleOrCombined, witness]

theorem collide : Collide privateMinimum special witness :=
  ⟨privateMinimum_applies, special_applies, fun n ⟨h1, _, h3⟩ => by omega⟩

/-- A regular class of a private ordinary school falls under čl. 48 st. 10 only. -/
def privateRegular : Klass := { witness with specialSchool := false }

/-- A class of a public school for children with developmental disabilities falls under čl. 99 st. 1 only. -/
def publicSpecial : Klass := { witness with privateSchool := false }

theorem not_special_le_private : ¬ MoreSpecific special privateMinimum :=
  not_moreSpecific_of (t := publicSpecial) (Or.inr rfl) (fun h => Bool.noConfusion h)

theorem not_private_le_special : ¬ MoreSpecific privateMinimum special :=
  not_moreSpecific_of (t := privateRegular) rfl
    (fun h => by rcases h with h | h <;> exact Bool.noConfusion h)

/-- The witness in words: a private primary school for children with hearing impairment, founded by a legal person
with the Government's consent, forms its first-grade class. It is a class of a private school, not combined and with
no pupil included under čl. 48 st. 3–8, so čl. 48 st. 10 requires at least 15 pupils and st. 11 does not lift it. It
is a class of a school for children with developmental disabilities, with no pupil with multiple disabilities and not
combined, so čl. 99 st. 1 sets six to ten and st. 2 does not apply. No number of pupils honours both. Both provisions
are of one act; their conditions cross (a regular class of a private ordinary school, a class of a public special
school) and neither has a priority clause, so no rule settles them. -/
theorem conflict : GenuineConflict privateMinimum special :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_private_le_special not_special_le_private
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading of čl. 99 st. 1 as a permission only, the class of ten it allows breaks čl. 48 st. 10. -/
theorem conflict_permission_reading : GenuineConflict privateMinimum specialPermission :=
  ⟨witness, ⟨privateMinimum_applies, special_applies, 10, by decide, by decide⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := privateRegular) rfl
        (fun h => by rcases h with h | h <;> exact Bool.noConfusion h))
      (not_moreSpecific_of (t := publicSpecial) (Or.inr rfl) (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0299
