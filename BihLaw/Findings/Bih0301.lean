import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0301: class size in a secondary school for children with developmental disabilities: a class there may have six to ten pupils (RS Zakon o srednjem obrazovanju i vaspitanju čl. 93 st. 1, st. 2 as its exception) vs a class that includes pupils with different psychophysical disabilities has at least four and at most eight (čl. 55 st. 7)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text; čl. 55, 88, 93 and 94 read
as in 41/18, no amending act changed them). Formalized in MH-147.

čl. 55 st. 6: 'Odjeljenje, odnosno vaspitna grupa učenika sa smetnjama u razvoju može imati od šest do deset učenika
ako su učenici sa istim smetnjama u školama za učenike sa smetnjama u razvoju.'
čl. 55 st. 7: 'Odjeljenje, odnosno vaspitna grupa u koju su uključeni učenici sa različitim psihofizičkim smetnjama
ima najmanje četiri, a najviše osam učenika.'
čl. 55 st. 8: 'Ministar može, u izuzetnim okolnostima, dati saglasnost za formiranje odjeljenja sa manjim ili većim
brojem učenika od propisanog u st. 2. i 3. ovog člana.' (not st. 7)
čl. 93 st. 1: 'U odjeljenju u srednjim školama za djecu sa smetnjama u razvoju iz člana 88. stav 3. tačka 2) ovog
zakona, može da bude od šest do deset učenika.'
čl. 93 st. 2: 'Izuzetno od stava 1. ovog člana, odjeljenje u koje su uključeni učenici sa višestrukim smetnjama u
razvoju i odjeljenje kombinovano od više razreda može imati od tri do šest učenika.'
čl. 94 st. 1: '… može se osnovati srednja škola za djecu sa smetnjama u razvoju.' čl. 88 st. 9: 'Rad sa učenicima
sa smetnjama u razvoju može se organizovati u manjim grupama u školi …'

Modelling choices.
* Situation: one class or group ('odjeljenje, odnosno vaspitna grupa') **made up of pupils with developmental
  disabilities** (čl. 88 st. 3 tač. 2). That restriction is in the type, so it holds for both norms alike: read
  literally, čl. 55 st. 7 would also reach a regular class of 16 to 32 into which two pupils with different
  disabilities are included (st. 4), and collide with st. 2 of its own article; the restriction keeps that reading
  out. Facts tested: the class is in a secondary school for children with developmental disabilities (čl. 94); its
  pupils have different disabilities; it includes pupils with multiple disabilities; it is combined from several
  grades.
