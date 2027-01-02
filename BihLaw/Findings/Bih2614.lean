import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2614: work on a Sunday: an increase of 35 % (pay law čl. 36 st. 1 d) vs 25 % as work on a non-working day (collective agreement 14/25 čl. 28 st. 3 b)

Formalized in MH-1913.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"), čl. 36 st. 1: 'U slučaju prekovremenog rada, rada u neradne dane, noćnog ili
rada u dane državnih praznika zaposleni … ima pravo na naknadu osnovne plaće, srazmjerno vremenu trajanja tog rada, uvećanom za procenat kako slijedi: a) prekovremeni rad 25% b) rad u
neradne dane 25% c) noćni rad 30% d) rad nedjeljom i rad u dane državnih praznika 35%'.

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"):
* čl. 28 st. 3 has the same opening words and the items 'a) prekovremeni rad - 25%; b) rad u neradne dane - 25%; c) noćni rad - 30% i d) rad u dane državnih praznika - 35%.'
* čl. 17 st. 2: 'Sedmično radno vrijeme raspoređeno je na pet radnih dana, osim u slučajevima kada to drugačije zahtijeva organizacija rada poslodavca'; st. 3: who works on the weekly rest
  day gets another day off.
* čl. 30: 'Pravo na … ostale naknade regulisane Zakonom o plaćama … se ostvaruju u skladu s odredbama navedenih propisa.'

**Is a Sunday a 'neradni dan' of the agreement?** Read so here, by the plain word: in a week of five working days it is a day on which no work is done. The PL supports it: its opening words
name only overtime, non-working days, night work and holidays, and yet Sunday has an item, so its 'neradni dani' there include Sunday. The Zakon o radu u institucijama BiH čl. 50 st. 4 l)
names the same four kinds without Sunday.
Against it: the Council of Ministers' decision on these allowances (4/09, čl. 3 st. 1) says that a 'neradni dan' 'u smislu člana 36.' of the PL is a religious holiday with paid leave, and has
Sunday apart (čl. 5). If the agreement uses the word so, it has no rule on Sundays and its čl. 30 sends to the law (`no_collision_if_religious_holidays_only`, `no_collision_if_sent_to_law`).
No words decide.

**Overlap.** Night work, holidays and overtime are left out of the situation for both norms: neither act says whether the percentages are added (BIH-2607), and overtime has its own rule
(BIH-2615).

**KU čl. 5 st. 1** ('primjenjuju se na sva pitanja iz radnih odnosa koja nisu uređena posebnim propisima') is not written as giving way to the PL. This is open (MH-2754, BIH-2615): the PL is
a special law on these very allowances; against that, KU čl. 27, 28 and 33 regulate what the PL regulates too, and čl. 30 sends to it only the other allowances. Read as giving way, the clause
settles the pair for the law (`settled_if_yields`).

**A floor?** The heading of KU čl. 5 speaks of the principle 'in favorem laboratoris', and st. 2 forbids an employer's general act to give less than the law and the agreement. That binds such an
act and does not say that the agreement's own sums are minimums: they are fixed ones, paid from the budget by decision of the head. An inference; read as the least that is due they leave no
collision (`no_collision_if_minimum`).

**Rank.** By the Zakon o radu u institucijama BiH čl. 91 st. 1 an agreement regulates rights 'u skladu sa zakonom i drugim propisima': it stands below the law.
-/

namespace BihLaw.Findings.Bih2614

open BihLaw

/-- Hours worked on one day, after 26 February 2025 (KU čl. 57), by a civil servant or employee of an institution of BiH; not by a person of PL čl. 1, a professional soldier (čl. 36 st. 4) or a
police officer (their law čl. 97 st. 5 has a further rule). The hours are neither overtime nor at night nor on a state holiday: another day off in the week is given for them (KU čl. 17 st. 3). -/
structure Work where
  /-- the employer is an institution bound by the agreement (KU čl. 3) -/
  bound : Bool
  hours : Nat
  sunday : Bool
  /-- the day is outside the five working days of the employee's week (KU čl. 17 st. 2) -/
  outsideWorkingWeek : Bool
  /-- a religious holiday for which the employee has paid leave (decision 4/09 čl. 3 st. 1) -/
  religiousHoliday : Bool
  deriving Repr

def lawAct : String := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
    article := "čl. 36 st. 1 tač. d" }

def agreementSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article := article }

