import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0780: how long the federal minister's urgent interim decision in a conflict of competence binds the HNK Ministry of Internal Affairs: 'do odluke Vlade Federacije' (Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona čl. 8) vs until the Constitutional Court of the Federation decides the conflict (Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine čl. 6 st. 1–2)

Formalized in MH-793.

HNK law (Službene novine Hercegovačko-neretvanskog kantona 2/98 … 12/25; čl. 8 as in the Ministry's unofficial
consolidated text), čl. 8: 'U slučaju sukoba nadležnosti između Ministarstva i Federalnog ministarstva, ako je neophodno
hitno postupanje, do odluke Vlade Federacije, primjenjivat će se odluka koju donose ministar unutrašnjih poslova
Federacije Bosne i Hercegovine'.

Federal law (Službene novine Federacije BiH 81/14), čl. 6 st. 1: 'U slučaju sukoba nadležnosti u obavljanju poslova iz
člana 3. st. (2) i (3) ovog zakona između Federalnog ministarstva i kantonalnog ministarstva, Ustavni sud Federacije
Bosne i Hercegovine riješit će to svojom odlukom.' st. 2: 'Ako je potrebno hitno postupiti radi sprečavanja nastanka
neotklonjivih štetnih posljedica, do odluke Ustavnog suda Federacije Bosne i Hercegovine primjenjivat će se odluka koju
donese ministar.'

## Reading

* **Conduct.** Which of the two ministries the HNK Ministry treats as competent for the disputed task. Each decision
  (the minister's, the Court's) assigns the task to one of them.
* **The Court's decision binds.** Čl. 6 st. 1 lets the Court resolve the conflict; Ustav Federacije Bosne i Hercegovine
  čl. IV.C.10 st. 1 tač. b gives it disputes 'između kantona i federalne vlasti', and čl. IV.C.12 tač. a: 'Sve strane u
  sporu moraju poštovati tu odluku'.
* **Open: does čl. 8 still apply once the Court has decided?** Its only stated end is the Government's decision, which
  speaks for yes. But it governs 'u slučaju sukoba nadležnosti', and one may say that the Court's decision ends the
  conflict, and with it the case of čl. 8. The act does not say. The term is an `OpenTerm`, needed only after a decision
  of the Court; `no_collision_if_conflict_ended` shows that on the other reading nothing collides.
* **Open: urgency** ('ako je neophodno hitno postupanje'), which the federal minister judges.
* **No clause of the HNK law yields.** Čl. 7 st. 1 (the Ministry 'neposredno primjenjuje zakone i druge propise koji su
  obavezujući u cijeloj Federaciji' in shared tasks) binds it to the federal law and orders no provision of its own act
  behind it. Čl. 79 st. 4 sends only 'Pitanja koja nisu regulisana ovim Zakonom' to federal laws; čl. 8 regulates this
  one. Two legal orders, no yielding clause: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0780

/-- The two ministries that may claim a task. -/
inductive Ministry where
  /-- Ministarstvo unutrašnjih poslova Hercegovačko-neretvanskog kantona. -/
  | cantonal
  /-- Federalno ministarstvo unutrašnjih poslova. -/
  | federal
  deriving Repr, DecidableEq

/-- A conflict of competence that arose between the HNK Ministry and the Federal Ministry over one task. Each decision,
if taken, names the ministry it assigns the task to. -/
structure Dispute where
  /-- The task is one of čl. 3 st. 2 or 3 of the federal law (shared competence). -/
  sharedTask : Bool
  /-- The federal minister's interim decision. -/
  ministerDecision : Option Ministry
  /-- A decision of the Government of the Federation on the conflict. -/
  governmentDecision : Option Ministry
  /-- The decision of the Constitutional Court of the Federation on the conflict. -/
  courtDecision : Option Ministry
  deriving Repr

def hnkSource : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25",
    article := "čl. 8" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 81/14",
    article := "čl. 6 st. 1–2" }

/-- 'ako je neophodno hitno postupanje' (HNK čl. 8). -/
def urgent : OpenTerm Dispute :=
  { term := "ako je neophodno hitno postupanje"
    source := hnkSource
    decidedBy := "the federal minister of internal affairs taking the interim decision, under court review"
    why := "the law gives no criteria for when urgent action is necessary" }

