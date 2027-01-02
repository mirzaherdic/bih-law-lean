import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2870 (rejected): the form of the 'pasoš za životinje': the federal minister's (FBiH Zakon o veterinarstvu čl. 52 st. 4) and the Council of Ministers' (state Zakon o veterinarstvu u BiH čl. 16 st. 3)

Formalized in MH-2017. Acts as in BIH-2867: "ZVS" 34/02, "ZVF" 46/00.

* ZVF čl. 52 st. 4: 'Obrazac pasoša … propisuje federalni ministar.'
* ZVS čl. 16 st. 3: 'Vijeće ministara, na prijedlog Ureda, propisuje … izgled i sadržaj pasoša za životinje …'

**One name, two papers.** What each law calls 'pasoš' does different work.
* ZVF: a health paper for a movement. Čl. 51 st. 4: 'Pasošom se potvrđuje da u mjestu porijekla ili boravka životinja … nije utvrđeno
  postojanje zaraznih bolesti koje se mogu prenijeti tim životinjama …'; st. 2 lists the movements that need it; it may not be issued from an
  infected place (st. 5), and only on proof of the ordered measures and tests (čl. 52 st. 3).
* ZVS: a part of the identification system. Čl. 16 st. 1: 'registraciju imanja, identifikacijsko markiranje životinja i kodifikaciju na
  državnom nivou i pasoš za životinje'. The health paper is another one there, the 'veterinarski certifikat' of st. 6 to 10, with the words
  ZVF has for its passport (st. 7): 'da na mjestu porijekla životinja nije bila ustanovljena određena zarazna bolest, koju mogu prenijeti
  predmetne životinjske vrste'.
The federal minister's later rulebook points the same way: 55/12, made under čl. 118 st. 1 tač. 2 of ZVF (the charge for issuing the
passport) and the state decision on the certificate, sets the charge for the 'svjedodžba o zdravstvenom stanju životinja'.

**Why nothing collides.** Each form is prescribed for its own paper, and an animal can have both. An inference from what the papers are
for, not a clause: ZVF's passport also shows the keeper and the mark (čl. 51 st. 3), as an identification paper would. If both
laws meant one paper, the conflict would be genuine (`conflict_if_one_paper`).
-/

namespace BihLaw.Findings.Bih2870

open BihLaw

/-- An animal to be moved in the Federation. -/
structure Animal where
  /-- A species of ZVF čl. 51 st. 1, in a movement of st. 2. -/
  needsFederalPassport : Bool
  /-- The state identification system covers the species ('počev od goveda', ZVS čl. 16 st. 1). -/
  inStateSystem : Bool
  deriving DecidableEq, Repr

/-- Whose regulation the form of a paper follows. -/
inductive Form where
  | federalMinister
  | councilOfMinisters
  deriving DecidableEq, Repr

/-- The papers of an animal: the health paper of ZVF čl. 51, 52 and the identification paper of ZVS čl. 16 st. 1, 3. -/
structure Papers where
  healthPaper : Form
  identificationPaper : Form
  deriving DecidableEq, Repr

def stateSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 34/02", article := "čl. 16 st. 3" }

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu",
    gazette := "Službene novine Federacije BiH 46/00", article := "čl. 52 st. 4" }

/-- ZVF čl. 52 st. 4 with čl. 51. Condition encoded: an animal that needs the federal passport. Compliant: its health paper is on the
federal minister's form. -/
def fbihForm : Norm Animal Papers :=
  { source := fbihSrc, enacted := 20001110, scope := fun a => a.needsFederalPassport = true
    deontic := .duty fun _ p => p.healthPaper = .federalMinister }

/-- ZVS čl. 16 st. 3 with st. 1. Condition encoded: a species the system covers. Compliant: its identification paper has the look and content
the Council of Ministers prescribes. -/
def stateForm : Norm Animal Papers :=
  { source := stateSrc, enacted := 20021130, scope := fun a => a.inStateSystem = true
    deontic := .duty fun _ p => p.identificationPaper = .councilOfMinisters }

theorem no_collision (a : Animal) : ¬ Collide fbihForm stateForm a :=
  fun ⟨_, _, h⟩ => h ⟨.federalMinister, .councilOfMinisters⟩ ⟨rfl, rfl⟩

/-- Each paper on its own form: no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict fbihForm stateForm :=
  fun ⟨a, hc, _⟩ => no_collision a hc

/-- A calf sent to a fair. -/
def witness : Animal := { needsFederalPassport := true, inStateSystem := true }

/-- The reading not followed: both laws speak of one paper. Conduct: whose form it is on. -/
def fbihOnePaper : Norm Animal Form :=
  { source := fbihSrc, enacted := 20001110, scope := fbihForm.scope, deontic := .duty fun _ f => f = .federalMinister }

def stateOnePaper : Norm Animal Form :=
  { source := stateSrc, enacted := 20021130, scope := stateForm.scope, deontic := .duty fun _ f => f = .councilOfMinisters }

/-- Control: on that reading the conflict would be genuine. -/
theorem conflict_if_one_paper : GenuineConflict fbihOnePaper stateOnePaper :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h, h'⟩ => Form.noConfusion (h.symm.trans h')⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: even then an animal outside the state system (not yet extended to its species) is under the federal law alone. -/
theorem no_collision_outside_system (a : Animal) (h : a.inStateSystem = false) : ¬ Collide fbihOnePaper stateOnePaper a :=
  fun ⟨_, hs, _⟩ => Bool.noConfusion (h.symm.trans hs.1)

end BihLaw.Findings.Bih2870
