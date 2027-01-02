import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2636: one-time aid on the death of a police officer of the institutions of BiH: six average net salaries (KU čl. 31 st. 1) vs six times the officer's own last net salary (PS čl. 92 st. 3)

Formalized in MH-1922.

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"), in force from 26. 2. 2025; čl. 1 counts 'policijskih službenika' among the 'zaposleni':
* čl. 31 st. 1: 'U slučaju smrti zaposlenog, članovima njegovog užeg domaćinstva, poslodavac je dužan isplatiti jednokratnu novčanu pomoć, u visini šest prosječnih mjesečnih neto plaća u Bosni i Hercegovini.'
* čl. 5 st. 1: 'Odredbe Ugovora primjenjuju se na sva pitanja iz radnih odnosa koja nisu uređena posebnim propisima.'

Zakon o policijskim službenicima Bosne i Hercegovine (Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12; the Parliamentary Assembly's unofficial consolidated text; "PS"):
* čl. 92 st. 3: 'Porodica koju je preminuli policijski službenik izdržavao ima pravo na jednokratnu finansijsku pomoć u iznosu posljednje neto plaće koju je primio preminuli uvećane šest puta.'

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"):
* čl. 43 st. 1: in the case of an employee's death the family gets six average net salaries. St. 3: 'Izuzetno od odredbi st. (1) i (2) ovog člana, u slučaju smrti policijskog službenika primjenjuju se odgovarajuće
  odredbe člana 92. Zakona o policijskim službenicima Bosne i Hercegovine.'
* čl. 56 st. 2: a head who approves an allowance contrary to čl. 30 to 48 is fined, so the amount is taken as exact.

Readings the proof rests on, each with the other one as a control.
* KU čl. 5 st. 1 is not read as giving way to PS and PL čl. 43 st. 3. This is the main doubt: both are special rules on this very aid (`settled_if_yields`).
* Both texts speak of one and the same aid, 'jednokratna', not of two owed side by side (`no_collision_if_two_aids`), and of an amount, not a least amount (`no_collision_if_minimum`).

Modelling choices.
* Situation: a police officer has died and one person claims the aid. The groups differ ('uže domaćinstvo'; the family the officer supported), so each is a field; the witness belongs to both.
* Čl. 92 st. 1 and 2 speak of death on duty, st. 3 does not. The witness died on duty, so the reading of st. 3 does not matter (`conflict_if_only_on_duty`).
* Conduct: the aid paid, in fening.

Priority (`docs/method/conflicts.md`, "A collective agreement against a law"): the agreement stands below the law (Zakon o radu u institucijama BiH čl. 91 st. 1).
-/

namespace BihLaw.Findings.Bih2636

open BihLaw BihLaw.Patterns

/-- A claim to the aid after the death of a police officer. -/
structure Claim where
  /-- the claimant is a member of the officer's 'uže domaćinstvo' -/
  household : Bool
  /-- the claimant is of the family the officer supported -/
  supported : Bool
  onDuty : Bool
  /-- the officer's last net salary, in fening -/
  lastNet : Nat
  /-- the average monthly net salary in BiH, in fening -/
  averageNet : Nat
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o policijskim službenicima Bosne i Hercegovine"

def kuSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article }

def psSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12", article }

/-- KU čl. 31 st. 1 (quoted above).

Conditions: an employee has died (the situation type); the claimant is of the closest household. Compliant: six average net salaries. -/
def agreement : Norm Claim (Qty .fening) :=
  { source := kuSource "čl. 31 st. 1"
    scope := fun s => s.household = true
    deontic := exactly fun s => ⟨6 * s.averageNet⟩ }

/-- PS čl. 92 st. 3 (quoted above), to which PL čl. 43 st. 3 sends.

Conditions: a police officer has died (the situation type); the claimant is of the family the officer supported. Compliant: six times the last net salary. -/
def law : Norm Claim (Qty .fening) :=
  { source := psSource "čl. 92 st. 3"
    scope := fun s => s.supported = true
    deontic := exactly fun s => ⟨6 * s.lastNet⟩ }

/-- For a claimant of both groups the two collide whenever the last salary was not exactly the average one. -/
theorem collide_of_ne (s : Claim) (hh : s.household = true) (hs : s.supported = true) (h : s.lastNet ≠ s.averageNet) :
    Collide agreement law s :=
  ⟨Norm.applies_of_no_exceptions rfl hh, Norm.applies_of_no_exceptions rfl hs,
    clash_exactly (Qty.ne_of_val_ne (by show 6 * s.averageNet ≠ 6 * s.lastNet; omega))⟩

/-- Round figures chosen for the example: a last net salary of 2.000 KM, an average one of 1.500 KM. -/
def witness : Claim := { household := true, supported := true, onDuty := true, lastNet := 200000, averageNet := 150000 }

/-- An officer dies on duty and leaves a spouse of the same household whom the officer supported: the law gives 12.000 KM, the agreement 9.000 KM.
The agreement stands below the law and, as read here, neither gives way to the other, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_ne witness rfl rfl (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 92 st. 3 read with st. 1 and 2, for death on duty only. -/
def lawOnDuty : Norm Claim (Qty .fening) :=
  { law with scope := fun s => s.supported = true ∧ s.onDuty = true }

theorem conflict_if_only_on_duty : GenuineConflict agreement lawOnDuty :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash_exactly (Qty.ne_of_val_ne (by decide))⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: each sum is only the least that is owed. -/
def agreementMinimum : Norm Claim (Qty .fening) :=
  { agreement with deontic := atLeast fun s => ⟨6 * s.averageNet⟩ }

def lawMinimum : Norm Claim (Qty .fening) :=
  { law with deontic := atLeast fun s => ⟨6 * s.lastNet⟩ }

theorem no_collision_if_minimum (s : Claim) : ¬ Collide agreementMinimum lawMinimum s :=
  fun h => not_clash_atLeast_atLeast _ _ s h.2.2

/-- Control: two aids owed side by side. Conduct: what is paid under the agreement and what under the law. -/
def agreementOwnAid : Norm Claim (Nat × Nat) :=
  { source := kuSource "čl. 31 st. 1", scope := agreement.scope, deontic := .duty fun s c => c.1 = 6 * s.averageNet }

def lawOwnAid : Norm Claim (Nat × Nat) :=
  { source := psSource "čl. 92 st. 3", scope := law.scope, deontic := .duty fun s c => c.2 = 6 * s.lastNet }

theorem no_collision_if_two_aids (s : Claim) : ¬ Collide agreementOwnAid lawOwnAid s :=
  fun h => h.2.2 (6 * s.averageNet, 6 * s.lastNet) ⟨rfl, rfl⟩

/-- Control, the other reading of KU čl. 5 st. 1: PS is a 'poseban propis', and the agreement gives way where it has a rule. -/
def agreementYields : Norm Claim (Qty .fening) :=
  { agreement with yields := fun src => src.act = lawAct }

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

end BihLaw.Findings.Bih2636
