import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3195, cross-check (MH-2400)

Second formalization, written without reading `BihLaw.Findings.Bih3195` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2400 and the texts in
`corpus/state/zakon-o-postupku-indirektnog-oporezivanja/` (Službeni glasnik BiH 89/05, 100/13; "ZPIO") and
`corpus/state/zakon-o-prekrsajima/` (Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20; "ZoP").

**The texts.**

* ZPIO čl. 113 st. 1: "Odgovornosti za prekršaje indirektnih poreza ugasit će se … istekom perioda od pet godina od dana
  kada je počinjen prekršaj."
* ZPIO čl. 113 st. 2: "Zastarjelost za izricanje sankcija indirektnih poreza obustavit će se: a) bilo kojom radnjom UIO s
  ciljem izricanja sankcije ako je lice koje je počinilo prekršaj znalo za to …, b) podnošenjem predmeta organu nadležnom
  za postupanje u krivičnim predmetima i c) bilo kojom radnjom lica koje je počinilo prekršaj prema UIO a u vezi s
  krivičnim predmetom."
* ZPIO čl. 105 st. 4: "Dostavljanje predmeta tužilaštvu obustavit će rok zastarjelosti koji će se nastaviti ako i kada se
  predmet vrati UIO."; st. 3: "Ako sud odluči da krivično djelo nije izvršeno, UIO će nastaviti prekršajni postupak
  sankcioniranja."
* ZPIO čl. 2 st. 2: "U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se odredbe
  ovog zakona."
* ZoP čl. 25 st. 3: "Svakim prekidom zastarjelost počinje ponovo teći, ali bez obzira na prekide, zastarjelost u svakom
  slučaju nastaje kada protekne dva puta onoliko vremena koliko je predviđeno u čl. 22. i 23. ovog Zakona."
* ZoP čl. 22: one year (fine to 3.000 KM) or two (above it); a law may set more for taxes, "ali ne duži od tri godine".

**Readings.**

* The period that čl. 113 st. 2 and čl. 105 st. 4 suspend is the five years of čl. 113 st. 1: ZPIO gives no other for
  sanctions. While the case is with the prosecutor the time does not count; it goes on ('nastaviti') when the case comes back. If the
  five years ran on regardless, st. 2 would suspend nothing (`no_permission_if_five_years_absolute` states that reading).
* The ZoP speaks of 'prekid', ZPIO of 'obustava'. Čl. 25 st. 3 sets the outer limit 'u svakom slučaju', and the ZoP knows no suspension that would
  add time to it, nor takes one over (čl. 16 lists the provisions taken over from the criminal laws; limitation is not among them). So time with the
  prosecutor counts toward it. This is an inference; `no_collision_if_suspended_time_is_left_out` is the other reading.
* The outer limit is twice the period of čl. 22, so at most six years (`outerLimit_le`).
* ZPIO čl. 39 sets an absolute limit of ten years. It stands in the chapter on the tax debt (čl. 36 lists what lapses: assessment,
  collection, refunds) and not on sanctions. The witness lies inside ten years, so the conflict does not depend on that.
* The ground modelled is tač. b, whose suspension has an end the law states. Tač. a and c suspend as well, without
  saying when time goes on; time suspended on those grounds counts in the same field, and the result does not depend on the ground.

**Priority.** As in BIH-3194: one legal order, one rank; ZPIO is special and has a clause, the ZoP is later.
-/

namespace BihLaw.Findings.Bih3195CrossCheck

open BihLaw

