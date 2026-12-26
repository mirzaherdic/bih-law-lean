import BihLaw.Defeasible

/-!
# BIH-3138, second formalization (MH-2393): changing to the citizenship of Republika Srpska a second time from Brčko

Written without sight of the first module, from the claim and the texts in `corpus/`.

Read: Zakon o državljanstvu RS (59/14) čl. 1, 29, 30, 31 st. 4 and 5, 32 st. 3 to 5, 46; Zakon o državljanstvu BiH (22/16) čl. 1, 2, 27,
29, 30, 31; Zakon Brčko distrikta o izboru i promjeni entitetskog državljanstva (32/09) čl. 1, 3, 4, 7; Zakon o državljanstvu
Federacije BiH (34/16) čl. 28; Ustav BiH čl. I st. 7.

**The reading that decides.** State čl. 30 st. 1: the resident 'ostaje državljanin tog entiteta, osim ako na svoj zahtjev ne promijeni
svoje entitetsko državljanstvo'.
* As a permission (`state`): the change depends on the person's request alone, with no number of times. Then the RS limit collides.
* As a rule on what happens without a request (`stateKeeps`): moving to Brčko changes nothing by itself. St. 2 says 'ima pravo da
  izabere'; st. 1 has no such words. It then leaves the conditions of a change to those who regulate entity
  citizenship ('državljanstvo svakog entiteta koje regulišu sami entiteti', Ustav BiH čl. I st. 7), and nothing collides (`no_collision_if_keeps`).
For the second: the Federation's law (čl. 28 st. 4) and Brčko's (čl. 4 st. 4), which says that it must agree with the state law
(čl. 1 st. 3), have the same limit. The text does not decide between the two.
-/

namespace BihLaw.Findings.Bih3138CrossCheck

inductive EntityCitizenship where
  | rs
  | fbih
  | undeclared
  deriving DecidableEq

/-- A citizen of BiH and that citizen's record of entity citizenship. -/
structure Situation where
  registeredInBrcko : Bool
  now : EntityCitizenship
  /-- times the citizenship of Republika Srpska was chosen on the basis of residence in Brčko -/
  chosenRs : Nat
  /-- times the entity citizenship was changed to that of Republika Srpska on that basis -/
  changedToRs : Nat

structure Conduct where
  /-- the person asks for the citizenship of Republika Srpska, on the basis of residence in Brčko -/
  request : Bool
  /-- that citizenship is acquired -/
  acquiresRs : Bool

/-! ## Sources -/

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14"
    article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := article }

/-! ## The norms -/

/-- RS čl. 30 st. 4: "Pravo državljanina Bosne i Hercegovine koji ima prebivalište u Brčko Distriktu Bosne i Hercegovine da odabere
državljanstvo Republike Srpske ili da promijeni svoje entitetsko državljanstvo sticanjem državljanstva Republike Srpske može se
ostvariti samo jednom na osnovu prebivališta u Brčko Distriktu Bosne i Hercegovine." Conditions: residence in Brčko, the right
already used once, and no citizenship of Republika Srpska now (st. 2 and 3). -/
def rs : Norm Situation Conduct :=
  { source := rsSource "čl. 30 st. 4"
    enacted := 20140719
    scope := fun s => s.registeredInBrcko = true ∧ s.now ≠ .rs ∧ 1 ≤ s.chosenRs + s.changedToRs
    deontic := .duty fun _ c => c.acquiresRs = false }

/-- State čl. 30 st. 1: "Državljanin Bosne i Hercegovine koji ima prijavljeno prebivalište u Brčko Distriktu Bosne i Hercegovine, a
koji ima državljanstvo jednog od entiteta, ostaje državljanin tog entiteta, osim ako na svoj zahtjev ne promijeni svoje entitetsko
državljanstvo." Conditions: registered residence in Brčko, the citizenship of one entity (here the Federation's, as the change is
to Republika Srpska). Read as allowing the change on request. -/
def state : Norm Situation Conduct :=
  { source := stateSource "čl. 30 st. 1"
    enacted := 19980101
    scope := fun s => s.registeredInBrcko = true ∧ s.now = .fbih
    deontic := .permission fun _ c => c.request = true ∧ c.acquiresRs = true }

/-! ## The conflict, on the reading as a permission -/

/-- Witness: a resident of Brčko, a citizen of the Federation, changed to Republika Srpska, later back to the Federation, and,
living in Brčko all the time, asks for the citizenship of Republika Srpska again. -/
theorem conflict : GenuineConflict rs state :=
  ⟨{ registeredInBrcko := true, now := .fbih, chosenRs := 0, changedToRs := 1 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      { request := true, acquiresRs := true }, ⟨rfl, rfl⟩, by decide⟩,
    unsettled_of_order_ne (by decide) id id⟩

/-! ## Control: the reading as a rule on keeping the citizenship -/

/-- Čl. 30 st. 1 read as saying only that without the person's request the entity citizenship stays. -/
def stateKeeps : Norm Situation Conduct :=
  { state with deontic := .duty fun _ c => c.request = false → c.acquiresRs = false }

theorem no_collision_if_keeps (s : Situation) : ¬ Collide rs stateKeeps s :=
  fun h => h.2.2 { request := true, acquiresRs := false } ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih3138CrossCheck
