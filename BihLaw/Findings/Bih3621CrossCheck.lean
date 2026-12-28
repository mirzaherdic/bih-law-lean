import BihLaw.Defects

/-!
# BIH-3621, cross-check (MH-2719)

Krivični zakon Brčko distrikta BiH (19/20 consolidated, 3/24, 14/24): the single prison sentence for joined
offences (čl. 54 st. 2 tač. b) within the limits and the form of a prison sentence (čl. 43). Written from the
articles only, before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih3621CrossCheck

/-- A length of imprisonment in full months and further full days. -/
structure Term where
  months : Nat
  days : Nat

/-- Lengths are compared with 30 days to a month. No result below depends on that figure: a sentence of over six
months has no days, and the witnesses are determined in full months. -/
def Term.length (t : Term) : Nat := 30 * t.months + t.days

def total (ts : List Term) : Nat := (ts.map Term.length).foldr (· + ·) 0

/-- One person before the court for joined offences, once the sentence for each has been determined (čl. 54 st. 1). -/
structure Case where
  /-- The prison sentences determined, one for each offence. -/
  determined : List Term
  /-- 'za koja mu se istovremeno sudi' (or čl. 56 st. 1, which applies čl. 54). -/
  triedTogether : Bool
  /-- Every sentence determined is 'kazna zatvora', none long-term imprisonment or a fine. -/
  allPrison : Bool
  /-- 'za sva krivična djela u sticaju propisane kazne zatvora do tri godine' (st. 2 tač. d). -/
  allPrescribedUpToThreeYears : Bool
  /-- The offender was 21 at the time of the offence (čl. 43b tač. 3). -/
  offenderIs21 : Bool
  /-- The offences form one continued offence (čl. 55 st. 2). -/
  continued : Bool

inductive Kind where
  | prison
  | longTerm

/-- The single sentence the court imposes. -/
structure Single where
  kind : Kind
  term : Term

/-- Čl. 43 st. 1: 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.' St. 2: 'Kazna zatvora izriče se
na pune godine i mjesece, a do šest mjeseci i na pune dane.' -/
def PrisonForm (t : Term) : Prop :=
  30 ≤ t.length ∧ t.length ≤ 30 * 240 ∧ (t.days = 0 ∨ t.length ≤ 30 * 6)

/-- Tač. b: 'jedinstvena kazna zatvora mora biti veća od svake pojedine utvrđene kazne, ali ne smije dostići zbir
utvrđenih kazni niti preći dvadeset godina'; tač. d: with only offences of up to three years, at most eight. -/
def ByItemB (s : Case) (t : Term) : Prop :=
  (∀ d ∈ s.determined, d.length < t.length) ∧ t.length < total s.determined ∧ t.length ≤ 30 * 240 ∧
    (s.allPrescribedUpToThreeYears = true → t.length ≤ 30 * 96) ∧ PrisonForm t

/-- Tač. c, the only other way out for prison sentences: 'ako je za dva ili više krivičnih djela počinjenih u sticaju
utvrdio kazne zatvora u trajanju dužem od deset godina, sud može izreći jedinstvenu kaznu dugotrajnog zatvora koja ne
smije dostići zbir pojedinačnih kazni zatvora'. Long-term imprisonment lasts 21 to 45 full years (čl. 43b tač. 1, 4)
and is not imposed on an offender under 21 (tač. 3). -/
def ByItemC (s : Case) (t : Term) : Prop :=
  2 ≤ (s.determined.filter (fun d => 30 * 120 < d.length)).length ∧ s.offenderIs21 = true ∧
    t.length < total s.determined ∧ t.days = 0 ∧ t.months % 12 = 0 ∧ 252 ≤ t.months ∧ t.months ≤ 540

def Complies (s : Case) (c : Single) : Prop :=
  match c.kind with
  | .prison => ByItemB s c.term
  | .longTerm => ByItemC s c.term

/-- Čl. 55 st. 1: 'Odredbe ovoga zakona o sticaju krivičnih djela neće se primijeniti kada učinilac učini produženo
krivično djelo.' -/
def continuedOffence : Exception Case where
  source := { jurisdiction := .brcko, rank := .law,
              act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
              gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24",
              article := "čl. 55 st. 1" }
  holds s := s.continued = true

