import BihLaw.Defects

/-!
# BIH-3694 (rejected): bankruptcy jurisdiction over an organisational part in Brčko (Brčko Zakon o stečaju čl. 261 st. 1)

Formalized in MH-2447 from the official consolidated text 18/25.

* Čl. 260 st. 1: 'Osnovni sud je isključivo nadležan za provođenje stečajnog postupka protiv stečajnog dužnika čiji je poslovno djelovanje na području Brčko distrikta BiH.'
* Čl. 260 st. 2: 'Poslovno djelovanje stečajnog dužnika je u mjestu u kojem je registrovan njegov organizacioni dio.'
* Čl. 261 st. 1: 'Ako Osnovni sud nije nadležan prema odredbi člana 260 stava 1 ovog zakona, nadležan je za provođenje stečajnog postupka protiv stečajnog dužnika ako on ima organizacioni dio bez svojstva pravnog lica u Brčko distriktu BiH.'
* Čl. 261 st. 5: 'Postupak iz stavova 1 i 2 ovog člana obuhvata samo imovinu stečajnog dužnika, koja se nalazi u Brčko distriktu BiH (poseban stečajni postupak).'
* Čl. 261 st. 6 speaks of proceedings already opened 'u državi u kojoj stečajni dužnik ima organizacioni dio' and of domestic proceedings opened 'na osnovu stava' 1.
* Čl. 2 tač. 27: 'isključiva nadležnost domaćeg suda je nadležnost koja se određuje za dužnika koji ima središte poslovnog djelovanja na domaćoj teritoriji'.
* Čl. 2 tač. 28: 'posebna nadležnost je nadležnost koja se određuje za mogućnost pokretanja stečajnog postupka za dužnika koji na teritoriji jedne zemlje ima imovinu, odnosno
  poslovnu jedinicu'.
* Čl. 2 tač. 29: the main proceedings are opened where the debtor 'ima središte poslovnog djelovanja'.

**The definitions decide.** The exclusive jurisdiction of čl. 260 is by čl. 2 tač. 27 that over a debtor whose *centre* of business is here, and čl. 260 st. 2 puts the activity in one place
('u mjestu'). A debtor with registered parts in two countries has its centre in one of them; for the part in the other there is the special jurisdiction of čl. 2 tač. 28, which is čl. 261.
Čl. 261 st. 6 assumes just this debtor: a part abroad, where proceedings run, and domestic proceedings under st. 1, that is for a part here. So the rule has cases (`live`).

**The reading not taken** (`dead_if_any_registered_part`): each registered part, wherever it is, puts the whole business activity there. Even then the rule is dead only
if every part is registered, which čl. 261 st. 1 does not say (`live_if_unregistered`).
-/

namespace BihLaw.Findings.Bih3694

open BihLaw

/-- An organisational part of the debtor ('organizacioni dio'). -/
structure Part where
  /-- it lies in Brčko -/
  here : Bool
  registered : Bool
  /-- it is a legal person of its own -/
  legalPerson : Bool
  deriving Repr, DecidableEq

/-- A debtor with cross-border business: the part at which the centre of its business activity lies, and its other parts. By čl. 260 st. 2 the centre is where a part is registered. -/
structure Debtor where
  centre : Part
  others : List Part
  centreRegistered : centre.registered = true

def Debtor.parts (d : Debtor) : List Part := d.centre :: d.others

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o stečaju",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)", article }

/-- čl. 260 st. 1 with st. 2 and čl. 2 tač. 27: the centre of the business activity is here. -/
def exclusive (d : Debtor) : Prop := d.centre.here = true

/-- čl. 261 st. 1, given a reading `excl` of čl. 260 st. 1. Conditions: the court is not competent under čl. 260 st. 1, and the debtor has here an organisational part that is no legal
person. The conduct is whether the court conducts the (special) proceedings. -/
def specialJurisdiction (excl : Debtor → Prop) : Norm Debtor Bool :=
  { source := src "čl. 261 st. 1"
    scope := fun d => ¬ excl d ∧ ∃ p ∈ d.parts, p.here = true ∧ p.legalPerson = false
    deontic := .duty fun _ conducts => conducts = true }

/-- A company with its registered centre in Zagreb and a registered branch in Brčko. -/
def witness : Debtor :=
  { centre := { here := false, registered := true, legalPerson := false }
    others := [{ here := true, registered := true, legalPerson := false }]
    centreRegistered := rfl }

/-- The rejection: the rule has cases. The court has no exclusive jurisdiction over the company, whose centre is in Zagreb, and has the special one over its branch here. -/
theorem live : ¬ DeadRule (specialJurisdiction exclusive) :=
  not_deadRule_of_scope (s := witness)
    ⟨by simp [exclusive, witness], ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), rfl, rfl⟩⟩

/-! ## The reading not taken -/

/-- čl. 260 st. 2 read alone: any registered part here puts the business activity here. -/
def anyRegisteredPart (d : Debtor) : Prop := ∃ p ∈ d.parts, p.here = true ∧ p.registered = true

/-- On that reading a debtor all of whose parts are registered never meets the conditions. -/
theorem dead_if_any_registered_part (d : Debtor) (hreg : ∀ p ∈ d.parts, p.registered = true) :
    ¬ (specialJurisdiction anyRegisteredPart).scope d := by
  intro ⟨hno, p, hp, hh, _⟩
  exact hno ⟨p, hp, hh, hreg p hp⟩

/-- Even on that reading a part here that is not registered leaves the rule a case. -/
theorem live_if_unregistered : ¬ DeadRule (specialJurisdiction anyRegisteredPart) :=
  not_deadRule_of_scope
    (s := { centre := { here := false, registered := true, legalPerson := false }
            others := [{ here := true, registered := false, legalPerson := false }]
            centreRegistered := rfl })
    ⟨by simp [anyRegisteredPart, Debtor.parts], ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), rfl, rfl⟩⟩

end BihLaw.Findings.Bih3694
