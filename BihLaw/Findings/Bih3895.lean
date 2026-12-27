import BihLaw.Defeasible

/-!
# BIH-3895: the Commission enters a capital reduction within 30 days of the request (FBiH Zakon o privrednim društvima čl. 163 st. 2), but only with proof about the creditors (čl. 166 st. 2)

Formalized in MH-84. Službene novine Federacije BiH 81/15, 75/21.

* čl. 163 st. 1: the company files the request for approval within 30 days of the decision of the general meeting. St. 2: 'Komisija je dužna donijeti odluku o zahtjevu i upisati smanjenje osnovnog kapitala u Registar emitenata u roku 30 dana od dana podnošenja
  zahtjeva iz stava (1) ovog člana, osim u slučaju iz člana 170. ovog zakona.'
* čl. 166 st. 2: 'Komisija će upisati smanjenje osnovnog kapitala u Registar emitenata samo ako je odluka skupštine o smanjenju osnovnog kapitala objavljena u skladu sa članom 161. stav (2) ovog zakona i ako društvo podnese izvještaj revizora iz člana 165.
  ovog zakona ili dokaz o sporazumu sa povjeriocima o osiguranju njihovih potraživanja.'
* čl. 164 st. 2: the creditors have 90 days to ask for security; čl. 166 st. 1: the request for the entry follows that time. This makes the case below the ordinary one; the proof does not use it.

**What is compared.** Both articles speak of one act of one body in the same words, 'upisati smanjenje osnovnog kapitala u Registar emitenata'. Both reach every reduction; the proof about the creditors is a limit on the entry ('samo ako'), so it stands in the conduct.

**Readings not taken** (controls): the missing proof as the case čl. 166 st. 2 is written for (`settled_if_missing_proof_is_condition`: then it is the narrower rule and prevails); two different entries, of the decision under čl. 163 and čl. 164 st. 1 and of the reduction
under čl. 166 (`no_collision_if_two_entries`); čl. 163 st. 2 as an order to enter only what may be granted, so that the Commission may refuse (`no_collision_if_refusal`).
-/

namespace BihLaw.Findings.Bih3895

open BihLaw

/-- A reduction of the capital of a joint-stock company on which the company filed the request of čl. 163 st. 1. Days are counted from the decision of the general meeting; none: it has not happened. -/
structure Reduction where
  /-- the request of čl. 163 st. 1 -/
  requestDay : Nat
  /-- 'slučaj iz člana 170.': the reduction withdraws shares -/
  withdrawsShares : Bool
  /-- the decision was published twice in a daily newspaper (čl. 161 st. 2) -/
  publishedDay : Option Nat
  /-- the auditor's report of čl. 165 was filed -/
  auditorReportDay : Option Nat
  /-- proof of an agreement with the creditors on security was filed -/
  agreementProofDay : Option Nat
  deriving Repr

/-- Something has happened by day `d`. -/
def By (x : Option Nat) (d : Nat) : Prop := ∃ e, x = some e ∧ e ≤ d

/-- What čl. 166 st. 2 asks for has been met by day `d`. -/
def Reduction.EntryAllowed (s : Reduction) (d : Nat) : Prop :=
  By s.publishedDay d ∧ (By s.auditorReportDay d ∨ By s.agreementProofDay d)

/-- The conduct: the day on which the Commission enters the reduction; none: it does not. -/
abbrev Entry := Option Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima", gazette := "Službene novine Federacije BiH 81/15, 75/21", article := article }

/-- Čl. 163 st. 2 (quoted above): the reduction is entered within 30 days of the request of st. 1. The case of čl. 170, which the paragraph itself takes out ('osim u slučaju iz člana 170.'), is the exception. -/
def timeLimit : Norm Reduction Entry :=
  { source := src "čl. 163 st. 2"
    enacted := 20151022
    scope := fun _ => True
    exceptions := [{ source := src "čl. 163 st. 2, čl. 170", holds := fun s => s.withdrawsShares = true }]
    deontic := .duty fun s entry => ∃ d, entry = some d ∧ d ≤ s.requestDay + 30 }

/-- Čl. 166 st. 2 (quoted above): the reduction is entered only when the decision was published and the auditor's report or the proof of an agreement was filed. -/
def creditorProof : Norm Reduction Entry :=
  { source := src "čl. 166 st. 2"
    enacted := 20151022
    scope := fun _ => True
    deontic := .duty fun s entry => ∀ d, entry = some d → s.EntryAllowed d }

