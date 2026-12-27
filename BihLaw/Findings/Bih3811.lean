import BihLaw.Defects

/-!
# BIH-3811: unequal representation counts as discrimination (state Zakon o ravnopravnosti spolova čl. 20 st. 3), but 'one of the sexes' always has 40 % (st. 2)

Formalized in MH-2482. Result: the rule is live.

* Čl. 20 st. 2: 'Ravnopravna zastupljenost spolova postoji u slučaju kada je jedan od spolova zastupljen najmanje u procentu 40% u tijelima iz stava (1) ovog člana.'
* Čl. 20 st. 3: 'Diskriminacijom po osnovu spola smatra se situacija kada ne postoji ravnopravna zastupljenost iz stava (2) ovog člana.'

**The reading.** 'Jedan od spolova' is whichever sex one looks at, so the less represented one too. Grounds in the texts:
* the act: st. 1 asks for the representation 'spolova' (of both); st. 3 and 4 assume that it can be missing ('u cilju ostvarivanja ravnopravne zastupljenosti spolova i
  otklanjanja diskriminacije dužna su donositi posebne mjere'); čl. 9 tač. b: persons of both sexes are 'jednako prisutne';
* the Izborni zakon uses the same words and shows what they mean. Čl. 4.19 st. 3 repeats the definition and goes on with 'Kandidati spola koji je manje zastupljen'.
  Čl. 2.14 st. 1 applies this law to election commissions 'osim ako se izborna komisija sastoji od tri člana kada ravnopravna zastupljenost postoji u slučaju kada je
  jedan od polova zastupljen s 1/3'. An exception for three members has a use only if 40 % is asked of the less represented sex: on the literal reading every
  commission of three already has it (`literal_always`).

This is an inference, not a definition in the act. The literal reading is kept as a control (`dead_if_literal`).
-/

namespace BihLaw.Findings.Bih3811

/-- A body of čl. 20 st. 1, by its members. 'Osobe muškog i ženskog spola' (čl. 2 st. 1, čl. 9): the law counts two sexes. -/
structure Body where
  men : Nat
  women : Nat
  deriving Repr

/-- Whose share st. 2 asks about. -/
inductive Reading where
  /-- each sex, so also the less represented one -/
  | lessRepresented
  /-- any one sex, whichever -/
  | literal
  deriving Repr, DecidableEq

/-- `n` of the body's members are at least 40 %. -/
def Has40 (b : Body) (n : Nat) : Prop := 40 * (b.men + b.women) ≤ 100 * n

/-- Čl. 20 st. 2 (quoted above). -/
def Equal : Reading → Body → Prop
  | .lessRepresented, b => Has40 b b.men ∧ Has40 b b.women
  | .literal, b => Has40 b b.men ∨ Has40 b b.women

/-- Čl. 20 st. 3 (quoted above). Conditions: a body of st. 1 with members; no equal representation in the sense of st. 2. Conduct: whether the
situation is treated as discrimination. -/
def unequalIsDiscrimination (r : Reading) : Norm Body Bool :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)", article := "čl. 20 st. 3" }
    scope := fun b => 0 < b.men + b.women ∧ ¬ Equal r b
    deontic := .duty fun _ treated => treated = true }

/-- A board of seven men and no woman falls under st. 3. -/
theorem live : ¬ DeadRule (unequalIsDiscrimination .lessRepresented) :=
  not_deadRule_of_scope (s := ⟨7, 0⟩) ⟨by decide, fun h => absurd h.2 (by unfold Has40; decide)⟩

/-! ## The reading not taken -/

/-- Of two sexes one always has at least half, so at least 40 %. -/
theorem literal_always (b : Body) : Equal .literal b := by
  show 40 * (b.men + b.women) ≤ 100 * b.men ∨ 40 * (b.men + b.women) ≤ 100 * b.women
  omega

/-- On the literal reading st. 3 would have no case. -/
theorem dead_if_literal : DeadRule (unequalIsDiscrimination .literal) :=
  fun b h => h.2 (literal_always b)

end BihLaw.Findings.Bih3811
