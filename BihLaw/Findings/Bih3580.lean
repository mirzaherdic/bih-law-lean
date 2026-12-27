import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3580: a soldier who flees in combat and weakens the unit: two to twelve years (čl. 246q st. 1) vs one to ten years (čl. 246t st. 1, 246s st. 1)

Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15,
40/15, 35/18, 46/21, 31/23, 47/23; 37/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-2450.

The law: 'Ko u toku borbe ili neposredno pred borbu oslabi borbenu gotovost u jedinici ili nanese štetu borbenoj situaciji, izazivanjem nezadovoljstva među vojnicima,
širenjem uznemirujućih vijesti, bježanjem, bacanjem oružja ili municije ili širenjem straha ili na drugi način, kaznit će se kaznom zatvora od dvije do dvanaest godina.' (čl. 246q
st. 1). 'Vojno lice koje za vrijeme borbe ili neposredno pred borbu bez dopuštenja napusti svoju dužnost, kaznit će se kaznom zatvora od jedne do deset godina.' (čl. 246t st. 1).
'Vojno lice koje za vrijeme borbe ili neposredno pred borbu ne izvrši svoju dužnost, pa time prouzrokuje štetne posljedice za vojnu jedinicu, sigurnosnu operaciju ili za borbenu
situaciju, kaznit će se kaznom zatvora od jedne do deset godina.' (čl. 246s st. 1).

Modelling choices.
* Situation: conduct in combat or immediately before it, without particularly grave consequences (čl. 246q st. 3, 246s st. 2 and 246t st. 2 have their own bands).
* A soldier who flees leaves their duty without permission and does not do it: `LeavesDuty` and `FailsDuty` hold for flight. Weakening the unit's readiness is a harmful consequence for the unit.
* 'Ko' in čl. 246q is anyone: the chapter writes 'vojno lice' or 'vojni starješina' where it means them (st. 2 of the same article), and 'ko' elsewhere (čl. 246n). Civilians who serve with a unit can spread
  alarming news, or flee.
* The list of ways in čl. 246q ends with 'ili na drugi način': one class, compared whole. So are the harms of čl. 246s.
* What if single alternatives are compared? The answer then turns round with the choice: flight alone, by soldiers only, is narrower than both other articles, and čl. 246q would prevail
  (`settled_flight_of_soldiers_246t`, `settled_flight_of_soldiers_246s`); harm to the battle alone makes čl. 246s narrower than čl. 246q, and čl. 246s would prevail (`settled_battle_harm_alone`).
  The first leaves out that čl. 246q says 'ko', the second that čl. 246s names other harms. This is the main doubt.
* Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: the witness sentence is above the ceiling of čl. 246t and 246s.
* One offence described twice, or two (čl. 53 st. 1)? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". The same soldier, the same flight and the same harm, the unit's strength
  in combat, which čl. 246s names in nearly the same words and čl. 246t takes for granted. Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, all three articles from 53/06, no clause.
* Conduct: the punishment determined for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 48 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within
  it, the other the duty to stay within it. As two duties only, overlapping bands would not collide. Prison runs from 30 days to 20 years (čl. 42 st. 1),
  written as 1 to 240 months.
-/

namespace BihLaw.Findings.Bih3580

/-- Conduct: the prison sentence determined for the act, in months. -/
structure Punishment where
  months : Nat
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prison (lo hi : Nat) (p : Punishment) : Prop := lo ≤ p.months ∧ p.months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- How the harm is done: the list of čl. 246q st. 1. -/
inductive Way where
  /-- 'Izazivanjem nezadovoljstva među vojnicima', 'širenjem uznemirujućih vijesti', 'širenjem straha'. -/
  | words
  /-- 'Bježanjem'. -/
  | flight
  /-- 'Bacanjem oružja ili municije'. -/
  | throwingWeapons
  /-- 'Ili na drugi način'. -/
  | other
  deriving DecidableEq, Repr

/-- Someone's conduct in combat or immediately before it, without particularly grave consequences. -/
structure Case where
  /-- 'Vojno lice' (čl. 1 st. 11). -/
  soldier : Bool
  way : Way
  /-- Leaves their duty without permission otherwise than by flight. -/
  leavesPost : Bool
  /-- Does not do their duty otherwise than by leaving it. -/
  omitsDuty : Bool
  /-- The combat readiness in the unit is weakened. -/
  readinessWeakened : Bool
  /-- The combat situation is harmed. -/
  battleHarmed : Bool
  /-- Another harmful consequence for the unit, or one for a security operation (čl. 246s only). -/
  otherHarm : Bool
  deriving DecidableEq, Repr

/-- 'Bez dopuštenja napusti svoju dužnost' (čl. 246t). -/
def LeavesDuty (s : Case) : Prop := s.way = .flight ∨ s.leavesPost = true

/-- 'Ne izvrši svoju dužnost' (čl. 246s). -/
def FailsDuty (s : Case) : Prop := LeavesDuty s ∨ s.omitsDuty = true

