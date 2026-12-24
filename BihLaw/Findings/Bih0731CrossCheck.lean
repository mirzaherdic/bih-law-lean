import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0731, cross-check (MH-1122)

Second formalization, written without reading `BihLaw.Findings.Bih0731` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text of the Закон о средњем образовању и одгоју of
Bosansko-podrinjski kanton Goražde (10/11, 5/16, 9/20, 4/24, 6/25) in `corpus/`.

**The texts.**

* čl. 171 st. 1: "Новчаном казном од 1.000 до 4.000 КМ казниће се за прекршај школа, ако: … 17) поступи супротно
  одредби члана 70. став 2.);"; st. 2: "За прекршај из претходног става казниће се и одговорно лице у школи новчаном
  казном од 300,00 до 1.200,00 КМ."
* čl. 70 (division VIII, adult education) has no text: 5/16 čl. 6 deleted the division with čl. 70 to 75, without
  renumbering the act, in force 6 May 2016. No later amendment (9/20, 4/24, 6/25) gave the number a new text.

**The reading.** To act contrary to a provision, the provision must be in force and require something when one acts.
Item 17 describes no conduct of its own, only the reference. The deletion is a repeal, not a move: no other article
took over čl. 70 st. 2. What the act still says of adult education (čl. 5 st. 2 and 5, čl. 6 st. 8, čl. 128, čl. 154)
is not čl. 70 st. 2, and an offence is not extended to it by analogy.

**Time.** The rule is judged as it stands since 6 May 2016: `Postupak.od2016`. Acts before that day are outside it
(`live_before`).
-/

namespace BihLaw.Findings.Bih0731CrossCheck

open BihLaw

/-- The provisions items of čl. 171 st. 1 refer to, as far as needed here. -/
inductive Odredba where
  /-- čl. 70 st. 2 -/
  | cl70st2
  /-- čl. 114, the reference of item 19, never deleted -/
  | cl114
  deriving DecidableEq, Repr

/-- The day 5/16 entered into force. -/
def brisanje : Nat := 20160506

/-- The provision is in force on the day (`YYYYMMDD`), from the act's own entry into force on 12 July 2011. -/
def Odredba.vazi : Odredba → Nat → Prop
  | .cl70st2, dan => 20110712 ≤ dan ∧ dan < brisanje
  | .cl114, dan => 20110712 ≤ dan

/-- An act of a person on a day, with the provisions it is contrary to. -/
structure Postupak where
  skola : Bool
  dan : Nat
  suprotno : Odredba → Prop
  /-- only a provision in force that day can be acted against -/
  samoVazece : ∀ o, suprotno o → o.vazi dan

/-- An act since the deletion, the period the consolidated text covers. -/
structure PostupakOd2016 extends Postupak where
  od2016 : brisanje ≤ dan

/-- The fines imposed, in KM. -/
structure Kazna where
  skola : Nat
  odgovornoLice : Nat

def izvor (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Закон о средњем образовању и одгоју"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25", article }

/-- An item of čl. 171 st. 1 of the form "поступи супротно одредби …". Conditions: the offender is a school and acts
contrary to `o`. Consequence: a fine of 1.000 to 4.000 KM. -/
def stavka (o : Odredba) : Norm PostupakOd2016 Kazna :=
  { source := izvor "čl. 171 st. 1 tač. 17"
    enacted := 20110712
    scope := fun s => s.skola = true ∧ s.suprotno o
    deontic := .duty fun _ c => 1000 ≤ c.skola ∧ c.skola ≤ 4000 }

/-- Item 17 as printed. -/
def rule : Norm PostupakOd2016 Kazna := stavka .cl70st2

/-- čl. 171 st. 2 as far as it rests on item 17: the responsible person is fined for the school's offence. -/
def ruleSt2 : Norm PostupakOd2016 Kazna :=
  { source := izvor "čl. 171 st. 2"
    enacted := 20110712
    scope := rule.scope
    deontic := .duty fun _ c => 300 ≤ c.odgovornoLice ∧ c.odgovornoLice ≤ 1200 }

/-- Since 6 May 2016 čl. 70 st. 2 is not in force, so no act is contrary to it and the item punishes nothing. -/
theorem defect : DeadRule rule := by
  intro s h
  have hv : s.dan < brisanje := (s.samoVazece .cl70st2 h.2).2
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hv s.od2016)

/-- Nor is a responsible person fined on account of item 17. -/
theorem defect_st2 : DeadRule ruleSt2 := defect

/-- Control: the same wording with a provision still in force (item 19, čl. 114) is live. -/
theorem in_force_live : ¬ DeadRule (stavka .cl114) :=
  not_deadRule_of_scope
    (s := { skola := true, dan := 20260301, suprotno := fun o => o = .cl114
            samoVazece := by intro o h; subst h; show 20110712 ≤ 20260301; decide
            od2016 := by decide })
    ⟨rfl, rfl⟩

/-- Control: before the deletion a school could act contrary to čl. 70 st. 2. -/
theorem live_before : ∃ p : Postupak, p.skola = true ∧ p.suprotno .cl70st2 :=
  ⟨{ skola := true, dan := 20150301, suprotno := fun o => o = .cl70st2
     samoVazece := by
       intro o h; subst h; show 20110712 ≤ 20150301 ∧ 20150301 < 20160506; decide }, rfl, rfl⟩

end BihLaw.Findings.Bih0731CrossCheck
