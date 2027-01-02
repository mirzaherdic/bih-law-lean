import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3976: other tasks of a primary school teacher in Unsko-sanski kanton: six hours of the 40-hour week (Pedagoški standardi i normativi za osnovno obrazovanje čl. 9 st. 2, table) vs items that add up to eight and a half (čl. 9 st. 2 tač. f)

Formalized in MH-3213. Act: Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24), one
paragraph: čl. 9 st. 2, 'Globalni pregled obaveza nastavnika u okviru radne sedmice za punu nastavnu normu'.

* Table: 'Ukupno 1. 31 31 31 31', '2. Razredništvo 3 3 3 3', '3. Ostali poslovi 6 6 6 6', 'Ukupno 1+2+3 40 40 40 40'.
* tač. a: 'Ostali neophodni poslovi se evidentiraju i utvrđuju kao prosječan broj sati sedmično'.
* tač. f, 'Ostali poslovi': 'Dodatna, dopunska i fakultativna nastava 1,5 sat'; 'Slobodne aktivnosti i drugi poslovi utvrđeni godišnjim programom
  rada 1,5 sat'; 'Rad u stručnim organima, stručno usavršavanje i inovacije 2,5 sati'; 'Dežurstvo izvan nastave 2,0 sata'; 'e-škola/digitalizacija 1 sat'.

**Reading.** tač. f splits row 3 of the table into its parts, as tač. c splits row 2 (1 + 0,5 + 1,0 + 0,5 = 3, exactly the row). So each figure of f
is the weekly average to be recorded for that task. An inference from the paragraph's structure. The reading not taken: f gives the most that can be
recorded for each task and the school picks six hours. The secondary standards (2/23, čl. 13 st. 9) say that in words ('maksimalno 6 sati ostalih
poslova'); this act does not. `no_collision_if_maxima` is the control.

Time is counted in half-hours, as weekly averages (tač. a). tač. g (grades 1 to 3: duty 'u odjeljenju') changes the place of the duty and not its hours. The
percentages for combined classes (tač. h) are left out. Both norms have the same condition, a full teaching norm, so no priority rule orders them.
-/

namespace BihLaw.Findings.Bih3976

structure Teacher where
  /-- 'za punu nastavnu normu'. -/
  fullNorm : Bool
  deriving Repr

/-- Weekly averages of the other tasks, in half-hours. -/
structure OtherTasks where
  extraTeaching : Nat
  freeActivities : Nat
  bodiesAndTraining : Nat
  dutyOutsideLessons : Nat
  digital : Nat
  deriving Repr

def OtherTasks.total (c : OtherTasks) : Nat :=
  c.extraTeaching + c.freeActivities + c.bodiesAndTraining + c.dutyOutsideLessons + c.digital

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

/-- The table: '3. Ostali poslovi 6 6 6 6'. Condition: a full teaching norm. Compliant: six hours of other tasks. -/
def table : Norm Teacher OtherTasks :=
  { source := src "čl. 9 st. 2"
    enacted := 20240619
    scope := fun t => t.fullNorm = true
    deontic := .duty fun _ c => c.total = 12 }

/-- tač. f: each task with its hours. Condition: a full teaching norm, which the whole paragraph is about. -/
def items : Norm Teacher OtherTasks :=
  { source := src "čl. 9 st. 2 tač. f"
    enacted := 20240619
    scope := fun t => t.fullNorm = true
    deontic := .duty fun _ c => c.extraTeaching = 3 ∧ c.freeActivities = 3 ∧ c.bodiesAndTraining = 5 ∧
      c.dutyOutsideLessons = 4 ∧ c.digital = 2 }

/-- A mathematics teacher with 16 lessons a week, the full norm. -/
def witness : Teacher := { fullNorm := true }

/-- For the witness the table sets six hours of other tasks and tač. f tasks of 1,5 + 1,5 + 2,5 + 2 + 1 = 8,5 hours. No week has both. One
paragraph, the same condition, no clause on priority. -/
theorem conflict : GenuineConflict table items :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, by
      intro c ⟨ht, h1, h2, h3, h4, h5⟩
      simp only [OtherTasks.total] at ht
      omega⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Every task of tač. f done by a class teacher, with the 31 hours of row 1 and the 3 of row 2: 42,5 hours (85 halves) and not 40. -/
theorem class_teacher_week (c : OtherTasks)
    (h : c.extraTeaching = 3 ∧ c.freeActivities = 3 ∧ c.bodiesAndTraining = 5 ∧ c.dutyOutsideLessons = 4 ∧ c.digital = 2) :
    62 + 6 + c.total = 85 := by
  simp only [OtherTasks.total]; omega

/-- The reading not taken: the figures of tač. f are the most that can be recorded for each task. -/
def itemsAsMaxima : Norm Teacher OtherTasks :=
  { items with deontic := .duty fun _ c => c.extraTeaching ≤ 3 ∧ c.freeActivities ≤ 3 ∧ c.bodiesAndTraining ≤ 5 ∧
      c.dutyOutsideLessons ≤ 4 ∧ c.digital ≤ 2 }

/-- Control: on that reading six hours can be picked from the list. -/
theorem no_collision_if_maxima (t : Teacher) : ¬ Collide table itemsAsMaxima t := fun h =>
  h.2.2 { extraTeaching := 3, freeActivities := 3, bodiesAndTraining := 5, dutyOutsideLessons := 1, digital := 0 }
    ⟨rfl, Nat.le_refl 3, Nat.le_refl 3, Nat.le_refl 5, Nat.le_of_ble_eq_true rfl, Nat.le_of_ble_eq_true rfl⟩

end BihLaw.Findings.Bih3976