/-- One misdemeanour, and the authority deciding whether to go on prosecuting it. -/
structure Situation where
  /-- laid down by a law or other regulation of BiH (ZoP čl. 1, 4, 22 st. 1) -/
  ofBihRegulation : Bool
  /-- laid down by ZPIO or another law on indirect taxes, not a customs one (ZPIO čl. 108 st. 1 and 3) -/
  indirectTax : Bool
  /-- the offender is an indirect tax payer or a subject of ZPIO čl. 18, and responsible (čl. 104 st. 1) -/
  responsiblePayer : Bool
  offenderDead : Bool
  /-- limitation was suspended on a ground of čl. 113 st. 2 (tač. b: the case went to the prosecutor) -/
  suspended : Bool
  /-- the case is still with the prosecutor or the criminal court (čl. 105 st. 1) -/
  stillWithProsecutor : Bool
  /-- the criminal court convicted (čl. 105 st. 2) -/
  convicted : Bool
  /-- completed months since the misdemeanour during which limitation ran -/
  monthsRun : Nat
  /-- completed months during which it was suspended -/
  monthsSuspended : Nat
  /-- the prescribed fine is above 3.000 KM (ZoP čl. 22 st. 1 tač. b), otherwise tač. a -/
  fineOver3000 : Bool
  /-- a period of limitation, in months, that a law sets for this misdemeanour, if any -/
  periodByLaw : Option Nat
  /-- no misdemeanour under čl. 104 st. 2, or corrected voluntarily (st. 3) -/
  excused : Bool
  /-- already sanctioned for the same act (čl. 103 st. 3), or barred by čl. 125 st. 2 or 127 st. 4 -/
  barred : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | prosecute
  | doNotProsecute
  deriving DecidableEq, Repr

def zpio (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o postupku indirektnog oporezivanja"
    gazette := "Službeni glasnik BiH 89/05, 100/13"
    article }

def zop (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20"
    article }

/-- All the time since the misdemeanour. -/
def elapsed (s : Situation) : Nat := s.monthsRun + s.monthsSuspended

/-- ZPIO čl. 113 st. 2 and čl. 105 st. 4 with čl. 113 st. 1: after a suspension the authority may still sanction while
less than five years have run, the suspended time left out. `overrides`: čl. 2 st. 2. -/
def suspendedTimeLeftOut : Norm Situation Conduct :=
  { source := zpio "čl. 113 st. 2 tač. b; čl. 105 st. 4; čl. 113 st. 1"
    enacted := 20051231
    scope := fun s => s.ofBihRegulation = true ∧ s.indirectTax = true ∧ s.responsiblePayer = true ∧
      s.offenderDead = false ∧ s.suspended = true ∧ s.monthsRun < 60
    exceptions :=
      [ { source := zpio "čl. 105 st. 1", holds := fun s => s.stillWithProsecutor = true },
        { source := zpio "čl. 105 st. 2", holds := fun s => s.convicted = true },
        { source := zpio "čl. 104 st. 2 i 3", holds := fun s => s.excused = true },
        { source := zpio "čl. 103 st. 3; čl. 125 st. 2; čl. 127 st. 4", holds := fun s => s.barred = true } ]
    overrides := fun src => src.act ≠ "Zakon o postupku indirektnog oporezivanja"
    deontic := .permission fun _ c => c = .prosecute }

/-- ZoP čl. 22: the period of st. 1, or a longer one a law sets, if it is at most three years (st. 2). -/
def period (s : Situation) : Nat :=
  let base := if s.fineOver3000 = true then 24 else 12
  match s.periodByLaw with
  | some p => if base < p ∧ p ≤ 36 then p else base
  | none => base

/-- ZoP čl. 25 st. 3, for every misdemeanour of a regulation of BiH: in every case limitation sets in after twice the
period, and then prosecution may not be undertaken (čl. 22 st. 1). -/
def outerLimit : Norm Situation Conduct :=
  { source := zop "čl. 25 st. 3; čl. 22 st. 1 i 2"
    enacted := 20070612
    scope := fun s => s.ofBihRegulation = true
    deontic := .duty fun s c => c = .prosecute → elapsed s < 2 * period s }

theorem period_le (s : Situation) : period s ≤ 36 := by
  unfold period
  cases s.periodByLaw with
  | none => dsimp only; split <;> omega
  | some p => dsimp only; split <;> split <;> omega

/-- The outer limit is never more than six years. -/
theorem outerLimit_le (s : Situation) : 2 * period s ≤ 72 := by
  have := period_le s
  omega

