import BihLaw.Findings.Bih1001

/-!
# BIH-1002: associates and students as chair of a faculty's teaching council (ZDK Zakon o visokom obrazovanju čl. 70 st. 6 vs Zakon o Javnoj ustanovi Univerzitet u Zenici čl. 21b st. 4): decided by the higher education law's own clauses

Rejected in MH-903. The acts, their gazettes and the clauses (ZVO čl. 155 and 156 st. 1) are those of `Bih1001`.

* ZVO čl. 70 st. 6: 'Predsjedavajući se bira iz reda članova …, s tim da dekan, prodekani, saradnici i studenti ne mogu biti imenovani
  za predsjedavajućeg.'
* University law čl. 21b st. 4: 'Predsjedavajući se bira iz reda članova vijeća, s tim da dekan i prodekani ne mogu biti imenovani za
  predsjedavajućeg.'

**What decides the pair.** Who may chair the council is a question the ZVO regulates in detail, so by its čl. 155 no other regulation of
the field applies to it, and by čl. 156 st. 1 the University had to align its organisation. The University law's sentence is, word for
word, the one of the higher education law of 2009 (6/09, item 79, st. 4 of its article on the council), printed in the same issue as the
amending law that inserted čl. 21b (item 80). The ZVO ended that law (čl. 158 st. 2) and added associates and students to the excluded.

**A second ground, not needed.** Čl. 21b st. 4 does not say that an associate or a student may chair. Read as silent on them, it leaves
room for the ZVO's further exclusion, and a teacher elected as chair honours both (`compatible_if_silent`).

Modelling choices. Situation: a teaching council in the canton elects its chair after 15 July 2022. Conduct: which kind of member is elected.
-/

namespace BihLaw.Findings.Bih1002

open BihLaw.Findings.Bih1001 (zvoSource universitySource zvoFirst)

/-- A teaching council electing its chair. -/
structure Council where
  /-- the unit belongs to the University of Zenica -/
  ofZenica : Bool

/-- The member elected. -/
inductive Member where
  | teacher
  | dean
  | viceDean
  | associate
  | student
  deriving DecidableEq

/-- ZVO čl. 70 st. 6. No condition beyond the situation type. -/
def higherEducationLaw : Norm Council Member :=
  { source := zvoSource "čl. 70 st. 6"
    enacted := 20220715
    scope := fun _ => True
    deontic := .duty fun _ m => m ≠ .dean ∧ m ≠ .viceDean ∧ m ≠ .associate ∧ m ≠ .student }

/-- University law čl. 21b st. 4 on the candidate's reading: any member but the dean and the vice-deans may be elected. Condition: a unit
of the University of Zenica. -/
def universityLaw (exceptions : List (Exception Council)) : Norm Council Member :=
  { source := universitySource "čl. 21b st. 4"
    enacted := 20090505
    scope := fun c => c.ofZenica = true
    exceptions := exceptions
    deontic := .permission fun _ m => m ≠ .dean ∧ m ≠ .viceDean }

/-- Who may chair is regulated by ZVO čl. 70 st. 6, in every council. -/
def chair : Exception Council := zvoFirst fun c => higherEducationLaw.scope c

/-- The rejection: the ZVO's rule alone governs the election. -/
theorem not_genuine : ¬ GenuineConflict (universityLaw [chair]) higherEducationLaw :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨chair, List.mem_singleton.mpr rfl, trivial⟩) h

/-- Without the clauses, and on the candidate's reading, the pair would be a genuine conflict (an associate elected in Zenica). -/
theorem genuine_without_clause : GenuineConflict (universityLaw []) higherEducationLaw :=
  ⟨⟨true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      ⟨.associate, ⟨by decide, by decide⟩, fun h => h.2.2.1 rfl⟩⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, ⟨false⟩, trivial, fun h => Bool.noConfusion h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- čl. 21b st. 4 read as only excluding the dean and the vice-deans, silent on the others. -/
def universityLawSilent : Norm Council Member :=
  { universityLaw [] with deontic := .duty fun _ m => m ≠ .dean ∧ m ≠ .viceDean }

/-- On that reading nothing collides even without the clauses: electing a teacher honours both. -/
theorem compatible_if_silent (c : Council) : ¬ Collide universityLawSilent higherEducationLaw c :=
  fun h => h.2.2 .teacher ⟨⟨by decide, by decide⟩, by decide, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih1002
