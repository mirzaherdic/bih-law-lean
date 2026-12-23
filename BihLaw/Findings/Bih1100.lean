import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1100: School-starting age: compulsory education begins in the calendar year in which the child turns six by 1 April, one year earlier only on the parents' initiative or with their consent (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2, 4) vs Hercegovačko-neretvanski kanton enrols in the first grade the children who are five and a half by 1 March of the current year, and the parents must enrol the child (Zakon o osnovnom odgoju i obrazovanju čl. 51 st. 1, čl. 52)

Formalized in MH-925. **The cantonal text is unofficial**: the consolidation to 7/16 of the Zavod za školstvo Mostar with 7/22 from the Assembly's
minutes (corpus `meta.json`). No gazette page was found.

**Rejected**: čl. 51 st. 3 limits st. 1, and then the two laws do not collide (`no_conflict_limited`).

Okvirni zakon čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života …'. st. 4: 'Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s
drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog
obrazovanja, ukoliko je to u najboljem interesu djeteta.'

HNK čl. 51 st. 1: 'U prvi razred osnovne škole upisuju se djeca koja do 1. ožujka tekuće godine imaju navršenih pet i pol
(5,5) života.' st. 3: 'Za dijete koje do 1. travnja tekuće godine ne navršava šest (6) godina života, roditelj ili skrbnik
može podnijeti zahtjev nadležnom općinskom tijelu uprave da dijete uvrsti u popis djece dorasle za upis u osnovnu školu
kako bi povjerenstvo moglo utvrditi je li dijete psiho-fizički sposobno za školu.' st. 4: deferral on the parents'
request. čl. 52: 'Roditelji, odnosno skrbnici, dužni su u propisanom roku upisati dijete u osnovnu školu'. čl. 5 st. 2:
'Osnovno obrazovanje i odgoj obvezno je za svu djecu od navršenih šest (6) do navršenih osamnaest (18) godina života.'

Modelling choices.
* Situation: a child living in the canton and the calendar year `year` whose enrolment is in question. Conduct: whether
  the child begins compulsory education in `year` (`Bool`).
* Framework čl. 16 st. 2 is read as a cut-off (as in the certified BIH-0258, BIH-0289 and BIH-0551).
* **The reading of HNK čl. 51 st. 3 decides** (`Reading`).
  - `limited` (taken): a child not six by 1 April enters the list of children ready for school only on the parents'
    request, so the duty of st. 1 with čl. 52 does not reach it without one. For this speak the words of st. 3, whose
    class is exactly every child not six by 1 April, the witness included; its purpose ('da dijete uvrsti u popis', for
    the examination that st. 2 asks for every enrolment), which would be empty for a child already due; its date, the
    framework's own; and čl. 5 st. 2, which makes education compulsory from six. St. 1 then sets the lowest age.
  - `wholeGroup`: st. 1 enrols everyone five and a half by 1 March without a request, and st. 3 serves only younger
    children. Then the laws collide (`conflict_wholeGroup`).
* A listing on the parents' request by the municipal body is taken as the framework's permitted earlier start; whether
  that body may decide it in the framework's sense is another question, not claimed by the finding.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide.
-/

namespace BihLaw.Findings.Bih1100

/-- A child in Hercegovačko-neretvanski kanton and the calendar year of the enrolment in question. -/
structure Child where
  /-- The calendar year whose enrolment is in question. -/
  year : Nat
  birthYear : Nat
  /-- Month (1–12) and day of birth. -/
  birthMonth : Nat
  birthDay : Nat
  /-- On the parents' request the municipal body put the child on the list of children ready for enrolment (HNK čl. 51
  st. 3), read as the earlier start the framework allows (čl. 16 st. 4). -/
  listedOnRequest : Bool
  /-- The municipal body deferred the start on the parents' request (HNK čl. 51 st. 4). -/
  deferred : Bool
  deriving Repr

/-- The birthday falls on or before the given day of the calendar year. -/
def Child.birthdayBy (c : Child) (m d : Nat) : Prop :=
  c.birthMonth < m ∨ (c.birthMonth = m ∧ c.birthDay ≤ d)

instance (c : Child) (m d : Nat) : Decidable (c.birthdayBy m d) := by unfold Child.birthdayBy; infer_instance

/-- 'do 1. travnja tekuće godine … navršava šest (6) godina života'. -/
def Child.sixByApril (c : Child) : Prop :=
  c.birthYear + 6 < c.year ∨ (c.birthYear + 6 = c.year ∧ c.birthdayBy 4 1)

/-- Five and a half by 1 March of `year`: born on or before 1 September six calendar years earlier. -/
def Child.fiveAndHalfByMarch (c : Child) : Prop :=
  c.birthYear + 6 < c.year ∨ (c.birthYear + 6 = c.year ∧ c.birthdayBy 9 1)

/-- Framework čl. 16 st. 2: the first calendar year by whose 1 April the child has turned six. -/
def Child.frameworkYear (c : Child) : Nat :=
  if c.birthdayBy 4 1 then c.birthYear + 6 else c.birthYear + 7

/-- The two readings of HNK čl. 51 st. 3 beside st. 1. -/
inductive Reading where
  /-- A child not six by 1 April is enrolled only on the parents' request. -/
  | limited
  /-- St. 1 enrols everyone five and a half by 1 March; st. 3 serves younger children only. -/
  | wholeGroup
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def hnkSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22",
    article := article }

