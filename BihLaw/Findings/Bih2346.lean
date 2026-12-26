import BihLaw.Defeasible

/-!
# BIH-2346 (rejected): the mother's telephone number in the birth report (FBiH Pravilnik o obrascima prijave rođenja djeteta čl. 5 st. 2) vs the grounds of processing (state Zakon o zaštiti ličnih podataka čl. 8 st. 1, 3)

Formalized in MH-1769. Nothing collides, for two reasons, each enough alone.

1. **The mother decides.** The rulebook has the doctor write the address and the telephone number 'na osnovu izjave majke djeteta'. No provision obliges her to state a
   number. The doctor can tell her what it is for and ask; if she agrees, her statement is consent (čl. 8 st. 1 tač. a; čl. 4 tač. n: 'izjavom ili jasnom potvrdnom radnjom');
   if she does not, there is no statement to write from. That conduct meets both rules (`not_genuine`).
2. **Čl. 8 st. 3 speaks to the lawmaker** ('Posebnim zakonom … propisuje se svrha obrade … Tim zakonom propisuju se: … vrste podataka koji se obrađuju'). What binds the
   controller is st. 1, with st. 2 (the ground of tač. c and e is laid down by laws). The register law obliges the hospital to report on a form 'čiji je sadržaj utvrđen u
   propisu iz člana 79. stav 2.' (čl. 15 st. 1, 79 st. 2, 5), so a law lays down the ground. That it does not name the kinds of data is a question about that law
   (`no_collision_if_law_suffices`).
-/

namespace BihLaw.Findings.Bih2346

open BihLaw

/-- A mother in a maternity ward. -/
structure Mother where
  /-- told what the number is for and that she need not give it, she agrees to give it -/
  willing : Bool
  /-- a law lays down a ground of čl. 8 st. 1 tač. c or e for the number -/
  lawfulGround : Bool
  deriving Repr

/-- What the doctor does. -/
structure Conduct where
  /-- informs her and asks for consent -/
  asks : Bool
  /-- writes the number -/
  writes : Bool
  deriving Repr

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti",
    gazette := "Službene novine Federacije BiH 68/12, 83/14", article := "čl. 5 st. 2" }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Rulebook čl. 5 st. 2: a number she states is written. An informed mother states it when she is willing; one who is not asked properly may state it anyway. -/
def writeStated : Norm Mother Conduct :=
  { source := rulebook
    enacted := 20120816
    scope := fun _ => True
    deontic := .duty fun m c => (c.asks = true ∧ m.willing = false) ∨ c.writes = true }

/-- Data law čl. 8 st. 1: the number is processed with consent or on a lawful ground. -/
def lawfulOnly : Norm Mother Conduct :=
  { source := dataLaw "čl. 8 st. 1"
    enacted := 20250308
    scope := fun _ => True
    deontic := .duty fun m c => c.writes = true → (c.asks = true ∧ m.willing = true) ∨ m.lawfulGround = true }

/-- Asking first, and writing what a willing mother states, meets both rules in every case. -/
theorem not_genuine : ¬ GenuineConflict writeStated lawfulOnly := by
  intro ⟨m, hc, _⟩
  refine hc.2.2 ⟨true, m.willing⟩ ⟨?_, fun h => Or.inl ⟨rfl, h⟩⟩
  cases h : m.willing
  · exact Or.inl ⟨rfl, h⟩
  · exact Or.inr rfl

/-! ## Controls -/

/-- If the rulebook wanted the number whatever she says. -/
def writeAlways : Norm Mother Conduct := { writeStated with deontic := .duty fun _ c => c.writes = true }

/-- Then the two would collide for an unwilling mother if no law gave a ground. -/
theorem collide_if_always : Collide writeAlways lawfulOnly ⟨false, false⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c hc
  have h : (c.asks = true ∧ false = true) ∨ false = true := hc.2 hc.1
  simp at h

/-- But not where the register law gives one (reason 2). -/
theorem no_collision_if_law_suffices (m : Mother) (h : m.lawfulGround = true) : ¬ Collide writeAlways lawfulOnly m :=
  fun hc => hc.2.2 ⟨false, true⟩ ⟨rfl, fun _ => Or.inr h⟩

end BihLaw.Findings.Bih2346
