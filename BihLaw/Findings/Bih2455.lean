import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2455 (rejected): disciplinary fine for a serious breach by staff of the Indirect Taxation Authority, up to six months (Zakon o UIO čl. 60 st. 2 tač. a), and the limitation of execution two months after the decision is final (čl. 62 st. 5)

Zakon o Upravi za indirektno oporezivanje (Službeni glasnik BiH 89/05). Formalized in MH-1847.

**Does st. 5 limit only the start of the execution? Yes** (`Reading.start`). Čl. 62 uses two forms of words. Where a step must
be begun in time it speaks of limitation: 'Pokretanje disciplinskog postupka … zastarijeva' (st. 1, 2). Where something must be
finished in time it says so: 'mora se okončati najkasnije u roku od …' (st. 3, 4). St. 5 has the words of limitation
('Zastarjelost za izvršenje … nastupa'), not those of completion. And čl. 60 st. 2 tač. a has a fine that is itself paid over
up to six months; a limit on its completion would leave nothing of the third to the sixth month. The Authority's rulebook (6/20)
puts the two side by side in the same way: the two months (čl. 77) and the withholding 'u visini i trajanju kako je mjera
izrečena' (čl. 80). A bylaw does not decide what the law means; it shows that the reading can be carried out.

So a fine of six months whose withholding begins within two months of the final decision honours both (`six_months_in_time`), and
nothing collides for any fine (`no_collision`, `not_genuine`), even with čl. 60 written stronger than it is, as a duty to carry
the fine out for all the months imposed.

**The reading not taken** (`Reading.everyDeduction`): each deduction must fall within the two months. Then every fine longer than
two months would collide (`collides_if_every_deduction`), but čl. 60 st. 2 tač. a, the rule for one measure with a duration of its
own, would be the special rule to čl. 62 st. 5, which is for every measure (`settled_if_every_deduction`). No genuine conflict
either way (`not_genuine_if_every_deduction`).
-/

namespace BihLaw.Findings.Bih2455

open BihLaw

/-- The measures of čl. 59. -/
inductive Measure where
  | oralWarning
  | writtenWarning
  | fine
  | demotion
  | termination
  deriving DecidableEq, Repr

/-- A disciplinary measure imposed on an employee by a decision that has become final. -/
structure Case where
  /-- for a serious breach (čl. 58 st. 2), not a light one -/
  serious : Bool
  measure : Measure
  /-- for how many months the measure was imposed -/
  months : Nat
  /-- objective circumstances interrupted the running of time (čl. 62 st. 6) -/
  interrupted : Bool
  deriving Repr

/-- How the measure is executed. Months are counted from the day the decision became final: month 1 is the first. -/
structure Execution where
  /-- the month in which the execution begins (for a fine, the first deduction) -/
  first : Nat
  /-- for how many months it runs -/
  length : Nat
  deriving Repr

/-- What must happen within the two months of čl. 62 st. 5. -/
inductive Reading where
  /-- the execution begins -/
  | start
  /-- every single act of execution is done -/
  | everyDeduction
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 89/05", article }

/-- Čl. 60 st. 2 tač. a: "(2) Za teže povrede službene dužnosti zaposlenom se mogu izreći disciplinske mjere: a) novčana kazna u
visini od 15% do 30% od mjesečne plaće zaposlenog ostvarene u mjesecu u kojem se mjera izriče, u trajanju do šest mjeseci;".
Conditions: a serious breach, a fine, imposed for one to six months. Written stronger than it is: the fine so imposed *must* run
for all its months. It says nothing of when it begins. The amount plays no part. In force since 24. 12. 2005 (čl. 70 st. 1). -/
def fine : Norm Case Execution :=
  { source := src "čl. 60 st. 2 tač. a"
    enacted := 20051224
    scope := fun k => k.serious = true ∧ k.measure = .fine ∧ 1 ≤ k.months ∧ k.months ≤ 6
    deontic := .duty fun k e => e.length = k.months }

/-- What čl. 62 st. 5 asks of an execution that takes place. -/
def inTime : Reading → Execution → Prop
  | .start, e => e.first ≤ 2
  | .everyDeduction, e => e.length = 0 ∨ e.first + e.length ≤ 3

/-- Čl. 62 st. 5: "Zastarjelost za izvršenje disciplinske mjere nastupa po isteku roka od dva mjeseca od dana konačnosti odluke
kojom je mjera izrečena." Condition: a measure imposed by a final decision, whatever the measure and the breach. Exception: st. 6,
"Ako postoje objektivne okolnosti koje utiču na preduzimanje radnji iz ovog člana, tok zastarjelosti se prekida." -/
def limitation (r : Reading) : Norm Case Execution :=
  { source := src "čl. 62 st. 5"
    enacted := 20051224
    scope := fun _ => True
    exceptions := [{ source := src "čl. 62 st. 6", holds := fun k => k.interrupted = true }]
    deontic := .duty fun _ e => inTime r e }

/-- A fine of six months begun in the first month honours both. -/
theorem six_months_in_time : (⟨1, 6⟩ : Execution).length = 6 ∧ inTime .start ⟨1, 6⟩ :=
  ⟨rfl, (by decide : 1 ≤ 2)⟩

/-- Whatever fine was imposed, withholding it for all its months, begun in time, honours both. -/
theorem no_collision (k : Case) : ¬ Collide fine (limitation .start) k :=
  fun ⟨_, _, h⟩ => h ⟨1, k.months⟩ ⟨rfl, (by decide : 1 ≤ 2)⟩

/-- The rejection of BIH-2455. -/
theorem not_genuine : ¬ GenuineConflict fine (limitation .start) :=
  fun ⟨k, h⟩ => no_collision k h.1

theorem limitation_applies (r : Reading) {k : Case} (h : k.interrupted = false) : (limitation r).applies k := by
  refine ⟨trivial, ?_⟩
  intro e he hk
  have he' := List.mem_singleton.mp he
  subst he'
  exact Bool.noConfusion (h.symm.trans hk)

/-- The candidate's witness, a fine of six months, is governed by both articles: the theorem above is not vacuous. -/
theorem both_apply (r : Reading) :
    fine.applies ⟨true, .fine, 6, false⟩ ∧ (limitation r).applies ⟨true, .fine, 6, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, limitation_applies r rfl⟩

/-- The reading not taken: if every deduction had to fall within the two months, no fine longer than that could be carried out in
full; six months is the case shown. -/
theorem collides_if_every_deduction : Collide fine (limitation .everyDeduction) ⟨true, .fine, 6, false⟩ := by
  refine ⟨(both_apply .everyDeduction).1, (both_apply .everyDeduction).2, ?_⟩
  rintro ⟨f, l⟩ ⟨hl, h⟩
  have hl' : l = 6 := hl
  have h' : l = 0 ∨ f + l ≤ 3 := h
  omega

/-- On that reading čl. 60 st. 2 tač. a, for one measure with a duration, is the special rule to čl. 62 st. 5, for every measure. -/
theorem settled_if_every_deduction : Settled fine (limitation .everyDeduction) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, .oralWarning, 0, false⟩, trivial, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So there is no genuine conflict on that reading either. -/
theorem not_genuine_if_every_deduction : ¬ GenuineConflict fine (limitation .everyDeduction) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_if_every_deduction) h

end BihLaw.Findings.Bih2455
