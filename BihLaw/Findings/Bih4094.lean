import BihLaw.Defeasible

/-!
# BIH-4094: no display of religious symbols in a District school (Brčko Zakon o obrazovanju u osnovnim i srednjim školama čl. 6 tač. c) vs no measure of the school that limits the expression of one's own religious beliefs (state Okvirni zakon o osnovnom i srednjem obrazovanju čl. 9 st. 3)

Formalized in MH-3554. The result rests on one open term: whether a symbol a pupil wears is 'isticanje' of it.

**The open term.** 'Isticanje bilo kakvih … religijskih … simbola … u školi' names no one who displays and no manner. 'Bilo kakvih' widens the symbols, not the displaying. It can mean what the school puts on its walls, or also what a
person wears to be seen. The act defines nothing, and no other article speaks of symbols on persons. So the term is decided by whoever applies the ban; `no_collision_if_not_display` is the other answer. Then the school's neutrality limits
no one's expression.

**What the ban asks of the school.** 'U osnovnim i srednjim školama zabranjena je': the article binds everyone in the school, and the school runs the place and applies the act. It is read as having to end a display that goes on. This is an
inference; if the ban bound only the pupil, the school could do nothing and keep both (`no_collision_if_pupil_only`).

**The framework law.** Čl. 9 st. 3: 'Škola ne može preduzimati bilo kakve mjere i aktivnosti kojima bi se ograničavala sloboda izražavanja sopstvenih … vjerskih uvjerenja.' No exception. Wearing a religious sign because of one's belief is
read as expressing the belief (Convention čl. 9 is not weighed here: it allows limits, this article writes none).

**Priority.** Two legal orders; neither act has a clause that gives way. Framework law čl. 1 and čl. 59 st. 3 and Statut čl. 1 st. 4 make the District's rule unlawful where it collides; they do not reconcile the two.
-/

namespace BihLaw.Findings.Bih4094

open BihLaw

/-- A pupil with a sign in a school. -/
structure Sign where
  /-- 'u školi čiji je osnivač ili suosnivač Distrikt' -/
  districtSchool : Bool
  /-- a religious symbol -/
  religiousSymbol : Bool
  /-- 'izuzev simbola utvrđenih Statutom Distrikta' -/
  statuteSymbol : Bool
  /-- The pupil wears it to express a belief of their own. -/
  expressesOwnBelief : Bool
  /-- The pupil, told of the ban, goes on wearing it, so that only a measure of the school ends the display. -/
  goesOn : Bool
  deriving Repr

/-- What the school does: `true` when it has the sign taken off or covered. -/
abbrev Measure := Bool

def schoolSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)", article := article }

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini", gazette := "Službeni glasnik BiH 18/03", article := article }

/-- `Holds`: the sign the pupil wears is displayed in the sense of čl. 6 tač. c. -/
def display : OpenTerm Sign :=
  { term := "isticanje"
    source := schoolSource "čl. 6 tač. c"
    decidedBy := "the school and the education inspection that apply the ban, under court review"
    why := "the act does not say whether displaying is only what is put up in the school or also what a person wears" }

/-- Čl. 6 tač. c: 'zabranjena je: … isticanje bilo kakvih … religijskih … simbola, izuzev simbola utvrđenih Statutom Distrikta, u školi čiji je osnivač ili suosnivač Distrikt'. Conditions encoded: a District school, a religious symbol,
its display (open term), which goes on. Exception: the symbols of the Statute. The school then ends the display. -/
def symbolBan : Norm Sign Measure :=
  { source := schoolSource "čl. 6 tač. c"
    enacted := 20080424
    scope := fun s => s.districtSchool = true ∧ s.religiousSymbol = true ∧ s.goesOn = true ∧ display.Holds s
    exceptions := [{ source := schoolSource "čl. 6 tač. c", holds := fun s => s.statuteSymbol = true }]
    deontic := .duty fun _ m => m = true }

/-- Framework law čl. 9 st. 3, for every school (čl. 1). Condition encoded: the sign expresses the pupil's own belief. To have it taken off or covered is a measure that limits that expression. -/
def noLimit : Norm Sign Measure :=
  { source := frameworkSource "čl. 9 st. 3"
    enacted := 20030701
    scope := fun s => s.expressesOwnBelief = true
    deontic := .duty fun _ m => m = false }

def witness : Sign := { districtSchool := true, religiousSymbol := true, statuteSymbol := false, expressesOwnBelief := true, goesOn := true }

/-- The witness in words: a pupil of a secondary school founded by the District wears a visible cross, or a headscarf with a religious meaning, out of belief and does not want to take it off. If that is a display, the District's law has the
school end it. The framework law forbids the school any measure that limits the expression of the pupil's belief. The school either has the sign taken off or does not. -/
theorem conflict (h : display.Holds witness) : GenuineConflict symbolBan noLimit := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, h⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he hh
  cases List.mem_singleton.mp he
  exact Bool.noConfusion hh

/-! ## Controls -/

/-- If what a pupil wears is no display, the ban does not reach it and nothing collides. -/
theorem no_collision_if_not_display (s : Sign) (h : ¬ display.Holds s) : ¬ Collide symbolBan noLimit s :=
  fun hc => h hc.1.1.2.2.2

/-- A sign that expresses no belief of the pupil, or a symbol of the Statute: nothing collides. -/
theorem no_collision_outside (s : Sign) (h : s.expressesOwnBelief = false ∨ s.statuteSymbol = true) : ¬ Collide symbolBan noLimit s := by
  rcases h with h | h
  · exact fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)
  · exact not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- The reading not taken: the ban binds the pupil alone and asks nothing of the school. -/
def pupilOnly : Norm Sign Measure := { symbolBan with deontic := .duty fun _ _ => True }

theorem no_collision_if_pupil_only (s : Sign) : ¬ Collide pupilOnly noLimit s :=
  fun hc => hc.2.2 false ⟨trivial, rfl⟩

end BihLaw.Findings.Bih4094
