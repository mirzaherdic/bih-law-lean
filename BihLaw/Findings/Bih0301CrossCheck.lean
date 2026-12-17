import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0301, cross-check (MH-485)

Second formalization, written without reading `BihLaw.Findings.Bih0301` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23, 59/26).

**The law.** Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20,
92/20, 55/23, 59/26):

* čl. 55 st. 6: "Odjeljenje, odnosno vaspitna grupa učenika sa smetnjama u razvoju može imati od šest do
  deset učenika ako su učenici sa istim smetnjama u školama za učenike sa smetnjama u razvoju."
* čl. 55 st. 7: "Odjeljenje, odnosno vaspitna grupa u koju su uključeni učenici sa različitim
  psihofizičkim smetnjama ima najmanje četiri, a najviše osam učenika."
* čl. 55 st. 8: "Ministar može, u izuzetnim okolnostima, dati saglasnost za formiranje odjeljenja sa
  manjim ili većim brojem učenika od propisanog u st. 2. i 3. ovog člana." It reaches st. 2 and 3 only,
  not st. 7.
* čl. 88 st. 3 tač. 2: pupils with developmental disabilities, among them "7. učenici sa višestrukim
  smetnjama".
* čl. 93 st. 1: "U odjeljenju u srednjim školama za djecu sa smetnjama u razvoju iz člana 88. stav 3.
  tačka 2) ovog zakona, može da bude od šest do deset učenika."
* čl. 93 st. 2: "Izuzetno od stava 1. ovog člana, odjeljenje u koje su uključeni učenici sa višestrukim
  smetnjama u razvoju i odjeljenje kombinovano od više razreda može imati od tri do šest učenika."
* čl. 94 st. 1: "… može se osnovati srednja škola za djecu sa smetnjama u razvoju."

**The collision.** A class of a secondary school for children with developmental disabilities with
three pupils: one with multiple disabilities, one with a visual and one with a hearing impairment.
Čl. 93 st. 2 allows such a class to have three pupils (it includes pupils with multiple disabilities);
čl. 55 st. 7 requires at least four in a class that includes pupils with different psychophysical
disabilities. The permission allows what the duty forbids. Same act, conditions that cross (a combined
class of pupils with the same disability is under čl. 93 st. 2 only; a class with different
disabilities and no pupil with multiple disabilities, under čl. 55 st. 7 only), no priority clause:
genuine (`conflict`).

**Readings.**

* čl. 93 st. 2 is an exception to st. 1, so it speaks of classes of st. 1, those of secondary schools
  for children with disabilities; that restriction is kept in its scope.
* čl. 55 st. 7 names no kind of school. Read as written it covers every class including pupils with
  different disabilities (`mixedBand`). Read together with st. 6 (which names schools for pupils with
  disabilities) as speaking only of such schools (`mixedBandSpecial`), it still collides with čl. 93
  st. 2 on the same witness and the conditions still cross (`conflict_specialReading`).
* "višestruke smetnje" (a pupil with several disabilities) and "različite psihofizičke smetnje" (pupils
  with disabilities that differ) are kept as two facts; the witness has both, so the collision does not
  depend on whether one implies the other.
* čl. 93 st. 1 against čl. 55 st. 7 (nine pupils with different disabilities, none with multiple ones)
  collides too, and is genuine on the literal reading of st. 7 (`conflict_st1`). On the reading that
  st. 7 speaks only of schools for pupils with disabilities, st. 7 is strictly narrower than čl. 93 st. 1
  and prevails as *lex specialis* (`st1_settled_specialReading`); that pair is not the claim and is left
  to the comparison.
-/

namespace BihLaw.Findings.Bih0301CrossCheck

open BihLaw

/-- A class of a secondary school. -/
structure Situation where
  /-- the school is a secondary school for children with developmental disabilities (čl. 94 st. 1) -/
  specialSchool : Bool
  /-- pupils with multiple developmental disabilities are included (čl. 93 st. 2, čl. 88 st. 3 tač. 2) -/
  multipleDisabilities : Bool
  /-- the class is combined of several grades (čl. 93 st. 2) -/
  combined : Bool
  /-- pupils with different psychophysical disabilities are included (čl. 55 st. 7) -/
  differentDisabilities : Bool
  deriving Repr, DecidableEq

/-- How many pupils the class has. -/
structure Conduct where
  pupils : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

/-- čl. 93 st. 2: "Izuzetno od stava 1. ovog člana, odjeljenje u koje su uključeni učenici sa
višestrukim smetnjama u razvoju i odjeljenje kombinovano od više razreda može imati od tri do šest
učenika." Condition: a class of a school for children with disabilities (st. 1) with pupils with
multiple disabilities, or combined. Permission: three to six pupils. -/
def smallPermission : Norm Situation Conduct :=
  { source := src "čl. 93 st. 2",
    scope := fun s => s.specialSchool = true ∧ (s.multipleDisabilities = true ∨ s.combined = true),
    deontic := .permission fun _ c => 3 ≤ c.pupils ∧ c.pupils ≤ 6 }

/-- čl. 55 st. 7: "Odjeljenje, odnosno vaspitna grupa u koju su uključeni učenici sa različitim
psihofizičkim smetnjama ima najmanje četiri, a najviše osam učenika." Condition: pupils with different
disabilities are included. Duty: four to eight pupils. (St. 8 reaches st. 2 and 3 only.) -/
def mixedBand : Norm Situation Conduct :=
  { source := src "čl. 55 st. 7",
    scope := fun s => s.differentDisabilities = true,
    deontic := .duty fun _ c => 4 ≤ c.pupils ∧ c.pupils ≤ 8 }

