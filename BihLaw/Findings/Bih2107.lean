import BihLaw.Defeasible

/-!
# BIH-2107 (rejected): a submission that asks a state institution for an opinion, an analysis or new information: a notice without a decision, or a refusal by a decision (state Zakon o slobodi pristupa informacijama čl. 26 st. 2 tač. e against čl. 26 st. 6 tač. c)

Formalized in MH-1556. Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).

* Čl. 23 st. 6: 'Zahtjevom za pristup informacijama ne smatra se: davanje mišljenja, objašnjenja ili uputa vezano uz ostvarivanje nekog prava ili izvršavanje obaveze, izrada
  analize ili tumačenje nekog propisa, kao ni stvaranje nove informacije.'
* Čl. 26 st. 2 tač. e: 'Institucija BiH ne donosi rješenje po zahtjevu u slučaju … kad obavještava podnosioca zahtjeva da se podnesak ne smatra zahtjevom u smislu člana 23. ovog
  zakona'; st. 3: a written notice within eight days, with an appeal.
* Čl. 26 st. 6 tač. c: 'Institucija BiH će rješenjem odbiti zahtjev ako … se traži informacija koja se ne smatra informacijom u smislu člana 5. stav (1) tačka c)'.
* Čl. 5 tač. c: 'informacija podrazumijeva svaki sadržaj u posjedu institucija BiH, zabilježen u bilo kojoj formi, a koji je institucija BiH sačinila, primijenila ili dobila'.

**The act says which one applies.** St. 6 orders the refusal of a 'zahtjev'. Čl. 23 st. 6 says that a submission asking for something to be created is not one, and čl. 26 st. 2 tač. e, which
calls it a 'podnesak', says what is done with it. So the refusal is defeated wherever the notice is due (`refusal_defeated`, `not_genuine`).

**The same follows without that definition**, in the finding's own case. What has yet to be created is never content recorded and held, so every such submission also asks for something
that is no information; the converse fails (a request for a report that was never made). In one act the narrower rule prevails (`settled`, `not_genuine_creation`).

**Tač. c keeps cases of its own**: a request for existing or supposed content that is not held or not recorded (`refusal_has_cases`).

**What the rejection rests on.** Čl. 23 st. 4 may let an electronic submission without the data of st. 3 also be no request. The first ground covers that case too. Only if čl. 23 st. 6 did not
reach čl. 26 st. 6, and both cases of tač. e were compared together, would nothing order the two (`conflict_if_neither`). St. 2 does open with 'po zahtjevu', but its tač. e then
denies that the submission is one.
-/

namespace BihLaw.Findings.Bih2107

open BihLaw

/-- What the submission asks for. -/
inductive Sought where
  /-- something to be created: an opinion, an explanation, an analysis, an interpretation, new information (čl. 23 st. 6) -/
  | toBeCreated
  /-- content said to exist; `information`: held by an institution of BiH, recorded, and made, applied or received by one (čl. 5 tač. c) -/
  | content (information : Bool)
  deriving DecidableEq, Repr

/-- A submission to a state institution under the act. -/
structure Submission where
  sought : Sought
  /-- electronic, and without the data of čl. 23 st. 3 (čl. 23 st. 4) -/
  electronicIncomplete : Bool
  deriving DecidableEq, Repr

/-- How the institution answers. -/
inductive Answer where
  /-- a written notice, no decision (čl. 26 st. 2, 3) -/
  | notice
  /-- a decision refusing the request (čl. 26 st. 6) -/
  | refusal
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

/-- Čl. 5 tač. c. What has yet to be created is held and recorded by nobody. -/
def IsInformation (s : Submission) : Prop := s.sought = .content true

/-- 'Ne smatra se zahtjevom u smislu člana 23': st. 6, and st. 4 with st. 3. -/
def NotRequest (s : Submission) : Prop := s.sought = .toBeCreated ∨ s.electronicIncomplete = true

/-- Čl. 26 st. 2 tač. e with st. 3 (quoted above). Condition: the submission is no request within čl. 23. -/
def notice : Norm Submission Answer :=
  { source := src "čl. 26 st. 2 tač. e"
    scope := NotRequest
    deontic := .duty fun _ a => a = .notice }

/-- Tač. e in the finding's case, čl. 23 st. 6 alone. -/
def noticeCreation : Norm Submission Answer := { notice with scope := fun s => s.sought = .toBeCreated }

/-- Čl. 23: what is not a request is not subject to the rules on refusing one. -/
def noRequest : Exception Submission := { source := src "čl. 23 st. 4, 6", holds := NotRequest }

/-- Čl. 26 st. 6 tač. c (quoted above). Condition: what is asked for is no information within čl. 5 tač. c. -/
def refuse (es : List (Exception Submission)) : Norm Submission Answer :=
  { source := src "čl. 26 st. 6 tač. c"
    scope := fun s => ¬ IsInformation s
    exceptions := es
    deontic := .duty fun _ a => a = .refusal }

theorem refusal_defeated {s : Submission} (h : notice.applies s) : (refuse [noRequest]).Defeated s :=
  ⟨noRequest, List.mem_singleton.2 rfl, h.1⟩

/-- **The rejection**: the two never govern one submission. -/
theorem not_genuine : ¬ GenuineConflict notice (refuse [noRequest]) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr (refusal_defeated h.1.1)) h

/-- Second ground: the notice is the special rule. -/
theorem settled : Settled noticeCreation (refuse []) := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ⟨.content false, false⟩, ?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro s h hi
    exact Sought.noConfusion (Eq.trans (Eq.symm h) hi)
  · intro h; exact absurd h (by unfold IsInformation; decide)
  · intro h; exact Sought.noConfusion h

theorem not_genuine_creation : ¬ GenuineConflict noticeCreation (refuse []) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- A proper request for a report that was never made is refused by a decision. -/
theorem refusal_has_cases : (refuse [noRequest]).applies ⟨.content false, false⟩ := by
  refine ⟨fun h => absurd h (by unfold IsInformation; decide), ?_⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => h.elim (fun h => Sought.noConfusion h) (fun h => Bool.noConfusion h)

/-- Without either ground nothing would order the two. -/
theorem conflict_if_neither : GenuineConflict notice (refuse []) := by
  refine ⟨⟨.toBeCreated, false⟩, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl),
    Norm.applies_of_no_exceptions rfl (fun h => Sought.noConfusion h), fun _ h => Answer.noConfusion (h.1.symm.trans h.2)⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.content true, true⟩) (Or.inr rfl) (fun h => h rfl))
    (not_moreSpecific_of (t := ⟨.content false, false⟩) (fun h => absurd h (by unfold IsInformation; decide))
      (fun h => h.elim (fun h => Sought.noConfusion h) (fun h => Bool.noConfusion h)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2107
