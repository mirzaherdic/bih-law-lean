import BihLaw.Defeasible

/-!
# BIH-2358: renunciation by a citizen living abroad: the day citizenship ended, in the Ministry's record (records rulebook 7/14 čl. 8) and by the law (Zakon o državljanstvu BiH čl. 19 st. 3)

Formalized in MH-1772. State law in the official consolidated text 22/16.

* Rulebook 7/14 čl. 8, for the record of čl. 3 (tač. a: 'lica kojima je državljanstvo BiH prestalo odricanjem'): it 'sadrži sljedeće podatke: … datum prestanka
  državljanstva (datum dostave rješenja, datum objave rješenja u "Službenom glasniku BiH") …'.
* Law čl. 19 st. 3: in the cases of st. 1 and 2 citizenship ends 'kada nadležni organ utvrdi da su ispunjeni potrebni uslovi … i stranci uruči rješenje o prestanku
  državljanstva BiH, ili kad joj ga nadležno diplomatsko-konzularno predstavništvo Bosne i Hercegovine u inostranstvu uputi poštom.'

**'Datum dostave'** is read as the day the ruling is handed over. ZUP čl. 73 st. 1: 'Dostavljanje pismena … vrši se, po pravilu, tako što se pismeno predaje osobi kojoj je
namijenjeno'; the post and the missions are ways to do it (čl. 73 st. 2, čl. 84 st. 2). Were it the day of dispatch, nothing would collide (`apart_if_dispatch`).

**The bracket** says which day the 'datum prestanka' is. It repeats the two days of the law's čl. 24 (st. 1 'danom dostavljanja', st. 2 publication where the residence is
unknown). Čl. 24 st. 1 speaks of every ending; čl. 19 st. 3 is the narrower rule for renunciation (as in BIH-2324). Read as examples only, the bracket would leave
room for the day of posting (`apart_if_examples`): not taken, since a record needs one day and the bracket closes with two.

**Priority.** A bylaw against its law: *lex superior* names the law's day and does not settle. Conduct: the day entered as the end of citizenship, counted from any fixed day.
-/

namespace BihLaw.Findings.Bih2358

open BihLaw

structure Renunciation where
  /-- lives abroad (law čl. 19 st. 1 and 2) -/
  livesAbroad : Bool
  /-- the other conditions of those paragraphs are found to be met -/
  conditionsMet : Bool
  /-- the residence is known (otherwise publication: law čl. 24 st. 2) -/
  residenceKnown : Bool
  /-- the day the mission posted the ruling, if it did -/
  posted : Option Nat
  /-- the day the ruling was handed to the person -/
  handedOver : Nat
  deriving Repr

/-- The day citizenship ends by čl. 19 st. 3: posting or handing over, whichever comes first. -/
def Renunciation.ends (r : Renunciation) : Nat :=
  match r.posted with
  | some p => min p r.handedOver
  | none => r.handedOver

def rulebookSource : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 7/14", article := "čl. 8" }

/-- Rulebook čl. 8 with čl. 3 tač. a (quoted above). Conditions: citizenship ended by renunciation (the law's conditions are met); the residence is known, so the ruling is
served and not published. Compliant: the day entered is the day of service. -/
def dayOfService : Norm Renunciation Nat :=
  { source := rulebookSource
    enacted := 20140129
    scope := fun r => r.livesAbroad = true ∧ r.conditionsMet = true ∧ r.residenceKnown = true
    deontic := .duty fun r day => day = r.handedOver }

/-- Law čl. 19 st. 3 (quoted above). Conditions: lives abroad; the conditions are met. Compliant: the day entered as the end of citizenship is the day it ended. -/
def dayOfEnd : Norm Renunciation Nat :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
        article := "čl. 19 st. 3" }
    scope := fun r => r.livesAbroad = true ∧ r.conditionsMet = true
    deontic := .duty fun r day => day = r.ends }

/-- The embassy in Vienna posts the ruling on 3 March (day 62) and the citizen receives it on 10 March (day 69). -/
def vienna : Renunciation := ⟨true, true, true, some 62, 69⟩

/-- Witness: `vienna`. The rulebook has the Ministry enter 10 March; by the law citizenship ended on 3 March. -/
theorem conflict : GenuineConflict dayOfService dayOfEnd := by
  refine ⟨vienna, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro day ⟨h₁, h₂⟩
  have h₁' : day = 69 := h₁
  have h₂' : day = 62 := h₂
  omega

/-- Control: a ruling handed over at the mission and never posted gives one day. -/
theorem apart_if_not_posted (r : Renunciation) (h : r.posted = none) : ¬ Collide dayOfService dayOfEnd r := by
  intro ⟨_, _, hc⟩
  refine hc r.handedOver ⟨rfl, ?_⟩
  show r.handedOver = r.ends
  unfold Renunciation.ends
  rw [h]

/-- A reading not taken: 'datum dostave' includes the day of dispatch by post. -/
def dayOfDispatch : Norm Renunciation Nat :=
  { dayOfService with deontic := .duty fun r day => day = r.ends }

theorem apart_if_dispatch (r : Renunciation) : ¬ Collide dayOfDispatch dayOfEnd r :=
  fun ⟨_, _, hc⟩ => hc r.ends ⟨rfl, rfl⟩

/-- A reading not taken: the bracket gives examples, and any day on which citizenship ended by law may be entered. -/
def dayByExample : Norm Renunciation Nat :=
  { dayOfService with deontic := .duty fun r day => day = r.handedOver ∨ day = r.ends }

theorem apart_if_examples (r : Renunciation) : ¬ Collide dayByExample dayOfEnd r :=
  fun ⟨_, _, hc⟩ => hc r.ends ⟨Or.inr rfl, rfl⟩

end BihLaw.Findings.Bih2358
