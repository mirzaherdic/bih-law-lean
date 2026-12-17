import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0333: police entry into a higher education institution in Brčko District: without the rector's or director's approval the police have no access, save to prevent or stop a crime (Okvirni zakon o visokom obrazovanju čl. 23 st. 2, 3) vs the police may also take necessary measures inside to prevent harm from natural disasters or other accidents (Brčko Zakon o visokom obrazovanju čl. 8 st. 3)

Formalized in MH-527.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 23 (paragraphs not
numbered, cited by position): '(2) Bez odobrenja rektora univerziteta, direktora visoke škole ili lica koje su oni
ovlastili, policija i drugi organi za gonjenje i sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj
školi. (3) Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela mogu se preduzeti
neophodne mjere, s tim da se o preduzetim radnjama odmah obavijesti uprava univerziteta, odnosno visoke škole.' Text:
59/07 with 59/09 applied by hand (59/09 changed only čl. 6 and čl. 61).

Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 21/24
(prečišćeni tekst), 4/26; 4/26 did not change čl. 8), čl. 8 st. 2: 'Bez odobrenja rektora univerziteta, direktora
visoke škole, rukovodioca organizacione jedinice, lica koja su oni ovlastili ili drugih ovlaštenih lica, pripadnici
policije i drugih organa za gonjenje i sprečavanje krivičnih djela nemaju pravo ulaska u objekte visokoškolske
ustanove.' st. 3: 'Izuzetno, da bi se spriječilo krivično djelo, zaustavilo izvršenje krivičnog djela ili spriječilo
nastupanje štetnih posljedica od prirodnih nepogoda ili drugih nesreća, organi iz stava 2 ovog člana i druge nadležne
institucije mogu preduzeti neophodne mjere unutar objekta visokoškolske ustanove, s tim da se o preduzetim radnjama
odmah obavijesti rukovodstvo visokoškolske ustanove.' čl. 158: 'Na pitanja koja nisu propisana ovim zakonom primjenjuje
se Okvirni zakon …'.

Statut Brčko distrikta Bosne i Hercegovine čl. 1 st. 4: 'Ustav Bosne i Hercegovine, kao i važeći zakoni i odluke
institucija Bosne i Hercegovine, direktno su primjenljivi na cijeloj teritoriji Distrikta. Zakoni i odluke svih vlasti
Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija Bosne i Hercegovine.' (Framework čl. 63 st. 1
names only RS and cantonal laws.)

Modelling choices.
* Situation: Brčko police officers who would enter a building of a higher education institution in the District:
  whether the rector, the director or a person they authorised approved (`approval`), whether the entry aims to
  prevent or stop a crime (`preventOrStopCrime`), and whether it aims to prevent harm from a natural disaster or another
  accident (`disaster`).
* Conduct: the police enter and take measures inside (`Bool`). Brčko st. 3 is 'Izuzetno' to st. 2, so the measures it
  allows 'unutar objekta' include entering without approval.
* Framework st. 3 is an `Exception` for every entry with its aim ('neophodne mjere' dropped: wider than the text, which
  only narrows the framework norm).
* 'neophodne mjere' in Brčko st. 3 is an open term, decided by the police and reviewed by the courts; the conflict holds
  if the entry is determined to be necessary (`Determined [necessaryMeasures] witness`).
* Reading: framework st. 2 bars 'policija' access without approval whatever the purpose; its only exception is crime
  prevention. A purposive reading that the inviolability protects only against prosecution, so that rescue in a
  disaster is outside st. 2, removes the collision; the words do not carry that limit.
* Not formalized: the first lead of the candidate (a dean or 'drugih ovlaštenih lica' approving, Brčko st. 2), since
  Brčko st. 2 is itself worded as a prohibition and allows entry with a dean's approval only *a contrario*.
* Binding force: Statut čl. 1 st. 4. *Lex superior* would name the framework norm to apply but would not settle the
  collision; whether the State could legislate on higher education at all is a constitutional question this module
  does not decide. No clause of either act yields to the other (čl. 158 applies the framework only to what the Brčko
  law does not regulate, and čl. 8 st. 3 regulates this): `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0333

/-- Brčko police officers who would enter a building of a higher education institution in the District. -/
structure Entry where
  /-- The rector, the college director or a person they authorised approved the entry. -/
  approval : Bool
  /-- The entry aims to prevent a crime or to stop one being committed. -/
  preventOrStopCrime : Bool
  /-- The entry aims to prevent harmful consequences of a natural disaster or another accident. -/
  disaster : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26",
    article := article }

/-- Brčko čl. 8 st. 3: 'neophodne mjere'. -/
def necessaryMeasures : OpenTerm Entry :=
  { term := "neophodne mjere"
    source := brckoSource "čl. 8 st. 3"
    decidedBy := "the police taking the measures, reviewed by the courts"
    why := "the law does not say which measures are necessary" }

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

/-- Brčko čl. 8 st. 3: 'Izuzetno, da bi se … spriječilo nastupanje štetnih posljedica od prirodnih nepogoda ili drugih
nesreća, organi iz stava 2 ovog člana i druge nadležne institucije mogu preduzeti neophodne mjere unutar objekta
visokoškolske ustanove …'.

Conditions encoded: the police (organs of st. 2), the aim of preventing harm from a natural disaster or another
accident, the measure necessary (open term). Allowed: entering and taking the measure inside, without approval. -/
def brckoDisaster : Norm Entry Bool :=
  ({ source := brckoSource "čl. 8 st. 3"
     applies := fun e => e.disaster = true ∧ necessaryMeasures.Holds e
     allows := fun _ c => c = true } : Permission Entry Bool).toNorm

/-- Witness: the river floods the town at night; Brčko police officers enter a faculty building of the District's
university to carry out the people inside and move equipment out of the flooded ground floor; the rector cannot be
reached and nobody he authorised is there. No crime is being prevented or stopped. -/
def witness : Entry := { approval := false, preventOrStopCrime := false, disaster := true }

theorem framework_applies : frameworkAccess.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkAccess, List.mem_singleton] at he
  subst he
  simp [crimePrevention, witness]

/-- If the entry is determined to be necessary, both norms govern: the Brčko law allows the police to enter and act
inside without approval to prevent harm from the flood; the framework denies them access without the rector's approval
and excuses only crime prevention. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : Determined [necessaryMeasures] witness) :
    GenuineConflict frameworkAccess brckoDisaster :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with the rector's approval the framework does not bar the entry. -/
theorem no_collision_with_approval :
    ¬ Collide frameworkAccess brckoDisaster { witness with approval := true } := by
  intro ⟨⟨h, _⟩, _⟩
  cases h

end BihLaw.Findings.Bih0333