/-- 'Oslabi borbenu gotovost u jedinici ili nanese štetu borbenoj situaciji' (čl. 246q). -/
def Weakens (s : Case) : Prop := s.readinessWeakened = true ∨ s.battleHarmed = true

/-- Čl. 246q st. 1, quoted above. Any way will do ('ili na drugi način'), so the way is no condition. The court may impose any sentence of the band. -/
def weakening246q : Norm Case Punishment :=
  { source := kzSource "čl. 246q st. 1"
    scope := Weakens
    deontic := .permission fun _ p => prison 24 144 p }

/-- Čl. 246t st. 1, quoted above. The court must stay within the band. -/
def leaving246t : Norm Case Punishment :=
  { source := kzSource "čl. 246t st. 1"
    scope := fun s => s.soldier = true ∧ LeavesDuty s
    deontic := .duty fun _ p => prison 12 120 p }

/-- Čl. 246s st. 1, quoted above. The court must stay within the band. -/
def failing246s : Norm Case Punishment :=
  { source := kzSource "čl. 246s st. 1"
    scope := fun s => s.soldier = true ∧ FailsDuty s ∧ (Weakens s ∨ s.otherHarm = true)
    deontic := .duty fun _ p => prison 12 120 p }

/-- Witness: a machine-gunner runs from the line in combat, and the enemy breaks through at the gap. -/
def witness : Case :=
  { soldier := true, way := .flight, leavesPost := false, omitsDuty := false, readinessWeakened := true, battleHarmed := true, otherHarm := false }

/-- A civilian driver with the unit spreads alarming news before the battle: čl. 246q only. -/
def civilian : Case := { witness with soldier := false, way := .words, battleHarmed := false }

/-- A soldier leaves their duty and nothing comes of it: čl. 246t only. -/
def withoutEffect : Case := { witness with readinessWeakened := false, battleHarmed := false }

/-- A soldier does not do their duty and only a security operation suffers: čl. 246s, not čl. 246q. -/
def operationOnly : Case := { withoutEffect with way := .other, omitsDuty := true, otherHarm := true }

/-- The witness in words: a machine-gunner flees in combat, which weakens the unit and harms its situation (čl. 246q), and leaves their duty without permission (čl. 246t). Eleven years are within
the first band and above the second, which ends at ten. A civilian falls under čl. 246q alone, a soldier whose leaving does no harm under čl. 246t alone. -/
theorem conflict : GenuineConflict weakening246q leaving246t :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
      ⟨132⟩, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := civilian) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := withoutEffect) ⟨rfl, Or.inl rfl⟩ (fun h => h.elim Bool.noConfusion Bool.noConfusion))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same flight against čl. 246s, which asks for the harm too: the soldier does not do their duty, and the unit and the battle suffer. -/
theorem conflict_246s : GenuineConflict weakening246q failing246s :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (Or.inl rfl), Or.inl (Or.inl rfl)⟩,
      ⟨132⟩, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := civilian) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := operationOnly) ⟨rfl, Or.inr rfl, Or.inr rfl⟩ (fun h => h.elim Bool.noConfusion Bool.noConfusion))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Single alternatives compared -/

/-- Čl. 246q cut down to flight, and to soldiers. -/
def flightOfSoldiers : Norm Case Punishment :=
  { weakening246q with scope := fun s => s.soldier = true ∧ s.way = .flight ∧ Weakens s }

/-- Then čl. 246q is the narrower rule by its effect and prevails over čl. 246t. -/
theorem settled_flight_of_soldiers_246t : Settled flightOfSoldiers leaving246t :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2.1⟩, withoutEffect, ⟨rfl, Or.inl rfl⟩, fun h => h.2.2.elim Bool.noConfusion Bool.noConfusion⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- And over čl. 246s by the way of acting. -/
theorem settled_flight_of_soldiers_246s : Settled flightOfSoldiers failing246s :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl (Or.inl h.2.1), Or.inl h.2.2⟩, operationOnly, ⟨rfl, Or.inr rfl, Or.inr rfl⟩, fun h => Way.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 246s cut down to harm to the combat situation. -/
def failingBattleHarm : Norm Case Punishment :=
  { failing246s with scope := fun s => s.soldier = true ∧ FailsDuty s ∧ s.battleHarmed = true }

/-- Then čl. 246s is the narrower rule by the person and the duty, and prevails over čl. 246q. -/
theorem settled_battle_harm_alone : Settled failingBattleHarm weakening246q :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h.2.2, civilian, Or.inl rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne
za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `weakening246q`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `weakening246q`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := weakening246q.source
    scope := weakening246q.scope
    deontic := .permission fun _ f => f.first = true ∧ prison 24 144 f.punishment }

/-- `leaving246t`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := leaving246t.source
    scope := leaving246t.scope
    deontic := .duty fun _ f => f.first = false → prison 12 120 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3580
