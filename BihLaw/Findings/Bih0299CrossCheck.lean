import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0299, cross-check (MH-485)

Second formalization, written without reading `BihLaw.Findings.Bih0299` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-osnovnom-vaspitanju-i-obrazovanju/` (81/22 with 59/26 applied by hand; 59/26 does
not touch čl. 17, 20, 48, 49 or 99).

**The law.** Zakon o osnovnom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 81/22, 59/26):

* čl. 1: the act governs "osnivanje i prestanak rada ustanova osnovnog vaspitanja i obrazovanja (u
  daljem tekstu: škola)".
* čl. 17 st. 1: "Škola može biti osnovana kao javna ili kao privatna ustanova."
* čl. 20 st. 1: "… može se osnovati osnovna škola za djecu sa smetnjama u razvoju sa najmanje devet
  odjeljenja." Nothing limits such a school to public ownership.
* čl. 48 st. 1: "Nastavni proces se realizuje u redovnom, kombinovanim i posebnim odjeljenjima u
  osnovnim školama i u odjeljenjima u školama za djecu sa smetnjama u razvoju."
* čl. 48 st. 10: "U privatnim školama odjeljenje ima minimalno 15 učenika."
* čl. 48 st. 11: "U slučajevima iz st. 3, 4, 5, 6, 7. i 8. ovog člana, osnivač privatne škole svojim
  aktom propisuje broj učenika." St. 3 and 4: pupils with disabilities included in a regular or
  combined class, and pupils on individual programmes in a regular class; st. 5 to 7: combined
  classes of two, three, four or five grades; st. 8: combined classes with pupils on individual
  programmes.
* čl. 99 st. 1: "U posebnom odjeljenju i odjeljenju u osnovnim školama za djecu sa smetnjama u razvoju
  iz člana 95. tačka 2) ovog zakona, može da bude od šest do deset učenika u zavisnosti od vrste i
  stepena smetnji koje učenik ima."
* čl. 99 st. 2: "Izuzetno od stava 1. ovog člana, odjeljenje u koje su uključeni učenici sa
  višestrukim smetnjama u razvoju i kombinovano odjeljenje može imati od tri do šest učenika …"

**The collision.** A private primary school for children with developmental disabilities (čl. 17
st. 1 with čl. 20 st. 1), one of its classes, single-grade, no pupil with multiple disabilities. Čl. 48
st. 10 requires at least 15 pupils in every class of a private school; čl. 99 st. 1 gives a class in a
school for children with disabilities six to ten. No number of pupils meets both. The class is none of
the cases of čl. 48 st. 3 to 8 (it is not combined, and st. 3 and 4 speak of regular classes of an
ordinary school), so st. 11 does not take it out of st. 10. Same act, conditions that cross (a public
school for children with disabilities falls under čl. 99 only, an ordinary private school under čl. 48
st. 10 only), no priority clause: genuine (`conflict`). With pupils with multiple disabilities the
class falls under čl. 99 st. 2 (three to six) instead, and collides with st. 10 the same way
(`conflict_st2`).

**Readings.**

* "U privatnim školama" covers a private school for children with disabilities: čl. 1 calls every
  institution of primary education "škola", and čl. 2 st. 2 has primary education acquired "u školama i
  školama za djecu sa smetnjama u razvoju" alike. Read as ordinary private schools only, st. 10 would
  not reach the witness; nothing in čl. 48 says so.
* A class in a school for children with disabilities is not a "redovno odjeljenje" of st. 3 and 4: čl. 48
  st. 1 names classes in such schools apart from regular, combined and special classes of ordinary
  schools. The exception of st. 11 is still modelled broadly (any combined class, of any school; any
  class of an ordinary school with pupils with disabilities or on individual programmes), and the
  witness falls under none of it.
* čl. 99 st. 1 "može da bude od šest do deset" is read as the lawful band (a duty: at least six, at most
  ten), as the claim's kind says. Read as a bare permission of six to ten pupils it still collides with
  st. 10 (it allows six where st. 10 forbids fewer than 15): `conflict_permissionReading`.
* "iz člana 95. tačka 2)": čl. 95 has no points; the pupils meant are those of čl. 94 tač. 2 (pupils with
  developmental disabilities), as in čl. 20 st. 1. The words only describe the pupils and change no
  condition.
* The band of čl. 99 depends on "vrste i stepena smetnji" only within six to ten; every value of it is
  below 15.
-/

namespace BihLaw.Findings.Bih0299CrossCheck

open BihLaw

/-- A class of a primary school. -/
structure Situation where
  /-- the school is a private institution (čl. 17 st. 1) -/
  privateSchool : Bool
  /-- the school is a primary school for children with developmental disabilities (čl. 20 st. 1) -/
  specialSchool : Bool
  /-- the class is a special class (posebno odjeljenje, čl. 3 tač. 18) of an ordinary school -/
  specialClass : Bool
  /-- the class is combined of two or more grades (čl. 3 tač. 17) -/
  combined : Bool
  /-- pupils with developmental disabilities included in the class (čl. 48 st. 3) -/
  includedDisabled : Nat
  /-- pupils following individual educational programmes (čl. 48 st. 4, 8) -/
  iepPupils : Nat
  /-- pupils with multiple developmental disabilities are included (čl. 99 st. 2) -/
  multipleDisabilities : Bool
  deriving Repr, DecidableEq

/-- How many pupils the class has. -/
structure Conduct where
  pupils : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o osnovnom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 81/22, 59/26", article }

/-- čl. 48 st. 11: "U slučajevima iz st. 3, 4, 5, 6, 7. i 8. ovog člana, osnivač privatne škole svojim
aktom propisuje broj učenika." Taken broadly: any combined class (st. 5 to 8), and any class of an
ordinary school (not a school for children with disabilities, not a special class) with included pupils
with disabilities or pupils on individual programmes (st. 3, 4). -/
def founderSetsNumber : Exception Situation :=
  { source := src "čl. 48 st. 11",
    holds := fun s => s.combined = true ∨
      (s.specialSchool = false ∧ s.specialClass = false ∧ (0 < s.includedDisabled ∨ 0 < s.iepPupils)) }

/-- čl. 48 st. 10: "U privatnim školama odjeljenje ima minimalno 15 učenika." Condition: a class of a
private school. Duty: at least 15 pupils. Exception: st. 11. -/
def privateMinimum : Norm Situation Conduct :=
  { source := src "čl. 48 st. 10",
    scope := fun s => s.privateSchool = true,
    exceptions := [founderSetsNumber],
    deontic := .duty fun _ c => 15 ≤ c.pupils }

/-- čl. 99 st. 2 as an exception to st. 1 ("Izuzetno od stava 1. ovog člana"): a class with pupils
with multiple disabilities, or a combined class. -/
def st2Cases : Exception Situation :=
  { source := src "čl. 99 st. 2",
    holds := fun s => s.multipleDisabilities = true ∨ s.combined = true }

/-- čl. 99 st. 1: "U posebnom odjeljenju i odjeljenju u osnovnim školama za djecu sa smetnjama u
razvoju … može da bude od šest do deset učenika". Condition: a special class, or a class of a school
for children with disabilities. Duty (the band): six to ten pupils. Exception: st. 2. -/
def specialBand : Norm Situation Conduct :=
  { source := src "čl. 99 st. 1",
    scope := fun s => s.specialClass = true ∨ s.specialSchool = true,
    exceptions := [st2Cases],
    deontic := .duty fun _ c => 6 ≤ c.pupils ∧ c.pupils ≤ 10 }

/-- čl. 99 st. 2: "… odjeljenje u koje su uključeni učenici sa višestrukim smetnjama u razvoju i
kombinovano odjeljenje može imati od tri do šest učenika". Condition: within st. 1's classes, one with
pupils with multiple disabilities or a combined one. Duty (the band): three to six pupils. -/
def smallBand : Norm Situation Conduct :=
  { source := src "čl. 99 st. 2",
    scope := fun s => (s.specialClass = true ∨ s.specialSchool = true) ∧
      (s.multipleDisabilities = true ∨ s.combined = true),
    deontic := .duty fun _ c => 3 ≤ c.pupils ∧ c.pupils ≤ 6 }

/-- čl. 99 st. 1 read as a bare permission of six to ten pupils. -/
def specialPermission : Norm Situation Conduct :=
  { specialBand with deontic := .permission fun _ c => 6 ≤ c.pupils ∧ c.pupils ≤ 10 }

/-- The witness: a single-grade class of a private school for children with disabilities, no pupil
with multiple disabilities. -/
def witness : Situation :=
  { privateSchool := true, specialSchool := true, specialClass := false, combined := false,
    includedDisabled := 0, iepPupils := 0, multipleDisabilities := false }

/-- The same class with pupils with multiple disabilities. -/
def witnessMultiple : Situation := { witness with multipleDisabilities := true }

/-- A public school for children with disabilities: under čl. 99, not under čl. 48 st. 10. -/
def publicSpecial : Situation := { witness with privateSchool := false }

/-- An ordinary private school, a regular class: under čl. 48 st. 10, not under čl. 99. -/
def privateOrdinary : Situation := { witness with specialSchool := false }

theorem privateMinimum_applies : privateMinimum.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [privateMinimum] at he
  subst he
  simp [founderSetsNumber, witness]

theorem specialBand_applies : specialBand.applies witness := by
  refine ⟨Or.inr rfl, ?_⟩
  intro e he
  simp [specialBand] at he
  subst he
  simp [st2Cases, witness]

theorem collide : Collide privateMinimum specialBand witness := by
  refine ⟨privateMinimum_applies, specialBand_applies, ?_⟩
  intro c h
  have h1 : 15 ≤ c.pupils := h.1
  have h2 : c.pupils ≤ 10 := h.2.2
  omega

theorem unsettled : ¬ Settled privateMinimum specialBand ∧ ¬ Settled specialBand privateMinimum :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := privateOrdinary) rfl (by simp [specialBand, privateOrdinary, witness]))
    (not_moreSpecific_of (t := publicSpecial) (Or.inr rfl) (by simp [privateMinimum, publicSpecial, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A single-grade class of a private primary school for children with developmental disabilities,
no pupil with multiple disabilities: čl. 48 st. 10 requires at least 15 pupils (the class is no case of
st. 3 to 8, so st. 11 does not apply), čl. 99 st. 1 at most ten. -/
theorem conflict : GenuineConflict privateMinimum specialBand :=
  ⟨witness, collide, unsettled⟩

theorem collide_st2 : Collide privateMinimum smallBand witnessMultiple := by
  refine ⟨⟨rfl, ?_⟩, ⟨⟨Or.inr rfl, Or.inl rfl⟩, fun e he => by cases he⟩, ?_⟩
  · intro e he
    simp [privateMinimum] at he
    subst he
    simp [founderSetsNumber, witnessMultiple, witness]
  · intro c h
    have h1 : 15 ≤ c.pupils := h.1
    have h2 : c.pupils ≤ 6 := h.2.2
    omega

/-- The same class with pupils with multiple disabilities: čl. 48 st. 10 at least 15, čl. 99 st. 2 at
most six. The conditions cross as before (a public school's class with such pupils is under st. 2
only). -/
theorem conflict_st2 : GenuineConflict privateMinimum smallBand :=
  ⟨witnessMultiple, collide_st2,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := privateOrdinary) rfl (by simp [smallBand, privateOrdinary, witness]))
      (not_moreSpecific_of (t := { publicSpecial with multipleDisabilities := true })
        ⟨Or.inr rfl, Or.inl rfl⟩ (by simp [privateMinimum, publicSpecial, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 99 st. 1 read as a permission: it allows a class of six, čl. 48 st. 10 forbids it. -/
theorem conflict_permissionReading : GenuineConflict specialPermission privateMinimum := by
  refine ⟨witness, ⟨specialBand_applies, privateMinimum_applies, ⟨6⟩, ⟨by decide, by decide⟩, ?_⟩, ?_⟩
  · show ¬ (15 ≤ 6)
    decide
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := publicSpecial) (Or.inr rfl)
        (by simp [privateMinimum, publicSpecial, witness]))
      (not_moreSpecific_of (t := privateOrdinary) rfl
        (by simp [specialPermission, specialBand, privateOrdinary, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0299CrossCheck
