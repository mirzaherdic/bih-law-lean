import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3984: police entry into a higher education institution in Unsko-sanski kanton on a valid court order: no access without the approval of the rector, the director or a person they authorised (Okvirni zakon o visokom obrazovanju čl. 23 st. 2) vs entry allowed on the order (Zakon o visokom obrazovanju na području Unsko-sanskog kantona čl. 9 st. 2)

Formalized in MH-3215, in the shape of the certified BIH-0840 (Kanton Sarajevo, the same words) and BIH-0330 (RS).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 23: '(1) Objekti
licenciranih visokoškolskih ustanova su nepovredivi. (2) Bez odobrenja rektora univerziteta, direktora visoke škole ili lica
koje su oni ovlastili, policija i drugi organi za gonjenje i sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj
školi. (3) Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela mogu se preduzeti neophodne
mjere, …' (the paragraphs are not numbered in the source and are cited by position).

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24), čl. 9:
* st. 2: 'Bez odobrenja rektora univerziteta, dekana organizacione jedinice, direktora visoke škole ili lica koje su oni posebno
  ovlastili, policija i drugi organi za gonjenje i sprečavanje krivičnih djela ne smiju ući u objekte i prostore visokoškolskih
  ustanova, osim u slučaju kada imaju validan sudski nalog.'
* st. 4: 'Policija i drugi organi gonjenja ne mogu pretraživati objekte i prostore visokoškolskih ustanova bez prisustva rektora
  univerziteta, dekana organizacione jedinice, direktora visoke škole ili lica koje oni ovlaste osim …'.

Modelling choices.
* Situation: the police or another prosecuting body would enter an institution in the canton. Conduct: they enter (`Bool`);
  'pristup' and 'ući u objekte i prostore' are the same conduct.
* Framework st. 3 is an `Exception` for every entry with its aims ('neophodne mjere' dropped, which only narrows the framework norm).
  Theological institutions are outside the framework law (čl. 65 st. 1): a second `Exception`.
* The cantonal clause 'osim u slučaju kada imaju validan sudski nalog' is read as allowing the entry on the order: it names the case, and
  st. 4 goes on to regulate the search inside, asking for the officers' presence and not their approval. The other reading, a ban
  that only stops short of the case, is the control `no_collision_prohibition_only`.
* A court order opens the building under criminal procedure law too (FBiH Zakon o krivičnom postupku čl. 65, 67, 74: after showing the order
  the officer may use force when refused access). The framework's list of cases that open access has no court order. A reading
  on which it does not reach court-ordered measures is the control `no_collision_if_order_outside_framework`.
* The dean's approval is not part of this finding.
* Framework čl. 63 st. 1 orders the cantonal laws to be harmonised with it; the cantonal čl. 1 st. 2 ('u skladu sa relevantnim odredbama i
  principima Okvirnog zakona') states conformity and is no clause by which its norms yield (as in the certified BIH-0280). Two legal orders:
  `unsettled_of_order_ne`. Whether the State could bind the cantons in higher education is not decided here.
-/

namespace BihLaw.Findings.Bih3984

/-- The police or another prosecuting body would enter a higher education institution in the canton. -/
structure Entry where
  /-- The rector, the college director or a person they authorised approved the entry. -/
  approval : Bool
  /-- The body has a valid court order. -/
  courtOrder : Bool
  /-- The entry aims to prevent a crime or to stop one being committed. -/
  preventOrStopCrime : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- Framework čl. 23 st. 3: 's ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela'. -/
def crimePrevention : Exception Entry :=
  { source := frameworkSource "čl. 23 st. 3", holds := fun e => e.preventOrStopCrime = true }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalInstitution : Exception Entry :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun e => e.theological = true }

/-- Framework čl. 23 st. 2, read as silent on court-ordered measures (the reading not taken). -/
def courtOrdered : Exception Entry :=
  { source := frameworkSource "čl. 23 st. 2", holds := fun e => e.courtOrder = true }

/-- Framework čl. 23 st. 2 (quoted above).

Conditions encoded: a prosecuting body, a university or college, no approval of the rector, the director or a person they
authorised. Exceptions: st. 3, čl. 65 st. 1. Compliant: no entry. -/
def frameworkAccess : Norm Entry Bool :=
  { source := frameworkSource "čl. 23 st. 2"
    scope := fun e => e.approval = false
    exceptions := [crimePrevention, theologicalInstitution]
    deontic := .duty fun _ c => c = false }

/-- USK čl. 9 st. 2, last clause: 'osim u slučaju kada imaju validan sudski nalog'.

Conditions encoded: a prosecuting body with a valid court order, whether or not anyone approved. Allowed: entry. -/
def uskCourtOrder : Norm Entry Bool :=
  ({ source := uskSource "čl. 9 st. 2"
     applies := fun e => e.courtOrder = true
     allows := fun _ c => c = true } : Permission Entry Bool).toNorm

/-- USK čl. 9 st. 2 read as a prohibition and nothing more.

Conditions encoded: no approval, no court order. Compliant: no entry. -/
def uskProhibition : Norm Entry Bool :=
  ({ source := uskSource "čl. 9 st. 2"
     applies := fun e => e.approval = false ∧ e.courtOrder = false
     compliant := fun _ c => c = false } : Duty Entry Bool).toNorm

/-- Witness: a court orders a search of the offices of a faculty in Bihać for evidence of bribes taken for examinations already held;
the rector refuses approval. No crime is being prevented or stopped. -/
def witness : Entry :=
  { approval := false, courtOrder := true, preventOrStopCrime := false, theological := false }

theorem framework_applies {e : Entry} (ha : e.approval = false) (hc : e.preventOrStopCrime = false)
    (ht : e.theological = false) : frameworkAccess.applies e :=
  ⟨ha, by simp [frameworkAccess, crimePrevention, theologicalInstitution, hc, ht]⟩

/-- In the witness the cantonal law allows the entry on the court order without any approval, and the framework law denies access
without the rector's approval; its st. 3 does not apply, as the offence is complete. Two legal orders and no clause by which one norm
yields: genuine. -/
theorem conflict : GenuineConflict frameworkAccess uskCourtOrder :=
  ⟨witness, ⟨framework_applies rfl rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the cantonal paragraph only prohibits, nothing collides in any situation. -/
theorem no_collision_prohibition_only (e : Entry) : ¬ Collide frameworkAccess uskProhibition e :=
  fun ⟨_, _, h⟩ => h false ⟨rfl, rfl⟩

/-- Control: if the framework law does not reach court-ordered measures, nothing collides in any situation. -/
theorem no_collision_if_order_outside_framework (e : Entry) :
    ¬ Collide { frameworkAccess with exceptions := [courtOrdered, crimePrevention, theologicalInstitution] } uskCourtOrder e :=
  fun ⟨⟨_, hall⟩, ⟨h, _⟩, _⟩ => hall courtOrdered (by simp) h

/-- Control: with the rector's approval the framework does not bar the entry. -/
theorem no_collision_with_approval : ¬ Collide frameworkAccess uskCourtOrder { witness with approval := true } :=
  fun ⟨⟨h, _⟩, _⟩ => Bool.noConfusion h

/-- Control: a court-ordered entry to stop a crime falls under framework st. 3. -/
theorem no_collision_stopping_crime :
    ¬ Collide frameworkAccess uskCourtOrder { witness with preventOrStopCrime := true } :=
  fun ⟨⟨_, hall⟩, _⟩ => hall crimePrevention (by simp [frameworkAccess]) rfl

end BihLaw.Findings.Bih3984
