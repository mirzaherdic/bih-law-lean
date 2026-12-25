import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih1890CrossCheck

/-!
# BIH-1891, cross-check (MH-1724)

Second formalization, written without reading `BihLaw.Findings.Bih1891` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1724 and the texts in `corpus/state/`.
The situation, the sources and the law's norm `right` are those of `Bih1890CrossCheck`, written in the same session.

**Readings**

* While the proceedings are only started, the residence is still approved: an appeal stays the decision (Zakon o strancima
  čl. 98 st. 4, čl. 105 st. 9), the permit is annulled once the decision is final (čl. 99 st. 1), and the duty to return the
  document falls on a person 'kojem je otkazan boravak' (čl. 45 st. 2).
* No bar of čl. 44 st. 1 is the mere start of these proceedings. Čl. 98 st. 5 and čl. 105 st. 11 take away the documents a
  person holds. The conflict is proved on the reading of them least favourable to it, and on the narrow one.
* The rulebook was made under Zakon o strancima čl. 46 st. 2, on the form and contents of the document, the papers enclosed,
  the handling and 'druga tehnička pitanja'. No clause of the two laws leaves further grounds of refusal to it, so the
  law's norm yields to nothing. The days of entry into force play no part between ranks; the law's is not given.
* The conventions of čl. 42 st. 1 are not in the corpus: that their conditions are met is a fact of the situation.
-/

namespace BihLaw.Findings.Bih1891CrossCheck

open BihLaw
open BihLaw.Findings.Bih1890CrossCheck hiding refusal witness conflict

/-- Rulebook čl. 7 st. 1: "Zahtjev za izdavanje putne isprave odbit će se podnosiocu zahtjeva u sljedećim slučajevima: …
e) ako je protiv podnosioca zahtjeva, od strane Službe pokrenut postupak otkaza boravka ili protjerivanja". -/
def refusal : Norm Situation Decision where
  source := rulebook "čl. 7 st. 1 tač. e"
  enacted := 20160910
  scope s := entitled s ∧ s.pending ≠ none
  deontic := .duty fun _ c => c = .refuse

/-- Proceedings to cancel the residence were started, nothing is decided, and the person agreed to leave if it is cancelled. -/
def witness : Situation := { plain with pending := some .cancellation, agreedToLeave := true }

/-- The collision in any case where no bar of the two laws holds. -/
theorem collision (r : Bool) (s : Situation) (ha : (right r).applies s) (hp : s.pending ≠ none) :
    GenuineConflictAt (right r) refusal s := by
  refine ⟨⟨ha, ⟨⟨ha.1, hp⟩, ?_⟩, .issue, rfl, ?_⟩, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩
  · intro e he; cases he
  · intro h; cases h

/-- **Witness:** the Služba has started proceedings to cancel the residence of a stateless person and has decided nothing;
the person has agreed to leave BiH voluntarily should it come to that. The residence is still approved and no bar of either
law holds, not even the seizure of documents, so the document may be issued. The rulebook orders a refusal. -/
theorem conflict : GenuineConflict (right true) refusal := by
  refine ⟨witness, collision true witness ⟨⟨rfl, rfl, rfl⟩, ?_⟩ (by decide)⟩
  · intro e he
    simp only [right, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with h | h | h | h | h | h | h | h | h <;> subst h <;> simp [witness, plain]

/-- If the seizure provisions are no bar to a new document, the conflict needs no agreement to leave; here in expulsion
proceedings. -/
theorem conflict_narrow_seizure : GenuineConflict (right false) refusal := by
  refine ⟨{ plain with pending := some .expulsion }, collision false _ ⟨⟨rfl, rfl, rfl⟩, ?_⟩ (by simp)⟩
  · intro e he
    simp only [right, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with h | h | h | h | h | h | h | h | h <;> subst h <;> simp [plain]

/-- Control: once the residence is cancelled by a final decision, the right is gone and nothing collides (čl. 45 st. 2). -/
theorem cancelled_no_conflict (r : Bool) (s : Situation) (h : s.residenceEnded = true) :
    ¬ GenuineConflictAt (right r) refusal s := by
  intro hc
  have := hc.1.1.1.2.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih1891CrossCheck
