import BihLaw.Defeasible

/-!
# BIH-3976, blind cross-check (MH-3717)

Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24), čl. 9 st. 2: the
weekly hours of a teacher's 'ostali poslovi'. The table gives one figure, tač. f the hours of each item.
Hours are counted in half hours.
-/

namespace BihLaw.Findings.Bih3976CrossCheck

/-- A teacher's week of duties. -/
structure Week where
  /-- A teacher (class or subject teaching) of a primary school of the canton. -/
  teacher : Bool
  /-- The teacher has the full teaching norm ('za punu nastavnu normu'). -/
  fullNorm : Bool
  /-- The teacher works in a combined class (tač. h: 'priznaje uvećano angažiranje'). -/
  combinedClass : Bool

/-- Average weekly half hours assigned to each item of 'ostali poslovi'. -/
structure OtherTasks where
  /-- 'Dodatna, dopunska i fakultativna nastava' -/
  extraTeaching : Nat
  /-- 'Slobodne aktivnosti i drugi poslovi utvrđeni godišnjim programom rada' -/
  activities : Nat
  /-- 'Rad u stručnim organima, stručno usavršavanje i inovacije' -/
  professional : Nat
  /-- 'Dežurstvo izvan nastave' -/
  supervision : Nat
  /-- 'e-škola/digitalizacija' -/
  eSchool : Nat

def OtherTasks.total (c : OtherTasks) : Nat :=
  c.extraTeaching + c.activities + c.professional + c.supervision + c.eSchool

def src (article : String) : Source where
  jurisdiction := .canton "Unsko-sanski"
  rank := .bylaw
  act := "Pedagoški standardi i normativi za osnovno obrazovanje"
  gazette := "Službeni glasnik Unsko-sanskog kantona 20/24"
  article := article

/-- čl. 9 st. 2 tač. h: 'Za rad s kombinovanim odjeljenjima u okviru radne sedmice nastavniku se priznaje uvećano
angažiranje'. It may change the distribution of the week, so it is taken out of both norms. -/
def combined : Exception Week where
  source := src "čl. 9 st. 2 tač. h"
  holds w := w.combinedClass = true

/-- čl. 9 st. 2, table: 'Globalni pregled obaveza nastavnika u okviru radne sedmice za punu nastavnu normu: … 3. Ostali
poslovi 6 6 6 6 … Ukupno 1+2+3 40 40 40 40'. All four columns (class teaching and the three subject norms) have 6. -/
def table : Norm Week OtherTasks where
  source := src "čl. 9 st. 2"
  enacted := 20240619
  scope w := w.teacher = true ∧ w.fullNorm = true
  exceptions := [combined]
  deontic := .duty fun _ c => c.total = 12

/-- čl. 9 st. 2 tač. f: 'Ostali poslovi: Dodatna, dopunska i fakultativna nastava 1,5 sat; Slobodne aktivnosti i drugi
poslovi utvrđeni godišnjim programom rada 1,5 sat; Rad u stručnim organima, stručno usavršavanje i inovacije 2,5 sati;
Dežurstvo izvan nastave 2,0 sata; e-škola/digitalizacija 1 sat'. Tač. a: these are 'prosječan broj sati sedmično'. The
item stands under st. 2, so it has the paragraph's condition (the full teaching norm). -/
def items : Norm Week OtherTasks where
  source := src "čl. 9 st. 2 tač. f"
  enacted := 20240619
  scope w := w.teacher = true ∧ w.fullNorm = true
  exceptions := [combined]
  deontic := .duty fun _ c =>
    c.extraTeaching = 3 ∧ c.activities = 3 ∧ c.professional = 5 ∧ c.supervision = 4 ∧ c.eSchool = 2

def witness : Week := ⟨true, true, false⟩

theorem unsettled : ¬ Settled table items ∧ ¬ Settled items table :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A teacher with the full norm, not in a combined class: the table gives 6 hours a week to the other tasks, the items
of the same heading take 1,5 + 1,5 + 2,5 + 2 + 1 = 8,5 hours. No assignment of hours keeps both. -/
theorem conflict : GenuineConflict table items := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩, unsettled⟩
  · simp [table, combined, witness]
  · simp [items, combined, witness]
  · intro c ⟨h, h1, h2, h3, h4, h5⟩
    simp only [OtherTasks.total] at h
    omega

/-- Control: the items of the class teacher's work (tač. c: 1 + 0,5 + 1 + 0,5 hours) do add up to the table's row
'2. Razredništvo 3', so the lettered lists are meant as the breakdown of the rows. -/
theorem homeroom_items_fit : 2 + 1 + 2 + 1 = 2 * 3 := rfl

/-- Control: with the hours of the items, the week of the table has 42,5 hours, not 40. -/
theorem week_with_items : 2 * 31 + 2 * 3 + (3 + 3 + 5 + 4 + 2) = 2 * 42 + 1 := rfl

/-- Control: without the supervision outside lessons (teachers of the first three grades, tač. g) the items still take
6,5 hours. -/
theorem without_supervision : 3 + 3 + 5 + 2 ≠ 12 := by decide

/-- Control, the reading not taken: were the items only ceilings, six hours could be spread over them. -/
theorem no_collision_if_ceilings : ∃ c : OtherTasks, c.total = 12 ∧ c.extraTeaching ≤ 3 ∧ c.activities ≤ 3 ∧
    c.professional ≤ 5 ∧ c.supervision ≤ 4 ∧ c.eSchool ≤ 2 :=
  ⟨⟨2, 2, 4, 3, 1⟩, by simp [OtherTasks.total]⟩

end BihLaw.Findings.Bih3976CrossCheck
