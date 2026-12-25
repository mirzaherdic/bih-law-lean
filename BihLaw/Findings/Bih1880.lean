import BihLaw.Defeasible

/-!
# BIH-1880 (rejected): travel document returned by the post, collected later at the authority (state instruction 79/13 čl. 4 st. 6), and annulled when not collected within 90 days (state instruction 55/09, 103/13 čl. 6 st. 1)

* 79/13 čl. 4 st. 6: 'Ako se putna isprava podnositelju zahtjeva ne uruči putem pošte, ona se vraća nadležnom organu, gubi aktivan status i može se naknadno
  preuzeti kod organa koji je izdao putnu ispravu.' In force 22. 10. 2013.
* 55/09 čl. 6 st. 1: 'Nadležni organ vrši poništavanje putne isprave … koja nije preuzeta u roku od 90 dana od dana isteka zakonom utvrđenog roka za izdavanje
  putne isprave'. The words on 90 days were written by 103/13, in force 7. 1. 2014. St. 2: annulment destroys the document and stamps it.

Rejected in MH-1383. Both are instructions of the Ministry of Civil Affairs, neither issued under the other, so the usual rules order them.

**The later rule prevails** (`settled`). The 90 days are the later rule. Neither rule is the special one: the first covers a returned document also before the 90
days are over, the second also a document that was never posted (`not_narrower`). Neither instruction has a clause on the other.

**On the milder reading nothing collides**: 'naknadno' sets no time, and may mean as long as the document exists, that is, within the 90 days
(`no_collision_if_within`).
-/

namespace BihLaw.Findings.Bih1880

open BihLaw

/-- A travel document that was issued and has not been collected. -/
structure Document where
  /-- sent by post, not served and returned to the authority -/
  returnedByPost : Bool
  /-- days since the legal time limit for issue ran out -/
  daysAfterLimit : Nat
  deriving Repr

/-- What the authority does with the document. -/
inductive Act where
  | handsOver
  | annuls
  deriving DecidableEq, Repr

/-- 79/13 čl. 4 st. 6 (quoted above). Condition: the document was not served by post and went back. Allowed: the applicant collects it. -/
def laterCollection : Norm Document Act :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o preuzimanju putne isprave putem punomoćnika i putem pošte",
        gazette := "Službeni glasnik BiH 79/13", article := "čl. 4 st. 6" }
    enacted := 20131022
    scope := fun d => d.returnedByPost = true
    deontic := .permission fun _ a => a = .handsOver }

/-- 55/09 čl. 6 st. 1 as amended by 103/13 (quoted above). Condition: not collected within 90 days of the end of the time limit for issue. -/
def annulment : Norm Document Act :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o načinu oduzimanja i poništavanja putnih isprava",
        gazette := "Službeni glasnik BiH 55/09, 103/13", article := "čl. 6 st. 1" }
    enacted := 20140107
    scope := fun d => 90 < d.daysAfterLimit
    deontic := .duty fun _ a => a = .annuls }

/-- Read without a limit, the permission does collide with the duty on day 100. -/
theorem collides : Collide laterCollection annulment ⟨true, 100⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (by decide : 90 < 100), .handsOver, rfl,
    fun h => Act.noConfusion h⟩

/-- Neither rule's conditions are narrower. -/
theorem not_narrower : ¬ MoreSpecific laterCollection annulment ∧ ¬ MoreSpecific annulment laterCollection :=
  ⟨not_moreSpecific_of (t := ⟨true, 10⟩) rfl (by decide : ¬ 90 < 10),
    not_moreSpecific_of (t := ⟨false, 100⟩) (by decide : 90 < 100) (fun h => Bool.noConfusion h)⟩

/-- **The later rule on annulment prevails**, and no rule points to the other. -/
theorem settled : Settled annulment laterCollection := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_narrower.1 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.2.1 (by decide)
    · exact h

theorem not_genuine : ¬ GenuineConflict laterCollection annulment :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- The milder reading: later collection while the 90 days run. -/
def collectionWithin : Norm Document Act :=
  { laterCollection with scope := fun d => d.returnedByPost = true ∧ d.daysAfterLimit ≤ 90 }

theorem no_collision_if_within (d : Document) : ¬ Collide collectionWithin annulment d :=
  fun h => Nat.not_lt.2 h.1.1.2 h.2.1.1

end BihLaw.Findings.Bih1880
