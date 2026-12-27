import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3867: defendant who asked for a court decision on an order and misses the hearing: decision on the evidence (RS čl. 187 st. 1) vs the order declared final (čl. 188 st. 1, 2)

Formalized in MH-103. Act: Zakon o prekršajima Republike Srpske (Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23; the corpus's
consolidation, not an official one). One act, so `enacted` is left out: it decides nothing.

* Čl. 187 st. 1: 'Ako na pretres koji je zakazan na osnovu zahtjeva za pokretanje prekršajnog postupka i zahtjeva za sudsko odlučivanje ne dođe
  okrivljeni koji je uredno pozvan i ne opravda izostanak, ili okrivljeni koji je pismenim izjašnjenjem prihvatio odgovornost, sud će, na osnovu
  dokaza …, donijeti odluku u odsustvu okrivljenog.' The words 'i zahtjeva za sudsko odlučivanje' came with 90/23.
* Čl. 188 st. 1: 'Ako na pretres, koji je zakazan na osnovu zahtjeva za sudsko odlučivanje, ne dođe okrivljeni, smatraće se da je prihvatio odgovornost
  za prekršaj propuštanjem.' St. 2: 'U slučaju iz stava 1. ovog člana sud će rješenjem utvrditi da je prekršajni nalog konačan i izvršan danom
  donošenja rješenja, zbog propuštanja pojavljivanja okrivljenog.'
