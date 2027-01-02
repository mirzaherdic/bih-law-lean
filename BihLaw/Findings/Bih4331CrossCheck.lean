import BihLaw.Defeasible

/-!
# BIH-4331, cross-check (MH-3961)

Second formalization, written from the claim and the articles' text only.

Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, čl. 101:
"Naknadu umjesto plaće iz člana 99. ovog Zakona može ostvariti i radnik - otac djeteta, odnosno njegov usvojitelj ukoliko
porodiljsko odsustvo koristi zbog smrti majke djeteta ili zbog toga što je majka napustila dijete ili je iz opravdanih
razloga spriječena koristiti porodiljsko odsustvo."

FBiH Zakon o radu: čl. 62 st. 4 "Nakon 42 dana poslije porođaja pravo na porođajno odsustvo može koristiti i radnik- otac
djeteta, ako se roditelji tako sporazumiju."; čl. 68 st. 1 "Za vrijeme korištenja porođajnog odsustva, radnik ima pravo na
naknadu plaće, u skladu sa posebnim zakonom." Čl. 62 st. 5 separately gives the father the leave in the three cases of the
canton's čl. 101.

Two clauses may make room for the canton's law: 'u skladu sa posebnim zakonom' (čl. 68 st. 1) and 'ako drugim zakonom …
nije drugačije određeno' (čl. 1). Neither says whether a canton's law is meant.

FBiH Zakon o materijalnoj podršci porodicama s djecom čl. 46: the compensation 'će se nastaviti isplaćivati u skladu s
kantonalnim propisima … do donošenja posebnog propisa u skladu s odredbama Zakona o radu, … a najkasnije do tri godine od
dana stupanja na snagu ovog zakona'. That law entered into force on 9 July 2022 (52/22 of 1 July 2022, čl. 50).
-/

namespace BihLaw.Findings.Bih4331CrossCheck

/-- An employed father on maternity leave who asks for the compensation in Zeničko-dobojski kanton. -/
structure Situation where
  /-- Works under an employment contract (Zakon o radu čl. 6). -/
  worker : Bool
  /-- Uses the maternity leave. -/
  onLeave : Bool
  daysSinceBirth : Nat
  /-- The parents agreed that he uses it (čl. 62 st. 4). -/
  agreement : Bool
  motherDied : Bool
  motherLeftChild : Bool
  /-- Some reason keeps the mother from using the leave. Whether it is 'opravdan' is for the body to say; the refusal below
  is asserted only where there is no such reason at all. -/
  motherPrevented : Bool
  /-- Six months of residence in the Canton, or an employer seated there (čl. 99 st. 2), so that only čl. 101 is in question. -/
  connectedToCanton : Bool
  /-- The day of the request, `YYYYMMDD`. -/
  requestDay : Nat

inductive Outcome where
  | compensation
  | nothing
  deriving DecidableEq

def cantonSource : Source where
  jurisdiction := .canton "Zeničko-dobojski"
  rank := .law
  act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
  gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)"
  article := "čl. 101"

def labourSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o radu"
  gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
  article := "čl. 62 st. 4, čl. 68 st. 1"

def transitionSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 52/22, 58/24"
  article := "čl. 46"

/-- Federal right, čl. 68 st. 1 read as giving the right itself. Conditions: a worker on maternity leave, as a father after
the 42nd day by agreement. Exception: up to 9 July 2025 čl. 46 had the compensation paid under the cantons' rules. -/
def right : Norm Situation Outcome where
  source := labourSource
  scope := fun s => s.worker = true ∧ s.onLeave = true ∧ 42 < s.daysSinceBirth ∧ s.agreement = true
  exceptions := [⟨transitionSource, fun s => s.requestDay ≤ 20250709⟩]
  deontic := .permission fun _ o => o = .compensation

/-- Cantonal rule, read as closed: a father on leave for none of the three causes gets no compensation. -/
def refusal : Norm Situation Outcome where
  source := cantonSource
  scope := fun s => s.worker = true ∧ s.onLeave = true ∧ s.connectedToCanton = true ∧
    s.motherDied = false ∧ s.motherLeftChild = false ∧ s.motherPrevented = false
  deontic := .duty fun _ o => o = .nothing

/-- The mother went back to work after two months; the father, a worker who has long lived in the Canton, took over the
leave by agreement and asked for the compensation on 1 September 2026. -/
def witness : Situation where
  worker := true
  onLeave := true
  daysSinceBirth := 60
  agreement := true
  motherDied := false
  motherLeftChild := false
  motherPrevented := false
  connectedToCanton := true
  requestDay := 20260901

theorem right_applies : right.applies witness := by
  refine ⟨⟨rfl, rfl, by decide, rfl⟩, ?_⟩
  intro e he
  simp only [right, List.mem_singleton] at he
  subst he
  show ¬ (20260901 ≤ 20250709)
  decide

theorem collide : Collide right refusal witness :=
  ⟨right_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, .compensation, rfl, fun h => nomatch h⟩

theorem unsettled : ¬ Settled right refusal ∧ ¬ Settled refusal right :=
  unsettled_of_order_ne (by simp [right, refusal, labourSource, cantonSource]) (fun h => h) (fun h => h)

/-- **The conflict**, on the reading that čl. 68 st. 1 gives the right and leaves only amount and procedure to the special
law. The federal law lets this father use the leave and gives every worker on it a compensation; the canton's law gives a
father one only in three cases, none of them his. -/
theorem conflict : GenuineConflict right refusal := ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- The other reading: the canton's law is the 'poseban zakon' of čl. 68 st. 1 (or the 'drugi zakon' of čl. 1) and also
says who has the right, so the federal rule gives way to it. -/
def rightUnderSpecialLaw : Norm Situation Outcome :=
  { right with yields := fun src => src = cantonSource }

/-- On that reading the canton's rule prevails and there is no defect. -/
theorem settled_if_canton_is_special_law : Settled refusal rightUnderSpecialLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, rightUnderSpecialLaw, right, refusal, labourSource, cantonSource])
  | posterior => exact absurd hp.1 (by simp [SameOrder, rightUnderSpecialLaw, right, refusal, labourSource, cantonSource])
  | superior =>
    obtain ⟨h, hy⟩ := hp
    exact hy rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- While čl. 46 ran, nothing collided. -/
theorem no_collision_before_july_2025 {s : Situation} (h : s.requestDay ≤ 20250709) : ¬ Collide right refusal s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- A father whose child's mother has died: nothing collides. -/
theorem no_collision_if_mother_died {s : Situation} (h : s.motherDied = true) : ¬ Collide right refusal s := by
  intro ⟨_, ⟨⟨_, _, _, hd, _⟩, _⟩, _⟩
  rw [h] at hd
  cases hd

end BihLaw.Findings.Bih4331CrossCheck
