import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0896 (rejected): sanction for a severe breach by a Kanton 10 police officer who has collected 60 points in five years: mandatory termination (Zakon o policijskim službenicima Kantona 10 čl. 114 st. 7) vs a fine at most for a breach of 5 to 9 points (čl. 114 st. 3)

Formalized in MH-834; the Kanton 10 counterpart of BIH-0859 (Sarajevo, MH-826), decided the same way. Zakon o policijskim
službenicima Kantona 10 (Narodne novine Hercegbosanske županije 11/23):

* čl. 109 st. 2: the severe breaches of st. 1 'stupnjuju se bodovima': tač. a–c 5 points, d–g 10, h–k 15, 'povrede iz točki
  I) i m) - 20 bodova' ('I)' as printed, for 'l)'), n–u 25, v–hh 30.
* čl. 114 st. 3: 'Novčana kazna za teže povrede službene dužnosti te prestanak radnoga odnosa izriču se prema sljedećoj
  tablici:' with a row for each band of points and its 'Minimalna sankcija' and 'Maksimalna sankcija' (percentage of the
  basic monthly salary, months): 5–9 (15% for 2; 15% for 3), 10–14 (15% for 3; 20% for 4), 15–19 (20% for 4; 30% for 5),
  20–24 (20% for 5; 30% for 6), 'od 25 ili više' (20% for 6; 'Prestanak radnog odnosa').
* čl. 114 st. 7: 'Stegovna sankcija prekida radnog odnosa obvezno se izriče kada policijski službenik sakupi 60 ili više
  bodova za povredu po kojoj se postupa i ranije povrede službene dužnosti u proteklih pet godina.' ('Prekid radnog odnosa'
  is read as the 'prestanak radnog odnosa' of st. 2 tač. c: the law knows no other such sanction.)

**Why the finding is rejected.** For a breach of 5 points that brings the officer to 60 the two paragraphs prescribe
different sanctions (`collide`), but st. 7 is the special rule. St. 3 is one paragraph with one lead-in: it measures the
sanction of every severe breach, by the points of that breach. St. 7 takes out of those cases the ones in which the points of
the breach and of the past five years together reach 60, and says that then termination 'obvezno se izriče'. Every case of
st. 7 is a case of st. 3 and not the reverse, so within one act *lex specialis* settles the pair (`settled`). It is the rule
for repeated breaches: it looks at the sum, whatever the points of the last breach.

**What the rejection rests on.**
* The table is read as one rule. The candidate set st. 7 against the row of 5 to 9 points alone; cut out so, the row (any
  past) and st. 7 (any severe breach) cross, and no rule would order them (`genuine_against_row_alone`). The crossing comes
  only from st. 7 being written once for all groups of points: its part for breaches of 5 to 9 points lies strictly within
  that row (`settled_within_row`).
* The breach being decided is a severe one. St. 7 counts points collected 'za povredu po kojoj se postupa', and only the
  severe breaches carry points (čl. 109 st. 2); for the minor ones of čl. 108, čl. 114 st. 1 lists a written warning and a
  fine, no termination.

Modelling choices.
* One case: the breach by which the sanction is fixed (st. 5: with several breaches of one event, the one with most points).
* `earlier`: the points of the earlier breaches of the past five years that count under st. 7. Which count (for instance
  after a sanction is erased under čl. 119 st. 8) is left open; `settled` holds for every number.
* Not modelled: the suspension of promotion that st. 4 adds from 20 points, and st. 6 (BIH-0895).
-/

namespace BihLaw.Findings.Bih0896

/-- A breach of duty, by the groups of points of čl. 109 st. 2; `minor` is a breach of čl. 108. -/
inductive Breach where
  | minor
  | aToC
  | dToG
  | hToK
  | lOrM
  | nToU
  | vToHh
  deriving Repr, DecidableEq

/-- čl. 109 st. 2 (a minor breach carries no points). -/
def Breach.points : Breach → Nat
  | .minor => 0
  | .aToC => 5
  | .dToG => 10
  | .hToK => 15
  | .lOrM => 20
  | .nToU => 25
  | .vToHh => 30

