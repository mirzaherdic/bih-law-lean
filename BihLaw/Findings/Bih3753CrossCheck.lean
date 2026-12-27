import BihLaw.Defeasible

/-!
# BIH-3753, blind cross-check (MH-2559)

Second formalization, from the claim and the corpus text only. Čl. 28 st. 1 of the Zakon o upravnim sporovima lets the court decide every
administrative dispute 'nejavno'; only a party can change that, and only in the claim or in the answer to it (st. 2, 3). The Constitution of
the Federation makes all court proceedings public and lets a law provide otherwise 'za određene izuzetne situacije' (čl. IV.C.4 tač. 5).

The law does provide otherwise, so the clause has to be read with its limit. A law may close proceedings in *certain exceptional situations*;
the clause does not give way to every law. Whether an ordinary administrative dispute is such a situation is an open term, and the theorem
assumes that it is not. If it is, there is no conflict (`no_conflict_if_exceptional`).
-/

namespace BihLaw.Findings.Bih3753CrossCheck

/-- Which procedure of the Zakon o upravnim sporovima the court conducts. -/
inductive Stage where
  /-- on the claim ('tužba'), čl. 18 to 39 -/
  | claim
  /-- on a request for extraordinary review, with its own rule: 'po pravilu, u nejavnoj sjednici' (čl. 45) -/
  | extraordinaryReview
  /-- on a claim to reopen the case, with its own rule: 'bez održavanja rasprave' (čl. 51 st. 1) -/
  | reopening
  deriving DecidableEq, Repr

/-- What a party asks for under čl. 28 st. 2. -/
inductive Request where
  | nothing
  /-- 'da prisustvuje nejavnom rješavanju' -/
  | attend
  /-- 'da se u predmetu održi javna rasprava' -/
  | publicHearing
  deriving DecidableEq, Repr

/-- One court proceeding. -/
structure Situation where
  /-- a cantonal, municipal or federal court, which exercise the judicial function in the Federation (Constitution čl. IV.C.1 st. 1) -/
  courtInFederation : Bool
  /-- the proceeding is an administrative dispute over an administrative act (čl. 8) -/
  administrativeDispute : Bool
  stage : Stage
  /-- the claim is not rejected as inadmissible (čl. 24 st. 2, 25), so the court decides the dispute itself -/
  admissible : Bool
  /-- the court establishes other facts than the administrative procedure did, 'po pravilu, na raspravi' (čl. 33 st. 2, 3) -/
  establishesFacts : Bool
  request : Request
  /-- the request is made in the claim or in the answer to it (čl. 28 st. 3) -/
  requestInTime : Bool
  /-- a ground on which the civil procedure law lets the court exclude the public: secrets, minors, public order, morals, or a hearing that
  cannot be kept in order (Zakon o parničnom postupku čl. 119; čl. 55 of the Zakon o upravnim sporovima) -/
  groundToExclude : Bool
  deriving DecidableEq, Repr

/-- How the court decides. -/
inductive Conduct where
  /-- 'nejavno', nobody but the court present -/
  | closed
  /-- 'nejavno', with the parties present -/
  | closedWithParties
  /-- after an oral hearing open to the public -/
  | openHearing
  deriving DecidableEq, Repr

/-- Open to the public, not only to the parties. -/
def IsPublic (c : Conduct) : Prop := c = .openHearing

/-- The Zakon o upravnim sporovima, at the article given. -/
def zus (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o upravnim sporovima"
    gazette := "Službene novine Federacije BiH 9/05"
    article }

