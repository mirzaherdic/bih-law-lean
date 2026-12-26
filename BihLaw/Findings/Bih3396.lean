import BihLaw.Findings.Bih3165

/-!
# BIH-3396 (rejected): a woman may not be employed underground in a mine (Zapadnohercegovački kanton Zakon o radu čl. 59) vs no different treatment by sex in access to employment (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2397, decided like its FBiH twin BIH-3165 (`BihLaw/Findings/Bih3165.lean`), whose situation, state norm and open terms are used here. Čl. 59 has the words
of the FBiH čl. 59. Twin: BIH-3394.

**Čl. 1 gives way.** 'Ovim se Zakonom uređuju radni odnosi …, ako drugim zakonom ili međunarodnim ugovorom, a koji je na snazi, nije drukčije određeno'. The state law is in force. The words name any other law and set treaties beside it; where this act means a special law it writes 'posebnom zakonu' or 'posebnim zakonom'
(čl. 68, 156). The state law speaks of employment (čl. 6 tač. a), binds private employers (čl. 2 st. 2) and bodies of the cantons (čl. 6), and expects other laws to differ from it
(čl. 24). Where it forbids the ban of čl. 59 it determines the matter 'drukčije', and čl. 59 gives way; where its čl. 5 excepts the ban, nothing collides.
The clause is general and does not name the state law, so this is a reading; `genuine_if_not_yielding` shows what rests on it.
-/

namespace BihLaw.Findings.Bih3396

open BihLaw BihLaw.Findings.Bih3165

/-- Čl. 59: 'Žena ne može biti uposlena na poslovima pod zemljom (u rudnicima), osim u slučaju ako …'. The exceptions of the article are the job
`exceptedUnderground`. Priority: čl. 1 gives way to another law. In force on 11. 8. 2017 (čl. 177). -/
def cantonBan : Norm Application Bool :=
  { source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu", gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article := "čl. 59" }
    enacted := 20170811
    scope := fun s => s.woman = true ∧ s.job = .underground
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ employed => employed = false }

/-- The canton's law gives way by its own clause, and no rule points the other way. -/
theorem settled : Settled equalTreatment cantonBan := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, by decide⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

/-- The two norms are in no genuine conflict in any case. -/
theorem not_genuine : ¬ GenuineConflict cantonBan equalTreatment :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- Control: if čl. 1 did not give way to the state law, a trained miner refused for her sex would be a genuine conflict, unless čl. 5 excepts the ban. -/
theorem genuine_if_not_yielding (hj : ¬ justified.Holds miner) (hr : ¬ determiningRequirement.Holds miner) :
    GenuineConflict { cantonBan with yields := fun _ => False } equalTreatment := by
  refine ⟨miner, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact hj hh
  · exact hr hh

end BihLaw.Findings.Bih3396
