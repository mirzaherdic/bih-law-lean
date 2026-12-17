import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0291, cross-check (MH-546)

Second formalization, written without reading `BihLaw.Findings.Bih0291` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
18/03):

* čl. 16 st. 1: "Osnovno obrazovanje obavezno je za svu djecu."
* čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
  šest godina života …".
* čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s
  drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka
  obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta." An exception to st. 2.
* čl. 1 st. 16: the "Organi vlasti nadležni za organiziranje obrazovnog sistema u Brčko Distriktu BiH" and
  the schools "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom".

**Brčko law.** Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine
(Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)):

* čl. 8 st. 1: "Osnovno obrazovanje je obavezno."
* čl. 48 st. 2: "Upis se vrši u toku aprila i maja mjeseca na osnovu nalaza komisije za ocjenu sposobnosti
  djeteta za upis u osnovnu školu."
* čl. 48 st. 4: "U prvi razred osnovne škole upisuju se djeca koja do 1. aprila tekuće godine navršavaju
  šest godina života i koja su po ocjeni komisije iz stava 2 ovog člana sposobna za pohađanje prvog
  razreda." Read: a child of the year's cohort whom the commission finds not fit is not enrolled that year;
  the law allows (indeed requires) the school not to enrol it. No word on the parents.
* čl. 48 st. 5: "Nakon stručnog nalaza, a uz saglasnost roditelja, Odjeljenje može da dozvoli jednu godinu
  ranijeg ili jednu godinu kasnijeg upisa u prvi razred, ukoliko je to u najboljem interesu djeteta." The
  route that matches the Okvirni zakon; the witness does not take it.
* čl. 49 st. 1: enrolment in classes for pupils with special needs rests on another commission's findings
  and a categorisation decision. A child enrolled there in the year begins compulsory education in it, so
  the Brčko permission is read for a child not enrolled under čl. 49.

**The conduct.** The calendar year in which the child begins compulsory primary education.

**Open words.** "u najboljem interesu djeteta" (Okvirni zakon čl. 16 st. 4) is left out of the state
exception with the consultations: that makes the exception hold more often, so it can only weaken the
conflict; the witness is outside it anyway (no parental initiative or consent). The commission's finding of
unfitness is the act of a named body (čl. 48 st. 2–4), the case the witness describes.
-/

namespace BihLaw.Findings.Bih0291CrossCheck

open BihLaw

/-- A child due to begin primary education, `year` being the calendar year in which it turns six. -/
structure Situation where
  /-- the child's education is organised by competent education authorities and schools in BiH (čl. 1
  st. 16, čl. 16 st. 1) -/
  inBiH : Bool
  /-- the child belongs to the enrolment area of a Brčko District primary school (čl. 48 st. 1) -/
  brckoEnrolmentArea : Bool
  year : Nat
  month : Nat
  day : Nat
  /-- the commission of čl. 48 st. 2 found the child fit for the first grade -/
  commissionFoundFit : Bool
  /-- the child is enrolled in a class for pupils with special needs (čl. 49) -/
  specialNeedsEnrolment : Bool
  /-- the competent education authorities (in Brčko the Odjeljenje, čl. 48 st. 5) allowed an earlier or
  later start -/
  authorityAllowed : Bool
  /-- the parents took the initiative for, or consented to, the change -/
  parentsInitiativeOrConsent : Bool
  deriving Repr, DecidableEq

structure Conduct where
  startYear : Nat
  deriving Repr, DecidableEq

/-- The sixth birthday falls on or before 1 April. -/
def Situation.sixByApril (s : Situation) : Prop := s.month < 4 ∨ (s.month = 4 ∧ s.day ≤ 1)

instance (s : Situation) : Decidable s.sixByApril :=
  inferInstanceAs (Decidable (s.month < 4 ∨ (s.month = 4 ∧ s.day ≤ 1)))

/-- The start year of Okvirni zakon čl. 16 st. 2. -/
def stateStart (s : Situation) : Nat := if s.sixByApril then s.year else s.year + 1

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def zoos (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
    article }

/-- Okvirni zakon čl. 16 st. 4: the competent authorities' allowance on the parents' initiative or with
their consent. -/
def authorityAllowance : Exception Situation :=
  { source := ozoso "čl. 16 st. 4",
    holds := fun s => s.authorityAllowed = true ∧ s.parentsInitiativeOrConsent = true }

/-- Okvirni zakon čl. 16 st. 2: compulsory education begins in the calendar year in which the child turns
six by 1 April. Condition: a child in BiH. Exception: st. 4. -/
def stateStartYear : Norm Situation Conduct :=
  { source := ozoso "čl. 16 st. 2",
    scope := fun s => s.inBiH = true,
    exceptions := [authorityAllowance],
    deontic := .duty fun s c => c.startYear = stateStart s }

/-- Brčko čl. 48 st. 4 with st. 2: only children found fit by the commission are enrolled. For a child of
the year's cohort (six by 1 April) whom the commission finds not fit, and who is not enrolled in a
special-needs class (čl. 49), the law allows the start to fall after that year. -/
def brckoUnfit : Norm Situation Conduct :=
  { source := zoos "čl. 48 st. 4",
    scope := fun s => s.brckoEnrolmentArea = true ∧ s.sixByApril ∧ s.commissionFoundFit = false ∧
      s.specialNeedsEnrolment = false,
    deontic := .permission fun s c => s.year < c.startYear }

/-- The witness: a child of a Brčko school's enrolment area who turns six on 20 January 2027; the
commission of čl. 48 st. 2 finds it not fit for the first grade; it has no special-needs categorisation;
the parents do not agree to a later start and the Odjeljenje allowed none. -/
def witness : Situation :=
  { inBiH := true, brckoEnrolmentArea := true, year := 2027, month := 1, day := 20,
    commissionFoundFit := false, specialNeedsEnrolment := false, authorityAllowed := false,
    parentsInitiativeOrConsent := false }

theorem state_applies : stateStartYear.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [stateStartYear, List.mem_singleton] at he
  subst he
  simp [authorityAllowance, witness]

/-- Not enrolled in 2027, the child begins in 2028: allowed by the Brčko law, against the Okvirni zakon's
2027. -/
theorem clash : Deontic.Clash brckoUnfit.deontic stateStartYear.deontic witness := by
  refine ⟨⟨2028⟩, by decide, ?_⟩
  intro h
  simp [stateStart, witness, Situation.sixByApril] at h

/-- A child who turns six on 20 January 2027 and whom the Brčko commission finds not fit: the Brčko law
lets the school leave it unenrolled in 2027, without the parents; the Okvirni zakon starts its compulsory
education in 2027 and allows a deferral only on the parents' initiative or with their consent. Different
legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict brckoUnfit stateStartYear :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl⟩, state_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0291CrossCheck
