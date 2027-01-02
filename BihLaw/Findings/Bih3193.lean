import BihLaw.Patterns.Numeric

/-!
# BIH-3193: judge or prosecutor whose permanent loss of the capacity to work is proved by medical documents: the term ends (Zakon o VSTV čl. 88 st. 1 tač. f, st. 4) vs the Council decides on it only on a final decision of another body (Poslovnik VSTV čl. 117 st. 2)

Formalized in MH-2198.

* Zakon čl. 88 st. 1: 'Mandat sudije ili tužioca prestaje: … f) ako se dokaže na osnovu medicinske dokumentacije da je trajno izgubio radnu sposobnost za vršenje dužnosti sudije ili tužioca.' St. 4: 'Mandat sudije ili tužioca iz tač. (e) i (f)
  ističe na dan koji utvrdi Vijeće'.
* Poslovnik čl. 117 st. 2: 'Odluku o prestanku mandata iz razloga navedenih u članu 88. stav (1) tačka f) Zakona, Vijeće donosi na osnovu pravomoćne odluke nadležnog organa o trajnom gubitku radne sposobnosti odnosno sposobnosti za vršenje
  dužnosti sudije ili tužioca.'

**Is čl. 117 st. 2 only about how the proof is brought?** The law names the means of proof, medical documents, and leaves the day to the Council. The rules ask for something else: a decision of another body, and a final one. While no such
procedure was started, or an appeal is pending, documents that prove the loss are not enough. That is a further condition of the end of the term, not a form of the same proof. It is an inference: if the loss counted as proved only once the
competent body has finally found it, nothing would collide (`apart_if_proved_by_decision`).

**Must the Council act at once?** The law sets no time limit, but 'prestaje' makes the end of the term the consequence of the proof, and the Council only sets its day. So the Council may not refuse the decision for want of something the law does
not ask. If it were free to wait, nothing would collide (`apart_if_free_to_wait`).

**'Dokaže'** is a finding of fact, not an open standard: the witness is a case where the documents prove the loss.

**Priority.** The rules of procedure are a bylaw adopted under the law (čl. 16 and 62 of the law). *Lex superior* names the law as the norm to apply (`law_prevails`) and does not settle the collision (`unsettled_of_rank_ne`).
Neither article gives way to the other.
-/

namespace BihLaw.Findings.Bih3193

open BihLaw

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

def lawOnCouncil (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- A case before the Council on the end of a judge's or prosecutor's term for lost capacity (čl. 88 st. 1 tač. f). -/
structure Case where
  /-- the medical documents before the Council prove that the capacity for the office is permanently lost -/
  provedByDocuments : Bool
  /-- the competent body has found the loss in a decision that is final -/
  finalDecision : Bool
  deriving DecidableEq, Repr

/-- What the Council does with the case as it stands. -/
inductive Step where
  /-- decides that the term ends and sets the day -/
  | endsTerm
  /-- makes no such decision, for want of a further paper -/
  | waits
  deriving DecidableEq, Repr

/-- Čl. 117 st. 2 (quoted above). Condition: a case of čl. 88 st. 1 tač. f. Compliant: the term is ended only on a final decision of the competent body. -/
def onlyOnFinalDecision : Norm Case Step :=
  { source := rules "čl. 117 st. 2"
    scope := fun _ => True
    deontic := .duty fun c x => x = .endsTerm → c.finalDecision = true }

/-- Čl. 88 st. 1 tač. f, st. 4 (quoted above). Condition: the medical documents prove the permanent loss. Compliant: the Council ends the term and sets the day. -/
def endsOnProof : Norm Case Step :=
  { source := lawOnCouncil "čl. 88 st. 1 tač. f, st. 4"
    scope := fun c => c.provedByDocuments = true
    deontic := .duty fun _ x => x = .endsTerm }

def noDecisionYet : Case := { provedByDocuments := true, finalDecision := false }

theorem rules_apply : onlyOnFinalDecision.applies noDecisionYet := Norm.applies_of_no_exceptions rfl trivial
theorem law_applies : endsOnProof.applies noDecisionYet := Norm.applies_of_no_exceptions rfl rfl

/-- Witness: the medical documents prove that a judge has permanently lost the capacity for the office; no other body has finally decided on it. The law has the Council end the term, the rules of procedure forbid it to. -/
theorem conflict : GenuineConflict onlyOnFinalDecision endsOnProof :=
  ⟨noDecisionYet, ⟨rules_apply, law_applies, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1 h2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails endsOnProof onlyOnFinalDecision noDecisionYet :=
  (superior_beats_posterior (a := endsOnProof) (b := onlyOnFinalDecision) rfl (by decide) (fun h => h) (fun h => h) law_applies rules_apply).2

/-- Control: once the competent body has finally decided, both are kept. -/
theorem apart_with_final_decision (c : Case) (h : c.finalDecision = true) : ¬ Collide onlyOnFinalDecision endsOnProof c :=
  fun hc => hc.2.2 .endsTerm ⟨fun _ => h, rfl⟩

/-- The law on a reading not taken: the loss is proved only by the final decision of the competent body. -/
def endsOnProofByDecision : Norm Case Step :=
  { endsOnProof with scope := fun c => c.provedByDocuments = true ∧ c.finalDecision = true }

/-- Control: on that reading nothing collides. -/
theorem apart_if_proved_by_decision (c : Case) : ¬ Collide onlyOnFinalDecision endsOnProofByDecision c :=
  fun h => h.2.2 .endsTerm ⟨fun _ => h.2.1.1.2, rfl⟩

/-- The law on the other reading not taken: the Council may choose when to decide. -/
def endsWhenCouncilDecides : Norm Case Step :=
  { endsOnProof with deontic := .duty fun _ _ => True }

/-- Control: on that reading the Council waits and keeps both. -/
theorem apart_if_free_to_wait (c : Case) : ¬ Collide onlyOnFinalDecision endsWhenCouncilDecides c :=
  fun h => h.2.2 .waits ⟨(fun e => nomatch e), trivial⟩

end BihLaw.Findings.Bih3193