/-- A disciplinary case in which the officer is found responsible. -/
structure Case where
  /-- the breach being decided ('povreda po kojoj se postupa') -/
  breach : Breach
  /-- points of the earlier breaches of the past five years -/
  earlier : Nat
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
sanction within the row of the points of that breach. -/
def table : Norm Case Sanction :=
  { source := src "čl. 114 st. 3"
    scope := fun s => 5 ≤ s.breach.points
    deontic := .duty fun s x => tableAllows s.breach.points x }

/-- čl. 114 st. 7 (quoted above). Conditions encoded: points collected for the breach being decided (a severe breach), and
60 or more together with those of the earlier breaches of the past five years. Compliant: termination. -/
def cumulative : Norm Case Sanction :=
  { source := src "čl. 114 st. 7"
    scope := fun s => 5 ≤ s.breach.points ∧ 60 ≤ s.breach.points + s.earlier
    deontic := .duty fun _ x => x = .termination }

/-- An officer with 55 points from the past five years (two breaches of 25 points and one of 5) commits a breach of 5. -/
def witness : Case := { breach := .aToC, earlier := 55 }

/-- Both paragraphs cover the witness: st. 7 prescribes termination, the row of 5 points a fine. -/
theorem collide : Collide cumulative table witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show 5 ≤ 5 ∧ 60 ≤ 5 + 55 by decide),
    Norm.applies_of_no_exceptions rfl (show 5 ≤ 5 by decide),
    fun x ⟨h1, h2⟩ => by
      have h1' : x = .termination := h1
      subst h1'
      exact h2⟩

/-- Every case of st. 7 is a severe breach under the table; a first breach of five points is under the table only. -/
theorem moreSpecific : MoreSpecific cumulative table :=
  ⟨fun _ h => h.1, { breach := .aToC, earlier := 0 }, show 5 ≤ 5 by decide,
    show ¬ (5 ≤ 5 ∧ 60 ≤ 5 + 0) by decide⟩

/-- St. 7 is the special rule of the same article: settled over the table by *lex specialis*. -/
theorem settled : Settled cumulative table :=
  settled_specialis_within_act rfl rfl rfl moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So no case is a genuine conflict between them: the rejection of BIH-0896. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt cumulative table s :=
  fun _ => not_genuine_of_settled (Or.inl settled)

/-! ## The row-by-row reading -/

/-- The row of 5 to 9 points read as a norm of its own. -/
def rowA : Norm Case Sanction :=
  { source := src "čl. 114 st. 3"
    scope := fun s => 5 ≤ s.breach.points ∧ s.breach.points ≤ 9
    deontic := .duty fun _ x => FineWithin 15 2 15 3 x }

/-- What the rejection rests on: against that row alone the conditions of st. 7 cross (it also covers breaches of 10 to 30
points; the row also covers officers below 60), and the collision would be genuine. -/
theorem genuine_against_row_alone : GenuineConflict cumulative rowA := by
  refine ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl (show 5 ≤ 5 ∧ 5 ≤ 9 by decide), ?_⟩, ?_⟩
  · intro x ⟨h1, h2⟩
    have h1' : x = .termination := h1
    subst h1'
    exact h2
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { breach := .nToU, earlier := 50 })
        (show 5 ≤ 25 ∧ 60 ≤ 25 + 50 by decide) (show ¬ (5 ≤ 25 ∧ 25 ≤ 9) by decide))
      (not_moreSpecific_of (t := { breach := .aToC, earlier := 0 })
        (show 5 ≤ 5 ∧ 5 ≤ 9 by decide) (show ¬ (5 ≤ 5 ∧ 60 ≤ 5 + 0) by decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 7 for the breaches of 5 to 9 points only. -/
def cumulativeRowA : Norm Case Sanction :=
  { cumulative with scope := fun s => cumulative.scope s ∧ s.breach.points ≤ 9 }

/-- Compared for the same breaches, st. 7 is the special rule against that row too: the crossing above comes only from st. 7
being written once for all groups of points. -/
theorem settled_within_row : Settled cumulativeRowA rowA :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2⟩, { breach := .aToC, earlier := 0 }, show 5 ≤ 5 ∧ 5 ≤ 9 by decide,
      show ¬ ((5 ≤ 5 ∧ 60 ≤ 5 + 0) ∧ 5 ≤ 9) by decide⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0896
