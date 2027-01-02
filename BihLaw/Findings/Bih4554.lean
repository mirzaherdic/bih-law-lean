import BihLaw.Defeasible

/-!
# BIH-4554: pupil of Kanton Sarajevo back from an international exchange whose foreign curriculum differs considerably: exams are ordered on recognition (Pravilnik 10/25 čl. 9 st. 1) vs no duty to sit exams in the differences (Zakon 27/24 čl. 9 st. 4)

Formalized in MH-3828.

* Rulebook (Službene novine Kantona Sarajevo 10/25, 29/26) čl. 9 ('Polaganje dopunskih ispita') st. 1: 'Rješenjem iz člana 8. stav (2) ovog
  pravilnika utvrđuje se obaveza polaganja razrednih odnosno predmetnih ispita ako se u postupku nostrifikacije odnosno ekvivalencije
  inostrane svjedodžbe utvrdi da se nastavni plan i program po kojim je inostrana svjedodžba stečena znatno razlikuju od nastavnog plana i
  programa u Kantonu Sarajevo.' It covers every foreign certificate, also of single grades (čl. 1, 2 st. 2, 3), but those of čl. 10.
* School law (27/24) čl. 9 st. 4: 'Učenici škole u Kantonu koji su dio obrazovanja stekli u inostranstvu po programu međunarodne razmjene učenika
  i imaju certifikat/uvjerenje, diplomu i/ili drugi dokument o priznanju o uspješno završenom završetku međunarodnog programa razmjene,
  nemaju obavezu pohađanja posebnog programa iz stava (2) ovog člana, niti imaju obavezu polaganja razlike predmeta.'

**Readings.**
1. *The rulebook's exams are the 'razlika predmeta' of the law.* Both are ordered because the curricula differ, the rulebook calls them
   'dopunski ispiti', and the law uses these words for one thing: 'dopunske ispite kao razliku predmeta' (čl. 71 st. 7). An inference; on the
   other reading nothing collides (`apart_if_other_exams`).
2. *Recognition reaches exchange pupils.* The law does not say they need it. St. 4 stands in the article on recognition, and frees from a
   consequence that arises 'prilikom ekvivalencije' (st. 2), so it supposes such cases. The theorem speaks only of a pupil whose certificate is
   in that procedure; without it nothing collides (`apart_without_recognition`).

**Priority.** A rulebook against the law it executes (law čl. 9 st. 3): the law is the norm to apply (`law_prevails`), which does not settle the pair.
-/

namespace BihLaw.Findings.Bih4554

open BihLaw

/-- A pupil who got part of their schooling abroad. -/
structure Pupil where
  /-- a pupil of a school in the Canton -/
  ofCantonSchool : Bool
  /-- the schooling abroad was under an international pupil exchange programme -/
  exchange : Bool
  /-- has a document on the successful completion of the exchange programme -/
  completionDocument : Bool
  /-- a foreign certificate, subject to recognition (not one of rulebook čl. 10), is before the Ministry -/
  inRecognition : Bool
  /-- the Ministry found that the curricula differ considerably -/
  differsConsiderably : Bool
  deriving Repr

/-- What the decision on recognition lays on the pupil. -/
structure Decision where
  /-- class or subject exams because of the difference -/
  exams : Bool
  /-- the special programme of law čl. 9 st. 2 -/
  specialProgramme : Bool
  deriving Repr

/-- Rulebook čl. 9 st. 1 (quoted above). Conditions: a foreign certificate in the procedure; the curricula found to differ considerably.
Compliant: the decision establishes the duty to sit the exams. -/
def examsOrdered : Norm Pupil Decision :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .bylaw,
        act := "Pravilnik o nostrifikaciji i ekvivalenciji inostranih svjedodžbi/obrazovnih isprava u osnovnoj i srednjoj školi",
        gazette := "Službene novine Kantona Sarajevo 10/25, 29/26", article := "čl. 9 st. 1" }
    enacted := 20250314
    scope := fun p => p.inRecognition = true ∧ p.differsConsiderably = true
    deontic := .duty fun _ d => d.exams = true }

/-- School law čl. 9 st. 4 (quoted above). Conditions: a pupil of a school in the Canton; schooling abroad under an international exchange
programme; a document on its successful completion. Compliant: neither the special programme nor the exams are laid on the pupil. -/
def exchangeFreed : Norm Pupil Decision :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 27/24", article := "čl. 9 st. 4" }
    scope := fun p => p.ofCantonSchool = true ∧ p.exchange = true ∧ p.completionDocument = true
    deontic := .duty fun _ d => d.exams = false ∧ d.specialProgramme = false }

/-- A pupil of a gymnasium in Sarajevo after a school year in the United States. -/
def witness : Pupil :=
  { ofCantonSchool := true, exchange := true, completionDocument := true, inRecognition := true, differsConsiderably := true }

/-- The witness in words: a pupil of a gymnasium in Sarajevo spends the third grade in the United States on an international exchange
programme, completes it, has the certificate of completion, and asks the Ministry to recognise the grade; the curricula differ considerably. The
rulebook makes the decision order exams, the law says the pupil has no duty to sit them. -/
theorem conflict : GenuineConflict examsOrdered exchangeFreed :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.2.1.symm.trans h.1)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law as the norm to apply wherever both govern. -/
theorem law_prevails (p : Pupil) (ha : exchangeFreed.applies p) (hb : examsOrdered.applies p) :
    Prevails exchangeFreed examsOrdered p :=
  (superior_beats_posterior (a := exchangeFreed) (b := examsOrdered) rfl (by decide) (fun h => h) (fun h => h) ha hb).2

/-- Control: a pupil whose certificate is not in the recognition procedure is not reached by the rulebook. -/
theorem apart_without_recognition (p : Pupil) (h : p.inRecognition = false) : ¬ Collide examsOrdered exchangeFreed p :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1.1)

/-- The law under the reading **not** taken: 'razlika predmeta' are other exams than those of the rulebook, so only the programme is waived. -/
def freedFromOtherExams : Norm Pupil Decision :=
  { exchangeFreed with deontic := .duty fun _ d => d.specialProgramme = false }

theorem apart_if_other_exams (p : Pupil) : ¬ Collide examsOrdered freedFromOtherExams p :=
  fun ⟨_, _, h⟩ => h { exams := true, specialProgramme := false } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4554