* Čl. 189 st. 1 (the issuer's representative, duly summoned, is absent: proceedings end) and čl. 190 (both are absent) take their cases out of both.

'I' in čl. 187 joins two kinds of hearing: proceedings start either by an order or by a request (čl. 147), so no hearing rests on both.

**Priority.** As written the conditions cross: čl. 187 also covers a hearing on a request to open proceedings, čl. 188 also a defendant who was not duly
summoned or has an excuse. The act has no clause on which article goes first, and čl. 134 st. 1 names both outcomes side by side. Two other ways to
compare give opposite results, and no words of the act choose between them:
* čl. 187 taken apart by kind of hearing is narrower than čl. 188 and prevails (`settled_if_split`); čl. 188 would then keep only the defendants with an
  excuse or without a due summons, those least at fault;
* čl. 188 read with a due summons and no excuse is narrower than čl. 187 and prevails (`settled_if_summons_implied`); the words 90/23 added would then
  keep only the defendant who accepted responsibility in writing.

Modelling choices.
* Conduct: how the court ends the case at that hearing. A decision on the evidence can acquit or set another penalty; a ruling that the order is final does neither.
* 'Ne opravda izostanak': the witness gives no reason at all, so nothing has to be judged.
* Juveniles are outside: no order is issued to them (čl. 73 st. 3) and they are not tried in absence (čl. 80 st. 1).
-/

namespace BihLaw.Findings.Bih3867

open BihLaw

/-- A hearing the defendant did not attend. -/
structure Hearing where
  /-- Scheduled on a request for a court decision on an order; otherwise on a request to open proceedings (čl. 147). -/
  onOrder : Bool
  summoned : Bool
  /-- The defendant justified the absence. -/
  excused : Bool
  /-- Accepted responsibility in a written statement. -/
  accepted : Bool
  /-- The representative of the applicant or of the issuer of the order is there. -/
  issuerPresent : Bool
  deriving DecidableEq, Repr

inductive Outcome where
  /-- a decision on the evidence, in absence -/
  | decision
  /-- a ruling that the order is final and enforceable -/
  | orderFinal
  | discontinued
  deriving DecidableEq, Repr

def zp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

/-- Čl. 189 st. 1, čl. 190 st. 1 and 2: the other side is absent too. -/
def issuerAbsent : Exception Hearing := { source := zp "čl. 189 st. 1, čl. 190", holds := fun h => h.issuerPresent = false }

/-- Čl. 187 st. 1 (quoted above). Conditions encoded: the defendant is absent (the type); either kind of hearing; duly summoned and without an excuse, or
responsibility accepted in writing. Compliant: a decision on the evidence. -/
def decideInAbsence : Norm Hearing Outcome :=
  { source := zp "čl. 187 st. 1"
    scope := fun h => (h.summoned = true ∧ h.excused = false) ∨ h.accepted = true
    exceptions := [issuerAbsent]
    deontic := .duty fun _ o => o = .decision }

/-- Čl. 188 st. 1 and 2 (quoted above). Conditions encoded: the defendant is absent (the type); the hearing was scheduled on a request for a court
decision. The article names no summons and no excuse. Compliant: a ruling that the order is final. -/
def declareFinal : Norm Hearing Outcome :=
  { source := zp "čl. 188 st. 1, 2"
    scope := fun h => h.onOrder = true
    exceptions := [issuerAbsent]
    deontic := .duty fun _ o => o = .orderFinal }

/-- Asked in time for a court decision on an order, duly summoned, stays away without giving a reason; the issuer's representative is there. -/
def staysAway : Hearing := ⟨true, true, false, false, true⟩

/-- Witness: `staysAway`. Čl. 187 st. 1 names this hearing and this defendant and has the court decide on the evidence; čl. 188 names the same hearing and an
absent defendant and has the court declare the order final. -/
theorem conflict : GenuineConflict decideInAbsence declareFinal := by
  refine ⟨staysAway, ⟨⟨Or.inl ⟨rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, true, false, false, true⟩) (Or.inl ⟨rfl, rfl⟩) (fun e => Bool.noConfusion e))
      (not_moreSpecific_of (t := ⟨true, true, true, false, true⟩) rfl (by simp [decideInAbsence]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [decideInAbsence, issuerAbsent, staysAway]
  · simp [declareFinal, issuerAbsent, staysAway]
  · intro o ⟨h₁, h₂⟩
    exact Outcome.noConfusion (h₁.symm.trans h₂)

/-- Control: before 90/23 čl. 187 st. 1 spoke only of a hearing on a request to open proceedings, and the two articles divided the cases. -/
def decideBefore2023 : Norm Hearing Outcome :=
  { decideInAbsence with scope := fun h => h.onOrder = false ∧ decideInAbsence.scope h }

theorem no_conflict_before_2023 : ¬ GenuineConflict decideBefore2023 declareFinal := by
  rintro ⟨h, hg⟩
  have h₁ : h.onOrder = false := hg.1.1.1.1
  have h₂ : h.onOrder = true := hg.1.2.1.1
  rw [h₁] at h₂
  cases h₂

/-- Control: where the issuer's representative is absent too, neither article governs. -/
theorem no_collision_if_issuer_absent (h : Hearing) (ha : h.issuerPresent = false) : ¬ Collide decideInAbsence declareFinal h :=
  not_collide_of_defeated_left ⟨issuerAbsent, List.Mem.head _, ha⟩

/-- Čl. 187 st. 1 for the hearing on an order alone. -/
def decideOnOrder : Norm Hearing Outcome :=
  { decideInAbsence with scope := fun h => h.onOrder = true ∧ decideInAbsence.scope h }

/-- Čl. 188 read with a due summons and without an excuse. -/
def declareFinalIfSummoned : Norm Hearing Outcome :=
  { declareFinal with scope := fun h => h.onOrder = true ∧ h.summoned = true ∧ h.excused = false }

/-- First reading not taken: čl. 187 compared by kind of hearing. Then it is the narrower rule, and the court decides on the evidence. -/
theorem settled_if_split : Settled decideOnOrder declareFinal :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, true, true, false, true⟩, rfl, by simp [decideOnOrder, decideInAbsence]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Second reading not taken: čl. 188 presupposes a due summons and no excuse. Then it is the narrower rule, and the order becomes final. -/
theorem settled_if_summons_implied : Settled declareFinalIfSummoned decideInAbsence :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h.2, ⟨false, true, false, false, true⟩, Or.inl ⟨rfl, rfl⟩, fun e => Bool.noConfusion e.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3867
