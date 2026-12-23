import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0919 (rejected): sanction for a severe breach by an HNK police officer who has collected 60 points in five years: mandatory termination (Zakon o policijskim službenicima Hercegovačko-neretvanske županije čl. 112 st. 9) vs a fine at most in the row for a total of 15 to 19 points (čl. 112 st. 3 with st. 6)

Formalized in MH-876, decided as BIH-0859 (Kanton Sarajevo). Zakon o policijskim službenicima Hercegovačko-neretvanske
županije (Narodne novine Hercegovačko-neretvanske županije 9/07, with the amending laws to 12/25 applied in `corpus/`):

* čl. 107 st. 2: the severe breaches of st. 1 'stupnjuju se bodovima': items 1–3 5 points, 4–6 10, 7–11 15, 12 20, 13–19 25,
  20–26 30.
* čl. 112 st. 3: 'Novčana kazna za teže povrede službene dužnosti te prestanak radnog odnosa izriču se prema sljedećoj
  tabeli:' and a row for each band of points: 5–9, 10–14, 15–19 ('kazna od 20% za 4 mjeseca | kazna odT 30% za 5 mjeseci') and
  20–24 fines, 'od 25 ili više | kazna od 20% za 6 mjeseci | prestanak radnog odnosa'.
* čl. 112 st. 6: 'Prilikom odlučivanja o disciplinskoj sankciji bodovi pripisani za svaku povredu u proteklih pet godina se
  zbrajaju, množe sa faktorom 0,2 i pribrajaju bodovima pripisanim za povredu službene dužnosti po kojoj se postupa.'
* čl. 112 st. 9: 'Obvezna disciplinska sankcija prekida radnog odnosa izriče se kada policijski službenik sakupi 60 ili više
  bodova za povredu po kojoj se postupa i ranije povrede službene dužnosti u proteklih pet godina.'

**Why the finding is rejected.** For a breach of 5 points after 55 past ones the table (total 5 + 0,2 × 55 = 16) prescribes
a fine and st. 9 termination (`collide`), but st. 9 is the special rule. St. 3 is one paragraph with one lead-in: it measures
the sanction of every severe breach. St. 9 takes out of those cases the ones in which the points of the breach and of the
past five years reach 60, and makes termination 'obvezna'. Every case of st. 9 is a case of st. 3 and not the reverse, so
within one act *lex specialis* settles the pair (`settled`). The factor 0,2, which the Sarajevo law does not have, changes
only which row the total falls in.

**What the rejection rests on.**
* The table is read as one rule. Set against the row for 15 to 19 points alone, st. 9 crosses it (it covers totals in the
  other rows too) and no rule would order them (`genuine_against_row_alone`). The crossing comes only from st. 9 being
  written once for all rows: its part for totals of 15 to 19 lies strictly within the row (`settled_within_row`).
* The breach being decided is a severe one. By čl. 112 st. 2 tač. c termination is a sanction for severe breaches only;
  st. 1 lists a written warning and a fine for minor ones.
* St. 9 adds the points as they are, without the factor of st. 6, which it does not name. If the factor applied there too,
  the table itself would allow termination in every case of st. 9 and nothing would collide
  (`no_collision_if_factor_applies`): the finding fails on that reading as well.

Modelling choices.
* Totals are counted in fifths of a point, so that the factor 0,2 stays exact.
* A total between two rows (19,2) has no row (BIH-0920, a gap): st. 3 is then left without a range. This does not affect
  `settled`, which holds by the conditions of the two paragraphs.
* `earlier`: the points of the breaches of the past five years that count, minor ones included (st. 7: one point each).
  Which count is left open; `settled` holds for every number.
* Not modelled: the suspension of promotion that st. 4 adds from 20 points, st. 5 (several breaches of one event), and
  st. 8 and 10 (other grounds of mandatory termination).
-/

namespace BihLaw.Findings.Bih0919

/-- A breach of duty, by the groups of items of čl. 107 st. 2; `minor` is a breach of čl. 106. -/
inductive Breach where
  | minor
  | items1to3
  | items4to6
  | items7to11
  | item12
  | items13to19
  | items20to26
  deriving Repr, DecidableEq