* Conduct: the number of pupils the class is formed with.
* čl. 93 st. 1 'može da bude' is a permission (the finding's kind); its exception is st. 2. čl. 55 st. 7 'ima
  najmanje četiri, a najviše osam' is a duty; the minister's consent of st. 8 reaches only st. 2 and 3 and is not an
  exception to st. 7.
* No priority clause ('Izuzetno od stava 1.' in čl. 93 st. 2 carves only inside čl. 93); one act, so no posterior.
  Specialis does not decide: a smaller group of pupils with different disabilities in an ordinary school (čl. 88 st. 9)
  falls under čl. 55 st. 7 only; a class of pupils with the same disability in a special school under čl. 93 st. 1
  only.
* Witness 1 of the candidate (three pupils with multiple, different disabilities; čl. 93 st. 2 allows three, čl. 55
  st. 7 requires four) is not formalized: whether pupils with multiple disabilities have 'different' disabilities is
  a further reading. Witness 2 needs none.
-/

namespace BihLaw.Findings.Bih0301

/-- One class or group made up of pupils with developmental disabilities. -/
structure Klass where
  /-- The class is in a secondary school for children with developmental disabilities (čl. 94 st. 1; čl. 93 st. 1
  'U odjeljenju u srednjim školama za djecu sa smetnjama u razvoju'). -/
  specialSchool : Bool
  /-- Its pupils have different psychophysical disabilities (čl. 55 st. 7 'u koju su uključeni učenici sa različitim
  psihofizičkim smetnjama'). -/
  differentDisabilities : Bool
  /-- It includes pupils with multiple developmental disabilities (čl. 93 st. 2). -/
  multipleDisabilities : Bool
  /-- It is combined from several grades (čl. 93 st. 2 'odjeljenje kombinovano od više razreda'). -/
  combined : Bool
  deriving Repr

def act : String := "Zakon o srednjem obrazovanju i vaspitanju"

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act,
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

/-- čl. 93 st. 2: "Izuzetno od stava 1. ovog člana, odjeljenje u koje su uključeni učenici sa višestrukim smetnjama u
razvoju i odjeljenje kombinovano od više razreda može imati od tri do šest učenika." -/
def multipleOrCombined : Exception Klass :=
  { source := src "čl. 93 st. 2", holds := fun k => k.multipleDisabilities = true ∨ k.combined = true }

/-- čl. 93 st. 1: "U odjeljenju u srednjim školama za djecu sa smetnjama u razvoju … može da bude od šest do deset
učenika."

Conditions encoded: a class of a secondary school for children with developmental disabilities. Exception: st. 2.
Allows: six to ten pupils. -/
def specialSchoolRange : Norm Klass Nat :=
  { source := src "čl. 93 st. 1"
    scope := fun k => k.specialSchool = true
    exceptions := [multipleOrCombined]
    deontic := .permission fun _ n => 6 ≤ n ∧ n ≤ 10 }

/-- čl. 55 st. 7: "Odjeljenje, odnosno vaspitna grupa u koju su uključeni učenici sa različitim psihofizičkim
smetnjama ima najmanje četiri, a najviše osam učenika."

Conditions encoded: a class or group (of pupils with developmental disabilities, the situation type) whose pupils have
different disabilities. Compliant: four to eight pupils. -/
def mixedRange : Norm Klass Nat :=
  { source := src "čl. 55 st. 7"
    scope := fun k => k.differentDisabilities = true
    deontic := .duty fun _ n => 4 ≤ n ∧ n ≤ 8 }

/-- Witness: a secondary school for children with developmental disabilities forms a first-grade class, not
combined, of nine pupils with single but different impairments (five hearing-impaired, four visually impaired); none
has multiple disabilities. -/
def witness : Klass :=
  { specialSchool := true, differentDisabilities := true, multipleDisabilities := false, combined := false }

theorem specialSchoolRange_applies : specialSchoolRange.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [specialSchoolRange, List.mem_cons, List.mem_nil_iff, or_false] at he
  subst he; simp [multipleOrCombined, witness]

/-- Nine pupils: allowed by čl. 93 st. 1, more than the eight of čl. 55 st. 7. -/
theorem collide : Collide specialSchoolRange mixedRange witness :=
  ⟨specialSchoolRange_applies, Norm.applies_of_no_exceptions rfl rfl, 9, by decide, by decide⟩

/-- A smaller group of pupils with different disabilities in an ordinary school (čl. 88 st. 9): čl. 55 st. 7 only. -/
def ordinarySchoolGroup : Klass := { witness with specialSchool := false }

/-- A class of pupils with the same disability in a special school: čl. 93 st. 1 only. -/
def sameDisability : Klass := { witness with differentDisabilities := false }

/-- The witness in words: a secondary school for children with developmental disabilities forms a first-grade class,
not combined, of nine pupils, five hearing-impaired and four visually impaired, none with multiple disabilities. čl. 93
st. 1 allows a class of six to ten in such a school and st. 2 does not apply (no multiple disabilities, not combined);
the class includes pupils with different psychophysical disabilities, so čl. 55 st. 7 allows at most eight, and the
minister's consent of st. 8 does not reach st. 7. Forming the class of nine is allowed by one provision and forbidden
by the other. Both are of one act; their conditions cross (a group in an ordinary school, a same-disability class in
a special school) and neither has a priority clause, so no rule settles them. -/
theorem conflict : GenuineConflict specialSchoolRange mixedRange :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := sameDisability) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := ordinarySchoolGroup) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0301
