import BihLaw.Defeasible

/-!
# BIH-2336, cross-check (MH-2159)

Second formalization, written without reading `BihLaw.Findings.Bih2336` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2159 and the text in `corpus/`.

**The state law** (Zakon o državljanstvu BiH). Čl. 30 st. 1: "Državljanin Bosne i Hercegovine koji ima prijavljeno
prebivalište u Brčko Distriktu Bosne i Hercegovine, a koji ima državljanstvo jednog od entiteta, ostaje državljanin tog
entiteta, osim ako na svoj zahtjev ne promijeni svoje entitetsko državljanstvo." The only condition of the change is the
person's own request; no number of changes is named. Čl. 2 st. 2: a change of entity citizenship does not touch the BiH
citizenship. Čl. 1 st. 2: the entities' citizenship laws "moraju biti u skladu sa … ovim zakonom".

**The Federation's law** (Zakon o državljanstvu FBiH). Čl. 28 st. 2: a citizen of Republika Srpska resident in Brčko may
acquire the Federation's citizenship by change, on request; st. 3: a citizen of the Federation resident there may change to
that of Republika Srpska. St. 4: "Pravo državljanina Bosne i Hercegovine na sticanje, odnosno promjenu entitetskog
državljanstva iz st. (1), (2) i (3) ovog člana može se ostvariti samo jednom na osnovu prebivališta u Brčko Distriktu BiH."

**Reading.** The state law words the change as the exception to 'ostaje državljanin'; the permission is what that exception
presupposes, on the one condition it names. St. 4 counts an earlier change on the basis of residence in Brčko (and an earlier
choice under st. 1: `priorChoice`; the claim needs only the change). A change under čl. 27 (residence in the other entity) does
not count and is not limited; a resident of Brčko cannot use it. Neither provision yields to the other: čl. 1 of the
Federation's law ('u skladu sa') states an aim, not a clause of priority for the single case.
-/

namespace BihLaw.Findings.Bih2336CrossCheck

open BihLaw

inductive Entity where
  | federation
  | srpska
  deriving DecidableEq, Repr

/-- A person who considers changing entity citizenship. -/
structure Situation where
  bihCitizen : Bool
  /-- registered residence in the Brčko Distrikt -/
  residentInBrcko : Bool
  /-- the entity citizenship held now; `none` if none is declared -/
  entityCitizenship : Option Entity
  /-- the person has already changed entity citizenship on the basis of residence in Brčko (čl. 28 st. 2 or 3) -/
  priorChange : Bool
  /-- the person has already chosen an entity citizenship on that basis (čl. 28 st. 1) -/
  priorChoice : Bool
  deriving DecidableEq, Repr

/-- What the person does with the entity citizenship held. -/
inductive Conduct where
  | keep
  | changeOnRequest
  deriving DecidableEq, Repr

/-- State law čl. 30 st. 1: a BiH citizen with registered residence in Brčko and the citizenship of an entity keeps it, or
changes it on request. -/
def stateLaw : Permission Situation Conduct where
  source :=
    { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
      article := "čl. 30 st. 1" }
  applies s := s.bihCitizen = true ∧ s.residentInBrcko = true ∧ s.entityCitizenship ≠ none
  allows _ c := c = .keep ∨ c = .changeOnRequest

/-- Federation's law čl. 28 st. 4 with st. 1 to 3: whoever has used the right once on the basis of residence in Brčko may not
change again on that basis. -/
def federationLaw : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 34/16", article := "čl. 28 st. 4" }
  applies s := s.bihCitizen = true ∧ s.residentInBrcko = true ∧ s.entityCitizenship ≠ none ∧
    (s.priorChange = true ∨ s.priorChoice = true)
  compliant _ c := c ≠ .changeOnRequest

def witness : Situation :=
  { bihCitizen := true, residentInBrcko := true, entityCitizenship := some .srpska
    priorChange := true, priorChoice := false }

/-- A resident of Brčko, once a citizen of the Federation, changed to the citizenship of Republika Srpska on the basis of that
residence and, still living in Brčko, asks for the Federation's again. The state law allows the change on request; the
Federation's law says the right is used up. Two legal orders, and no clause by which either yields. -/
theorem conflict : GenuineConflict federationLaw.toNorm stateLaw.toNorm := by
  refine ⟨witness, ⟨?_, ?_, .changeOnRequest, Or.inr rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, federationLaw, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [Permission.toNorm, stateLaw, witness])

/-- Control: before the right is used, the Federation's law forbids nothing and the two do not collide. -/
theorem no_collision_first_time (s : Situation) (h : s.priorChange = false) (h' : s.priorChoice = false) :
    ¬ Collide federationLaw.toNorm stateLaw.toNorm s := by
  intro hc
  have := hc.1.1
  simp [Duty.toNorm, federationLaw, h, h'] at this

end BihLaw.Findings.Bih2336CrossCheck
