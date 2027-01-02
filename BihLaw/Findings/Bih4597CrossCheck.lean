import BihLaw.Defeasible

/-!
# BIH-4597, cross-check (MH-3989): overtime at night in a cantonal body of ŽZH, one increase or both

Decree 16/26 čl. 5 st. 1 and 2 against čl. 27 st. 1, 2 and 5 of the pay law of budget users 14/26. Written without
opening the first formalization.
-/

namespace BihLaw.Findings.Bih4597CrossCheck

open BihLaw

/-- Whom the two acts may cover. -/
inductive Worker where
  /-- civil servant or employee of a cantonal body (law čl. 2 st. 1 d), also of the judiciary by čl. 1 st. 3 of both -/
  | servantOrEmployee
  /-- staff of primary and secondary schools: law čl. 49 st. 1 gives them the allowances of čl. 27 to 39 -/
  | schoolStaff
  /-- elected officials, ministers, advisers, attorneys: 'zaposlenik' in the decree (čl. 1), not named in čl. 27 -/
  | official
  /-- police officers, judges, prosecutors: outside both (law čl. 1 st. 2, decree čl. 1 st. 2) -/
  | excluded
  deriving DecidableEq

/-- The grounds both lists name. Standby, the law's one exception in st. 2, is no ground of the decree. -/
inductive Ground where
  | overtime
  | night
  | restDay
  | holiday
  deriving DecidableEq

/-- One hour of work. -/
structure Hour where
  /-- the day, as YYYYMMDD -/
  day : Nat
  worker : Worker
  /-- the hour of the day in which it starts, 0 to 23 -/
  clock : Nat
  /-- beyond full working time -/
  beyondFullTime : Bool
  /-- hours of overtime in that week, this one included -/
  weeklyOvertime : Nat
  restDay : Bool
  holiday : Bool
  /-- works in shifts by the schedule (decree čl. 5 st. 4) -/
  shifts : Bool
  /-- the ruling of decree čl. 5 st. 5, in line with the record of working time (st. 6) -/
  rulingAndRecord : Bool

/-- The grounds as the law defines them: night 22 to 6 (čl. 2 st. 1 k), overtime 'najviše do osam sati tjedno' (l). -/
def lawGround (h : Hour) : Ground → Prop
  | .overtime => h.beyondFullTime = true ∧ h.weeklyOvertime ≤ 8
  | .night => 22 ≤ h.clock ∨ h.clock < 6
  | .restDay => h.restDay = true
  | .holiday => h.holiday = true

/-- The grounds as the decree defines them: night 22 to 7 (čl. 2 a), overtime without a weekly limit (b). Its st. 4
ties a shift worker's rest day to that worker's own weekly rest, which `restDay` then means. -/
def decreeGround (h : Hour) : Ground → Prop
  | .overtime => h.beyondFullTime = true
  | .night => 22 ≤ h.clock ∨ h.clock < 7
  | .restDay => h.restDay = true
  | .holiday => h.holiday = true

/-- Which increases are paid for the hour. -/
abbrev Paid := Ground → Bool

def decreeSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Uredba o naknadama koje nemaju karakter plaće"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/26"
    article := "čl. 5 st. 2, 1" }

def lawSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26"
    article := "čl. 27 st. 2, 1, 5" }

/-- Decree čl. 1, 5 st. 1, 5 and 6; applied from 1. 6. 2026 (čl. 10): an hour on at least one of its grounds. -/
def DecreeScope (h : Hour) : Prop :=
  20260601 ≤ h.day ∧ h.worker ≠ .excluded ∧ h.rulingAndRecord = true ∧ ∃ g, decreeGround h g

/-- Law čl. 27 st. 1, for school staff through čl. 49 st. 1; applied from 1. 6. 2026 (čl. 60). The manner of using the
right is left to the decree (st. 5), so the ruling is a condition here too. -/
def LawScope (h : Hour) : Prop :=
  20260601 ≤ h.day ∧ (h.worker = .servantOrEmployee ∨ h.worker = .schoolStaff) ∧ h.rulingAndRecord = true ∧
    ∃ g, lawGround h g

/-- Čl. 5 st. 1: 'Zaposleniku će se osnovna plaća uvećati za: a) prekovremeni rad 50 %, b) rad noću 35 % …'; st. 2:
'Naknade iz stavka (1) ovoga članka se međusobno isključuju.' One increase for a ground that is met, never two. -/
def decree : Norm Hour Paid :=
  { source := decreeSource, enacted := 20260707, scope := DecreeScope
    deontic := .duty fun h p => (∃ g, decreeGround h g ∧ p g = true) ∧
      ∀ g k, p g = true → p k = true → g = k }

/-- Čl. 27 st. 1: 'ima pravo na naknadu osnovne plaće, razmjerno vremenu trajanja tog rada, uvećanom za postotak
utvrđen propisom Vlade'; st. 2: 'Naknade iz stavka (1) ovoga članka se međusobno ne isključuju, osim naknade za
pripravnost za rad.' Every ground that is met is paid. -/
def law : Norm Hour Paid :=
  { source := lawSource, enacted := 20260618, scope := LawScope
    deontic := .duty fun h p => ∀ g, lawGround h g → p g = true }

theorem unsettled : ¬ Settled decree law ∧ ¬ Settled law decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The whole class: any hour both norms govern in which two of the law's grounds meet. -/
theorem collide_of {h : Hour} (hd : DecreeScope h) (hl : LawScope h) {g k : Ground} (hne : g ≠ k)
    (hg : lawGround h g) (hk : lawGround h k) : Collide decree law h :=
  ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hl,
    fun _ ⟨h1, h2⟩ => hne (h1.2 g k (h2 g hg) (h2 k hk))⟩

