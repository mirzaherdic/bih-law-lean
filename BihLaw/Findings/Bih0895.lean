import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0895 (rejected): sanction for a severe breach of 20 points (čl. 109 st. 1 tač. l, m; on the printed 'i)' also i, j, k, 15 points) by a Kanton 10 police officer, with intent or gross negligence and no mitigating circumstance: mandatory termination (Zakon o policijskim službenicima Kantona 10 čl. 114 st. 6) vs a fine at most in the table of sanctions by points (čl. 114 st. 3)

Formalized in MH-834; the Kanton 10 counterpart of BIH-0858 (Sarajevo, MH-825), decided the same way. Zakon o policijskim
službenicima Kantona 10 (Narodne novine Hercegbosanske županije 11/23):

* čl. 109 st. 2: the severe breaches of st. 1 'stupnjuju se bodovima': tač. a–c 5 points, d–g 10, h–k 15, 'povrede iz točki
  I) i m) - 20 bodova' ('I)' as printed, for 'l)'), n–u 25, v–hh 30.
* čl. 114 st. 3: 'Novčana kazna za teže povrede službene dužnosti te prestanak radnoga odnosa izriču se prema sljedećoj
  tablici:' with a row for each band of points and its 'Minimalna sankcija' and 'Maksimalna sankcija' (percentage of the
  basic monthly salary, months): 5–9 (15% for 2; 15% for 3), 10–14 (15% for 3; 20% for 4), 15–19 (20% for 4; 30% for 5),
  20–24 (20% for 5; 30% for 6), 'od 25 ili više' (20% for 6; 'Prestanak radnog odnosa').
* čl. 114 st. 6: 'Stegovna sankcija prekida radnog odnosa obvezno se izriče za teže povrede službene dužnosti iz članka
  109. stavka (1) točke i), do hh). ovoga Zakona, ako je povreda počinjena s namjerom ili uslijed krajnje nepažnje, a nisu
  utvrđene olakotne okolnosti u prilog policijskom službeniku.' ('Prekid radnog odnosa' is read as the 'prestanak radnog
  odnosa' of st. 2 tač. c: the law knows no other such sanction.)

**Why the finding is rejected.** For a breach l) or m) so committed the two paragraphs prescribe different sanctions
(`collide`), but st. 6 is the special rule. St. 3 is one paragraph with one lead-in: it says how the sanctions for severe
breaches, all of them, are measured, by points alone. St. 6 takes out of those breaches the ones from the first letter it
names to hh) committed with intent or gross negligence and without mitigation, and says that for them termination 'obvezno
se izriče'. Every case of st. 6 is a case of st. 3 and not the reverse, so within one act *lex specialis* settles the pair
(`settled`). The text confirms that st. 6 is meant to reach rows whose maximum is a fine: on either reading of its first
letter it names breaches below 25 points, and if the table prevailed for them that naming would have no effect.

**The printed 'i)'.** Read as printed, st. 6 starts at tač. i) and also covers i), j) and k) (15 points). It may be a misprint
of 'l)': the Sarajevo law of the same model has 'od l) do hh)' (čl. 108 st. 6), and this text prints 'I)' for 'l)' in čl. 109
st. 2 tač. d. The result does not depend on it: `mandatory` takes the first letter as a parameter, and `collide` and
`settled` are proved for both (`collide_k` shows the 15-point collision, which exists only on the printed letter).

**What the rejection rests on.** The candidate set st. 6 against single rows. Cut out so, the row of 20 to 24 points (any
fault) and st. 6 (also 25 and 30 points) cross, and no rule would order them (`genuine_against_row_alone`). The crossing
comes only from st. 6 being written once for several groups of points: its part for the 20-point group lies strictly within
that row (`settled_within_row`), so the row-by-row reading leads to the same result once both are compared for the same
breaches. BIH-0394 differs: there neither paragraph is the general rule for all breaches, and each is limited to its own case.

Modelling choices.
* One case: the breach by which the sanction is fixed (st. 5: with several breaches of one event, the one with most points).
* Not modelled: the suspension of promotion that st. 4 adds from 20 points (a further measure, the same for both
  paragraphs), and st. 7 (60 points collected in five years), which concerns other cases (BIH-0896).
