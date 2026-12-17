import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0349: specialised programmes run by outside providers in a public preschool institution: parents provide the funds for specialised programmes (RS Zakon o predškolskom vaspitanju i obrazovanju čl. 103 st. 1, st. 3) vs no funds may be charged to parents for programmes that organisations or natural persons carry out in institutions (čl. 47 st. 1)

Zakon o predškolskom vaspitanju i obrazovanju (Republika Srpska; Službeni glasnik Republike Srpske 100/25, 59/26; 59/26
applied by hand in `corpus/`, not an official consolidated text). Formalized in MH-498.

čl. 103 st. 1: 'Roditelji u javnim predškolskim ustanovama, u skladu sa utvrđenom ekonomskom cijenom usluge, a na
osnovu ugovora kojim se uređuju međusobna prava i obaveze između roditelja kao korisnika usluge i predškolske ustanove
kao pružaoca usluge, obezbjeđuju sredstva za direktne ili indirektne troškove ishrane, realizaciju specijalizovanih
programa i osiguranje djece.' St. 3: 'Troškovi za realizaciju specijalizovanih programa i troškovi osiguranja djece ne
ulaze u mjesečni iznos koji roditelj plaća za boravak djeteta u predškolskoj ustanovi.'
čl. 47 st. 1: 'Nevladine organizacije, druge ustanove i organizacije, kao i fizička lica mogu, uz saglasnost
Ministarstva, realizovati programe, projekte, istraživanja ili druge aktivnosti u ustanovama, s tim da se za realizaciju
tih aktivnosti ne mogu naplaćivati sredstva od roditelja.'
čl. 28 st. 3: 'Specijalizovani razvojni programi mogu biti programi za vaspitne grupe koje vode obučena fizička lica ili
pravna lica registrovana za obavljanje djelatnosti u oblasti vaspitanja, kao što su: jezički, muzički, …'
čl. 3 st. 3: 'ustanove' are preschool institutions, primary schools and the other bodies that carry out the programme.

Modelling choices.
* Situation: a programme carried out in a preschool institution: whether the institution is public, whether the
  programme is a specialised programme (čl. 28), whether it is carried out by an outside actor of čl. 47 st. 1 (an NGO,
  another institution or organisation, a natural person) and whether the Ministry has consented. Conduct: whether the
  funds for carrying out the programme are collected from the parents.
* čl. 103 st. 1 (with st. 3) is a duty: parents in public institutions 'obezbjeđuju sredstva' for specialised
  programmes, on top of the monthly fee. It does not ask who carries the programme out.
* čl. 47 st. 1 grants the outside actors a permission with consent and attaches a prohibition: 'ne mogu naplaćivati
  sredstva od roditelja' for those activities, whoever collects. The prohibition is encoded with the permission's
  conditions (outside actor, Ministry consent).
* One act: posterior does not apply, no express clause; the scopes cross (`unsettled_within_act_of_incomparable`).
  Reading čl. 28 st. 3 with čl. 103 st. 1 as one special rule for outside-led specialised programmes would settle
  the pair by specialis; neither provision says so, and specialis compares the norms as written.
-/

namespace BihLaw.Findings.Bih0349

/-- A programme carried out in a preschool institution. -/
structure Programme where
  /-- The institution is public ('javnim predškolskim ustanovama'). -/
  publicInstitution : Bool
  /-- A specialised development programme (čl. 28). -/
  specialised : Bool
  /-- Carried out by an NGO, another institution or organisation or a natural person (čl. 47 st. 1), not by the
  institution itself. -/
  outsideActor : Bool
  /-- The Ministry has consented (čl. 47 st. 1–3). -/
  ministryConsent : Bool
  deriving Repr

/-- How the programme is paid for. -/
structure Funding where
  /-- The funds for carrying out the programme are collected from the parents. -/
  chargedToParents : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26", article }

/-- čl. 103 st. 1: "Roditelji u javnim predškolskim ustanovama, … obezbjeđuju sredstva za … realizaciju
specijalizovanih programa …"; st. 3: these costs "ne ulaze u mjesečni iznos koji roditelj plaća".

Conditions encoded: a public institution, a specialised programme. Compliant: the funds come from the parents. -/
def parentsFund : Norm Programme Funding :=
  { source := src "čl. 103 st. 1"
    scope := fun p => p.publicInstitution = true ∧ p.specialised = true
    deontic := .duty fun _ f => f.chargedToParents = true }

/-- čl. 47 st. 1: "Nevladine organizacije, druge ustanove i organizacije, kao i fizička lica mogu, uz saglasnost
Ministarstva, realizovati programe, projekte, istraživanja ili druge aktivnosti u ustanovama, s tim da se za realizaciju
tih aktivnosti ne mogu naplaćivati sredstva od roditelja."

Conditions encoded: an outside actor, with the Ministry's consent, in any institution. Compliant: nothing is collected
from the parents. -/
def noChargeForOutsiders : Norm Programme Funding :=
  { source := src "čl. 47 st. 1"
    scope := fun p => p.outsideActor = true ∧ p.ministryConsent = true
    deontic := .duty fun _ f => f.chargedToParents = false }

/-- Witness: a municipal kindergarten's English programme led by a private language school, with the Ministry's
consent. -/
def witness : Programme :=
  { publicInstitution := true, specialised := true, outsideActor := true, ministryConsent := true }

theorem collide : Collide parentsFund noChargeForOutsiders witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

/-- A specialised programme of a public institution led by its own staff: under čl. 103 st. 1 only. -/
def ownStaffProgramme : Programme :=
  { publicInstitution := true, specialised := true, outsideActor := false, ministryConsent := false }

/-- A research project of an NGO, with consent, that is no specialised programme: under čl. 47 st. 1 only. -/
def ngoResearch : Programme :=
  { publicInstitution := true, specialised := false, outsideActor := true, ministryConsent := true }

/-- The witness in words: a kindergarten founded by a municipality offers an English programme to a group of
five-year-olds, a specialised programme (čl. 28 st. 1 and 3). It is led by a private language school registered for
activities in education, and the Ministry has consented (čl. 47 st. 1–3). čl. 103 st. 1 and 3 require the parents to
provide the funds for carrying out the programme, on top of the monthly fee; čl. 47 st. 1 forbids collecting any funds
from the parents for it. Either the programme's cost is collected from the parents or it is not. One act, so posterior
does not apply; no clause says which prevails; neither scope is narrower (a specialised programme led by the
institution's own staff falls only under čl. 103, an NGO's research project only under čl. 47), so specialis does not
decide. -/
theorem conflict : GenuineConflict parentsFund noChargeForOutsiders :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ownStaffProgramme) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ngoResearch) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0349