/-- 10 September 2026, a Thursday, 23:00 to 24:00: a civil servant of a ministry works the third hour of overtime of
the week, with a ruling and a record. -/
def witness : Hour :=
  { day := 20260910, worker := .servantOrEmployee, clock := 23, beyondFullTime := true, weeklyOvertime := 3
    restDay := false, holiday := false, shifts := false, rulingAndRecord := true }

theorem witness_decree : DecreeScope witness :=
  ⟨by decide, by decide, rfl, .overtime, rfl⟩

theorem witness_law : LawScope witness :=
  ⟨by decide, Or.inl rfl, rfl, .overtime, rfl, by decide⟩

/-- **Conflict.** The hour is overtime and night work under the definitions of both acts. The decree pays one of the
two increases, the law both. -/
theorem conflict : GenuineConflict decree law :=
  ⟨witness, collide_of witness_decree witness_law (g := .overtime) (k := .night) (by decide)
    ⟨rfl, by decide⟩ (Or.inl (by decide)), unsettled⟩

/-- The law is the norm to apply (*lex superior*). -/
theorem law_prevails : PrevailsBy .superior law decree :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## The amounts -/

/-- The percentages of čl. 5 st. 1. -/
def rate : Ground → Nat
  | .overtime => 50
  | .night => 35
  | .restDay => 30
  | .holiday => 50

def total (p : Paid) : Nat :=
  let part := fun g => if p g then rate g else 0
  part .overtime + part .night + part .restDay + part .holiday

/-- The same in money: for the witness's hour the law's reading gives at least 85%. -/
theorem law_gives_85 {p : Paid} (h : ∀ g, lawGround witness g → p g = true) : 85 ≤ total p := by
  have h1 := h .overtime ⟨rfl, by decide⟩
  have h2 := h .night (Or.inl (by decide))
  simp only [total, h1, h2, rate]
  simp
  omega

/-- The decree's reading gives at most 50%. -/
theorem decree_gives_50 {p : Paid} (h : ∀ g k, p g = true → p k = true → g = k) : total p ≤ 50 := by
  have h1 := h .overtime .night
  have h2 := h .overtime .restDay
  have h3 := h .overtime .holiday
  have h4 := h .night .restDay
  have h5 := h .night .holiday
  have h6 := h .restDay .holiday
  cases e1 : p .overtime <;> cases e2 : p .night <;> cases e3 : p .restDay <;> cases e4 : p .holiday <;>
    simp_all [total, rate]

/-! ## Controls -/

/-- With one ground only, nothing collides. -/
theorem no_collision_with_one_ground {h : Hour} {g : Ground} (hg : decreeGround h g)
    (hone : ∀ k, lawGround h k → k = g) : ¬ Collide decree law h := by
  intro hc
  refine hc.2.2 (fun k => decide (k = g)) ⟨⟨⟨g, hg, by simp⟩, ?_⟩, ?_⟩
  · intro j k hj hk
    exact (of_decide_eq_true hj).trans (of_decide_eq_true hk).symm
  · intro k hk
    simp [hone k hk]

/-- From six to seven in the morning only the decree calls the work night work, so overtime then is one ground in the
law and nothing collides. -/
theorem no_collision_six_to_seven : ¬ Collide decree law { witness with clock := 6 } := by
  refine no_collision_with_one_ground (g := .overtime) rfl ?_
  intro k hk
  cases k with
  | overtime => rfl
  | night => exact absurd hk (by simp [lawGround])
  | restDay => cases (hk : false = true)
  | holiday => cases (hk : false = true)

/-- Decree čl. 1 st. 1 covers allowances 'čiji uvjeti, kriteriji, visina, način ili postupak ostvarivanja nisu regulirani
Zakonom'. Read so that its čl. 5 st. 2 gives way wherever the law says whether allowances meet, the pair is settled. -/
theorem settled_if_decree_gives_way :
    Settled law { decree with yields := fun src => src.act = lawSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.bylaw = Rank.law)
  | posterior => cases (h.2.1 : Rank.bylaw = Rank.law)
  | express => exact h.elim id (fun h => h.1)
  | superior => exact h.2 rfl

/-- Why that reading is not taken: the law's st. 2 reaches every worker for whom čl. 5 st. 2 could matter under the law
(servants and employees by čl. 27, school staff by čl. 49 st. 1), so the rule would be left with the officials alone,
whose own list (čl. 11 st. 1) has no such allowance and whose 'ostale naknade' follow the servants' rules (st. 3). The percentage is not regulated by the law, which puts these allowances in
the decree. -/
theorem law_covers_all_but_officials {h : Hour} (hd : DecreeScope h) (hg : ∃ g, lawGround h g)
    (ho : h.worker ≠ .official) : LawScope h := by
  refine ⟨hd.1, ?_, hd.2.2.1, hg⟩
  have hx := hd.2.1
  cases hw : h.worker <;> simp_all

/-- Čl. 27 st. 5 of the law ('Visina i način ostvarivanja prava') read as leaving to the Government also whether the
allowances are added: the law would give way. Its st. 2 decides that question itself. -/
theorem settled_if_delegation_covers_it :
    Settled decree { law with yields := fun src => src.act = decreeSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.law = Rank.bylaw)
  | posterior => cases (h.2.1 : Rank.law = Rank.bylaw)
  | express => exact h.elim id (fun h => h.1)
  | superior => exact h.2 rfl

end BihLaw.Findings.Bih4597CrossCheck