/-- The Constitution of the Federation, at the article given. -/
def ustav (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

/-- 'određene izuzetne situacije' (čl. IV.C.4 tač. 5). -/
def exceptionalSituation : OpenTerm Situation :=
  { term := "određene izuzetne situacije", source := ustav "čl. IV.C.4 tač. 5"
    decidedBy := "the Constitutional Court of the Federation, when it reviews the law (čl. IV.C.10, IV.C.11)"
    why := "the Constitution does not say which situations are exceptional, nor whether a whole kind of proceedings can be one" }

/-- Čl. 28 st. 1: 'O upravnim sporovima sud rješava nejavno, po sudiji pojedincu ili na sjednici.' The court is the cantonal court (čl. 5).
Read as what the court may do, the weaker reading of 'rješava'. St. 2, a party's request to attend or for a public hearing, takes the case
out, but 'samo u tužbi ili odgovoru na tužbu' (st. 3). Čl. 33 st. 3 sends the court to a hearing, as a rule, when it establishes other
facts. -/
def closedDecision : Norm Situation Conduct where
  source := zus "čl. 28 st. 1, 3"
  enacted := 20050224
  scope s := s.courtInFederation = true ∧ s.administrativeDispute = true ∧ s.stage = .claim ∧ s.admissible = true
  exceptions :=
    [{ source := zus "čl. 28 st. 2, 3", holds := fun s => s.request ≠ .nothing ∧ s.requestInTime = true },
     { source := zus "čl. 33 st. 2, 3", holds := fun s => s.establishesFacts = true }]
  deontic := .permission fun _ c => c = .closed

/-- A law provides that the proceeding is not public: čl. 28 st. 1 where it governs, čl. 45 and 51 at their stages, or čl. 119 of the civil
procedure law. -/
def LawProvidesOtherwise (s : Situation) : Prop :=
  closedDecision.applies s ∨ (s.administrativeDispute = true ∧ s.stage ≠ .claim) ∨ s.groundToExclude = true

/-- Čl. IV.C.4 tač. 5: 'Svi sudski postupci javni su, ukoliko, za određene izuzetne situacije, zakonom nije drugačije utvrđeno.' It covers
the courts of čl. IV.C.1 st. 1: the sentence says 'svi', and čl. IV.C.1 opens the chapter with all three kinds of courts. The clause has two
conditions, a law and an exceptional situation, so it is an exception that needs both and not a `yields` to every law. -/
def publicProceedings : Norm Situation Conduct where
  source := ustav "čl. IV.C.4 tač. 5"
  scope s := s.courtInFederation = true
  exceptions :=
    [{ source := ustav "čl. IV.C.4 tač. 5", holds := fun s => LawProvidesOtherwise s ∧ exceptionalSituation.Holds s }]
  deontic := .duty fun _ c => IsPublic c

/-- A person claims before the cantonal court against a refused building permit. Neither the claim nor the answer asks for a hearing or to
attend; the court decides on the facts of the administrative procedure; nothing in the case is secret. -/
def witness : Situation :=
  { courtInFederation := true, administrativeDispute := true, stage := .claim, admissible := true, establishesFacts := false
    request := .nothing, requestInTime := false, groundToExclude := false }

theorem unsettled : ¬ Settled closedDecision publicProceedings ∧ ¬ Settled publicProceedings closedDecision :=
  unsettled_of_rank_ne (by simp [closedDecision, publicProceedings, zus, ustav]) (fun h => h) (fun h => h)

/-- Every dispute čl. 28 st. 1 governs, and not only the witness, collides unless it is an exceptional situation. -/
theorem collides_everywhere (s : Situation) (hs : closedDecision.applies s) (h : ¬ exceptionalSituation.Holds s) :
    GenuineConflictAt closedDecision publicProceedings s := by
  refine ⟨⟨hs, ⟨hs.1.1, ?_⟩, .closed, rfl, fun hc => by cases hc⟩, unsettled⟩
  intro e he hh
  simp only [publicProceedings, List.mem_singleton] at he
  subst he
  exact h hh.2

theorem witness_governed : closedDecision.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he hh
  simp only [closedDecision, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact hh.1 rfl
  · cases hh

/-- **BIH-3753.** The dispute of `witness` is not one of the 'određene izuzetne situacije' (the hypothesis). The court may decide it
'nejavno' by čl. 28 st. 1, since nobody asked otherwise in time; by čl. IV.C.4 tač. 5 the proceeding must be public. The Constitution ranks
higher, which makes the law unlawful there and does not reconcile the two. -/
theorem conflict (h : ¬ exceptionalSituation.Holds witness) : GenuineConflict closedDecision publicProceedings :=
  ⟨witness, collides_everywhere witness witness_governed h⟩

/-- Control: if an administrative dispute is an exceptional situation, čl. 28 is the law the clause speaks of and nothing collides. -/
theorem no_conflict_if_exceptional (s : Situation) (h : exceptionalSituation.Holds s) :
    ¬ GenuineConflictAt closedDecision publicProceedings s := fun hg =>
  not_genuine_of_defeated (a := closedDecision) (b := publicProceedings) (s := s)
    (Or.inr ⟨_, List.Mem.head _, Or.inl hg.1.1, h⟩) hg

/-- Control: on a party's request in the claim or the answer, čl. 28 st. 1 does not govern. -/
theorem no_conflict_on_request (s : Situation) (hr : s.request ≠ .nothing) (ht : s.requestInTime = true) :
    ¬ GenuineConflictAt closedDecision publicProceedings s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, hr, ht⟩)

/-- The constitutional rule read as if it gave way to every law, without 'za određene izuzetne situacije'. -/
def yieldingToAnyLaw : Norm Situation Conduct :=
  { publicProceedings with exceptions := [], yields := fun src => src.rank = .law }

/-- Control: only on that reading, which drops words of the Constitution, would čl. 28 be settled over it. -/
theorem settled_without_limit : Settled closedDecision yieldingToAnyLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by simp [SameRank, yieldingToAnyLaw, publicProceedings, closedDecision, zus, ustav])
  | posterior => exact absurd hp.2.1 (by simp [SameRank, yieldingToAnyLaw, publicProceedings, closedDecision, zus, ustav])
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih3753CrossCheck
