import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1130: who sets the conditions for moving to a school of another occupation at the same qualification level in Zapadnohercegovački kanton: the school's expert bodies (čl. 33 st. 3) vs the minister (čl. 41 st. 3)

Formalized in MH-928. Text: Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj (Narodne
novine Županije Zapadnohercegovačke 2/25), applied from the school year 2025/2026 (čl. 58); no amendment known.

* Čl. 33 st. 1: 'U sustavu strukovnog obrazovanja omogućena je horizontalna i vertikalna prohodnost.' st. 2: 'Uvjete i
  načine nastavka obrazovanja na višu razinu kvalifikacije (vertikalna prohodnost) utvrđuje ministar pravilnikom.' st. 3:
  'Uvjete i načine nastavka obrazovanja za istu razinu kvalifikacije (horizontalna prohodnost) utvrđuju stručna tijela
  škole.'
* Čl. 41 st. 3: 'Uvjete za prijelaz iz škole u školu različitog zanimanja ili stupnja obrazovanja utvrđuje ministar.'
  st. 4: 'Promjena programa uvjetuje se polaganjem razlikovnih i/ili dopunskih ispita. Sadržaj, način i rokove razlikovnih
  i/ili dopunskih ispita utvrđuje nastavničko vijeće.'

**Is čl. 41 st. 3 the special rule on moves between schools?** Not on the words. Neither set of cases contains the other:
čl. 33 st. 3 also covers a change of programme inside one school, čl. 41 st. 3 also a move to another level
(`not_narrower`, `not_narrower'`). The reading that would keep them apart (`Reach.insideSchool`) limits čl. 33 st. 3 to
continuation inside a school. The text gives no such limit: st. 1 opens mobility 'u sustavu strukovnog obrazovanja', and
čl. 41 st. 2 itself uses the same verb of a pupil who goes on elsewhere ('Učenici mogu nastaviti svoje školovanje na cijelom
području Bosne i Hercegovine … u drugom upisnom programu'). `apart_insideSchool` shows that on that reading nothing
collides.

**Can both bodies set conditions?** 'Uvjete … utvrđuje' is read as giving the setting of the conditions to the body named
and to no other (`Power.exclusive`). The act says so where it divides a matter: čl. 41 st. 4 leaves the content, manner and
dates of the exams to the teachers' council, čl. 21 st. 3 has the council decide with the minister's consent. čl. 33
separates st. 2 (minister) from st. 3 (school) by the body alone. If each could add its own conditions (`Power.shared`)
both would be honoured (`apart_shared`).

Other choices.
* 'Razina kvalifikacije' (čl. 33) and 'stupanj obrazovanja' (čl. 41) are read as the same scale.
* A 'škola različitog zanimanja' is a school that educates for another occupation than the pupil's.
* The exams of čl. 41 st. 4 are a separate matter with its own rule and are left out of both norms.
* The state framework law (63/08) čl. 7 st. 4 gives the same matter to the competent minister, as čl. 41 st. 3 does. It is
  cited in the finding and not needed for the proof; it does not order two provisions of one cantonal act.
-/

namespace BihLaw.Findings.Bih1130

/-- The qualification level of the programme the person goes on to, against the present one. -/
inductive Level where
  | same
  | higher
  | lower
  deriving DecidableEq, Repr

/-- A person who goes on with vocational education in the canton in another programme. -/
structure Move where
  level : Level
  /-- From one school to another. -/
  betweenSchools : Bool
  /-- To another occupation. -/
  otherOccupation : Bool
  deriving DecidableEq, Repr

/-- Who sets the conditions of the move. -/
structure Setters where
  /-- 'stručna tijela škole' (secondary school law čl. 104: teachers' council, class council, stručni aktivi). -/
  expertBodies : Bool
  minister : Bool
  deriving DecidableEq, Repr

/-- Readings of the cases čl. 33 st. 3 covers. -/
inductive Reach where
  /-- Every continuation at the same level, as the words say (taken). -/
  | everyMove
  /-- Only continuation inside one school. -/
  | insideSchool
  deriving DecidableEq, Repr

/-- Readings of 'uvjete … utvrđuje'. -/
inductive Power where
  /-- The body named and no other (taken). -/
  | exclusive
  /-- The body named, without excluding another's further conditions. -/
  | shared
  deriving DecidableEq, Repr

def vetSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 2/25", article := article }

/-- Čl. 33 st. 3: 'Uvjete i načine nastavka obrazovanja za istu razinu kvalifikacije (horizontalna prohodnost) utvrđuju
stručna tijela škole.' Conditions encoded: continuation at the same qualification level; on `Reach.insideSchool` also inside
one school. Compliant: the school's expert bodies set the conditions; on `Power.exclusive` nobody else does. -/
def horizontal (r : Reach) (p : Power) : Norm Move Setters :=
  { source := vetSource "čl. 33 st. 3"
    scope := fun m => m.level = .same ∧ (r = .insideSchool → m.betweenSchools = false)
    deontic := .duty fun _ c => c.expertBodies = true ∧ (p = .exclusive → c.minister = false) }

/-- Čl. 41 st. 3: 'Uvjete za prijelaz iz škole u školu različitog zanimanja ili stupnja obrazovanja utvrđuje ministar.'
Conditions encoded: from school to school, and another occupation or another level. Compliant: the minister sets the
conditions; on `Power.exclusive` nobody else does. -/
def transfer (p : Power) : Norm Move Setters :=
  { source := vetSource "čl. 41 st. 3"
    scope := fun m => m.betweenSchools = true ∧ (m.otherOccupation = true ∨ m.level ≠ .same)
    deontic := .duty fun _ c => c.minister = true ∧ (p = .exclusive → c.expertBodies = false) }

/-- A pupil who finished the first year of the three-year programme for car mechanics in one school moves in 2026 to the
three-year programme for electricians in another. -/
def mechanic : Move := { level := .same, betweenSchools := true, otherOccupation := true }

/-- A change of occupation inside one school is only under čl. 33 st. 3. -/
theorem not_narrower (p q : Power) : ¬ MoreSpecific (horizontal .everyMove p) (transfer q) :=
  not_moreSpecific_of (t := { mechanic with betweenSchools := false }) ⟨rfl, fun h => Reach.noConfusion h⟩
    (fun h => Bool.noConfusion h.1)

/-- A move to a school of a higher level is only under čl. 41 st. 3 (and čl. 33 st. 2). -/
theorem not_narrower' (p q : Power) : ¬ MoreSpecific (transfer q) (horizontal .everyMove p) :=
  not_moreSpecific_of (t := { mechanic with level := .higher }) ⟨rfl, Or.inl rfl⟩
    (fun h => Level.noConfusion h.1)

/-- The witness: the car mechanic pupil goes on at the same level, so čl. 33 st. 3 has the school's expert bodies set the
conditions; the pupil goes from one school to a school of another occupation, so čl. 41 st. 3 has the minister set them.
One act, one date, no clause between the two and neither the narrower: genuine. -/
theorem conflict : GenuineConflict (horizontal .everyMove .exclusive) (transfer .exclusive) := by
  refine ⟨mechanic, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Reach.noConfusion h⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl (not_narrower _ _) (not_narrower' _ _)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.1.symm.trans (h2.2 rfl))

/-- Control: a move to a higher or lower level is not under čl. 33 st. 3. -/
theorem apart_other_level (r : Reach) (p q : Power) (m : Move) (h : m.level ≠ .same) :
    ¬ Collide (horizontal r p) (transfer q) m :=
  fun hc => h hc.1.1.1

/-- Not taken: čl. 33 st. 3 only inside one school. The two then never govern one move. -/
theorem apart_insideSchool (p q : Power) (m : Move) :
    ¬ Collide (horizontal .insideSchool p) (transfer q) m :=
  fun hc => Bool.noConfusion ((hc.1.1.2 rfl).symm.trans hc.2.1.1.1)

/-- Not taken: each body may set conditions beside the other's. Both are then honoured together. -/
theorem apart_shared (r : Reach) (m : Move) :
    ¬ Collide (horizontal r .shared) (transfer .shared) m :=
  fun hc => hc.2.2 ⟨true, true⟩
    ⟨⟨rfl, fun h => Power.noConfusion h⟩, ⟨rfl, fun h => Power.noConfusion h⟩⟩

end BihLaw.Findings.Bih1130
