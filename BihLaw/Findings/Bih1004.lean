import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1004: the Islamski pedagoški fakultet in Zenica keeps its legal personality (ZDK Zakon o Javnoj ustanovi Univerzitet u Zenici čl. 11a st. 3) vs units of an institution have none (Okvirni zakon o visokom obrazovanju čl. 20 st. 1–2): the framework law's exemption of theological faculties

Rejected in MH-903.

* University law (Službene novine Zeničko-dobojskog kantona 1/18 – prečišćeni tekst, 10/18, 13/21, 12/26) čl. 11a st. 3: 'Islamski
  pedagoški fakultet zadržava svojstvo pravnog lica, kao i posebnog budžetskog korisnika i pravnog djelovanja prema trećim licima u skladu
  sa zakonom.'
* Framework law (Službeni glasnik BiH 59/07, 59/09) čl. 20 st. 2: '… godinu dana nakon stupanja na snagu ovog zakona, takve jedinice neće
  imati pravni subjektivitet nezavisno od ustanove.'
* Framework law čl. 65: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije. Ove institucije mogu
  biti u sastavu univerziteta što se regulira posebnim ugovorom.' (The canton's higher education law repeats it in čl. 154.)

**What decides the pair.** The University law puts this faculty in the position čl. 65 describes: a member with special status is one
'čiji osnivač nije Skupština Kantona' (čl. 11 st. 4), whose place 'u sastavu Univerziteta' is set by a contract between the founders
(st. 5; čl. 11a st. 1 and 4). It is not in the list of the University's units (čl. 6 st. 1), and čl. 11a st. 2 equates it with them only in
academic rights and duties. The faculty's own site names the Islamic Community as founder (a decision of its Sabor of 28 August 1993) and
Islamic religious education as a department. So it is read as a theological faculty in the sense of čl. 65 (`Reading.founderAndContract`).

**What stays open.** No text in `corpus/` calls the faculty theological, and it also teaches social pedagogy, preschool and inclusive
education. If čl. 65 covered only faculties that teach nothing but theology (`Reading.theologyOnly`), it would not cover this one, and the
permission would collide with čl. 20 st. 2 (`genuine_if_theology_only`), provided also that a member with its own founder is a 'jedinica'
of čl. 20 st. 1. The narrower reading would leave the second sentence of čl. 65 without use for faculties of this kind.
-/

namespace BihLaw.Findings.Bih1004

/-- A faculty within a university, after the framework law's transitional year. -/
structure Faculty where
  /-- the Islamski pedagoški fakultet in Zenica -/
  ipfZenica : Bool
  /-- founded by a religious community -/
  religiousFounder : Bool
  /-- in the university under a special contract -/
  specialContract : Bool
  /-- all its studies are in theology -/
  onlyTheology : Bool

/-- What 'teološki fakultet' in čl. 65 covers. -/
inductive Reading where
  /-- a religious community's faculty, in the university by special contract (the second sentence of čl. 65) -/
  | founderAndContract
  /-- only a faculty all of whose studies are theology -/
  | theologyOnly

def Reading.Theological : Reading → Faculty → Prop
  | .founderAndContract, f => f.religiousFounder = true ∧ f.specialContract = true
  | .theologyOnly, f => f.onlyTheology = true

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article := article }

/-- Čl. 65, first sentence. -/
def theologicalExempt (r : Reading) : Exception Faculty :=
  { source := frameworkSource "čl. 65", holds := r.Theological }

/-- Framework law čl. 20 st. 1–2. Condition: a faculty within a university (the situation type). Conduct: whether the faculty acts as a
legal person of its own. -/
def framework (r : Reading) : Norm Faculty Bool :=
  { source := frameworkSource "čl. 20 st. 2"
    scope := fun _ => True
    exceptions := [theologicalExempt r]
    deontic := .duty fun _ ownPerson => ownPerson = false }

/-- University law čl. 11a st. 3. Condition: this faculty, which has a founder other than the canton and is in the University by contract
(čl. 11 st. 4–5, čl. 11a st. 1); the founder is the Islamic Community. -/
def universityLaw : Norm Faculty Bool :=
  { source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o Javnoj ustanovi Univerzitet u Zenici",
                gazette := "Službene novine Zeničko-dobojskog kantona 1/18 – prečišćeni tekst, 10/18, 13/21, 12/26",
                article := "čl. 11a st. 3" }
    enacted := 20210826
    scope := fun f => f.ipfZenica = true ∧ f.religiousFounder = true ∧ f.specialContract = true
    deontic := .permission fun _ _ => True }

/-- The rejection: the framework law does not govern the faculty. -/
theorem not_genuine : ¬ GenuineConflict universityLaw (framework .founderAndContract) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inr ⟨theologicalExempt .founderAndContract, List.mem_singleton.mpr rfl, h.1.1.1.2⟩) h

/-- On the narrower reading of čl. 65 the two would be in genuine conflict (different legal orders, no clause deferring): the rejection
rests on the reading. -/
theorem genuine_if_theology_only : GenuineConflict universityLaw (framework .theologyOnly) := by
  refine ⟨⟨true, true, true, false⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨trivial, ?_⟩,
    ⟨true, trivial, fun h => Bool.noConfusion h⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he
  rw [List.mem_singleton.mp he]
  exact fun h => Bool.noConfusion h

end BihLaw.Findings.Bih1004
