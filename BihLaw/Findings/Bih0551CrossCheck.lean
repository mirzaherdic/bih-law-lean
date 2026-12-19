import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0551, cross-check (MH-606)

Second formalization, written without reading `BihLaw.Findings.Bih0551` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
18/03):

* čl. 16 st. 1: "Osnovno obrazovanje obavezno je za svu djecu."
* čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
  šest godina života …". Read as: a child who turns six on or before 1 April of year Y begins in Y; a child
  who turns six after 1 April of Y begins in Y + 1 (the first calendar year by whose 1 April it is six).
* čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s
  drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka
  obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta." An exception to st. 2.
* čl. 1 st. 16: the "Organi vlasti nadležni za organiziranje obrazovnog sistema u … kantonima" ("nadležne
  obrazovne vlasti") and the schools "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim
  zakonom".

**Cantonal law.** Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst,
18/21, 11/22, 14/22, 7/23, 7/24):

* čl. 1 st. 1: the law governs "djelatnost osnovnog školstva … kao dio jedinstvenog sustava školstva
  Županije Posavske".
* čl. 40 st. 1: "U prvi razred osnovne škole upisuju se djeca koja će do polaska u prvi razred imati punih
  šest (6) godina."
* čl. 38 st. 1: "Školska godina počinje 01. rujna …". So the first grade starts on 1 September, and a child
  six by then is enrolled that year. čl. 40 st. 5 confirms the line: a child that "do 31. kolovoza tekuće
  godine ne navršava šest (6) godina" is enrolled only on the parents' request; read: a child six on or
  before 31 August of year Y is enrolled in Y.
* čl. 41 st. 1: "Roditelji, odnosno staratelji, dužni su u propisanom roku upisati dijete u osnovnu školu
  …"; st. 7 (the head teacher reports the parents) and st. 8 (a fine "do 500,00 KM" for a parent who "bez
  opravdanog razloga ne obavlja obveze iz stavka 1.") enforce it.
* čl. 40 st. 3, 4: the commission may propose, and the municipal/city education service decides,
  "odlaganje upisa za godinu dana": an exception to st. 1.
