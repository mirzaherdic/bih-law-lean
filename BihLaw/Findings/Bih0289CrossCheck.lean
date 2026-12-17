import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0289, cross-check (MH-546)

Second formalization, written without reading `BihLaw.Findings.Bih0289` or the finding's explanation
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
* čl. 1 st. 16: the "Organi vlasti nadležni za organiziranje obrazovnog sistema u … Republici Srpskoj"
  ("nadležne obrazovne vlasti") and the schools "obavezni su primjenjivati i poštivati principe i norme
  utvrđene ovim zakonom".
* čl. 59 st. 3: "Svi zakoni u entitetima … uskladit će se s odredbama ovog zakona …".

**RS law.** Zakon o osnovnom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 81/22, 59/26):

* čl. 68 st. 6: "U prvi razred upisuju se djeca koja zaključno sa 31. avgustom tekuće godine navršavaju
  šest godina." Enrolment takes place "u aprilu i maju tekuće godine" (st. 1), for the school year that
  begins that year.
* čl. 67 st. 2: "Roditelji su dužni da u propisanom roku upišu dijete u školu …"; čl. 196 fines a parent
  "ako ne upiše dijete u osnovnu školu".
* čl. 68 st. 8: the enrolment commission may defer enrolment (or enrol a younger child) "ukoliko komisija
  za upis djece u prvi razred procijeni da je to u najboljem interesu djeteta": an exception to st. 6.
  st. 10: "Raniji upis, kao i odgoda upisa mogu biti najduže za jednu školsku godinu."
* st. 7 (children turning six by the end of the year, on the parents' request) and st. 9 (older children
  not enrolled earlier) are other cohorts; st. 2 and st. 3 change the enrolment dates or school, not the
  year.

**The conduct.** The calendar year in which the child begins compulsory primary education (first grade).

**Open words.** Neither "u najboljem interesu djeteta" is used as an `OpenTerm`. In the state exception it
is one more condition of the authority's allowance; leaving it (and the consultations) out makes the
exception hold more often, so it can only weaken the conflict, and the witness falls outside the exception
anyway (no parental initiative or consent). In the RS exception the condition is the commission's
assessment, an act of a named body; the witness is a case where the commission made none.
-/

namespace BihLaw.Findings.Bih0289CrossCheck

open BihLaw

/-- A child due to begin primary education, `year` being the calendar year in which it turns six. -/
structure Situation where
  /-- the child's education is organised by competent education authorities and schools in BiH, which
  must apply the Okvirni zakon (čl. 1 st. 16; čl. 16 st. 1 "za svu djecu") -/
  inBiH : Bool
  /-- the child belongs to the enrolment area of an RS primary school (čl. 3 t. 12, čl. 67 st. 3) -/
  rsEnrolmentArea : Bool
  /-- the calendar year in which the child turns six -/
  year : Nat
  /-- month and day of the sixth birthday -/
  month : Nat
  day : Nat
  /-- the competent education authorities allowed an earlier or deferred start (Okvirni zakon čl. 16 st. 4) -/
  authorityAllowed : Bool
  /-- the parents took the initiative or consented (čl. 16 st. 4) -/
  parentsInitiativeOrConsent : Bool
  /-- the RS enrolment commission assessed an earlier or deferred enrolment to be in the child's best
  interest (RS čl. 68 st. 8) -/
  commissionAssessed : Bool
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

def zovo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o osnovnom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 81/22, 59/26", article }

/-- Okvirni zakon čl. 16 st. 4: the competent authorities' allowance, on the parents' initiative or with
their consent, of a start one year earlier or later. -/
def authorityAllowance : Exception Situation :=
  { source := ozoso "čl. 16 st. 4",
    holds := fun s => s.authorityAllowed = true ∧ s.parentsInitiativeOrConsent = true }

/-- Okvirni zakon čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1.
aprila navršava šest godina života". Condition: a child in BiH (st. 1, čl. 1 st. 16). Exception: st. 4. -/
def stateStartYear : Norm Situation Conduct :=
  { source := ozoso "čl. 16 st. 2",
    scope := fun s => s.inBiH = true,
    exceptions := [authorityAllowance],
    deontic := .duty fun s c => c.startYear = stateStart s }

/-- RS čl. 68 st. 8: the commission's earlier or deferred enrolment. -/
def commissionChange : Exception Situation :=
  { source := zovo "čl. 68 st. 8", holds := fun s => s.commissionAssessed = true }

/-- RS čl. 68 st. 6 with čl. 67 st. 2 and čl. 196: "U prvi razred upisuju se djeca koja zaključno sa 31.
avgustom tekuće godine navršavaju šest godina"; the parents must enrol, on pain of a fine. Conditions: a
child of an RS school's enrolment area, turning six on or before 31 August of the year. Exception: st. 8. -/
def rsEnrolment : Norm Situation Conduct :=
  { source := zovo "čl. 68 st. 6",
    scope := fun s => s.rsEnrolmentArea = true ∧ s.sixBy 8 31,
    exceptions := [commissionChange],
    deontic := .duty fun s c => c.startYear = s.year }

/-- The witness: a child of a Banja Luka school's enrolment area who turns six on 15 May 2027; no
authority allowed an earlier start, the parents neither asked for nor agreed to one, and the enrolment
commission made no assessment. -/
def witness : Situation :=
  { inBiH := true, rsEnrolmentArea := true, year := 2027, month := 5, day := 15,
    authorityAllowed := false, parentsInitiativeOrConsent := false, commissionAssessed := false }

theorem state_applies : stateStartYear.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [stateStartYear, List.mem_singleton] at he
  subst he
  simp [authorityAllowance, witness]

theorem rs_applies : rsEnrolment.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [rsEnrolment, List.mem_singleton] at he
  subst he
  simp [commissionChange, witness]

/-- The Okvirni zakon puts this child's start in 2028, the RS law in 2027. -/
theorem clash : Deontic.Clash stateStartYear.deontic rsEnrolment.deontic witness := by
  intro c ⟨h1, h2⟩
  have h1' : c.startYear = 2028 := by simpa [stateStart, witness, Situation.sixBy] using h1
  have h2' : c.startYear = 2027 := h2
  omega

/-- A child who turns six on 15 May 2027: under the Okvirni zakon its compulsory education begins in 2028
(it is not six by 1 April 2027), and an earlier start needs the parents' initiative or consent; under the
RS law it must be enrolled in 2027 (six by 31 August). Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateStartYear rsEnrolment :=
  ⟨witness, ⟨state_applies, rs_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0289CrossCheck