/-- Čl. 107 st. 2, and čl. 112 st. 7 for a minor breach. -/
def Breach.points : Breach → Nat
  | .minor => 1
  | .items1to3 => 5
  | .items4to6 => 10
  | .items7to11 => 15
  | .item12 => 20
  | .items13to19 => 25
  | .items20to26 => 30

/-- A disciplinary case in which the officer is found responsible. -/
structure Case where
  /-- the breach being decided ('povreda po kojoj se postupa') -/
  breach : Breach
  /-- points of the earlier breaches of the past five years -/
  earlier : Nat
  deriving Repr

/-- A severe breach (čl. 107): from five points. -/
def Case.severe (s : Case) : Prop := 5 ≤ s.breach.points

/-- The total of čl. 112 st. 6, in fifths of a point: the points of the breach and 0,2 of the earlier ones. -/
def Case.fifths (s : Case) : Nat := 5 * s.breach.points + s.earlier

/-- The points collected (čl. 112 st. 9): those of the breach and the earlier ones, as they are. -/
def Case.collected (s : Case) : Nat := s.breach.points + s.earlier

/-- The sanction imposed: a cut of the basic monthly salary, or termination of employment. -/
inductive Sanction where
  | fine (percent months : Nat)
  | termination
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25", article }

/-- A fine between the minimum and the maximum of a row. -/
def FineWithin (p₁ m₁ p₂ m₂ : Nat) : Sanction → Prop
  | .fine p m => p₁ ≤ p ∧ p ≤ p₂ ∧ m₁ ≤ m ∧ m ≤ m₂
  | .termination => False

/-- The last row: from the fine of 20% for six months up to termination. -/
def TopRow : Sanction → Prop
  | .fine p m => 20 ≤ p ∧ 6 ≤ m
  | .termination => True

/-- The total `t` (in fifths) is in the row 'od `lo` do `hi`'. -/
def InRow (lo hi t : Nat) : Prop := 5 * lo ≤ t ∧ t ≤ 5 * hi

/-- The rows of čl. 112 st. 3 by the total of st. 6, in fifths of a point: the sanction is within the row of the total. -/
def tableAllows (t : Nat) (x : Sanction) : Prop :=
  (InRow 5 9 t → FineWithin 15 2 15 3 x) ∧
  (InRow 10 14 t → FineWithin 15 3 20 4 x) ∧
  (InRow 15 19 t → FineWithin 20 4 30 5 x) ∧
  (InRow 20 24 t → FineWithin 20 5 30 6 x) ∧
  (5 * 25 ≤ t → TopRow x)

/-- Čl. 112 st. 3 with st. 6 (quoted above), the whole table. Condition encoded: a severe breach. Compliant: a sanction
within the row of the total. -/
def table : Norm Case Sanction :=
  { source := src "čl. 112 st. 3"
    scope := fun s => s.severe
    deontic := .duty fun s x => tableAllows s.fifths x }

/-- Čl. 112 st. 9 (quoted above). Conditions encoded: a severe breach is being decided (st. 2 tač. c); 60 or more points
collected for it and the earlier breaches of the past five years. Compliant: termination. -/
def cumulative : Norm Case Sanction :=
  { source := src "čl. 112 st. 9"
    scope := fun s => s.severe ∧ 60 ≤ s.collected
    deontic := .duty fun _ x => x = .termination }

/-- An officer with 55 points from the past five years (two breaches of 25 points and one of 5) commits a breach of 5. -/
def witness : Case := { breach := .items1to3, earlier := 55 }

/-- The witness's total is 16 points, in the row 15 to 19. -/
theorem witness_total : witness.fifths = 5 * 16 := rfl

/-- Both paragraphs cover the witness: st. 9 prescribes termination, the row of 16 points a fine. -/
theorem collide : Collide cumulative table witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show 5 ≤ 5 ∧ 60 ≤ 5 + 55 by decide),
    Norm.applies_of_no_exceptions rfl (show 5 ≤ 5 by decide),
    fun x ⟨h1, h2⟩ => by
      have h1' : x = .termination := h1
      subst h1'
      exact h2.2.2.1 (show 5 * 15 ≤ 5 * 5 + 55 ∧ 5 * 5 + 55 ≤ 5 * 19 by decide)⟩

/-- Every case of st. 9 is a severe breach under the table; a first breach of five points is under the table only. -/
theorem moreSpecific : MoreSpecific cumulative table :=
  ⟨fun _ h => h.1, { breach := .items1to3, earlier := 0 }, show 5 ≤ 5 by decide,
    show ¬ (5 ≤ 5 ∧ 60 ≤ 5 + 0) by decide⟩

