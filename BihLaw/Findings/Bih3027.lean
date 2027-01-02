import BihLaw.Defeasible

/-!
# BIH-3027: who adopts the standards of the Centre for storage, personalisation and transport of identification documents: the Council of Ministers (state Zakon o Agenciji za identifikacione dokumente čl. 5 st. 4) or the director (čl. 23 st. 3 tač. d)

Formalized in MH-2862. Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka BiH (Službeni glasnik BiH 56/08), in force 22 July 2008, never amended.

* Čl. 5 st. 4: 'Standardi funkcioniranja Centra, kao i sva druga pitanja značajna za funkcioniranje Centra bit će propisani podzakonskim aktima koje donosi Vijeće ministara, na
  prijedlog direktora Agencije, dok će unutrašnja organizacija i sistematizacija radnih mjesta Centra biti propisana Pravilnikom o unutrašnjoj organizaciji …'
* Čl. 23 st. 3: 'Direktor Agencije donijet će, u roku od šest mjeseci od dana stupanja na snagu ovog zakona, sljedeće akte: … d) Pravilnik o standardima funkcioniranja Centra, kao i o
  svim drugim pitanjima značajnim za funkcioniranje Centra.'
* Čl. 23 st. 1 lists the acts of the Council on the director's proposal, st. 2 those of the director with the Council's consent. So st. 3 leaves the Council out on purpose.

**One subject.** Both provisions name the same whole in the same words: the standards and 'all other questions important for the functioning of the Centre'. The internal organisation, which čl. 5
st. 4 sends to another rulebook, is left out. Both are read as rules on who adopts the regulation of that subject, as in BIH-0266 and BIH-1083.

**Readings not taken.**
* Two layers, an act of the Council and beside it the director's rulebook (`no_collision_if_two_layers`). Čl. 5 st. 4 speaks of 'acts' in the plural, but gives all of them to the Council;
  after an act on all questions nothing is left to the other author.
* Čl. 23 as a rule for the first adoption only (`settled_if_first_only`). It stands among the transitional provisions and sets six months, but says nothing of a later change of author.

**Priority.** One act, the same conditions, no clause: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih3027

open BihLaw

/-- A regulation of the Centre's work that is to be adopted. -/
structure Matter where
  /-- it concerns the standards of the Centre or another question important for its functioning -/
  centreFunctioning : Bool
  /-- it concerns the internal organisation and the posts (čl. 5 st. 4, second half) -/
  internalOrganisation : Bool
  /-- it is the first adoption under the law -/
  first : Bool
  deriving DecidableEq, Repr

inductive Body where
  | councilOfMinisters
  | director
  deriving DecidableEq, Repr

structure Adoption where
  adoptedBy : Body
  /-- the director proposed the act -/
  directorProposed : Bool
  /-- the other body adopts an act of its own on the same subject beside it -/
  otherActBeside : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- čl. 23 st. 3 says who adopts the act, whenever it is adopted (taken) -/
  | always
  /-- only for the first adoption (not taken) -/
  | firstOnly
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 56/08", article }

/-- Čl. 5 st. 4 (quoted above). Conditions: a question of the Centre's functioning, not its internal organisation. Compliant: the Council adopts the act on the director's proposal. -/
def byCouncil : Norm Matter Adoption :=
  { source := src "čl. 5 st. 4"
    enacted := 20080722
    scope := fun m => m.centreFunctioning = true ∧ m.internalOrganisation = false
    deontic := .duty fun _ a => a.adoptedBy = .councilOfMinisters ∧ a.directorProposed = true }

/-- Čl. 23 st. 3 tač. d (quoted above). Conditions: the same subject (the internal organisation is the act of st. 2 tač. a); on the reading `firstOnly`, for the first time. Compliant: the
director adopts the act. -/
def byDirector (r : Reading) : Norm Matter Adoption :=
  { source := src "čl. 23 st. 3 tač. d"
    enacted := 20080722
    scope := fun m => (m.centreFunctioning = true ∧ m.internalOrganisation = false) ∧ (r = .firstOnly → m.first = true)
    deontic := .duty fun _ a => a.adoptedBy = .director }

/-- The first regulation of the Centre's standards. -/
def witness : Matter := ⟨true, false, true⟩

theorem collide (r : Reading) : Collide byCouncil (byDirector r) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, fun _ => rfl⟩,
    fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.1.symm.trans h2)⟩

/-- The witness in words: the standards by which the Centre in Banja Luka stores, personalises and transports documents are to be adopted. Adopted by the director, čl. 5 st. 4 is not met; adopted
by the Council, čl. 23 st. 3. One law, one subject, no clause: no rule decides. -/
theorem conflict : GenuineConflict byCouncil (byDirector .always) :=
  ⟨witness, collide .always,
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨h, fun e => Reading.noConfusion e⟩, fun h => h.1⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- If čl. 23 were about the first adoption only, it would be the narrower rule and prevail there. -/
theorem settled_if_first_only : Settled (byDirector .firstOnly) byCouncil :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨⟨true, false, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h.2 rfl)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director's duty if a rulebook of the director beside the Council's act were enough. -/
def byDirectorLayered : Norm Matter Adoption :=
  { byDirector .always with deontic := .duty fun _ a => a.adoptedBy = .director ∨ a.otherActBeside = true }

/-- On two layers both can be honoured. -/
theorem no_collision_if_two_layers (m : Matter) : ¬ Collide byCouncil byDirectorLayered m :=
  fun ⟨_, _, h⟩ => h ⟨.councilOfMinisters, true, true⟩ ⟨⟨rfl, rfl⟩, Or.inr rfl⟩

/-- Control: the internal organisation of the Centre is outside both rules. -/
theorem no_collision_on_organisation (r : Reading) (m : Matter) (h : m.internalOrganisation = true) : ¬ Collide byCouncil (byDirector r) m :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

end BihLaw.Findings.Bih3027
