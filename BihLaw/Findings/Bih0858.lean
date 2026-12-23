import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0858 (rejected): sanction for a severe breach of 20 points (čl. 103 st. 1 tač. l, m) by a Kanton Sarajevo police officer, with intent or gross negligence and no mitigating circumstance: mandatory termination (Zakon o policijskim službenicima Kantona Sarajevo čl. 108 st. 6) vs a fine at most in the table of sanctions by points (čl. 108 st. 3 tač. d)

Formalized in MH-825. Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19,
39/20, 18/26):

* čl. 103 st. 2: the severe breaches of st. 1 'stepenuju se bodovima': tač. a–c 5 points, d–g 10, h–k 15, 'povrede iz
  tačke l) i m) - 20 bodova', n–u 25, v–hh 30.
* čl. 108 st. 3: 'Novčana kazna za teže povrede službene dužnosti, te prestanak radnog odnosa izriču se kako slijedi:' and a
  row for each band of points: 5–9, 10–14, 15–19 and 20–24 fines between a minimum and a maximum ('d) za 20 do 24 kaznenih
  bodova minimalna kazna, umanjenje osnovne jednomjesečne plaće od 20% na period od pet mjeseci, odnosno maksimalna kazna,
  umanjenje osnovne jednomjesečne plaće od 30% na period od šest mjeseci'), 'e) za 25 ili više kaznenih bodova' from a fine
  to 'prestanak radnog odnosa'.
* čl. 108 st. 6: 'Disciplinska sankcija prestanka radnog odnosa obavezno se izriče za teže povrede službene dužnosti iz
  člana 103. stav (1) tač. od l) do hh) ovog zakona, ako je povreda učinjena sa umišljajem ili uslijed krajnje nepažnje, a
  nisu utvrđene olakšavajuće okolnosti u prilog policijskom službeniku.'

**Why the finding is rejected.** For a breach l) or m) so committed the two paragraphs prescribe different sanctions
(`collide`), but st. 6 is the special rule. St. 3 is one paragraph with one lead-in: it says how the sanctions for severe
breaches, all of them, are measured, by points alone. St. 6 takes out of those breaches the ones of tač. l) to hh) committed
with intent or gross negligence and without mitigation, and says that for them termination 'obavezno se izriče'. Every case
of st. 6 is a case of st. 3 and not the reverse, so within one act *lex specialis* settles the pair (`settled`). The text
confirms that st. 6 is meant to reach 20 points: it names tač. l) as its first point, and l) and m) are the whole 20-point
group, so on the other reading that naming would have no effect.

**What the rejection rests on.** The candidate set st. 6 against row d) alone. Cut out so, the row (20 to 24 points, any
fault) and st. 6 (also 25 and 30 points) cross, and no rule would order them (`genuine_against_row_alone`). The crossing
comes only from st. 6 being written once for three groups of points: its part for the 20-point group lies strictly within
row d) (`settled_within_row`), so the row-by-row reading leads to the same result once both are compared for the same breaches.
BIH-0394 differs: there neither paragraph is the general rule for all breaches, and each is limited to its own case.

Modelling choices.
* One case: the breach by which the sanction is fixed (st. 5: with several breaches of one event, the one with most points).
* Not modelled: the suspension of promotion that st. 4 adds from 20 points (a further measure, the same for both
  paragraphs), and st. 7 (60 points collected in five years), which concerns other cases (BIH-0859).
* `mitigation`: whether the disciplinary commission established mitigating circumstances, a fact of the record ('nisu
  utvrđene'). `settled` does not depend on how it is determined.
* Amounts: percentage of the basic monthly salary and months, each between the row's minimum and maximum.
-/

namespace BihLaw.Findings.Bih0858

/-- A breach of duty, by the groups of points of čl. 103 st. 2; `minor` is a breach of čl. 102. -/
inductive Breach where
  | minor
  | aToC
  | dToG
  | hToK
  | lOrM
  | nToU
  | vToHh
  deriving Repr, DecidableEq

/-- čl. 103 st. 2 (a minor breach carries no points). -/
def Breach.points : Breach → Nat
  | .minor => 0
  | .aToC => 5
  | .dToG => 10
  | .hToK => 15
  | .lOrM => 20
  | .nToU => 25
  | .vToHh => 30

/-- The officer's fault: 'umišljaj', 'krajnja nepažnja', or a lesser degree. -/
inductive Fault where
  | intent
  | grossNegligence
  | lesser
  deriving Repr, DecidableEq

/-- A disciplinary case in which the officer is found responsible. -/
structure Case where
  breach : Breach
  fault : Fault
  /-- Mitigating circumstances were established in the officer's favour. -/
  mitigation : Bool
  deriving Repr

/-- The sanction imposed: a cut of the basic monthly salary, or termination of employment. -/
inductive Sanction where
  | fine (percent months : Nat)
  | termination
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article }

/-- A fine between the minimum and the maximum of a row. -/
def FineWithin (p₁ m₁ p₂ m₂ : Nat) : Sanction → Prop
  | .fine p m => p₁ ≤ p ∧ p ≤ p₂ ∧ m₁ ≤ m ∧ m ≤ m₂
  | .termination => False