/-- St. 9 is the special rule of the same article: settled over the table by *lex specialis*. -/
theorem settled : Settled cumulative table :=
  settled_specialis_within_act rfl rfl rfl moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So no case is a genuine conflict between them: the rejection of BIH-0919. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt cumulative table s :=
  fun _ => not_genuine_of_settled (Or.inl settled)

/-! ## The row-by-row reading -/

/-- The row 'od 15 do 19' read as a norm of its own. -/
def rowC : Norm Case Sanction :=
  { source := src "čl. 112 st. 3, row 'od 15 do 19'"
    scope := fun s => s.severe ∧ InRow 15 19 s.fifths
    deontic := .duty fun _ x => FineWithin 20 4 30 5 x }

/-- What the rejection rests on: against this row alone the conditions of st. 9 cross (it also covers totals of 25 and
more; the row also covers officers below 60), and the collision would be genuine. -/
theorem genuine_against_row_alone : GenuineConflict cumulative rowC := by
  refine ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl
    (show 5 ≤ 5 ∧ 5 * 15 ≤ 5 * 5 + 55 ∧ 5 * 5 + 55 ≤ 5 * 19 by decide), ?_⟩, ?_⟩
  · intro x ⟨h1, h2⟩
    have h1' : x = .termination := h1
    subst h1'
    exact h2
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { breach := .items13to19, earlier := 50 })
        (show 5 ≤ 25 ∧ 60 ≤ 25 + 50 by decide)
        (show ¬ (5 ≤ 25 ∧ 5 * 15 ≤ 5 * 25 + 50 ∧ 5 * 25 + 50 ≤ 5 * 19) by decide))
      (not_moreSpecific_of (t := { breach := .items7to11, earlier := 0 })
        (show 5 ≤ 15 ∧ 5 * 15 ≤ 5 * 15 + 0 ∧ 5 * 15 + 0 ≤ 5 * 19 by decide)
        (show ¬ (5 ≤ 15 ∧ 60 ≤ 15 + 0) by decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 9 for the totals of that row only. -/
def cumulativeRowC : Norm Case Sanction :=
  { cumulative with scope := fun s => cumulative.scope s ∧ InRow 15 19 s.fifths }

/-- Compared for the same totals, st. 9 is the special rule against the row too: the crossing above comes only from st. 9
being written once for all rows. -/
theorem settled_within_row : Settled cumulativeRowC rowC :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2⟩, { breach := .items7to11, earlier := 0 },
      show 5 ≤ 15 ∧ 5 * 15 ≤ 5 * 15 + 0 ∧ 5 * 15 + 0 ≤ 5 * 19 by decide,
      show ¬ ((5 ≤ 15 ∧ 60 ≤ 15 + 0) ∧ 5 * 15 ≤ 5 * 15 + 0 ∧ 5 * 15 + 0 ≤ 5 * 19) by decide⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Where termination is within the table anyway -/

/-- From a total of 25 points on, termination honours the table too. -/
theorem no_collision_in_top_row (s : Case) (h : 5 * 25 ≤ s.fifths) : ¬ Collide cumulative table s := by
  intro hc
  refine hc.2.2 .termination ⟨rfl, ?_, ?_, ?_, ?_, fun _ => trivial⟩ <;>
    · intro hr
      have := hr.2
      omega

/-- The other reading of st. 9: were its 60 points counted with the factor of st. 6, its cases would all be in the last
row, where termination is allowed, and nothing would collide. -/
theorem no_collision_if_factor_applies (s : Case) (h : 5 * 60 ≤ s.fifths) : ¬ Collide cumulative table s :=
  no_collision_in_top_row s (by omega)

/-- A breach of 20 points or more that reaches 60 collected points is in the last row: only breaches of 5, 10 and 15 points
collide. -/
theorem no_collision_from_twenty (s : Case) (h : 20 ≤ s.breach.points) (h60 : 60 ≤ s.collected) :
    ¬ Collide cumulative table s := by
  refine no_collision_in_top_row s ?_
  unfold Case.collected at h60
  unfold Case.fifths
  omega

end BihLaw.Findings.Bih0919