/-- PL čl. 36 st. 1 d) (quoted above). The conduct is what is paid for the hours, in per cent of the basic pay for one hour. Condition: work on a Sunday. Taken as the least that is due, since
another item may cover the same hours; a fixed sum would collide all the more. -/
def law : Norm Work Nat :=
  { source := lawSource
    enacted := 20080701
    scope := fun w => w.sunday = true
    deontic := .duty fun w paid => 135 * w.hours ≤ paid }

/-- KU čl. 28 st. 3 b) (quoted above). Conditions: an institution the agreement binds; a non-working day, by the employee's week or as a religious holiday. -/
def agreement : Norm Work Nat :=
  { source := agreementSource "čl. 28 st. 3 tač. b"
    enacted := 20250226
    scope := fun w => w.bound = true ∧ (w.outsideWorkingWeek = true ∨ w.religiousHoliday = true)
    deontic := .duty fun w paid => paid = 125 * w.hours }

/-- All such work on a Sunday that is no working day of the employee's week is a case of the collision. -/
theorem collide_of_rule (w : Work) (hb : w.bound = true) (hs : w.sunday = true) (ho : w.outsideWorkingWeek = true) (hh : 0 < w.hours) :
    Collide agreement law w := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hb, Or.inl ho⟩, Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro paid ⟨h1, h2⟩
  have h1' : paid = 125 * w.hours := h1
  have h2' : 135 * w.hours ≤ paid := h2
  omega

/-- An employee with a week from Monday to Friday works six hours on a Sunday that is no holiday, and has a day off for it in the same week. -/
def witness : Work := { bound := true, hours := 6, sunday := true, outsideWorkingWeek := true, religiousHoliday := false }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law gives the basic pay for the six hours increased by 35 %; the agreement, which has no item for Sundays, increases it by 25 % as work on a non-working day. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_rule witness rfl rfl rfl (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness := by
  have hc := collide_of_rule witness rfl rfl rfl (by decide)
  exact (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- On a non-working Saturday the agreement's sum has no rule of item d) against it. -/
theorem no_collision_on_other_days (w : Work) (h : w.sunday = false) : ¬ Collide agreement law w := by
  intro hc
  have h' : w.sunday = true := hc.2.1.1
  rw [h] at h'
  contradiction

/-- Where the Sunday is a working day of the employee's week (shift work), the agreement's item b) does not apply. -/
theorem no_collision_in_shifts (w : Work) (ho : w.outsideWorkingWeek = false) (hr : w.religiousHoliday = false) : ¬ Collide agreement law w := by
  intro hc
  have h' : w.outsideWorkingWeek = true ∨ w.religiousHoliday = true := hc.1.1.2
  rw [ho, hr] at h'
  cases h' <;> contradiction

/-! ## Controls: the readings not taken -/

/-- 'Neradni dani' are only the religious holidays with paid leave, as decision 4/09 čl. 3 st. 1 explains the word of PL čl. 36. -/
def agreementReligious : Norm Work Nat := { agreement with scope := fun w => w.bound = true ∧ w.religiousHoliday = true }

theorem no_collision_if_religious_holidays_only : ¬ Collide agreementReligious law witness :=
  fun hc => absurd (show false = true from hc.1.1.2) (by decide)

/-- The allowance for Sundays is one of the 'ostale naknade' that KU čl. 30 leaves to the pay law. -/
def agreementSentToLaw : Norm Work Nat :=
  { agreement with exceptions := [{ source := agreementSource "čl. 30", holds := fun w => w.sunday = true }] }

theorem no_collision_if_sent_to_law (w : Work) : ¬ Collide agreementSentToLaw law w :=
  fun h => not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h.2.1.1⟩ h

/-- The agreement's 25 % is the least that is due. -/
def agreementMinimum : Norm Work Nat := { agreement with deontic := .duty fun w paid => 125 * w.hours ≤ paid }

theorem no_collision_if_minimum (w : Work) : ¬ Collide agreementMinimum law w := by
  intro hc
  apply hc.2.2 (135 * w.hours)
  refine ⟨?_, Nat.le_refl _⟩
  show 125 * w.hours ≤ 135 * w.hours
  omega

/-- KU čl. 5 st. 1 read as giving way wherever the pay law has a rule. -/
def agreementYields : Norm Work Nat := { agreement with yields := fun src => src.act = lawAct }

theorem settled_if_yields : Settled law agreementYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | posterior => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact Rank.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2614
