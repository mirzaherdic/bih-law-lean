import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0700, cross-check (MH-1105)

Second formalization, written without reading `BihLaw.Findings.Bih0700` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1105 and the text in `corpus/`: OZS = Okvirni zakon o
srednjem stručnom obrazovanju i obuci u BiH (63/08), ZSŠ = Zakon o srednjoj školi of Zeničko-dobojski kanton (9/17).

**The text.** OZS čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog
ispita/mature." ZSŠ čl. 63 st. 2 (technical), the same words in čl. 67 st. 2 (vocational, 'završnog ispita') and čl.
57 st. 2 (art): "Od polaganja mature se oslobađaju učenici koji su sve razrede u tehničkoj i srodnoj školi završili s
odličnim uspjehom i imaju primjerno vladanje." Čl. 100 st. 2 gives them the diploma "sa napomenom da je oslobođen", so
their education ends without the exam.

**Do the state's words leave room for an exemption?** Čl. 11 st. 2 names none. St. 3 leaves the competent authorities
the "pravila i procedure ocjenjivanja i ispitivanja", by the Agency's standards, which cover the final exam too (čl. 10
st. 2): how pupils are examined, not whether the education may end without the exam. It is not read as a yielding
clause. Čl. 24 had the cantons' laws "usaglašeni sa odredbama ovog zakona" within six months; ZSŠ is of 2017.

**The same schools.** OZS čl. 2 tač. b: "srednja tehnička i stručna škola, umjetnička škola, škole posebne namjene i
druge vrste škola"; ZSŠ čl. 5 st. 2 lists the same. The gymnasium (čl. 54) is no vocational school.
-/

namespace BihLaw.Findings.Bih0700CrossCheck

open BihLaw

/-- The programme the pupil follows (ZSŠ čl. 4 st. 2; a mixed school, tač. e, runs several of them). -/
inductive School where
  | gymnasium
  /-- "umjetnička škola" -/
  | art
  /-- "tehnička i srodna škola" -/
  | technical
  /-- "stručna škola" -/
  | vocational
  /-- special-needs and religious schools (tač. f, g): the claim does not rest on them -/
  | other
  deriving DecidableEq, Repr

/-- The three schools the exemption articles name and OZS čl. 2 tač. b lists. -/
def School.Vocational (k : School) : Prop := k = .art ∨ k = .technical ∨ k = .vocational

/-- A pupil who has finished the last grade. -/
structure Situation where
  school : School
  /-- a school of Zeničko-dobojski kanton -/
  inCanton : Bool
  /-- 'učenik', not an adult attendant ('polaznik') -/
  regularPupil : Bool
  /-- the average mark of each grade finished in this kind of school, in hundredths -/
  gradeAverages : List Nat
  /-- grades of the programme (three or four) -/
  years : Nat
  /-- "imaju primjerno vladanje" -/
  exemplaryBehaviour : Bool
  deriving DecidableEq, Repr

/-- How the pupil's secondary education ends. -/
inductive Conduct where
  /-- the final exam or matura is taken -/
  | endsWithExam
  /-- the diploma is issued with the note that the pupil was exempt (ZSŠ čl. 100 st. 2) -/
  | endsWithoutExam
  deriving DecidableEq, Repr

/-- "sve razrede … završili s odličnim uspjehom": every grade of the programme, each with an average of at least 4,50
(ZSŠ čl. 96 st. 2 tač. a). -/
def AllGradesExcellent (s : Situation) : Prop :=
  0 < s.years ∧ s.gradeAverages.length = s.years ∧ ∀ g ∈ s.gradeAverages, 450 ≤ g

def ozs (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 63/08", article }

def zss (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o srednjoj školi"
    gazette := "Službene novine Zeničko-dobojskog kantona 9/17", article }

/-- OZS čl. 11 st. 2 (quoted above). Condition: secondary vocational education and training, in a school of čl. 2 tač.
b, regular or not (tač. a: "redovno ili vanredno obrazovanje"), anywhere in BiH. No exception in the act. -/
def endsByExam : Norm Situation Conduct :=
  { source := ozs "čl. 11 st. 2"
    enacted := 20080813
    scope := fun s => s.school.Vocational
    deontic := .duty fun _ c => c = .endsWithExam }

/-- ZSŠ čl. 63 st. 2, čl. 67 st. 2 and čl. 57 st. 2, one rule for the three schools. Conditions: a pupil of such a
school in the canton, every grade excellent, exemplary behaviour. An exempt pupil gets the diploma without the exam;
nothing forbids sitting it. -/
def exempt : Norm Situation Conduct :=
  { source := zss "čl. 63 st. 2; čl. 67 st. 2; čl. 57 st. 2"
    enacted := 20170815
    scope := fun s => s.school.Vocational ∧ s.inCanton = true ∧ s.regularPupil = true ∧ AllGradesExcellent s ∧
      s.exemplaryBehaviour = true
    deontic := .permission fun _ _ => True }

/-- Wherever the exemption applies, the state rule applies and is broken by using it. -/
theorem collides (s : Situation) (h : exempt.scope s) : Collide exempt endsByExam s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h.1, .endsWithoutExam, trivial,
    fun hc => by cases hc⟩

/-- A pupil of a four-year technical school in Zenica with averages 4,60, 4,70, 4,50 and 4,80 and exemplary
behaviour. -/
def witness : Situation :=
  { school := .technical, inCanton := true, regularPupil := true, gradeAverages := [460, 470, 450, 480], years := 4
    exemplaryBehaviour := true }

theorem witness_excellent : AllGradesExcellent witness := ⟨by decide, rfl, by decide⟩

/-- The witness may leave with a diploma and no matura under the cantonal law; the state law lets vocational education
end only by the exam. Two legal orders, neither norm yields: genuine. -/
theorem conflict : GenuineConflict exempt endsByExam :=
  ⟨witness,
    collides witness ⟨Or.inr (Or.inl rfl), rfl, rfl, witness_excellent, rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same in each of the three schools. -/
theorem collides_each (k : School) (hk : k.Vocational) : Collide exempt endsByExam { witness with school := k } :=
  collides _ ⟨hk, rfl, rfl, witness_excellent, rfl⟩

/-- Control: the state law on vocational education says nothing on the gymnasium's matura. -/
theorem no_collide_gymnasium : ¬ Collide exempt endsByExam { witness with school := .gymnasium } := by
  intro h
  rcases h.2.1.1 with h | h | h <;> cases h

end BihLaw.Findings.Bih0700CrossCheck