/-- The rows of čl. 108 st. 3, tač. a to e, by points. In tač. e the range runs from the fine of 20% for six months up to
termination. -/
def tableAllows (points : Nat) (x : Sanction) : Prop :=
  if points < 10 then FineWithin 15 2 15 3 x
  else if points < 15 then FineWithin 15 3 20 4 x
  else if points < 20 then FineWithin 20 4 30 5 x
  else if points < 25 then FineWithin 20 5 30 6 x
  else match x with
    | .fine p m => 20 ≤ p ∧ 6 ≤ m
    | .termination => True

/-- čl. 108 st. 3 (quoted above), the whole table. Conditions encoded: a severe breach (from five points). Compliant: a
sanction within the row of its points. -/
def table : Norm Case Sanction :=
  { source := src "čl. 108 st. 3"
    scope := fun s => 5 ≤ s.breach.points
    deontic := .duty fun s x => tableAllows s.breach.points x }

/-- čl. 108 st. 6 (quoted above). Conditions encoded: a breach of čl. 103 st. 1 tač. l to hh; intent or gross negligence;
no mitigating circumstances established. Compliant: termination. -/
def mandatory : Norm Case Sanction :=
  { source := src "čl. 108 st. 6"
    scope := fun s => (s.breach = .lOrM ∨ s.breach = .nToU ∨ s.breach = .vToHh) ∧
      (s.fault = .intent ∨ s.fault = .grossNegligence) ∧ s.mitigation = false
    deontic := .duty fun _ x => x = .termination }

/-- An officer intentionally conceals that a colleague used a firearm unlawfully (tač. l); no mitigating circumstance. -/
def witness : Case := { breach := .lOrM, fault := .intent, mitigation := false }

/-- Both paragraphs cover the witness: st. 6 prescribes termination, the row of 20 points a fine. -/
theorem collide : Collide mandatory table witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (show 5 ≤ 20 by decide),
    fun x ⟨h1, h2⟩ => by
      have h1' : x = .termination := h1
      subst h1'
      exact h2⟩

/-- Every case of st. 6 is a severe breach under the table; a five-point breach is under the table only. -/
theorem moreSpecific : MoreSpecific mandatory table := by
  refine ⟨?_, ⟨{ breach := .aToC, fault := .lesser, mitigation := false }, show 5 ≤ 5 by decide, ?_⟩⟩
  · intro s ⟨hb, _⟩
    show 5 ≤ s.breach.points
    rcases hb with hb | hb | hb <;> rw [hb] <;> decide
  · intro ⟨hb, _⟩
    rcases hb with hb | hb | hb <;> exact Breach.noConfusion hb

/-- St. 6 is the special rule of the same article: settled over the table by *lex specialis*. -/
theorem settled : Settled mandatory table :=
  settled_specialis_within_act rfl rfl rfl moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So no case is a genuine conflict between them: the rejection of BIH-0858. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt mandatory table s :=
  fun _ => not_genuine_of_settled (Or.inl settled)

/-! ## The row-by-row reading -/

/-- Row d of the table read as a norm of its own (20 to 24 points). -/
def rowD : Norm Case Sanction :=
  { source := src "čl. 108 st. 3 tač. d"
    scope := fun s => 20 ≤ s.breach.points ∧ s.breach.points ≤ 24
    deontic := .duty fun _ x => FineWithin 20 5 30 6 x }

/-- What the rejection rests on: against row d alone the conditions of st. 6 cross (it also covers 25 and 30 points; the row
also covers lesser fault), and the collision would be genuine. -/
theorem genuine_against_row_alone : GenuineConflict mandatory rowD := by
  refine ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl (show 20 ≤ 20 ∧ 20 ≤ 24 by decide), ?_⟩, ?_⟩
  · intro x ⟨h1, h2⟩
    have h1' : x = .termination := h1
    subst h1'
    exact h2
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { breach := .nToU, fault := .intent, mitigation := false })
        ⟨Or.inr (Or.inl rfl), Or.inl rfl, rfl⟩ (show ¬ (20 ≤ 25 ∧ 25 ≤ 24) by decide))
      (not_moreSpecific_of (t := { breach := .lOrM, fault := .lesser, mitigation := false })
        (show 20 ≤ 20 ∧ 20 ≤ 24 by decide) ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    intro ⟨_, hf, _⟩
    rcases hf with hf | hf <;> exact Fault.noConfusion hf

/-- St. 6 for the breaches of the 20-point group only (tač. l and m), which it names. -/
def mandatoryLM : Norm Case Sanction :=
  { mandatory with scope := fun s => mandatory.scope s ∧ s.breach = .lOrM }

/-- Compared for the same breaches, st. 6 is the special rule against row d too: the crossing above comes only from st. 6
being written once for three groups of points. -/
theorem settled_within_row : Settled mandatoryLM rowD := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨?_, ⟨{ breach := .lOrM, fault := .lesser, mitigation := false }, show 20 ≤ 20 ∧ 20 ≤ 24 by decide, ?_⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro s ⟨_, hb⟩
    show 20 ≤ s.breach.points ∧ s.breach.points ≤ 24
    rw [hb]; decide
  · intro ⟨⟨_, hf, _⟩, _⟩
    rcases hf with hf | hf <;> exact Fault.noConfusion hf

end BihLaw.Findings.Bih0858
