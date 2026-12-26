import BihLaw.Defeasible

/-!
# BIH-2337: citizenship entered in the register of births after the first entry is closed: on a final decision (FBiH Zakon o državljanstvu čl. 39 st. 2) vs without a separate decision (Zakon o državljanstvu BiH čl. 39 st. 2)

Formalized in MH-1760. FBiH law: Službene novine Federacije BiH 34/16. State law: official consolidated text, Službeni glasnik BiH 22/16.

**The two rules differ in one point.** Both have citizenship by descent, birth or adoption entered without a decision once the conditions are established. The
FBiH law keeps that for the first entry (st. 1: 'kada se upis vrši u okviru osnovnog upisa'); later it asks for a final decision (st. 2, čl. 30 st. 8) and fines
an entry without one (čl. 46 st. 1 tač. a). The state law makes no such distinction.

**What 'bez posebne odluke' says.** Read as the way the entry is made, it is a duty (`conflict`). Read as only freeing the registrar from needing a decision, it
is a permission to enter without one, and the FBiH law forbids what it permits (`conflict_as_permission`). The two collide on either reading. The state law itself
knows decisions under čl. 6 to 8 (čl. 31 st. 2, čl. 32 st. 2), which is why the second is kept in view. Only if the state provision also left the entities free
to ask for a decision would nothing collide (`no_collision_if_silent`); its words do not say so.

Modelling choices.
* The conditions of descent from two citizens are written out, as both laws have them (state čl. 6 tač. a with čl. 28 st. 1; FBiH čl. 5 st. 1 tač. a); the other
  grounds of state čl. 6 to 8 and FBiH čl. 5 to 7 are one field each, since the laws do not word them alike.
* 'Državljanstvo' in state čl. 39 st. 2 is that of BiH and of the entity (st. 1, čl. 38); a citizen of the Federation has both (čl. 2 st. 1).
* Persons who acquired citizenship under the law before the Constitution are outside state čl. 6 to 8; the state instruction 30/16 asks for a decision for them.
* No clause of either article gives way to the other law; FBiH čl. 30 st. 7 yields to state rules only for st. 6 (which registry is competent).
-/

namespace BihLaw.Findings.Bih2337

open BihLaw

/-- A person in the register of births whose citizenship is not entered yet; the registrar has established the facts below. -/
structure Person where
  /-- born after the Constitution of BiH came into force -/
  bornAfterConstitution : Bool
  /-- both parents were citizens of the Federation, so of BiH, at the birth -/
  bothParentsFederation : Bool
  /-- meets another ground of state čl. 6, 7 or 8 -/
  otherStateGround : Bool
  /-- meets another ground of FBiH čl. 5, 6 or 7 -/
  otherFbihGround : Bool
  /-- the first entry in the register of births is closed ('zaključen osnovni upis') -/
  firstEntryClosed : Bool
  deriving DecidableEq, Repr

/-- What the registrar does. -/
structure Entry where
  /-- the citizenship is entered -/
  entered : Bool
  /-- a separate decision was made and became final before the entry -/
  onDecision : Bool
  deriving DecidableEq, Repr

def byDescent (s : Person) : Prop := s.bornAfterConstitution = true ∧ s.bothParentsFederation = true

/-- FBiH čl. 39 st. 2: 'Kada se državljanstvo Federacije iz stava (1) ovog člana upisuje u matičnu knjigu rođenih poslije zaključenog osnovnog upisa u toj
knjizi, taj upis se vrši na osnovu pravomoćnog rješenja nadležnog organa o naknadnom upisu.' Conditions: the person meets čl. 5, 6 or 7 (st. 1) and the
first entry is closed. Compliant: no entry unless a final decision came first. -/
def onDecisionOnly : Norm Person Entry :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 34/16", article := "čl. 39 st. 2" }
    enacted := 20160505
    scope := fun s => (byDescent s ∨ s.otherFbihGround = true) ∧ s.firstEntryClosed = true
    deontic := .duty fun _ e => e.entered = true → e.onDecision = true }

/-- State čl. 39 st. 2 with its content left open: 'Državljanstvo se upisuje u matičnu knjigu rođenih bez posebne odluke kada se utvrdi da to lice
ispunjava uslove sticanja prema čl. 6., 7. i 8.' Condition: the person is established to meet one of čl. 6 to 8. -/
def stateRule (d : Deontic Person Entry) : Norm Person Entry :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 22/16", article := "čl. 39 st. 2" }
    scope := fun s => byDescent s ∨ s.otherStateGround = true
    deontic := d }

/-- As written: the citizenship is entered, and without a separate decision. -/
def withoutDecision : Norm Person Entry := stateRule (.duty fun _ e => e.entered = true ∧ e.onDecision = false)

/-- Read as saying only that no decision is needed: the registrar may enter without one. -/
def mayWithoutDecision : Norm Person Entry := stateRule (.permission fun _ e => e.entered = true ∧ e.onDecision = false)

/-- A woman born in Zenica in 2001 to two citizens of the Federation, whose citizenship was left out of the first entry. -/
def zenica : Person := ⟨true, true, false, false, true⟩

theorem unsettled (d : Deontic Person Entry) :
    ¬ Settled (stateRule d) onDecisionOnly ∧ ¬ Settled onDecisionOnly (stateRule d) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

theorem stateApplies (d : Deontic Person Entry) : (stateRule d).applies zenica :=
  Norm.applies_of_no_exceptions rfl (Or.inl ⟨rfl, rfl⟩)

theorem fbihApplies : onDecisionOnly.applies zenica :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl ⟨rfl, rfl⟩, rfl⟩

/-- The witness in words: she asks for the entry now, and the registrar establishes that both parents were citizens of the Federation when she was born after
the Constitution. The state law has her citizenship entered without a separate decision; the FBiH law forbids the entry until a decision on later entry is final. -/
theorem conflict : GenuineConflict withoutDecision onDecisionOnly :=
  ⟨zenica, ⟨stateApplies _, fbihApplies, fun _ ⟨⟨he, hn⟩, hd⟩ => Bool.noConfusion (hn.symm.trans (hd he))⟩, unsettled _⟩

/-- The same on the weaker reading of 'bez posebne odluke': the state law permits the entry the FBiH law forbids. -/
theorem conflict_as_permission : GenuineConflict mayWithoutDecision onDecisionOnly :=
  ⟨zenica, ⟨stateApplies _, fbihApplies, ⟨true, false⟩, ⟨rfl, rfl⟩, fun hd => Bool.noConfusion (hd rfl)⟩, unsettled _⟩

/-- Control: while the first entry is open the FBiH law asks for no decision either. -/
theorem no_collision_first_entry {s : Person} (h : s.firstEntryClosed = false) : ¬ Collide withoutDecision onDecisionOnly s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- The reading not taken: the state law asks only that the citizenship be entered and is silent on whether a decision may be required. -/
theorem no_collision_if_silent (s : Person) : ¬ Collide (stateRule (.duty fun _ e => e.entered = true)) onDecisionOnly s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih2337
