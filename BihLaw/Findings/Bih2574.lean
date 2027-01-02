import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2574: overtime, night, Sunday and holiday work on official travel: no allowance (travel decision čl. 12 st. 1) vs a right to one (pay law čl. 36 st. 1)

Formalized in MH-1903.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"):
* čl. 36 st. 1: 'U slučaju prekovremenog rada, rada u neradne dane, noćnog ili rada u dane državnih praznika zaposleni u institucijama Bosne i Hercegovine
  ima pravo na naknadu osnovne plaće, srazmjerno vremenu trajanja tog rada, uvećanom za procenat kako slijedi: a) prekovremeni rad 25% b) rad u neradne dane
  25% c) noćni rad 30% d) rad nedjeljom i rad u dane državnih praznika 35%'
* čl. 36 st. 2: item a) is applied 'u skladu s odgovarajućim odredbama' of the labour law and the police law; st. 3 leaves the bylaw 'Obračun i isplata'; st. 4:
  professional soldiers have their own rule. Čl. 1 leaves out judges, prosecutors and certain expert staff of the judicial institutions.
* čl. 40 st. 2: 'Odobrenje za službeno putovanje, naknada, trajanje, izvještavanje sa službenog puta i drugo bit će uređeno posebnim podzakonskim aktom …'

Odluka o načinu i postupku ostvarivanja prava zaposlenih … na naknadu za službeno putovanje (6/12, 10/18, 75/18), čl. 12 st. 1: 'Zaposleni u instituciji Bosne i
Hercegovine koji je upućen na službeni put, za vrijeme trajanja istog, nema pravo na naknadu na osnovu prekovremenog rada, rada u neradne dane, noćnog rada, rada
nedjeljom i rada u dane državnog praznika.'

**'Nema pravo'** is formalized in its weaker sense: the institution may pay nothing. Read as a ban on paying, it collides too (`conflict_if_ban`).

**Čl. 40 st. 2 of the law** is not read as letting the bylaw take the right of čl. 36 away: its 'i drugo' follows matters of the travel itself, and čl. 36 st. 3 says
what a bylaw may regulate about this allowance. An inference; the other reading leaves no collision (`no_collision_if_delegated`).

**The per diem** is no substitute by the decision's own words: 'naknada za ishranu na službenom putu' (čl. 4 st. 1).
-/

namespace BihLaw.Findings.Bih2574

open BihLaw

/-- The kinds of work of PL čl. 36 st. 1. -/
inductive Kind where
  | overtime
  | nonWorkingDay
  | night
  | sundayOrHoliday
  deriving Repr, DecidableEq

/-- The groups of persons the law tells apart. Police officers are a group of their own because their law has a further rule on night, Sunday and holiday work
(čl. 97 st. 5: BIH-2637); they are not left out of either norm here, but the witness is not one. -/
inductive Status where
  | employee
  | policeOfficer
  | professionalSoldier
  /-- judges, prosecutors and the expert staff whose pay a special law regulates (PL čl. 1) -/
  | judicial
  deriving Repr, DecidableEq

/-- Work of one of these kinds, done on the institution's order by a person who works in an institution of BiH. -/
structure Work where
  status : Status
  kind : Kind
  /-- hours of real work; time spent only travelling is not counted -/
  hours : Nat
  /-- done while the person is sent on an official journey (decision čl. 2) -/
  onOfficialTravel : Bool
  deriving Repr

/-- The basic pay for one hour with the increase of PL čl. 36 st. 1, in per cent of the basic pay for one hour. -/
def Kind.rate : Kind → Nat
  | .overtime => 125
  | .nonWorkingDay => 125
  | .night => 130
  | .sundayOrHoliday => 135

/-- PL čl. 36 st. 1 (quoted above). The conduct is the allowance paid for the work, in per cent of the basic pay for one hour.

Conditions: anyone in an employment relation in an institution of BiH (čl. 2 d), except those of čl. 1 and čl. 36 st. 4. The law is taken as the least that is due. -/
def law : Norm Work Nat :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 36 st. 1" }
    enacted := 20080701
    scope := fun w => w.status ≠ .professionalSoldier ∧ w.status ≠ .judicial
    deontic := .duty fun w paid => w.kind.rate * w.hours ≤ paid }

/-- Travel decision čl. 12 st. 1 (quoted above): the institution may leave the allowance unpaid. Condition: the person is on an official journey while working. -/
def decision : Norm Work Nat :=
  { source := { jurisdiction := .state, rank := .bylaw,
                act := "Odluka o načinu i postupku ostvarivanja prava zaposlenih u institucijama Bosne i Hercegovine na naknadu za službeno putovanje",
                gazette := "Službeni glasnik BiH 6/12, 10/18, 75/18", article := "čl. 12 st. 1" }
    scope := fun w => w.onOfficialTravel = true
    deontic := .permission fun _ paid => paid = 0 }

theorem pay_pos (w : Work) (hh : 0 < w.hours) : 0 < w.kind.rate * w.hours :=
  Nat.mul_pos (by cases w.kind <;> decide) hh

/-- Every case of some work of these kinds on official travel, by someone the law covers, is a case of the collision. -/
theorem collide_of_rule (w : Work) (ht : w.onOfficialTravel = true) (hs : law.scope w) (hh : 0 < w.hours) : Collide decision law w :=
  ⟨Norm.applies_of_no_exceptions rfl ht, Norm.applies_of_no_exceptions rfl hs, 0, rfl,
    fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (pay_pos w hh) h)⟩

/-- An employee of a ministry is sent to another town and works there for eight hours on a Sunday, on the institution's order. -/
def witness : Work := { status := .employee, kind := .sundayOrHoliday, hours := 8, onOfficialTravel := true }

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law gives the basic pay for the eight hours increased by 35 %. The decision says the employee has no right to it while the journey lasts, so the institution
may refuse. The decision stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness rfl ⟨by decide, by decide⟩ (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness rfl ⟨by decide, by decide⟩ (by decide)
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- Without real work (time spent only travelling, if that is not work) nothing is due and nothing collides. -/
theorem no_collision_without_work (w : Work) (h : w.hours = 0) : ¬ Collide decision law w := by
  intro ⟨_, _, paid, _, hn⟩
  apply hn
  show w.kind.rate * w.hours ≤ paid
  rw [h]
  exact Nat.zero_le _

/-- The decision read as a ban on paying. -/
def decisionBan : Norm Work Nat := { decision with deontic := .duty fun _ paid => paid = 0 }

theorem conflict_if_ban : GenuineConflict decisionBan law := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro paid ⟨h0, hl⟩
  have h1 : paid = 0 := h0
  have h2 : 135 * 8 ≤ paid := hl
  omega

/-- The reading not taken: PL čl. 40 st. 2 leaves to the travel bylaw also whether work on the journey is paid under čl. 36. -/
def lawDelegated : Norm Work Nat :=
  { law with exceptions := [{ source := { law.source with article := "čl. 40 st. 2" }, holds := fun w => w.onOfficialTravel = true }] }

theorem no_collision_if_delegated (w : Work) : ¬ Collide decision lawDelegated w :=
  fun h => not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h.1.1⟩ h

end BihLaw.Findings.Bih2574