* `mitigation`: whether the disciplinary commission established mitigating circumstances, a fact of the record ('nisu
  utvrđene'). `settled` does not depend on how it is determined.
* Amounts: percentage of the basic monthly salary and months, each between the row's minimum and maximum.
-/

namespace BihLaw.Findings.Bih0895

/-- A breach of duty, by the groups of points of čl. 109 st. 2, the 15-point group split at tač. i; `minor` is a breach of
čl. 108. -/
inductive Breach where
  | minor
  | aToC
  | dToG
  | h
  | iToK
  | lOrM
  | nToU
  | vToHh
  deriving Repr, DecidableEq

/-- čl. 109 st. 2 (a minor breach carries no points). -/
def Breach.points : Breach → Nat
  | .minor => 0
  | .aToC => 5
  | .dToG => 10
  | .h => 15
  | .iToK => 15
  | .lOrM => 20
  | .nToU => 25
  | .vToHh => 30

/-- The first letter of the range in čl. 114 st. 6: 'i)' as printed, or 'l)' if that is a misprint. -/
inductive FirstLetter where
  | i
  | l
  deriving Repr, DecidableEq

/-- The breaches of čl. 109 st. 1 from the first letter to hh). -/
def InRange (r : FirstLetter) (b : Breach) : Prop :=
  (r = .i ∧ b = .iToK) ∨ b = .lOrM ∨ b = .nToU ∨ b = .vToHh

/-- The officer's fault: 'namjera', 'krajnja nepažnja', or a lesser degree. -/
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
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o policijskim službenicima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23", article }

/-- A fine between the minimum and the maximum of a row. -/
def FineWithin (p₁ m₁ p₂ m₂ : Nat) : Sanction → Prop
  | .fine p m => p₁ ≤ p ∧ p ≤ p₂ ∧ m₁ ≤ m ∧ m ≤ m₂
  | .termination => False

/-- The rows of the table of čl. 114 st. 3, by points. In the last (25 or more) the range runs from the fine of 20% for six months up to
termination. -/
def tableAllows (points : Nat) (x : Sanction) : Prop :=
  if points < 10 then FineWithin 15 2 15 3 x
  else if points < 15 then FineWithin 15 3 20 4 x
  else if points < 20 then FineWithin 20 4 30 5 x
  else if points < 25 then FineWithin 20 5 30 6 x
  else match x with
    | .fine p m => 20 ≤ p ∧ 6 ≤ m
    | .termination => True

/-- čl. 114 st. 3 (quoted above), the whole table. Conditions encoded: a severe breach (from five points). Compliant: a
sanction within the row of its points. -/
def table : Norm Case Sanction :=
  { source := src "čl. 114 st. 3"
    scope := fun s => 5 ≤ s.breach.points
    deontic := .duty fun s x => tableAllows s.breach.points x }

/-- čl. 114 st. 6 (quoted above). Conditions encoded: a breach of čl. 109 st. 1 from the first letter `r` to hh; intent or
gross negligence; no mitigating circumstances established. Compliant: termination. -/
def mandatory (r : FirstLetter) : Norm Case Sanction :=
  { source := src "čl. 114 st. 6"
    scope := fun s => InRange r s.breach ∧ (s.fault = .intent ∨ s.fault = .grossNegligence) ∧ s.mitigation = false
    deontic := .duty fun _ x => x = .termination }

/-- An officer intentionally conceals that a colleague used a firearm unlawfully (tač. l); no mitigating circumstance. -/
def witness : Case := { breach := .lOrM, fault := .intent, mitigation := false }

/-- On either first letter both paragraphs cover the witness: st. 6 prescribes termination, the row of 20 points a fine. -/
theorem collide (r : FirstLetter) : Collide (mandatory r) table witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inl rfl), Or.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (show 5 ≤ 20 by decide),
    fun x ⟨h1, h2⟩ => by
      have h1' : x = .termination := h1
      subst h1'
      exact h2⟩

/-- An officer intentionally refuses help to a colleague who needs it for his tasks (tač. k); no mitigating circumstance. -/
def witnessK : Case := { breach := .iToK, fault := .intent, mitigation := false }

/-- On the printed 'i)' the row of 15 points collides with st. 6 too. -/
theorem collide_k : Collide (mandatory .i) table witnessK :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl ⟨rfl, rfl⟩, Or.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (show 5 ≤ 15 by decide),
    fun x ⟨h1, h2⟩ => by
      have h1' : x = .termination := h1
      subst h1'
      exact h2⟩