/-- The meeting decides on a lower nominal value of all shares; no shares are withdrawn. The company has creditors, so no auditor can report that it has none (čl. 165 st. 1 a). It files its request on day 9. The decision is published twice by day 20. The creditors use
their 90 days, and the proof of the agreement with them is filed on day 115. -/
def witness : Reduction :=
  { requestDay := 9, withdrawsShares := false, publishedDay := some 20, auditorReportDay := none, agreementProofDay := some 115 }

theorem witness_not_allowed {d : Nat} (h : d ≤ 39) : ¬ witness.EntryAllowed d := by
  rintro ⟨_, ⟨e, he, _⟩ | ⟨e, he, hd⟩⟩
  · exact Option.noConfusion he
  · have : (115 : Nat) = e := Option.some.inj he
    omega

theorem timeLimit_governs : timeLimit.applies witness := by
  refine ⟨trivial, fun e he => ?_⟩
  simp only [timeLimit, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h

/-- By čl. 163 st. 2 the reduction of the witness must be entered by day 39; by čl. 166 st. 2 it may not be entered before day 115. -/
theorem collision : Collide timeLimit creditorProof witness := by
  refine ⟨timeLimit_governs, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  rintro entry ⟨⟨d, hd, hle⟩, h⟩
  exact witness_not_allowed hle (h d hd)

/-- The witness falls under both articles: a request under čl. 163 st. 1, no withdrawal of shares, and an entry of the reduction. One act, the same cases, and no clause that orders them. -/
theorem conflict : GenuineConflict timeLimit creditorProof :=
  ⟨witness, collision, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The reading not taken: čl. 166 st. 2 as a ban for the reductions whose proof is still missing when the 30 days end. -/
def banWithoutProof : Norm Reduction Entry :=
  { creditorProof with
    scope := fun s => ¬ s.EntryAllowed (s.requestDay + 30) }

/-- A reduction with everything filed on the day of the request. -/
def ready : Reduction :=
  { requestDay := 25, withdrawsShares := false, publishedDay := some 20, auditorReportDay := some 25, agreementProofDay := none }

theorem ready_allowed : ready.EntryAllowed (ready.requestDay + 30) :=
  ⟨⟨20, rfl, by decide⟩, Or.inl ⟨25, rfl, by decide⟩⟩

/-- Then it is the narrower rule of the same act and prevails. -/
theorem settled_if_missing_proof_is_condition : Settled banWithoutProof timeLimit :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, ready, trivial, fun h => h ready_allowed⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two entries of the other reading: the decision of the meeting (čl. 164 st. 1, 'upisa odluke') and, later, the reduction. -/
structure TwoEntries where
  decision : Entry
  reduction : Entry

/-- If čl. 163 st. 2 speaks of the entry of the decision and čl. 166 st. 2 of that of the reduction, one course of events honours both, whatever the reduction. -/
theorem no_collision_if_two_entries (s : Reduction) :
    ∃ c : TwoEntries, (∃ d, c.decision = some d ∧ d ≤ s.requestDay + 30) ∧ ∀ d, c.reduction = some d → s.EntryAllowed d :=
  ⟨{ decision := some s.requestDay, reduction := none }, ⟨_, rfl, by omega⟩, fun _ h => Option.noConfusion h⟩

/-- If the Commission may answer the request within the 30 days by refusing it, it honours both by entering nothing. -/
theorem no_collision_if_refusal (s : Reduction) :
    ∃ c : Entry, (c = none ∨ ∃ d, c = some d ∧ d ≤ s.requestDay + 30) ∧ ∀ d, c = some d → s.EntryAllowed d :=
  ⟨none, Or.inl rfl, fun _ h => Option.noConfusion h⟩

/-- Where the proof is there in time, both are honoured: the articles collide only in the cases without it. -/
theorem no_collision_when_ready : ¬ Collide timeLimit creditorProof ready := by
  rintro ⟨_, _, h⟩
  refine h (some 25) ⟨⟨25, rfl, by decide⟩, fun d hd => ?_⟩
  have : (25 : Nat) = d := Option.some.inj hd
  subst this
  exact ⟨⟨20, rfl, by decide⟩, Or.inl ⟨25, rfl, by decide⟩⟩

end BihLaw.Findings.Bih3895
