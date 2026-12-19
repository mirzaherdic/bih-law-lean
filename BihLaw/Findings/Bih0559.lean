import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0559: pupils of vocational and art schools in Županija Posavska with excellent success throughout and a final paper graded excellent are exempt from the final exam (Zakon o srednjem školstvu čl. 66 st. 3–4) vs secondary vocational education and training ends by taking the final exam/matura (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 11 st. 2)

Formalized in MH-602.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 11
(POGLAVLJE IV. OCJENE I ISPITI, title 'Završni ispit/matura'): '(1) Uspjeh učenika ocjenjuje se kontinuirano. (2)
Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature. (3) Pravila i procedure
ocjenjivanja i ispitivanja određuju nadležne obrazovne vlasti u skladu sa standardima dostignuća učenika i ocjenjivanja
stepena njihovog uspjeha koji je utvrdila Agencija za obrazovanje.' čl. 2 tač. b: the institutions of secondary
vocational education and training are secondary schools organised 'kao srednja tehnička i stručna škola, umjetnička
škola, škole posebne namjene i druge vrste škola'. čl. 24: the cantons' laws on secondary vocational education 'bit
će usaglašeni sa odredbama ovog zakona, najkasnije u roku od 6 mjeseci'. Text: 63/08 as in corpus (no amending law
known).

Zakon o srednjem školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 7/24; čl. 66 not
amended by the three later laws), čl. 66: '(1) Na kraju srednjoškolskog obrazovanja učenik polaže maturu ili završni
ispit. (2) Maturu polaže učenik gimnazije. (3) Završni ispit polaže učenik strukovne škole i umjetničke škole. (4)
Učenik koji je tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh i završni mu je rad ocijenjen
ocjenom odličan (5), oslobađa se polaganja mature, odnosno završnog ispita. (5) Uvjete, način i postupak polaganja
mature, odnosno završnog ispita, propisuje ministar.' čl. 67 st. 2: at the end the pupil receives 'svjedodžba o maturi
ili svjedodžba o završnom ispitu'. The act refers to 63/08 itself (čl. 10a st. 1 and čl. 27a st. 1 copy its čl. 8 and
12).

Modelling choices.
* Situation: a pupil completing a secondary vocational (strukovna) or art school of the canton, a school of framework
  čl. 2 tač. b: whether he had excellent overall success in every grade, whether his final paper ('završni rad') was
  graded 5. Gymnasium pupils are outside the framework law and are not modelled.
* Conduct: how the pupil completes his education (`Completion`): by taking the final exam, or exempted from it on his
  excellent success and paper.
* ŽP čl. 66 st. 4 is a permission (an exemption): it lets the pupil it describes complete without taking the exam.
* **The reading of 'završni rad' decides it** (`Reading`). The act names the paper only in st. 4 and does not say what
  it is; the minister's rules on the exam (st. 5) are not in corpus. `.separate` (the reading taken): the paper is
  graded before, and apart from, the exam; st. 4 frees the pupil from 'polaganja … završnog ispita', not from the
  rest of it, and it frees gymnasium pupils from the matura on the same paper, so the paper is not the vocational
  exam. Then the exempted pupil completes vocational education without taking the final exam, against framework
  čl. 11 st. 2. `.partOfExam`: the paper is a part of the final exam (as in school models where the vocational exam is
  the making and defence of a final paper); then the exempted pupil has taken the exam in part, and if that counts as
  'polaganje završnog ispita' the framework is met and nothing collides (`no_collision_partOfExam`).
* Framework čl. 11 st. 3 leaves 'Pravila i procedure ocjenjivanja i ispitivanja' to the cantons; it is not encoded as
  an exception: an exemption removes the exam that st. 2 requires rather than setting a rule or a procedure for taking
  it.
* Binding force: 63/08 čl. 24, čl. 23 st. 2. No provision in corpus ranks the framework law above cantonal law;
  whether the State could bind the cantons in secondary education is a constitutional question this module does not
  decide. No clause of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0559