/-- On 'l)' st. 6 does not cover that case. -/
theorem no_collision_k : ¬ Collide (mandatory .l) table witnessK := by
  intro ⟨⟨⟨hb, _⟩, _⟩, _⟩
  rcases hb with ⟨hr, _⟩ | hb | hb | hb
  · exact FirstLetter.noConfusion hr
  all_goals exact Breach.noConfusion hb

/-- Every case of st. 6 is a severe breach under the table; a five-point breach is under the table only. -/
theorem moreSpecific (r : FirstLetter) : MoreSpecific (mandatory r) table := by
  refine ⟨?_, ⟨{ breach := .aToC, fault := .lesser, mitigation := false }, show 5 ≤ 5 by decide, ?_⟩⟩
  · intro s ⟨hb, _⟩
    show 5 ≤ s.breach.points
    rcases hb with ⟨_, hb⟩ | hb | hb | hb <;> rw [hb] <;> decide
  · intro ⟨hb, _⟩
    rcases hb with ⟨_, hb⟩ | hb | hb | hb <;> exact Breach.noConfusion hb

/-- St. 6 is the special rule of the same article, on either first letter: settled over the table by *lex specialis*. -/
theorem settled (r : FirstLetter) : Settled (mandatory r) table :=
  settled_specialis_within_act rfl rfl rfl (moreSpecific r) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So no case is a genuine conflict between them: the rejection of BIH-0895. -/
theorem not_genuine (r : FirstLetter) : ∀ s, ¬ GenuineConflictAt (mandatory r) table s :=
  fun _ => not_genuine_of_settled (Or.inl (settled r))

/-! ## The row-by-row reading -/

/-- The row of 20 to 24 points read as a norm of its own. -/
def row20 : Norm Case Sanction :=
  { source := src "čl. 114 st. 3"
    scope := fun s => 20 ≤ s.breach.points ∧ s.breach.points ≤ 24
    deontic := .duty fun _ x => FineWithin 20 5 30 6 x }

/-- What the rejection rests on: against that row alone the conditions of st. 6 cross (it also covers 25 and 30 points; the
row also covers lesser fault), and the collision would be genuine. -/
theorem genuine_against_row_alone (r : FirstLetter) : GenuineConflict (mandatory r) row20 := by
  refine ⟨witness, ⟨(collide r).1, Norm.applies_of_no_exceptions rfl (show 20 ≤ 20 ∧ 20 ≤ 24 by decide), ?_⟩, ?_⟩
  · intro x ⟨h1, h2⟩
    have h1' : x = .termination := h1
    subst h1'
    exact h2
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { breach := .nToU, fault := .intent, mitigation := false })
        ⟨Or.inr (Or.inr (Or.inl rfl)), Or.inl rfl, rfl⟩ (show ¬ (20 ≤ 25 ∧ 25 ≤ 24) by decide))
      (not_moreSpecific_of (t := { breach := .lOrM, fault := .lesser, mitigation := false })
        (show 20 ≤ 20 ∧ 20 ≤ 24 by decide) ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    intro ⟨_, hf, _⟩
    rcases hf with hf | hf <;> exact Fault.noConfusion hf

/-- St. 6 for the breaches of the 20-point group only (tač. l and m), which it covers on either first letter. -/
def mandatoryLM (r : FirstLetter) : Norm Case Sanction :=
  { mandatory r with scope := fun s => (mandatory r).scope s ∧ s.breach = .lOrM }

/-- Compared for the same breaches, st. 6 is the special rule against that row too: the crossing above comes only from st. 6
being written once for several groups of points. -/
theorem settled_within_row (r : FirstLetter) : Settled (mandatoryLM r) row20 := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨?_, ⟨{ breach := .lOrM, fault := .lesser, mitigation := false }, show 20 ≤ 20 ∧ 20 ≤ 24 by decide, ?_⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro s ⟨_, hb⟩
    show 20 ≤ s.breach.points ∧ s.breach.points ≤ 24
    rw [hb]; decide
  · intro ⟨⟨_, hf, _⟩, _⟩
    rcases hf with hf | hf <;> exact Fault.noConfusion hf

end BihLaw.Findings.Bih0895