* st. 5 (children turning six after 31 August but within the calendar year, on the parents' request) is
  another cohort and does not touch the witness.

**The conduct.** The calendar year in which the child begins compulsory primary education (first grade).

**Open words.** "u najboljem interesu djeteta" (state st. 4, canton čl. 40 st. 3) is a condition of the
exceptions only. Leaving it out of an exception makes the exception hold more often, so it can only
weaken the conflict; the witness is outside both exceptions anyway (no parental initiative or consent, no
deferral decision). The "opravdani razlog" of čl. 41 st. 8 conditions the fine, not the duty of st. 1.
-/

namespace BihLaw.Findings.Bih0551CrossCheck

open BihLaw

/-- A child due to begin primary education, `year` being the calendar year in which it turns six. -/
structure Situation where
  /-- the child's education is organised by competent education authorities and schools in BiH, which
  must apply the Okvirni zakon (čl. 1 st. 16; čl. 16 st. 1 "za svu djecu") -/
  inBiH : Bool
  /-- the child is to be enrolled in a primary school of Županija Posavska (čl. 1 st. 1, čl. 40 st. 1) -/
  posavina : Bool
  /-- the calendar year in which the child turns six -/
  year : Nat
  /-- month and day of the sixth birthday -/
  month : Nat
  day : Nat
  /-- the competent education authorities allowed an earlier or deferred start (Okvirni zakon čl. 16 st. 4) -/
  authorityAllowed : Bool
  /-- the parents took the initiative or consented (čl. 16 st. 4) -/
  parentsInitiativeOrConsent : Bool
  /-- the municipal/city education service decided to defer enrolment by a year on the commission's
  proposal (ŽP čl. 40 st. 3, 4) -/
  deferralDecided : Bool
  deriving Repr, DecidableEq

/-- The year in which the child begins compulsory primary education. -/
structure Conduct where
  startYear : Nat
  deriving Repr, DecidableEq

/-- The sixth birthday falls on or before day `d` of month `m`. -/
def Situation.sixBy (s : Situation) (m d : Nat) : Prop := s.month < m ∨ (s.month = m ∧ s.day ≤ d)

instance (s : Situation) (m d : Nat) : Decidable (s.sixBy m d) :=
  inferInstanceAs (Decidable (s.month < m ∨ (s.month = m ∧ s.day ≤ d)))

/-- The start year of Okvirni zakon čl. 16 st. 2. -/
def stateStart (s : Situation) : Nat := if s.sixBy 4 1 then s.year else s.year + 1

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def zos (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
    article }

/-- Okvirni zakon čl. 16 st. 4: the competent authorities' allowance, on the parents' initiative or with
their consent, of a start one year earlier or later. -/
def authorityAllowance : Exception Situation :=
  { source := ozoso "čl. 16 st. 4",
    holds := fun s => s.authorityAllowed = true ∧ s.parentsInitiativeOrConsent = true }

/-- Okvirni zakon čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1.
aprila navršava šest godina života". Condition: a child in BiH (st. 1, čl. 1 st. 16). Exception: st. 4. -/
def stateStartYear : Norm Situation Conduct :=
  { source := ozoso "čl. 16 st. 2",
    enacted := 20030701,
    scope := fun s => s.inBiH = true,
    exceptions := [authorityAllowance],
    deontic := .duty fun s c => c.startYear = stateStart s }

/-- ŽP čl. 40 st. 3, 4: deferral of enrolment by a year. -/
def deferral : Exception Situation :=
  { source := zos "čl. 40 st. 4", holds := fun s => s.deferralDecided = true }

/-- ŽP čl. 40 st. 1 with čl. 41 st. 1 and 8: "U prvi razred osnovne škole upisuju se djeca koja će do
polaska u prvi razred imati punih šest (6) godina"; the parents "dužni su … upisati dijete u osnovnu
školu", on pain of a fine. Conditions: a child of Županija Posavska turning six on or before 31 August of
the year (the first grade starts on 1 September, čl. 38 st. 1). Exception: čl. 40 st. 3, 4. -/
def cantonEnrolment : Norm Situation Conduct :=
  { source := zos "čl. 40 st. 1",
    scope := fun s => s.posavina = true ∧ s.sixBy 8 31,
    exceptions := [deferral],
    deontic := .duty fun s c => c.startYear = s.year }

/-- The witness: a child of Orašje who turns six on 15 May 2027; no authority allowed an earlier start,
the parents neither asked for nor agreed to one, and no deferral was decided. -/
def witness : Situation :=
  { inBiH := true, posavina := true, year := 2027, month := 5, day := 15,
    authorityAllowed := false, parentsInitiativeOrConsent := false, deferralDecided := false }

theorem state_applies : stateStartYear.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [stateStartYear, List.mem_singleton] at he
  subst he
  simp [authorityAllowance, witness]

theorem canton_applies : cantonEnrolment.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [cantonEnrolment, List.mem_singleton] at he
  subst he
  simp [deferral, witness]

/-- The Okvirni zakon puts this child's start in 2028, the cantonal law in 2027. -/
theorem clash : Deontic.Clash stateStartYear.deontic cantonEnrolment.deontic witness := by
  intro c ⟨h1, h2⟩
  have h1' : c.startYear = 2028 := by simpa [stateStart, witness, Situation.sixBy] using h1
  have h2' : c.startYear = 2027 := h2
  omega

/-- A child of Županija Posavska who turns six on 15 May 2027: under the Okvirni zakon its compulsory
education begins in 2028 (it is not six by 1 April 2027), and an earlier start needs the competent
authority's allowance on the parents' initiative or with their consent; under the cantonal law it is six
before the first grade starts on 1 September 2027, so it is enrolled in 2027 and the parents must enrol
it. Different legal orders, neither yielding to the other: genuine. -/
theorem conflict : GenuineConflict stateStartYear cantonEnrolment :=
  ⟨witness, ⟨state_applies, canton_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0551CrossCheck
