import BihLaw.Defeasible

/-!
# BIH-2337, cross-check (MH-2159)

Second formalization, written without reading `BihLaw.Findings.Bih2337` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2159 and the text in `corpus/`.

**The state law** (Zakon o državljanstvu BiH). Čl. 39 st. 2: "Državljanstvo se upisuje u matičnu knjigu rođenih bez posebne
odluke kada se utvrdi da to lice ispunjava uslove sticanja prema čl. 6., 7. i 8." (descent; birth or finding in BiH; full
adoption). No distinction between the first entry and a later one.

**The Federation's law** (Zakon o državljanstvu FBiH). Čl. 39 st. 1: citizenship under its čl. 5, 6 and 7 is entered "bez
donošenja posebnog rješenja … kada se upis vrši u okviru osnovnog upisa". St. 2: "Kada se državljanstvo Federacije iz stava (1)
ovog člana upisuje u matičnu knjigu rođenih poslije zaključenog osnovnog upisa u toj knjizi, taj upis se vrši na osnovu
pravomoćnog rješenja nadležnog organa o naknadnom upisu." So also čl. 30 st. 8 there and čl. 39a and 42 st. 2 of the Zakon o
matičnim knjigama; čl. 46 st. 1 tač. a fines the official who enters it without the decision.

**Same citizenship, same entry.** The state law's čl. 39 st. 1 treats BiH and entity citizenship together, and by čl. 25 whoever
is a BiH citizen under čl. 6 to 8 already has an entity's. The register holds both in one entry (Federation's law čl. 43 st. 1
tač. a). The situation keeps the two sets of grounds apart; the witness, a child of two citizens of the Federation, meets both.

**'Posebna odluka'.** The Federation's law uses the same words ('posebno rješenje') for what the first entry does without and the
later one needs, so the decision on later entry is a separate decision. The state law's čl. 31 st. 2 and 32 st. 2 speak of entity
'decisions' under čl. 6 to 8 that take effect on registration. Read with čl. 39 st. 2, the entry itself is that decision, as in
the Federation's čl. 39 st. 1 ('ima snagu rješenja'); otherwise čl. 39 st. 2 would say nothing.

**If 'bez posebne odluke' only means that none is needed**, the state norm is a permission to enter without one; it collides with
the same ban (`conflict_if_permission`).
-/

namespace BihLaw.Findings.Bih2337CrossCheck

open BihLaw

/-- A person's citizenship is to be entered in a birth register. -/
structure Situation where
  /-- the register is kept in the Federation -/
  registerInFederation : Bool
  /-- it is established that the person meets the conditions of state law čl. 6, 7 or 8 -/
  meetsStateGrounds : Bool
  /-- it is established that the person meets the conditions of the Federation's law čl. 5, 6 or 7 -/
  meetsFederationGrounds : Bool
  /-- the first entry (osnovni upis) of the person in the register is closed, without the citizenship -/
  firstEntryClosed : Bool
  deriving DecidableEq, Repr

/-- What the registrar does. -/
structure Conduct where
  entered : Bool
  /-- a separate final decision was made, and the entry rests on it -/
  onSeparateDecision : Bool
  deriving DecidableEq, Repr

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := "čl. 39 st. 2" }

/-- State law čl. 39 st. 2: once the conditions of čl. 6, 7 or 8 are established, the citizenship is entered, without a
separate decision. -/
def stateLaw : Duty Situation Conduct where
  source := stateSource
  applies s := s.meetsStateGrounds = true
  compliant _ c := c.entered = true ∧ c.onSeparateDecision = false

/-- Federation's law čl. 39 st. 2: after the first entry is closed, an entry of citizenship under čl. 5, 6 or 7 rests on a final
decision. Written as a condition of any entry, so that leaving the citizenship out does not breach it. -/
def federationLaw : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 34/16", article := "čl. 39 st. 2" }
  applies s := s.registerInFederation = true ∧ s.meetsFederationGrounds = true ∧ s.firstEntryClosed = true
  compliant _ c := c.entered = true → c.onSeparateDecision = true

def witness : Situation :=
  { registerInFederation := true, meetsStateGrounds := true, meetsFederationGrounds := true, firstEntryClosed := true }

/-- A child of two citizens of the Federation was entered in a birth register there without citizenship, and the entry was
closed. It is then established that the child is a citizen by descent. The state law has the citizenship entered without a
separate decision; the Federation's law has no such entry without a final one. Two legal orders, and neither yields. -/
theorem conflict : GenuineConflict federationLaw.toNorm stateLaw.toNorm := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, federationLaw, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, stateLaw, witness])
  · intro c ⟨hf, he, hn⟩
    have := hf he
    rw [hn] at this
    cases this

/-- The weaker reading of the state law: the citizenship may be entered without a separate decision. -/
def stateLawAsPermission : Permission Situation Conduct where
  source := stateSource
  applies := stateLaw.applies
  allows _ c := c.entered = true

/-- The conflict does not rest on reading 'bez posebne odluke' as a ban on making one. -/
theorem conflict_if_permission : GenuineConflict federationLaw.toNorm stateLawAsPermission.toNorm := by
  refine ⟨witness, ⟨?_, ?_, ⟨true, false⟩, rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, federationLaw, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [Permission.toNorm, stateLawAsPermission, stateLaw, witness])
  · intro h
    exact absurd (h rfl) (by decide)

/-- Control: within the first entry the Federation's čl. 39 st. 2 does not apply, and nothing collides. -/
theorem no_collision_in_first_entry (s : Situation) (h : s.firstEntryClosed = false) :
    ¬ Collide federationLaw.toNorm stateLaw.toNorm s := by
  intro hc
  have := hc.1.1
  simp [Duty.toNorm, federationLaw, h] at this

end BihLaw.Findings.Bih2337CrossCheck
