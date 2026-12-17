import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0291: School start and fitness: compulsory education begins in the year the child turns six by 1 April, deferral only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs Brčko enrols only children whom a commission finds fit for the first grade (Brčko Zakon o obrazovanju u osnovnim i srednjim školama čl. 48 st. 4, 2)

Formalized in MH-536.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 16 st. 1:
'Osnovno obrazovanje obavezno je za svu djecu.' st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj
dijete do 1. aprila navršava šest godina života …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz
saglasnost roditelja i uz konsultacije s drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg
ili odgođenog početka obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta.' čl. 1 st. 16: the competent
education authorities of Brčko District and the schools 'obavezni su primjenjivati i poštivati principe i norme
utvrđene ovim zakonom'; čl. 59 st. 3: harmonisation of District laws.

Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta
BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka); 27/26 changed only čl. 55, 56 and 148b), čl. 48 st. 2: 'Upis se
vrši u toku aprila i maja mjeseca na osnovu nalaza komisije za ocjenu sposobnosti djeteta za upis u osnovnu školu.'
st. 4: 'U prvi razred osnovne škole upisuju se djeca koja do 1. aprila tekuće godine navršavaju šest godina života i
koja su po ocjeni komisije iz stava 2 ovog člana sposobna za pohađanje prvog razreda.' st. 5: 'Nakon stručnog nalaza, a
uz saglasnost roditelja, Odjeljenje može da dozvoli jednu godinu ranijeg ili jednu godinu kasnijeg upisa u prvi razred,
ukoliko je to u najboljem interesu djeteta.' čl. 49 st. 1: enrolment in departments for pupils with special needs on
the finding of another commission and a decision on categorisation.

Modelling choices.
* Situation: a child living in Brčko District and the calendar year `year` of the enrolment in question: date of birth,
  whether the parents proposed or consented to a deferral, whether the Department (or another competent education
  authority) allowed it, and whether the child has a finding of the čl. 49 commission and a categorisation decision for
  a special department (`specialNeedsPlacement`).
* Conduct: whether the child is enrolled in the first grade and begins compulsory education in `year` (`Bool`).
* The framework norm: as in BIH-0290 (cut-off reading of čl. 16 st. 2), a duty that a child who has turned six by
  1 April of `year`, and was not six by 1 April of the year before, begins in `year`; st. 4 is its `Exception`
  (written as an authority's permission with the parents' initiative or consent, which only narrows the norm).
* The Brčko norm, a reading: st. 4 enrols the children who are six by 1 April **and** whom the commission finds fit,
  and st. 2 makes enrolment rest 'na osnovu nalaza komisije'; read together (a contrario) they allow not enrolling a
  child the commission finds unfit. Its fitness is an `OpenTerm` ('sposobna za pohađanje prvog razreda', the
  commission's assessment, no criteria in the act); the theorem takes it as assessed negatively (`¬ fit.Holds`). The
  Brčko permission asks for no consent of the parents (st. 5, which does, governs only a deferral of a child who meets
  st. 4). A child placed in a special department under čl. 49 begins school in that year, so the norm is written for a
  child with no such placement (the case of BIH-0291's doubt (1) left out of both norms alike by the witness).
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3; the Statut of Brčko District čl. 1 st. 4 has District laws
  comply with state laws, which makes the framework prevail by rank (*lex superior*) but does not settle the collision.
  No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0291

/-- A child in Brčko District and the calendar year of the enrolment in question. -/
structure Child where
  year : Nat
  birthYear : Nat
  birthMonth : Nat
  birthDay : Nat
  /-- The parents proposed a deferral or consented to it. -/
  parentsInitiativeOrConsent : Bool
  /-- The Department or another competent education authority allowed a deferral. -/
  authorityAllowed : Bool
  /-- The child is placed in a department for pupils with special needs (čl. 49 st. 1). -/
  specialNeedsPlacement : Bool
  deriving Repr

/-- The child has turned six by the given month and day of the calendar year `y`. -/
def Child.sixByIn (c : Child) (y month day : Nat) : Prop :=
  c.birthYear + 6 < y ∨
    (c.birthYear + 6 = y ∧ (c.birthMonth < month ∨ (c.birthMonth = month ∧ c.birthDay ≤ day)))

instance (c : Child) (y m d : Nat) : Decidable (c.sixByIn y m d) := by unfold Child.sixByIn; infer_instance

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
    article := article }

/-- Framework čl. 16 st. 4, written as an authority's permission on the parents' initiative or with their consent. -/
def deferralPermitted : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.authorityAllowed = true ∧ c.parentsInitiativeOrConsent = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života', on the cut-off reading.

Conditions encoded: the child has turned six by 1 April of `year` and had not by 1 April of `year - 1`. Exception:
st. 4. Compliant: the child begins in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.sixByIn c.year 4 1 ∧ ¬ c.sixByIn (c.year - 1) 4 1
    exceptions := [deferralPermitted]
    deontic := .duty fun _ enrol => enrol = true }

