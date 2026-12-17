import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0330: police entry into a higher education institution in Republika Srpska: without the rector's or director's approval the police have no access, save to prevent or stop a crime (Okvirni zakon o visokom obrazovanju čl. 23 st. 2, 3) vs police may enter without the institution's permission on a court order (RS Zakon o visokom obrazovanju čl. 7 st. 2)

Formalized in MH-527.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 23 (paragraphs not
numbered, cited by position): '(1) Objekti licenciranih visokoškolskih ustanova su nepovredivi. (2) Bez odobrenja
rektora univerziteta, direktora visoke škole ili lica koje su oni ovlastili, policija i drugi organi za gonjenje i
sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj školi. (3) Izuzetno, s ciljem sprečavanja krivičnog
djela ili zaustavljanja izvršenja krivičnog djela mogu se preduzeti neophodne mjere, s tim da se o preduzetim radnjama
odmah obavijesti uprava univerziteta, odnosno visoke škole.' čl. 63 st. 1: 'Zakoni Republike Srpske i kantonalni zakoni
iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona …'. Text: 59/07 with 59/09 applied by hand (59/09
changed only čl. 6 and čl. 61).

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24; 107/24 did not change čl. 7), čl. 7 st. 2:
'Policijski službenici mogu ući u prostorije visokoškolske ustanove, bez dozvole nadležnog organa visokoškolske
ustanove, na osnovu naloga suda.' st. 3 (not formalized here): 'Izuzetno od stava 2. ovog člana, policijski službenici
mogu ući … bez dozvole nadležnog organa visokoškolske ustanove i bez naloga suda ako je to neophodno radi lišavanja
slobode učinioca krivičnog djela ili radi spasavanja ljudi i imovine.'

Modelling choices.
* Situation: RS police officers who would enter the premises of a university or college in Republika Srpska: whether
  the rector, the director or a person they authorised approved (`approval`), whether a court ordered the measure
  (`courtOrder`), and whether the entry aims to prevent a crime or stop one being committed (`preventOrStopCrime`).
* Conduct: the police enter (`Bool`). The framework's 'pristup' and the RS 'ući u prostorije' are the same conduct.
* Framework st. 3 is an `Exception` to st. 2 for every entry with that aim ('neophodne mjere' dropped: wider than the
  text, which only narrows the framework norm).
* Reading: framework st. 2 names no court order among the cases that open access; its words cover a court-ordered
  entry. The criminal procedure codes (not in `corpus/`, not read) may let courts order searches of any premises; a
  reading that the framework cannot bar court-ordered measures removes this witness (the RS st. 3 cases, arrest and
  rescue without an order, would remain, and are not formalized here).
* Binding force: framework čl. 63 st. 1. Whether the State could bind the entities in higher education at all is a
  constitutional question this module does not decide; no clause of either act orders the norms, so no reconciling
  priority rule applies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0330

/-- RS police officers who would enter the premises of a higher education institution in Republika Srpska. -/
structure Entry where
  /-- The rector, the college director or a person they authorised approved the entry. -/
  approval : Bool
  /-- A court ordered the measure for which the police enter. -/
  courtOrder : Bool
  /-- The entry aims to prevent a crime or to stop one being committed. -/
  preventOrStopCrime : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
    article := article }

/-- Framework čl. 23 st. 3: 'Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela
mogu se preduzeti neophodne mjere …'. -/
def crimePrevention : Exception Entry :=
  { source := frameworkSource "čl. 23 st. 3"
    holds := fun e => e.preventOrStopCrime = true }

/-- Framework čl. 23 st. 2: 'Bez odobrenja rektora univerziteta, direktora visoke škole ili lica koje su oni ovlastili,
policija i drugi organi za gonjenje i sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj školi.'

Conditions encoded: the police, a university or college, no approval of the rector, the director or a person they
authorised. Exception: st. 3. Compliant: the police do not enter. -/
def frameworkAccess : Norm Entry Bool :=
  { source := frameworkSource "čl. 23 st. 2"
    scope := fun e => e.approval = false
    exceptions := [crimePrevention]
    deontic := .duty fun _ c => c = false }

/-- RS čl. 7 st. 2: 'Policijski službenici mogu ući u prostorije visokoškolske ustanove, bez dozvole nadležnog organa
visokoškolske ustanove, na osnovu naloga suda.'

Conditions encoded: police officers, a court order (with or without the institution's permission). Allowed: entry. -/
def rsCourtOrder : Norm Entry Bool :=
  ({ source := rsSource "čl. 7 st. 2"
     applies := fun e => e.courtOrder = true
     allows := fun _ c => c = true } : Permission Entry Bool).toNorm

/-- Witness: investigating bribes taken for examinations already held, a court orders a search of the offices of a
faculty of a public university in Republika Srpska; the rector refuses approval. No crime is being prevented or
stopped. -/
def witness : Entry := { approval := false, courtOrder := true, preventOrStopCrime := false }

theorem framework_applies : frameworkAccess.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkAccess, List.mem_singleton] at he
  subst he
  simp [crimePrevention, witness]

/-- In the witness both norms govern: the RS law allows the police to enter on the court order without the
institution's permission; the framework denies them access without the rector's approval, and st. 3 does not apply.
Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkAccess rsCourtOrder :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl rfl, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with the rector's approval the framework does not bar the entry, so nothing collides. -/
theorem no_collision_with_approval :
    ¬ Collide frameworkAccess rsCourtOrder { witness with approval := true } := by
  intro ⟨⟨h, _⟩, _⟩
  cases h

/-- Control: a court-ordered entry to stop a crime being committed falls under framework st. 3. -/
theorem no_collision_stopping_crime :
    ¬ Collide frameworkAccess rsCourtOrder { witness with preventOrStopCrime := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall crimePrevention (List.mem_singleton.mpr rfl) rfl

end BihLaw.Findings.Bih0330
