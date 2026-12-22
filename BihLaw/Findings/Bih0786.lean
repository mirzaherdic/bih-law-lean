import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0786 (rejected): the final-exam exemption of the ŽZH secondary school law in vocational schools, since the ŽZH vocational education law of 2025

Županija Zapadnohercegovačka, Zakon o odgoju i obrazovanju u srednjoj školi (Narodne novine Županije
Zapadnohercegovačke 20/17, 11/24), čl. 73:

* st. 3: "Završni ispit polaže učenik strukovne ili umjetničke škole."
* st. 4: "Učenik koji je tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh oslobađa se polaganja
  mature odnosno završnog ispita."

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 11
st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature."

Županija Zapadnohercegovačka, Zakon o srednjem strukovnom obrazovanju i obuci (Narodne novine Županije
Zapadnohercegovačke 2/25), applied from the beginning of the school year 2025/2026 (čl. 58), 1 September 2025 (čl. 18
st. 1):

* čl. 3 st. 1 tač. b: the institutions of vocational education are secondary schools organised "kao srednja tehnička i
  srednja strukovna škola, umjetnička škola, škola posebne namjene ili škola druge vrste".
* čl. 32 st. 1: "Srednje strukovno obrazovanje i obuka završava se polaganjem završnog ispita."
* čl. 54 st. 2: "U slučaju sukoba odredbi ovoga Zakona i odredbi Zakona koji uređuje djelatnost srednjoškolskog odgoja i
  obrazovanja u Županiji u ustanovama za srednje strukovno obrazovanje i obuku, primijenit će se odredbe ovoga
  Zakona."

**Why the candidate fails.** The state rule and čl. 32 st. 1 of the new cantonal law have the same words. The
candidate needs one reading of them: education that "ends by taking" the exam cannot end without it
(`Reading.requirement`). On that reading čl. 32 st. 1 contradicts the exemption inside cantonal law too, čl. 54 st. 2
gives čl. 32 precedence in vocational schools (`cantonal_pair_settled`), and the exemption no longer reaches the pupil
the state law governs (`not_genuine`). On the other reading (the exam is the ordinary end, an exemption is
possible, `Reading.ordinary`) čl. 32 displaces nothing, but the state rule does not exclude the exemption either
(`not_genuine`). So the pair is in no genuine conflict on either reading.

Modelling choices.
* Situation: a pupil who completes secondary education in the canton under the laws in force since 1 September 2025.
  Completions before that day are outside the situation type: the vocational law in force until then (22/13) is not
  in corpus, and this module says nothing about them.
* The same reading is taken of čl. 11 st. 2 and of čl. 32 st. 1, whose operative words are the same.
* Pupils of gymnasiums are in the situation type: the exemption still applies to them, and the state vocational law
  does not (`exemption_live`).
-/

namespace BihLaw.Findings.Bih0786

open BihLaw

/-- A pupil completing secondary education in Županija Zapadnohercegovačka on or after 1 September 2025. -/
structure Pupil where
  /-- the school is an institution of vocational education: technical, vocational or art school (63/08 čl. 2 tač. b;
  ŽZH 2/25 čl. 3 st. 1 tač. b) -/
  vocational : Bool
  /-- "tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh" -/
  excellentThroughout : Bool

/-- How the pupil completes secondary education. -/
inductive Completion where
  | byExam
  | exempted
  deriving DecidableEq

/-- Two readings of "završava(ju) se polaganjem završnog ispita", the words of both laws. -/
inductive Reading where
  /-- vocational education cannot end without the exam (the candidate's reading) -/
  | requirement
  /-- the exam is the ordinary end; an exemption is not excluded -/
  | ordinary

/-- Which ways of completing the words admit. -/
def Reading.admits : Reading → Completion → Prop
  | .requirement, c => c = .byExam
  | .ordinary, _ => True

def schoolLawAct : String := "Zakon o odgoju i obrazovanju u srednjoj školi"

/-- 63/08 čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature."

Conditions encoded: a pupil of a vocational institution (čl. 2 tač. b). -/
def framework (r : Reading) : Norm Pupil Completion :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08", article := "čl. 11 st. 2" },
    scope := fun p => p.vocational = true,
    deontic := .duty fun _ c => r.admits c }

