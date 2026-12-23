import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1053: the extended health insurance the governing board of the Zeničko-dobojski kanton institute carries out: the one determined 'aktom Vlade' (ZDK Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje čl. 15 st. 1 alineja 9) vs only the one determined 'odlukom zakonodavnog tijela kantona' (FBiH Zakon o zdravstvenom osiguranju čl. 103 st. 1 alineja 8, with čl. 8 and čl. 77 st. 1)

Formalized in MH-917. The cantonal law still governs (`BihLaw.Findings.Bih1050`, on federal čl. 128).

**Reading of the federal 'ako' (`Reading`).** The theorem rests on `.condition`: the board carries out extended insurance if,
and only if, the canton's legislature has determined it.
* The words 'ako je utvrđeno odlukom zakonodavnog tijela kantona' have no other function in the alineja than to limit the
  task.
* Čl. 8 lets the legislature introduce the insurance, and čl. 77 st. 1 has its decision fix the kinds of care, the
  contribution, the conditions of joining and the way it is run. Nothing is left for another body to determine.
* The last alineja of čl. 103 st. 1 (other tasks the board has by law) cannot supply the task without emptying that condition.
On `.taskOnly` (the alineja orders the board to carry out what the legislature determined, and says nothing of anything else)
the Government's scheme is outside the federal rule and nothing collides: `no_collision_taskOnly`.

**The cantonal words.** 'utvrđeno aktom Vlade' names the act that determines the insurance. The alineja has no other condition;
it does not mention a decision of the Assembly. Where the Assembly has also decided, both laws ask the board to carry the
insurance out: `no_collision_assembly`.

Modelling choices.
* Situation: an extended insurance scheme in the canton, and which bodies have determined it. The Government's act is one that
  has been adopted; whether it had power to adopt it is the point on which the laws part, not a condition of alineja 9.
* Conduct: whether the board carries the scheme out.
* Two legal orders; neither article yields: `unsettled_of_order_ne`. No constitutional priority clause is encoded (as in
  BIH-0458).
-/

namespace BihLaw.Findings.Bih1053

open BihLaw

/-- An extended health insurance scheme in the canton. -/
structure Scheme where
  /-- An act of the cantonal Government determines it. -/
  byGovernmentAct : Bool
  /-- A decision of the canton's legislature (the Assembly) introduces and determines it. -/
  byAssemblyDecision : Bool
  deriving Repr

/-- What the institute's governing board does with the scheme. -/
structure BoardConduct where
  carriesOut : Bool
  deriving Repr

/-- What 'ako je utvrđeno odlukom zakonodavnog tijela kantona' does. -/
inductive Reading where
  /-- It limits the board's task: this insurance and no other. -/
  | condition
  /-- It says when the board must act, and nothing about other schemes. -/
  | taskOnly
  deriving DecidableEq, Repr

/-- ZDK čl. 15 st. 1 alineja 9: "Upravni odbor Zavoda: … sprovodi prošireno zdravstveno osiguranje utvrđeno aktom Vlade".
Condition: an act of the Government determines the scheme. Compliant: the board carries it out. -/
def cantonal : Norm Scheme BoardConduct :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
        act := "Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje",
        gazette := "Službene novine Zeničko-dobojskog kantona 11/97, 2/98, 11/98",
        article := "čl. 15 st. 1 alineja 9" }
    enacted := 19970826
    scope := fun s => s.byGovernmentAct = true
    deontic := .duty fun _ c => c.carriesOut = true }

/-- FBiH čl. 103 st. 1 alineja 8: "Upravni odbor kantonalnog zavoda osigurana: … provodi prošireno zdravstveno osiguranje ako
je utvrđeno odlukom zakonodavnog tijela kantona". Čl. 8: "… zakonodavno tijelo kantona može uvesti prošireno zdravstveno
osiguranje." Čl. 77 st. 1: "Ukoliko zakonodavno tijelo kantona, saglasno članu 8. ovog zakona uvede prošireno zdravstveno
osiguranje, odlukom će odrediti vidove zdravstvene zaštite, … visinu doprinosa …".

On `.condition` every scheme is governed, and the board carries it out exactly if the legislature determined it. On
`.taskOnly` only a scheme the legislature determined is governed. -/
def federal (r : Reading) : Norm Scheme BoardConduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
        gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22",
        article := "čl. 103 st. 1 alineja 8 (with čl. 8, čl. 77 st. 1)" }
    enacted := 19980102
    scope := fun s => match r with
      | .condition => True
      | .taskOnly => s.byAssemblyDecision = true
    deontic := .duty fun s c => c.carriesOut = s.byAssemblyDecision }

/-- The witness in words: the Government of the canton adopts an act determining an extended insurance; the Assembly has taken
no decision. The cantonal law has the board carry it out; the federal law has the board carry out only what the legislature
determined. Two legal orders, neither norm yields: genuine, on the reading that 'ako' limits the task. -/
theorem conflict : GenuineConflict cantonal (federal .condition) := by
  refine ⟨⟨true, false⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.symm.trans h2)

/-- Control: where the Assembly has decided, both laws have the board carry the insurance out, on either reading. -/
theorem no_collision_assembly (r : Reading) (s : Scheme) (h : s.byAssemblyDecision = true) :
    ¬ Collide cantonal (federal r) s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨true⟩ ⟨rfl, h.symm⟩

/-- Control: if 'ako' says nothing about other schemes, the two never collide. -/
theorem no_collision_taskOnly (s : Scheme) : ¬ Collide cantonal (federal .taskOnly) s :=
  fun hc => no_collision_assembly .taskOnly s hc.2.1.1 hc

end BihLaw.Findings.Bih1053