/-- čl. 55 st. 7 read as speaking of schools for pupils with disabilities only (with st. 6). -/
def mixedBandSpecial : Norm Situation Conduct :=
  { mixedBand with scope := fun s => s.specialSchool = true ∧ s.differentDisabilities = true }

/-- čl. 93 st. 1: "U odjeljenju u srednjim školama za djecu sa smetnjama u razvoju … može da bude od
šest do deset učenika." Condition: a class of such a school. Permission: six to ten pupils. Exception:
st. 2 ("Izuzetno od stava 1."). -/
def bandPermission : Norm Situation Conduct :=
  { source := src "čl. 93 st. 1",
    scope := fun s => s.specialSchool = true,
    exceptions := [{ source := src "čl. 93 st. 2",
                     holds := fun s => s.multipleDisabilities = true ∨ s.combined = true }],
    deontic := .permission fun _ c => 6 ≤ c.pupils ∧ c.pupils ≤ 10 }

/-- The witness: a single-grade class of a school for children with disabilities, with a pupil with
multiple disabilities and pupils with different disabilities. -/
def witness : Situation :=
  { specialSchool := true, multipleDisabilities := true, combined := false,
    differentDisabilities := true }

/-- A combined class of pupils with the same disability in such a school: under čl. 93 st. 2 only. -/
def combinedSame : Situation :=
  { specialSchool := true, multipleDisabilities := false, combined := true,
    differentDisabilities := false }

/-- A single-grade class of such a school with different disabilities, none multiple: under čl. 55
st. 7 (and čl. 93 st. 1), not under čl. 93 st. 2. -/
def mixedOnly : Situation :=
  { specialSchool := true, multipleDisabilities := false, combined := false,
    differentDisabilities := true }

theorem collide : Collide smallPermission mixedBand witness := by
  refine ⟨⟨⟨rfl, Or.inl rfl⟩, fun e he => by cases he⟩, ⟨rfl, fun e he => by cases he⟩,
    ⟨3⟩, ⟨by decide, by decide⟩, ?_⟩
  show ¬ (4 ≤ 3 ∧ 3 ≤ 8)
  decide

theorem unsettled : ¬ Settled smallPermission mixedBand ∧ ¬ Settled mixedBand smallPermission :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := combinedSame) ⟨rfl, Or.inr rfl⟩ (by simp [mixedBand, combinedSame]))
    (not_moreSpecific_of (t := mixedOnly) rfl (by simp [smallPermission, mixedOnly]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A single-grade class of three pupils in a secondary school for children with disabilities, one with
multiple disabilities and two with different ones: čl. 93 st. 2 allows three pupils, čl. 55 st. 7
requires at least four. -/
theorem conflict : GenuineConflict smallPermission mixedBand :=
  ⟨witness, collide, unsettled⟩

/-- The same collision on the reading that čl. 55 st. 7 speaks only of schools for pupils with
disabilities. -/
theorem conflict_specialReading : GenuineConflict smallPermission mixedBandSpecial := by
  refine ⟨witness, ⟨⟨⟨rfl, Or.inl rfl⟩, fun e he => by cases he⟩, ⟨⟨rfl, rfl⟩, fun e he => by cases he⟩,
    ⟨3⟩, ⟨by decide, by decide⟩, ?_⟩, ?_⟩
  · show ¬ (4 ≤ 3 ∧ 3 ≤ 8)
    decide
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := combinedSame) ⟨rfl, Or.inr rfl⟩
        (by simp [mixedBandSpecial, mixedBand, combinedSame]))
      (not_moreSpecific_of (t := mixedOnly) ⟨rfl, rfl⟩ (by simp [smallPermission, mixedOnly]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 93 st. 1 against čl. 55 st. 7 on the literal reading: a class of nine pupils with different
disabilities, none with multiple ones, in a school for children with disabilities. St. 1 allows nine,
st. 7 forbids more than eight. An ordinary school's class with different disabilities is under st. 7
only, a same-disability class of such a school under st. 1 only. -/
theorem conflict_st1 : GenuineConflict bandPermission mixedBand := by
  refine ⟨mixedOnly, ⟨⟨rfl, ?_⟩, ⟨rfl, fun e he => by cases he⟩, ⟨9⟩, ⟨by decide, by decide⟩, ?_⟩, ?_⟩
  · intro e he
    simp [bandPermission] at he
    subst he
    simp [mixedOnly]
  · show ¬ (4 ≤ 9 ∧ 9 ≤ 8)
    decide
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { mixedOnly with differentDisabilities := false }) rfl
        (by simp [mixedBand, mixedOnly]))
      (not_moreSpecific_of (t := { mixedOnly with specialSchool := false }) rfl
        (by simp [bandPermission, mixedOnly]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On the reading that čl. 55 st. 7 speaks only of schools for pupils with disabilities, it is
strictly narrower than čl. 93 st. 1 and settled over it by *lex specialis*. -/
theorem st1_settled_specialReading : Settled mixedBandSpecial bandPermission :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨{ mixedOnly with differentDisabilities := false }, rfl,
      by simp [mixedBandSpecial, mixedBand, mixedOnly]⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0301CrossCheck