/-- Framework čl. 16 st. 4: the authorities, 'na inicijativu ili uz saglasnost roditelja …, mogu dozvoliti jednu godinu
ranijeg … početka obaveznog obrazovanja'. -/
def earlierStart : Exception Child :=
  { source := frameworkSource "čl. 16 st. 4"
    holds := fun c => c.year + 1 = c.frameworkYear ∧ c.listedOnRequest = true }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
šest godina života'.

Conditions encoded: `year` is before the year in which the child's compulsory education begins. Exception: st. 4.
Compliant: the child does not begin in `year`. -/
def frameworkStart : Norm Child Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun c => c.year < c.frameworkYear
    exceptions := [earlierStart]
    deontic := .duty fun _ begins => begins = false }

/-- HNK čl. 51 st. 4: 'mjerodavni općinski organ može odgoditi početak obveznog osnovnog školovanja'. -/
def deferral : Exception Child :=
  { source := hnkSource "čl. 51 st. 4"
    holds := fun c => c.deferred = true }

/-- HNK čl. 51 st. 3, on the `limited` reading: a child not six by 1 April, not listed on the parents' request. -/
def requestNeeded (r : Reading) : Exception Child :=
  { source := hnkSource "čl. 51 st. 3"
    holds := fun c => r = .limited ∧ ¬ c.sixByApril ∧ c.listedOnRequest = false }

/-- HNK čl. 51 st. 1 with čl. 52: 'U prvi razred osnovne škole upisuju se djeca koja do 1. ožujka tekuće godine imaju
navršenih pet i pol (5,5) života.'; 'Roditelji, odnosno skrbnici, dužni su … upisati dijete u osnovnu školu'.

Conditions encoded: five and a half by 1 March of `year`. Exceptions: deferral (st. 4); st. 3 as the reading has it.
Compliant: the child is enrolled and begins in `year`. -/
def hnkEnrolment (r : Reading) : Norm Child Bool :=
  { source := hnkSource "čl. 51 st. 1"
    scope := fun c => c.fiveAndHalfByMarch
    exceptions := [deferral, requestNeeded r]
    deontic := .duty fun _ begins => begins = true }

/-- On the `limited` reading the norms collide in no situation: a child whom HNK enrols is six by 1 April, and then the
framework starts it by that year too, or was listed on the parents' request, which is the framework's earlier start. -/
theorem no_collision_limited (c : Child) : ¬ Collide frameworkStart (hnkEnrolment .limited) c := by
  intro ⟨⟨hf, hfe⟩, ⟨hs, hse⟩, _⟩
  have h1 : ¬ (c.year + 1 = c.frameworkYear ∧ c.listedOnRequest = true) :=
    hfe earlierStart (List.mem_singleton.mpr rfl)
  have h2 : ¬ (Reading.limited = .limited ∧ ¬ c.sixByApril ∧ c.listedOnRequest = false) :=
    hse (requestNeeded .limited) (by simp [hnkEnrolment])
  have hf' : c.year < c.frameworkYear := hf
  have hs' : c.fiveAndHalfByMarch := hs
  have hn : ¬ c.sixByApril := by
    intro h
    unfold Child.frameworkYear at hf'
    unfold Child.sixByApril at h
    split at hf'
    · omega
    · rename_i hb
      rcases h with h | ⟨_, h⟩
      · omega
      · exact hb h
  cases hl : c.listedOnRequest with
  | false => exact h2 ⟨rfl, hn, hl⟩
  | true =>
    refine h1 ⟨?_, hl⟩
    unfold Child.fiveAndHalfByMarch at hs'
    unfold Child.frameworkYear at hf' ⊢
    split at hf' <;> split <;> first | contradiction | omega

/-- The rejection: with st. 3 read as limiting st. 1 there is no conflict. -/
theorem no_conflict_limited : ¬ GenuineConflict frameworkStart (hnkEnrolment .limited) :=
  fun ⟨c, h, _⟩ => no_collision_limited c h

/-- A child born on 1 May 2020; the enrolment of 2026 is in question and the parents ask for nothing. -/
def witness : Child :=
  { year := 2026, birthYear := 2020, birthMonth := 5, birthDay := 1, listedOnRequest := false, deferred := false }

/-- The candidate's claim, on the reading not taken: were st. 1 to enrol the whole group without a request, HNK would
start the witness in 2026 and the framework in 2027. -/
theorem conflict_wholeGroup : GenuineConflict frameworkStart (hnkEnrolment .wholeGroup) := by
  refine ⟨witness, ⟨⟨show witness.year < witness.frameworkYear by decide, ?_⟩, ⟨?_, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [frameworkStart, List.mem_singleton] at he
    subst he
    exact fun h => Bool.noConfusion h.2
  · exact Or.inr ⟨rfl, Or.inl (by decide)⟩
  · intro e he
    simp only [hnkEnrolment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with he | he <;> subst he
    · exact fun h => Bool.noConfusion h
    · exact fun h => by cases h.1
  · intro b ⟨h1, h2⟩
    simp only at h1 h2
    rw [h1] at h2
    exact Bool.noConfusion h2

end BihLaw.Findings.Bih1100
