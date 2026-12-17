import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0352: Foreign and stateless pupils in Brčko primary schools: compulsory education is free and free primary education is provided to all children (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 5) vs foreign nationals and stateless persons pay the costs of education unless a treaty provides otherwise (Brčko Zakon o obrazovanju u osnovnim i srednjim školama čl. 61)

Formalized in MH-547.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 1:
'Osnovno obrazovanje obavezno je za svu djecu.' st. 5: 'Obavezno obrazovanje je besplatno. Besplatno osnovno
obrazovanje osigurava se svoj djeci.' st. 6: 'Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine
života.' čl. 4 st. 1: equal access 'bez diskriminacije na bilo kojoj osnovi'. čl. 1 st. 16: the competent education
authorities of Brčko District and the schools 'obavezni su primjenjivati i poštivati principe i norme utvrđene ovim
zakonom'; čl. 59 st. 3: District laws are to be harmonised with it.

Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta
BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka); 27/26 changed only čl. 55, 56 and 148b), čl. 61 (title
'Troškovi obrazovanja stranih državljana i lica bez državljanstva'): 'Strani državljanin i lice bez državljanstva
plaćaju troškove obrazovanja, ukoliko međunarodnim ugovorima, sporazumima ili drugim aktima nije drugačije utvrđeno.'
čl. 16: foreign nationals and stateless persons 'imaju pravo da stiču osnovno i srednje obrazovanje u Distriktu u
skladu s odredbama ovog zakona, međunarodnim konvencijama, međudržavnim ugovorima i sporazumima koje je zaključila BiH,
te ugovorima i sporazumima koje je zaključila Skupština Distrikta'. čl. 8 st. 3: 'Osnovno obrazovanje je besplatno i
obezbjeđuje se svoj djeci.' čl. 10 st. 2: secondary education in District schools 'je besplatno u smislu plaćanja
bilo kakvih naknada ili taksi za pohađanje škole'; st. 4: 'Srednje obrazovanje nije obavezno.'

Modelling choices.
* Situation: a pupil enrolled in a school in Brčko District: whether in a primary school, age, whether a foreign
  national or stateless person, and whether a treaty, agreement or other act provides otherwise for the pupil.
* Conduct: whether the pupil (the parents) is charged the costs of the pupil's education (`Bool`).
* The framework norm: st. 5 as a duty not to charge a child (st. 6) in primary education for it.
* **The reading of the reach of čl. 61 decides it** (`Reading`). Čl. 61 sits in GLAVA II 'UPIS UČENIKA U SREDNJU
  ŠKOLU' of DIO ČETVRTI, between the enrolment of pupils from the entities and abroad in secondary school (čl. 60) and
  part-time secondary study (čl. 62). Read with that placement and with čl. 8 st. 3 of the same act (primary education
  free 'svoj djeci'), čl. 61 governs pupils of secondary schools only (`.secondaryOnly`), where the framework law
  makes nothing free (secondary education is not compulsory, Brčko čl. 10 st. 4), and there is no collision
  (`no_collision_secondaryOnly`). Its words and its title are general ('Strani državljanin i lice bez državljanstva
  plaćaju troškove obrazovanja'), and MH-146 read it so, as the special rule against čl. 8 st. 3 (`.general`); this
  module proves the conflict on that reading. A chapter's title is a systematic argument, not a condition the article
  states; the text does not settle which reading is right.
* The proviso 'ukoliko međunarodnim ugovorima, sporazumima ili drugim aktima nije drugačije utvrđeno' is an
  `Exception` of the Brčko norm (`otherwiseProvided`). Reading: 'drugi akti' are acts of the same kind as the treaties
  and agreements it lists (čl. 16 names conventions, interstate treaties and agreements concluded by BiH or the
  Assembly of the District), not the framework law; on the reading that a state law is such an act, čl. 61 would
  yield to the framework law for primary education and the collision would be settled (no `yields` is set here).
* 'troškovi obrazovanja' are read in their general sense, including charges for attending school; only that reading
  makes them collide with 'besplatno'.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3; the Statut of Brčko District čl. 1 st. 4 has District laws
  comply with state laws, which makes the framework prevail by rank (*lex superior*) but does not settle the collision.
  No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0352

/-- A pupil enrolled in a school in Brčko District. -/
structure Pupil where
  /-- Enrolled in a primary school (compulsory, free primary education). -/
  primaryPupil : Bool
  age : Nat
  /-- A foreign national or a stateless person. -/
  foreignOrStateless : Bool
  /-- An international treaty, agreement or other act provides otherwise for the pupil's costs (Brčko čl. 61). -/
  otherwiseProvided : Bool
  deriving Repr

/-- The two readings of the reach of Brčko čl. 61. -/
inductive Reading where
  /-- Every foreign or stateless pupil, primary or secondary (its words and title). -/
  | general
  /-- Only pupils of secondary schools (its place in GLAVA II 'UPIS UČENIKA U SREDNJU ŠKOLU', with čl. 8 st. 3). -/
  | secondaryOnly
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
    article := article }

