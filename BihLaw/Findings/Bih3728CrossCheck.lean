import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3728, cross-check (MH-2556)

Second formalization, written without reading `BihLaw.Findings.Bih3728` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and `corpus/rs/zakon-o-strajku/`, with
`corpus/rs/zakon-o-mirnom-rjesavanju-radnih-sporova/`.

* čl. 7 st. 1: "Štrajkački odbor i poslodavac, odnosno pregovaračko tijelo koje odredi poslodavac dužni su da od dana
  dostavljanja pisane odluke o stupanju u štrajk, kao i za vrijeme trajanja štrajka pokušaju da sporazumno riješe nastali
  spor ili mogu iznijeti spor pred posebno tijelo za mirenje, koje strane u sporu sporazumno osnivaju."
* čl. 23 st. 1 tač. a: the employer is fined if it "ne pristupi postupku mirenja u roku utvrđenim ovim zakonom, odnosno
  postupku posredovanja (član 7. stav 1.)". čl. 24 st. 1 tač. b says the same of the union that organises the strike.

**What the text leaves open.** The fine has a condition of its own, 'u roku utvrđenim ovim zakonom'. čl. 7 st. 1 sets no time
limit for conciliation, and no other article of the law does. On one reading the 'rok' is the period čl. 7 st. 1 names (from
the notice, and during the strike), and the fine punishes what čl. 7 st. 1 permits (`conflict`). On the other the condition is
never met and no one is fined for staying away from conciliation (`no_collision_if_no_time_limit`). If 'postupak
posredovanja' is the attempt at agreement of čl. 7 st. 1, nothing collides either
(`no_collision_if_posredovanje_is_the_attempt`). The module proves the conflict on the first reading only.
-/

namespace BihLaw.Findings.Bih3728CrossCheck

open BihLaw

/-- The party whose conduct is judged. The strike is one a union organises, so the strike committee acts for the union
(čl. 5 st. 1 tač. d: the committee 'zastupa interese radnika i u njihovo ime vodi štrajk'); čl. 24 fines the union. -/
inductive Strana where
  | poslodavac
  | sindikat
  deriving Repr, DecidableEq

/-- A party to the dispute of a strike organised by a union. -/
structure Situation where
  strana : Strana
  /-- the written decision to strike has been delivered (čl. 7 st. 1 'od dana dostavljanja') -/
  odlukaDostavljena : Bool
  /-- the dispute is still unsolved -/
  sporTraje : Bool

/-- What the party does about the dispute. -/
structure Postupak where
  /-- it tries to solve the dispute by agreement -/
  pokusajSporazuma : Bool
  /-- it goes to conciliation -/
  mirenje : Bool
  /-- it goes to a mediation procedure -/
  posredovanje : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Zakon o štrajku"
    gazette := "Službeni glasnik Republike Srpske 111/08, 23/20"
    article := article }

/-- The period of čl. 7 st. 1: from the delivery of the decision, and during the strike, while the dispute lasts. -/
def period (s : Situation) : Prop := s.odlukaDostavljena = true ∧ s.sporTraje = true

/-- čl. 7 st. 1: in the period, a party that tries to reach an agreement may ('mogu') go to conciliation or not. -/
def choice : Norm Situation Postupak :=
  { source := src "čl. 7 st. 1"
    enacted := 20081206
    scope := period
    deontic := .permission fun _ c => c.pokusajSporazuma = true }

/-- čl. 23 st. 1 tač. a, čl. 24 st. 1 tač. b, with the 'rok' read as the period of čl. 7 st. 1: the party must go to conciliation
or mediation. -/
def fined : Norm Situation Postupak :=
  { source := src "čl. 23 st. 1 tač. a; čl. 24 st. 1 tač. b"
    enacted := 20081206
    scope := period
    deontic := .duty fun _ c => c.mirenje = true ∨ c.posredovanje = true }

/-- An employer has received the written decision to strike; the dispute lasts. -/
def witness : Situation := { strana := .poslodavac, odlukaDostavljena := true, sporTraje := true }

/-- The party negotiates and does not go to conciliation or mediation. -/
def negotiatesOnly : Postupak := { pokusajSporazuma := true, mirenje := false, posredovanje := false }

theorem clash (s : Situation) : Deontic.Clash choice.deontic fined.deontic s :=
  ⟨negotiatesOnly, rfl, by simp [negotiatesOnly]⟩

/-- One act, the same conditions, no clause on priority. -/
theorem unsettled : ¬ Settled choice fined ∧ ¬ Settled fined choice :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **The conflict, if the time limit is the period of čl. 7 st. 1.** The employer in `witness` negotiates but does not go to
conciliation: čl. 7 st. 1 leaves that to it, čl. 23 st. 1 tač. a fines it. -/
theorem conflict : GenuineConflict choice fined :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash witness⟩,
    unsettled⟩

/-- The same for the union (čl. 24 st. 1 tač. b). -/
theorem collide_union : Collide choice fined { witness with strana := .sindikat } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash _⟩

/-- The fine with 'u roku utvrđenim ovim zakonom' as a condition of its own: `rok` is the time limit for conciliation the law
sets, in days, if any. -/
def finedWithin (rok : Option Nat) : Norm Situation Postupak :=
  { fined with scope := fun s => period s ∧ ∃ d, rok = some d }

/-- Control: the law sets no such time limit; read literally the fine then never applies and nothing collides. -/
theorem no_collision_if_no_time_limit (s : Situation) : ¬ Collide choice (finedWithin none) s := by
  intro ⟨_, hb, _⟩
  obtain ⟨_, _, h⟩ := hb.1
  cases h

/-- The fine with 'postupak posredovanja' read as the attempt at agreement of čl. 7 st. 1, which it cites. -/
def finedForNoAttempt : Norm Situation Postupak :=
  { fined with deontic := .duty fun _ c => c.mirenje = true ∨ c.pokusajSporazuma = true }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_posredovanje_is_the_attempt (s : Situation) : ¬ Collide choice finedForNoAttempt s := by
  intro ⟨_, _, _, hp, hn⟩
  exact hn (Or.inr hp)

end BihLaw.Findings.Bih3728CrossCheck