/-- 'U slučaju sukoba nadležnosti' (HNK čl. 8), after the Constitutional Court has decided: `Holds s` says that the case
is still one of a conflict of competence in the sense of čl. 8, as long as the Government has not decided. -/
def stillConflict : OpenTerm Dispute :=
  { term := "U slučaju sukoba nadležnosti"
    source := hnkSource
    decidedBy := "the HNK Ministry of Internal Affairs applying the article, under court review"
    why := "the article names only the Government's decision as the end of the interim decision and does not say whether a decision of the Constitutional Court ends the conflict it speaks of" }

/-- HNK čl. 8.

Conditions encoded: a conflict of competence between the two ministries over any task (the situation type), still one
after a decision of the Court (open); urgent action necessary (open); the federal minister has decided; the Government of
the Federation has not ('do odluke Vlade Federacije'). Compliant: the minister's assignment is applied. -/
def hnkInterim : Norm Dispute Ministry :=
  { source := hnkSource
    scope := fun s => (s.courtDecision = none ∨ stillConflict.Holds s) ∧ urgent.Holds s ∧
      s.ministerDecision ≠ none ∧ s.governmentDecision = none
    deontic := .duty fun s c => s.ministerDecision = some c }

/-- FBiH čl. 6 st. 1, with the end st. 2 sets to the interim decision ('do odluke Ustavnog suda').

Conditions encoded: the conflict concerns a task of čl. 3 st. 2 or 3; the Court has decided. Compliant: the Court's
assignment is applied. Not encoded here: in an administrative procedure the Zakon o upravnom postupku čl. 28 tač. 4 gives such
conflicts to the Vrhovni sud Federacije; the cross-check (MH-1134) takes them out as an exception, and the witness is to be
read as a task outside such a procedure. -/
def fbihCourt : Norm Dispute Ministry :=
  { source := fbihSource
    scope := fun s => s.sharedTask = true ∧ s.courtDecision ≠ none
    deontic := .duty fun s c => s.courtDecision = some c }

/-- Witness (a hypothetical case): both ministries claim a task in the implementation of the rules on personal names, a
shared task (FBiH čl. 3 st. 2 'osobno ime'; HNK čl. 2 tač. 6 'ličnim imenima'). The federal minister urgently assigns it
to the Federal Ministry; the Constitutional Court then decides that the HNK Ministry is competent; the Government of the
Federation has decided nothing. -/
def witness : Dispute :=
  { sharedTask := true, ministerDecision := some .federal, governmentDecision := none,
    courtDecision := some .cantonal }

/-- In the witness, if the case was urgent and is still one of čl. 8, the HNK law keeps the minister's assignment to the
Federal Ministry in force, because the Government has not decided, while the federal law has replaced it with the Court's
assignment to the HNK Ministry. The HNK Ministry cannot follow both. Different legal orders and no yielding clause:
genuine. -/
theorem conflict (h : Determined [urgent, stillConflict] witness) :
    GenuineConflict hnkInterim fbihCourt := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl
      ⟨Or.inr (h stillConflict (by simp)), h urgent (by simp), by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have e1 : Ministry.federal = c := Option.some.inj h1
  have e2 : Ministry.cantonal = c := Option.some.inj h2
  exact Ministry.noConfusion (e1.trans e2.symm)

/-- On the other reading of 'sukob nadležnosti' (the Court's decision ends the conflict, and čl. 8 with it) nothing
collides, in any situation. -/
theorem no_collision_if_conflict_ended (s : Dispute) (h : ¬ stillConflict.Holds s) :
    ¬ Collide hnkInterim fbihCourt s := by
  intro ⟨⟨⟨hc, _⟩, _⟩, ⟨⟨_, hd⟩, _⟩, _⟩
  exact hc.elim hd h

/-- Control: where the Court confirms the minister's assignment, both norms can be followed. -/
theorem no_collision_if_confirmed (s : Dispute) (h : s.ministerDecision = s.courtDecision) :
    ¬ Collide hnkInterim fbihCourt s := by
  intro ⟨_, ⟨⟨_, hd⟩, _⟩, hclash⟩
  cases hk : s.courtDecision with
  | none => exact hd hk
  | some c => exact hclash c ⟨h.trans hk, hk⟩

/-- Control: once the Government has decided, čl. 8 no longer prescribes the interim decision. -/
theorem no_collision_after_government (s : Dispute) (h : s.governmentDecision ≠ none) :
    ¬ Collide hnkInterim fbihCourt s :=
  fun hc => h hc.1.1.2.2.2

/-- Control: outside the shared tasks the federal article does not apply (as in BIH-0404). -/
theorem no_collision_other_task (s : Dispute) (h : s.sharedTask = false) :
    ¬ Collide hnkInterim fbihCourt s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

end BihLaw.Findings.Bih0780