/-- Wherever ZPIO still lets the authority sanction and six years have passed in all, the two collide: whatever the fine and
whatever period any law has set. -/
theorem collide_after_six_years (s : Situation) (h : suspendedTimeLeftOut.applies s) (h72 : 72 ≤ elapsed s) :
    Collide suspendedTimeLeftOut outerLimit s := by
  refine ⟨h, Norm.applies_of_no_exceptions rfl h.1.1, .prosecute, rfl, ?_⟩
  intro hc
  have h1 : elapsed s < 2 * period s := hc rfl
  have h2 := outerLimit_le s
  omega

/-- A company concealed value added tax (a grave misdemeanour, fine far above 3.000 KM). After one year the authority sent the case to the
prosecutor; five years later it came back for want of grounds (čl. 105 st. 1 tač. c). One more year has passed: seven years
in all, two of them counted. -/
def witness : Situation :=
  { ofBihRegulation := true, indirectTax := true, responsiblePayer := true, offenderDead := false, suspended := true
    stillWithProsecutor := false, convicted := false, monthsRun := 24, monthsSuspended := 60, fineOver3000 := true
    periodByLaw := some 60, excused := false, barred := false }

theorem witness_open : suspendedTimeLeftOut.applies witness := by
  refine ⟨by simp [suspendedTimeLeftOut, witness], ?_⟩
  intro e he
  simp only [suspendedTimeLeftOut, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;> simp [witness]

/-- The witness lies within the ten years of ZPIO čl. 39, should that article reach sanctions. -/
theorem witness_within_ten_years : elapsed witness < 120 := by decide

theorem special : PrevailsBy .specialis suspendedTimeLeftOut outerLimit :=
  ⟨rfl, rfl, fun _ h => h.1, { witness with indirectTax := false }, rfl, by simp [suspendedTimeLeftOut, witness]⟩

theorem later : PrevailsBy .posterior outerLimit suspendedTimeLeftOut := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [outerLimit, suspendedTimeLeftOut, zop, zpio]

/-- The clause of ZPIO čl. 2 st. 2 points the same way as *lex specialis*. -/
theorem clause : PrevailsBy .express suspendedTimeLeftOut outerLimit := by
  refine Or.inr ⟨?_, rfl, rfl⟩
  simp [suspendedTimeLeftOut, outerLimit, zop]

/-- **BIH-3195.** In the witness ZPIO counts two years of its five, so the authority goes on and may sanction; under the
ZoP limitation set in 'u svakom slučaju' after four years, and after six at the very most. ZPIO is special and has a clause, the
ZoP is later: nothing settles it. -/
theorem conflict : GenuineConflict suspendedTimeLeftOut outerLimit :=
  ⟨witness, collide_after_six_years witness witness_open (by decide), unsettled_specialis_posterior special later⟩

/-- Control: čl. 25 st. 3 read as counting only the time during which limitation ran. -/
def ifSuspendedTimeLeftOut : Norm Situation Conduct :=
  { outerLimit with deontic := .duty fun s c => c = .prosecute → s.monthsRun < 2 * period s }

/-- On that reading the witness is no conflict. -/
theorem no_collision_if_suspended_time_is_left_out : ¬ Collide suspendedTimeLeftOut ifSuspendedTimeLeftOut witness := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => by decide

/-- Control: the five years of čl. 113 st. 1 read as running on in spite of st. 2. -/
def ifFiveYearsAbsolute : Norm Situation Conduct :=
  { suspendedTimeLeftOut with scope := fun s => suspendedTimeLeftOut.scope s ∧ elapsed s < 60 }

/-- On that reading ZPIO permits nothing in the witness. -/
theorem no_permission_if_five_years_absolute : ¬ ifFiveYearsAbsolute.applies witness := by
  intro ⟨h, _⟩
  exact absurd h.2 (by decide)

end BihLaw.Findings.Bih3195CrossCheck