/-- Brčko čl. 48 st. 4: 'koja su po ocjeni komisije iz stava 2 ovog člana sposobna za pohađanje prvog razreda'. -/
def fit : OpenTerm Child :=
  { term := "koja su po ocjeni komisije iz stava 2 ovog člana sposobna za pohađanje prvog razreda"
    source := brckoSource "čl. 48 st. 4"
    decidedBy := "the commission for assessing a child's fitness for enrolment, appointed by the head of the Department (čl. 48 st. 2, 3)"
    why := "an assessment of the child's fitness; the act gives no criteria" }

/-- Brčko čl. 48 st. 4 with st. 2, read a contrario: 'U prvi razred osnovne škole upisuju se djeca koja do 1. aprila
tekuće godine navršavaju šest godina života i koja su po ocjeni komisije iz stava 2 ovog člana sposobna za pohađanje
prvog razreda.'; 'Upis se vrši … na osnovu nalaza komisije …'.

Conditions encoded: a child the commission does not find fit, with no special-needs placement (čl. 49). Allowed: not
enrolling the child in `year`. -/
def brckoNotFit : Norm Child Bool :=
  ({ source := brckoSource "čl. 48 st. 4 (a contrario)"
     applies := fun c => ¬ fit.Holds c ∧ c.specialNeedsPlacement = false
     allows := fun _ enrol => enrol = false } : Permission Child Bool).toNorm

/-- Witness: a child born on 20 February 2019 lives in Brčko. In April 2025 the commission finds the child not fit
for the first grade; the child has no finding of the čl. 49 commission and no placement in a special department. The
parents want the child enrolled in 2025 and do not consent to a deferral; the Department has allowed none. -/
def witness : Child :=
  { year := 2025, birthYear := 2019, birthMonth := 2, birthDay := 20,
    parentsInitiativeOrConsent := false, authorityAllowed := false, specialNeedsPlacement := false }

theorem framework_applies : frameworkStart.applies witness := by
  refine ⟨⟨by decide, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkStart, List.mem_singleton] at he
  subst he
  simp [deferralPermitted, witness]

/-- In the witness both norms govern, once the commission has found the child not fit. The child turned six on
20 February 2025, so under the framework compulsory education begins in 2025 and a deferral needs an authority's
permission on the parents' initiative or with their consent, which there is not. The Brčko law, read a contrario,
does not enrol the child in 2025. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : ¬ fit.Holds witness) : GenuineConflict frameworkStart brckoNotFit :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨h, rfl⟩, ⟨false, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a child placed in a special department under čl. 49 is outside the Brčko norm as written. -/
theorem no_collision_special_department :
    ¬ Collide frameworkStart brckoNotFit { witness with specialNeedsPlacement := true } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

/-- Control: a deferral the Department allowed with the parents' consent takes the case out of the framework norm. -/
theorem no_collision_with_consent :
    ¬ Collide frameworkStart brckoNotFit
      { witness with parentsInitiativeOrConsent := true, authorityAllowed := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall deferralPermitted (List.mem_singleton.mpr rfl) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0291