/-- A pupil completing a vocational or art school of Županija Posavska. -/
structure Pupil where
  /-- A strukovna or umjetnička škola (ŽP čl. 66 st. 3), a school of framework čl. 2 tač. b. -/
  vocationalOrArtSchool : Bool
  /-- Excellent overall success throughout secondary education ('tijekom cijelog … postigao odličan uspjeh'). -/
  excellentThroughout : Bool
  /-- His final paper was graded excellent (5). -/
  finalPaperGrade5 : Bool
  deriving Repr

/-- How the pupil completes secondary education. -/
inductive Completion where
  /-- He takes the final exam. -/
  | byExam
  /-- He is exempted from the final exam on his success and his final paper (ŽP čl. 66 st. 4). -/
  | exempted
  deriving Repr, DecidableEq

/-- Two readings of the 'završni rad' of ŽP čl. 66 st. 4. -/
inductive Reading where
  /-- The paper is graded apart from the final exam, which the exempted pupil does not take. -/
  | separate
  /-- The paper is a part of the final exam, so the exempted pupil has taken it in part. -/
  | partOfExam
  deriving Repr, DecidableEq

/-- Whether a way of completing counts as 'polaganje završnog ispita' on a reading. -/
def Reading.takesExam : Reading → Completion → Bool
  | _, .byExam => true
  | .separate, .exempted => false
  | .partOfExam, .exempted => true

/-- 63/08 čl. 11 st. 2: 'Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature.'

Conditions encoded: a pupil of a school of čl. 2 tač. b completing secondary vocational education. Compliant: he
completes it by taking the final exam (on reading `r`). -/
def framework (r : Reading) : Norm Pupil Completion :=
  ({ source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08",
        article := "čl. 11 st. 2" }
     applies := fun p => p.vocationalOrArtSchool = true
     compliant := fun _ c => r.takesExam c = true } : Duty Pupil Completion).toNorm

/-- ŽP čl. 66 st. 4: 'Učenik koji je tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh i završni mu
je rad ocijenjen ocjenom odličan (5), oslobađa se polaganja mature, odnosno završnog ispita.' (with st. 3: 'Završni
ispit polaže učenik strukovne škole i umjetničke škole.')

Conditions encoded: a pupil of a vocational or art school (st. 3, 'odnosno završnog ispita'), excellent success
throughout, final paper graded 5. Allowed: completion without the final exam. -/
def canton : Norm Pupil Completion :=
  ({ source :=
      { jurisdiction := .canton "Posavski", rank := .law,
        act := "Zakon o srednjem školstvu",
        gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 7/24",
        article := "čl. 66 st. 4" }
     applies := fun p => p.vocationalOrArtSchool = true ∧ p.excellentThroughout = true ∧ p.finalPaperGrade5 = true
     allows := fun _ c => c = .exempted } : Permission Pupil Completion).toNorm

/-- Witness: a pupil of a four-year secondary technical school in Orašje with excellent overall success in each of
the four grades, whose final paper is graded 5, completes his education in 2026. -/
def witness : Pupil := { vocationalOrArtSchool := true, excellentThroughout := true, finalPaperGrade5 := true }

/-- On the reading that the paper is not the exam, both norms govern the witness: the cantonal law lets him complete
exempted from the final exam; the framework law has vocational education end by taking it. Different legal orders and
no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .separate) canton :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨.exempted, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the reading that the paper is part of the final exam, the exempted pupil has taken the exam, so nothing
collides anywhere. -/
theorem no_collision_partOfExam (p : Pupil) : ¬ Collide (framework .partOfExam) canton p := by
  intro ⟨_, _, c, hc, hn⟩
  cases hc
  exact hn rfl

/-- Control: a pupil whose paper is graded below 5 is not exempted, so nothing collides. -/
theorem no_collision_paperBelow5 :
    ¬ Collide (framework .separate) canton { witness with finalPaperGrade5 := false } := by
  intro ⟨_, ⟨⟨_, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0559
