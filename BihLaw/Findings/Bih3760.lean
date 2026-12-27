import BihLaw.Findings.Bih3756

/-!
# BIH-3760: defence counsel fined for motions aimed at delay or for insulting the court (RS Zakon o krivičnom postupku čl. 218 st. 1, 61) vs counsel cannot be called to account for acts taken in the defence (Ustav Republike Srpske čl. 19 st. 3)

Formalized in MH-2479; corrected in the cross-check (MH-2563): what is aimed at delay and what insults the court are open terms, no plain facts, and čl. 218 and 61 have their conditions on the proceedings and the form of the insult.

**The code**: čl. 218 st. 1 'Суд може током поступка новчаном казном до 5.000 КМ казнити тужиоца, браниоца, … ако су њихови поступци очигледно усмјерени на одуговлачење кривичног поступка.' Čl. 61 'Суд ће новчаном казном до 5.000 КМ казнити …
браниоца … који у поднеску или усмено вријеђа суд.' Both send word to the bar. Fines for disorder at the hearing (čl. 257 st. 3, 4) are left out: disturbing order is no act of defence.

**The Constitution**, čl. 19 st. 3: 'Branilac ne može biti pozvan na odgovornost za radnje preduzete u postupku odbrane.' No exception, and no reference to a law.

**Readings** (`Reading`):
* `.everyAct`, the theorem's: a motion filed for the accused is an act taken in the defence, whatever the court thinks of its aim; and a fine is a way of being called to account. The Constitution names the kind of liability where it means only some:
  'na odgovornost u krivičnom ili građanskom postupku' (čl. 126 st. 1, on judges).
* `.noAbuse`: an act plainly aimed at delay, or an insult, is no longer defence. Nothing collides (`no_collision_if_abuse_excluded`). This is the main objection, stronger for the insult (`conflict_insult`) than for motions.
* `.criminalOrCivil`: 'odgovornost' means criminal or civil liability only. Nothing collides (`no_collision_if_criminal_or_civil`).
-/

namespace BihLaw.Findings.Bih3760

open Bih3756 (zkpSource ustavSource unsettled prevails)

/-- An act of defence counsel in criminal proceedings. -/
structure Act where
  /-- taken in the defence of the accused: a motion, a submission, a pleading -/
  inDefence : Bool
  /-- done while the proceedings are pending, 'током поступка' (čl. 218 st. 1) -/
  duringProceedings : Bool
  /-- 'у поднеску или усмено' (čl. 61) -/
  submissionOrOral : Bool
  deriving Repr

/-- Plainly aimed at delaying the proceedings (čl. 218 st. 1). -/
def plainlyForDelay : OpenTerm Act :=
  { term := "очигледно усмјерени на одуговлачење кривичног поступка", source := zkpSource "čl. 218 st. 1"
    decidedBy := "the court conducting the criminal proceedings"
    why := "the code gives no test of when an act is evidently aimed at delay" }

/-- Insults the court (čl. 61). -/
def insultsCourt : OpenTerm Act :=
  { term := "вријеђа суд", source := zkpSource "čl. 61"
    decidedBy := "the court conducting the criminal proceedings, on appeal the higher court"
    why := "the code does not say which words insult the court" }

/-- The fine the court imposes on counsel, in KM; 0 is none. -/
abbrev Fine := Nat

inductive Reading where
  | everyAct
  | noAbuse
  | criminalOrCivil
  deriving Repr, DecidableEq

def Reading.covers : Reading → Act → Prop
  | .everyAct, s => s.inDefence = true
  | .noAbuse, s => s.inDefence = true ∧ ¬ plainlyForDelay.Holds s ∧ ¬ insultsCourt.Holds s
  | .criminalOrCivil, _ => False

/-- ZKP čl. 218 st. 1 (quoted above). Allowed: a fine of up to 5.000 KM. -/
def mayFineDelay : Norm Act Fine :=
  { source := zkpSource "čl. 218 st. 1"
    scope := fun s => s.duringProceedings = true ∧ plainlyForDelay.Holds s
    deontic := .permission fun _ c => c ≤ 5000 }

/-- ZKP čl. 61 (quoted above). Compliant: a fine, of up to 5.000 KM. -/
def mustFineInsult : Norm Act Fine :=
  { source := zkpSource "čl. 61"
    scope := fun s => s.submissionOrOral = true ∧ insultsCourt.Holds s
    deontic := .duty fun _ c => 0 < c ∧ c ≤ 5000 }

/-- Constitution čl. 19 st. 3 (quoted above). Compliant: no fine. -/
def immunity (r : Reading) : Norm Act Fine :=
  { source := ustavSource "čl. 19 st. 3"
    scope := fun s => r.covers s
    deontic := .duty fun _ c => c = 0 }

/-- A written submission in the defence, during the proceedings. -/
def witness : Act := ⟨true, true, true⟩

theorem law_applies (h : Determined [plainlyForDelay] witness) : mayFineDelay.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _)⟩

theorem const_applies : (immunity .everyAct).applies witness := Norm.applies_of_no_exceptions rfl rfl

/-- The witness in words: counsel files a third motion to hear further witnesses for the accused; the court finds it plainly meant to delay the case and fines counsel 1.000 KM. ZKP čl. 218 st. 1 allows the fine. The motion is an act taken in the
defence, for which the Constitution says that counsel cannot be called to account. -/
theorem conflict (h : Determined [plainlyForDelay] witness) : GenuineConflict mayFineDelay (immunity .everyAct) :=
  ⟨witness, ⟨law_applies h, const_applies, (1000 : Nat), by show (1000 : Nat) ≤ 5000; decide, by show ¬ (1000 : Nat) = 0; decide⟩, unsettled rfl rfl id id⟩

/-- An insult in the text of an appeal for the accused: čl. 61 orders a fine, the Constitution forbids it. -/
theorem conflict_insult (h : Determined [insultsCourt] witness) : GenuineConflict mustFineInsult (immunity .everyAct) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _)⟩, const_applies, ?_⟩, unsettled rfl rfl id id⟩
  intro c hc
  exact absurd hc.2 (Nat.pos_iff_ne_zero.mp hc.1.1)

theorem constitution_prevails (h : Determined [plainlyForDelay] witness) : Prevails (immunity .everyAct) mayFineDelay witness :=
  prevails rfl rfl rfl id id const_applies (law_applies h)

/-! ## Controls -/

/-- If abuse and insult are outside 'radnje preduzete u postupku odbrane', neither article collides. -/
theorem no_collision_if_abuse_excluded (s : Act) : ¬ Collide mayFineDelay (immunity .noAbuse) s ∧ ¬ Collide mustFineInsult (immunity .noAbuse) s :=
  ⟨fun h => h.2.1.1.2.1 h.1.1.2, fun h => h.2.1.1.2.2 h.1.1.2⟩

/-- If 'odgovornost' means criminal or civil liability only, neither article collides. -/
theorem no_collision_if_criminal_or_civil (s : Act) : ¬ Collide mayFineDelay (immunity .criminalOrCivil) s ∧ ¬ Collide mustFineInsult (immunity .criminalOrCivil) s :=
  ⟨fun h => h.2.1.1, fun h => h.2.1.1⟩

end BihLaw.Findings.Bih3760