/-- ŽZH 2/25 čl. 32 st. 1: "Srednje strukovno obrazovanje i obuka završava se polaganjem završnog ispita."

Conditions encoded: a pupil of a vocational institution. `overrides`: čl. 54 st. 2, "U slučaju sukoba odredbi ovoga
Zakona i odredbi Zakona koji uređuje djelatnost srednjoškolskog odgoja i obrazovanja u Županiji u ustanovama za srednje
strukovno obrazovanje i obuku, primijenit će se odredbe ovoga Zakona" (this norm's scope is those institutions).
`enacted`: in force on 31 January 2025 (čl. 58, the eighth day after 23 January 2025). -/
def vocationalLaw (r : Reading) : Norm Pupil Completion :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 2/25", article := "čl. 32 st. 1" },
    enacted := 20250131,
    scope := fun p => p.vocational = true,
    overrides := fun src => src.act = schoolLawAct,
    deontic := .duty fun _ c => r.admits c }

/-- ŽZH 20/17, 11/24 čl. 73 st. 4 as written: "Učenik koji je tijekom cijelog srednjoškolskog obrazovanja postigao
odličan uspjeh oslobađa se polaganja mature odnosno završnog ispita."

Conditions encoded: excellent success throughout, any secondary school. Allowed: completing without the exam.
`enacted`: in force on 24 November 2017 (čl. 116). -/
def exemptionAsWritten : Norm Pupil Completion :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := schoolLawAct,
        gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article := "čl. 73 st. 4" },
    enacted := 20171124,
    scope := fun p => p.excellentThroughout = true,
    deontic := .permission fun _ c => c = .exempted }

/-- The displacement 2/25 čl. 54 st. 2 works: in a vocational institution, where čl. 32 st. 1 excludes completing
without the exam (a "sukob odredbi"), the exemption is not applied. -/
def displaced (r : Reading) : Exception Pupil :=
  { source := { (vocationalLaw r).source with article := "čl. 54 st. 2" },
    holds := fun p => p.vocational = true ∧ ¬ r.admits .exempted }

/-- čl. 73 st. 4 as it applies since 1 September 2025. -/
def exemption (r : Reading) : Norm Pupil Completion :=
  { exemptionAsWritten with exceptions := [displaced r] }

/-- Inside cantonal law, on the candidate's reading, the new law and the exemption do collide for the excellent pupil
of a technical school ... -/
theorem cantonal_pair_collides :
    Collide (vocationalLaw .requirement) exemptionAsWritten { vocational := true, excellentThroughout := true } :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.exempted, rfl, fun h => Completion.noConfusion h⟩⟩

/-- ... and čl. 54 st. 2 settles it for čl. 32 (which is also the later law). -/
theorem cantonal_pair_settled (r : Reading) : Settled (vocationalLaw r) exemptionAsWritten := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h : (false : Bool) = true :=
      hp.2.2.1 { vocational := false, excellentThroughout := true } rfl
    exact Bool.noConfusion h
  | posterior => exact absurd hp.2.2.2.2 (by cases r <;> decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by cases r <;> decide)
    · exact absurd h.2.1 (by decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- The rejection: since the 2025 law applies, the exemption and the state rule are in no genuine conflict, whichever
way the common words of the two laws are read. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict (framework r) (exemption r) := by
  intro ⟨p, ⟨hf, he, c, hc, hn⟩, _⟩
  cases r with
  | requirement =>
    exact he.2 (displaced .requirement) (List.Mem.head _) ⟨hf.1, fun h => Completion.noConfusion h⟩
  | ordinary => exact hn trivial

/-- Without the 2025 law the candidate's collision stands on its own reading: the rejection rests on that law. -/
theorem collides_without_2025_law :
    Collide (framework .requirement) exemptionAsWritten { vocational := true, excellentThroughout := true } :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.exempted, rfl, fun h => Completion.noConfusion h⟩⟩

/-- The exemption is not emptied: it still governs the excellent pupil of a gymnasium. -/
theorem exemption_live (r : Reading) :
    (exemption r).applies { vocational := false, excellentThroughout := true } := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h.1
  | tail _ h => cases h

end BihLaw.Findings.Bih0786
