import BihLaw.Defeasible

/-!
# BIH-4332, cross-check (MH-3961)

Second formalization, written from the claim and the articles' text only.

Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, čl. 99
st. 2: "Naknadu plaće iz stava (1) ovog člana ostvaruje žena-majka koja ima prebivalište na području Kantona u periodu od
6 mjeseci prije podnošenja zahtjeva ili žena-majka čiji poslodavac ima sjedište na području Kantona pod uslovom da ovo
pravo nije regulisano prema mjestu prebivališta porodilje i da isto pravo ne koristi po nekom drugom propisu."

FBiH Zakon o radu: čl. 62 st. 1 (leave of one year for the woman); čl. 68 st. 1 "Za vrijeme korištenja porođajnog
odsustva, radnik ima pravo na naknadu plaće, u skladu sa posebnim zakonom."

Two clauses may make room for the canton's law: 'u skladu sa posebnim zakonom' (čl. 68 st. 1) and 'ako drugim zakonom …
nije drugačije određeno' (čl. 1). Neither says whether a canton's law is meant.

FBiH Zakon o materijalnoj podršci porodicama s djecom čl. 46: the compensation 'će se nastaviti isplaćivati u skladu s
kantonalnim propisima … do donošenja posebnog propisa u skladu s odredbama Zakona o radu, … a najkasnije do tri godine od
dana stupanja na snagu ovog zakona'. That law entered into force on 9 July 2022 (52/22 of 1 July 2022, čl. 50).
-/

namespace BihLaw.Findings.Bih4332CrossCheck

/-- An employed mother on maternity leave who asks for the compensation in Zeničko-dobojski kanton. -/
structure Situation where
  /-- Works in the Federation under an employment contract (Zakon o radu čl. 6). -/
  worker : Bool
  /-- Uses the maternity leave. -/
  onLeave : Bool
  residesInCanton : Bool
  /-- Whole months of residence in the Canton before the request. -/
  monthsResident : Nat
  employerSeatInCanton : Bool
  /-- The right is regulated by her place of residence (the proviso for an employer seated in the Canton). -/
  regulatedAtResidence : Bool
  /-- She has the same right under another regulation, such as that of the canton where the employer is seated. -/
  paidUnderOtherRegulation : Bool
  /-- The day of the request, `YYYYMMDD`. -/
  requestDay : Nat

/-- The mothers čl. 99 st. 2 names: six months of residence, *or* an employer seated in the Canton under the two provisos
(read with the second case, whose words they follow). -/
def Situation.namedByCanton (s : Situation) : Prop :=
  (s.residesInCanton = true ∧ 6 ≤ s.monthsResident) ∨
    (s.employerSeatInCanton = true ∧ s.regulatedAtResidence = false ∧ s.paidUnderOtherRegulation = false)

inductive Outcome where
  | compensation
  | nothing
  deriving DecidableEq

def cantonSource : Source where
  jurisdiction := .canton "Zeničko-dobojski"
  rank := .law
  act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
  gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)"
  article := "čl. 99 st. 2"

def labourSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o radu"
  gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
  article := "čl. 68 st. 1"

def transitionSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 52/22, 58/24"
  article := "čl. 46"

/-- Federal right, čl. 68 st. 1 read as giving the right itself. Conditions: a worker who uses maternity leave. The case
where another regulation already pays her is left out: there the right is met, and the Canton's refusal takes nothing.
Exception: up to 9 July 2025 čl. 46 had the compensation paid under the cantons' rules. -/
def right : Norm Situation Outcome where
  source := labourSource
  scope := fun s => s.worker = true ∧ s.onLeave = true ∧ s.paidUnderOtherRegulation = false
  exceptions := [⟨transitionSource, fun s => s.requestDay ≤ 20250709⟩]
  deontic := .permission fun _ o => o = .compensation

/-- Cantonal rule, read as closed: a working mother on leave whom čl. 99 st. 2 does not name gets no compensation. -/
def refusal : Norm Situation Outcome where
  source := cantonSource
  scope := fun s => s.worker = true ∧ s.onLeave = true ∧ ¬ s.namedByCanton
  deontic := .duty fun _ o => o = .nothing

/-- A worker who moved to the Canton three months before the request, works for an employer seated outside it, and has no
compensation under any other regulation; the request is of 1 September 2026. -/
def witness : Situation where
  worker := true
  onLeave := true
  residesInCanton := true
  monthsResident := 3
  employerSeatInCanton := false
  regulatedAtResidence := false
  paidUnderOtherRegulation := false
  requestDay := 20260901

theorem right_applies : right.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [right, List.mem_singleton] at he
  subst he
  show ¬ (20260901 ≤ 20250709)
  decide

theorem not_named : ¬ witness.namedByCanton := by
  simp [Situation.namedByCanton, witness]

theorem collide : Collide right refusal witness :=
  ⟨right_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, not_named⟩, .compensation, rfl, fun h => nomatch h⟩

theorem unsettled : ¬ Settled right refusal ∧ ¬ Settled refusal right :=
  unsettled_of_order_ne (by simp [right, refusal, labourSource, cantonSource]) (fun h => h) (fun h => h)

/-- **The conflict**, on the reading that čl. 68 st. 1 gives the right and leaves only amount and procedure to the special
law. Every worker on maternity leave has a right to the compensation; the canton's law withholds it from one who has lived
there for three months and whose employer is seated elsewhere. -/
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

/-- With six months of residence, or where another regulation pays, nothing collides. -/
theorem no_collision_if_resident_or_paid {s : Situation}
    (h : (s.residesInCanton = true ∧ 6 ≤ s.monthsResident) ∨ s.paidUnderOtherRegulation = true) :
    ¬ Collide right refusal s := by
  intro ⟨⟨⟨_, _, hp⟩, _⟩, ⟨⟨_, _, hn⟩, _⟩, _⟩
  cases h with
  | inl h => exact hn (Or.inl h)
  | inr h => rw [h] at hp; cases hp

end BihLaw.Findings.Bih4332CrossCheck