/-- Čl. 54 st. 1: 'Ako je izvršilac … izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi
kazne za svako od tih krivičnih djela, pa će za sva krivična djela izreći jedinstvenu kaznu …'; st. 2 tač. b: 'ako je za
krivična djela u sticaju sud utvrdio kazne zatvora'. Each sentence determined is itself one čl. 43 allows. -/
def singleSentence : Norm Case Single where
  source := { jurisdiction := .brcko, rank := .law,
              act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
              gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24",
              article := "čl. 54 st. 2 tač. b" }
  scope s := 2 ≤ s.determined.length ∧ s.triedTogether = true ∧ s.allPrison = true ∧
    ∀ d ∈ s.determined, PrisonForm d
  exceptions := [continuedOffence]
  deontic := .duty Complies

/-- 20 years for one offence and two years for the other. -/
def twentyAndTwo : Case :=
  { determined := [⟨240, 0⟩, ⟨24, 0⟩], triedTogether := true, allPrison := true,
    allPrescribedUpToThreeYears := false, offenderIs21 := true, continued := false }

/-- One year for one offence and one month for the other. -/
def yearAndMonth : Case :=
  { determined := [⟨12, 0⟩, ⟨1, 0⟩], triedTogether := true, allPrison := true,
    allPrescribedUpToThreeYears := true, offenderIs21 := true, continued := false }

theorem governs_twentyAndTwo : singleSentence.applies twentyAndTwo := by
  simp [Norm.applies, singleSentence, twentyAndTwo, continuedOffence, PrisonForm, Term.length]

theorem governs_yearAndMonth : singleSentence.applies yearAndMonth := by
  simp [Norm.applies, singleSentence, yearAndMonth, continuedOffence, PrisonForm, Term.length]

/-- A person of full age is tried for two offences; the court determines 20 years for the first and two years for the
second. The single sentence must be longer than 20 years and may not be; long-term imprisonment is closed, since only
one sentence is over ten years. -/
theorem impossible_twentyAndTwo : ImpossibleDutyAt singleSentence twentyAndTwo := by
  refine ⟨governs_twentyAndTwo, ?_⟩
  intro ⟨k, ⟨m, d⟩⟩ h
  cases k with
  | prison =>
    simp [Complies, ByItemB, twentyAndTwo, Term.length] at h
    omega
  | longTerm =>
    simp [Complies, ByItemC, twentyAndTwo, Term.length] at h

/-- One year and one month: a sentence between 12 and 13 months would need days, which čl. 43 st. 2 allows only up to
six months. -/
theorem impossible_yearAndMonth : ImpossibleDutyAt singleSentence yearAndMonth := by
  refine ⟨governs_yearAndMonth, ?_⟩
  intro ⟨k, ⟨m, d⟩⟩ h
  cases k with
  | prison =>
    simp [Complies, ByItemB, PrisonForm, total, yearAndMonth, Term.length] at h
    omega
  | longTerm =>
    simp [Complies, ByItemC, yearAndMonth, Term.length] at h

/-- The duty of čl. 54 st. 2 tač. b is impossible where 20 years and two years are determined (and also for one year
and one month, `impossible_yearAndMonth`). -/
theorem defect : ImpossibleDuty singleSentence := ⟨twentyAndTwo, impossible_twentyAndTwo⟩

/-- Control: with two sentences of over ten years (20 and 11), item c opens long-term imprisonment, and 25 years comply. -/
theorem meetable_with_item_c :
    ∃ c, Complies { twentyAndTwo with determined := [⟨240, 0⟩, ⟨132, 0⟩] } c :=
  ⟨⟨.longTerm, ⟨300, 0⟩⟩, by simp [Complies, ByItemC, twentyAndTwo, total, Term.length]⟩

/-- Control: an ordinary case (three years and two years) is met by four years. -/
theorem meetable_ordinary :
    ∃ c, Complies { twentyAndTwo with determined := [⟨36, 0⟩, ⟨24, 0⟩] } c :=
  ⟨⟨.prison, ⟨48, 0⟩⟩, by simp [Complies, ByItemB, PrisonForm, twentyAndTwo, total, Term.length]⟩

/-- Control: if the words 'mora biti veća od svake pojedine utvrđene kazne' gave way at the ceiling (the sentence may
then equal the highest one determined), 20 years would do. The article does not say so. -/
theorem met_if_ceiling_prevails :
    ∃ t : Term, (∀ d ∈ twentyAndTwo.determined, d.length ≤ t.length) ∧
      t.length < total twentyAndTwo.determined ∧ PrisonForm t :=
  ⟨⟨240, 0⟩, by simp [twentyAndTwo, total, PrisonForm, Term.length]⟩

end BihLaw.Findings.Bih3621CrossCheck