/-- Framework čl. 16 st. 5: 'Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj
djeci.', with st. 6 ('Dijete … je svaka osoba do navršene osamnaeste godine života').

Conditions encoded: a pupil in primary education under 18. Compliant: the pupil is not charged the costs of the
education. -/
def frameworkFree : Norm Pupil Bool :=
  ({ source := frameworkSource "čl. 16 st. 5"
     applies := fun p => p.primaryPupil = true ∧ p.age < 18
     compliant := fun _ charged => charged = false } : Duty Pupil Bool).toNorm

/-- Brčko čl. 61, the proviso: 'ukoliko međunarodnim ugovorima, sporazumima ili drugim aktima nije drugačije
utvrđeno'. -/
def otherwiseProvided : Exception Pupil :=
  { source := brckoSource "čl. 61"
    holds := fun p => p.otherwiseProvided = true }

/-- Brčko čl. 61: 'Strani državljanin i lice bez državljanstva plaćaju troškove obrazovanja, ukoliko međunarodnim
ugovorima, sporazumima ili drugim aktima nije drugačije utvrđeno.'

Conditions encoded: a foreign or stateless pupil; on `.secondaryOnly` also a pupil of a secondary school. Exception:
the proviso. Allowed: charging the pupil the costs of education (the duty to pay, read as the school's permission to
charge, the weaker reading). -/
def brckoCharge (r : Reading) : Norm Pupil Bool :=
  { source := brckoSource "čl. 61"
    scope := fun p => p.foreignOrStateless = true ∧ (r = .secondaryOnly → p.primaryPupil = false)
    exceptions := [otherwiseProvided]
    deontic := .permission fun _ charged => charged = true }

/-- Witness: a stateless child of eight lives in Brčko and is enrolled in the primary school of the area; no treaty,
agreement or other act covers the child's costs. -/
def witness : Pupil :=
  { primaryPupil := true, age := 8, foreignOrStateless := true, otherwiseProvided := false }

theorem brcko_applies : (brckoCharge .general).applies witness := by
  refine ⟨⟨rfl, fun h => Reading.noConfusion h⟩, ?_⟩
  intro e he
  simp only [brckoCharge, List.mem_singleton] at he
  subst he
  simp [otherwiseProvided, witness]

/-- On the general reading of čl. 61 both norms govern the witness: the child is under 18 and in primary education,
which the framework law makes free for every child, and is a stateless pupil whom no treaty covers, so čl. 61 lets the
school charge the costs of education. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkFree (brckoCharge .general) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, brcko_applies, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the reading that čl. 61 governs secondary-school pupils only, the two norms never govern the same pupil. -/
theorem no_collision_secondaryOnly (p : Pupil) : ¬ Collide frameworkFree (brckoCharge .secondaryOnly) p := by
  intro ⟨⟨⟨hprim, _⟩, _⟩, ⟨⟨_, hsec⟩, _⟩, _⟩
  have h := hsec rfl
  rw [hprim] at h
  exact Bool.noConfusion h

/-- Control: where a treaty provides otherwise, the Brčko norm is defeated. -/
theorem no_collision_treaty :
    ¬ Collide frameworkFree (brckoCharge .general) { witness with otherwiseProvided := true } :=
  not_collide_of_defeated_right ⟨otherwiseProvided, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih0352
