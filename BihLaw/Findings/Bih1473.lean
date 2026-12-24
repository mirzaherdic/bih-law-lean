import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1473 (rejected): the public notice for trainees (Kanton 10 Uredba o postupku prijema čl. 16) vs admission without a notice (čl. 5 tač. b–d)

Formalized in MH-1046. The decree: Narodne novine Hercegbosanske županije 4/23, as published.

**Why the finding is rejected.** The text brings the exceptions of čl. 5 along with čl. 16.

* Čl. 16 sets no notice duty of its own. It says what 'postupak prijema u radni odnos propisan ovom uredbom' includes 'i u
  slučajevima prijema vježbenika': the same procedure, for trainees too. That procedure is the notice of čl. 4 with the exceptions
  of čl. 5, which cover 'prijem u radni odnos' of anybody.
* Čl. 19 st. 1 tač. a fines an employer who 'izvrši prijem u radni odnos bez provedene procedure javnog oglašavanja, osim u
  slučajevima predviđenim odredbom članka 5. ove uredbe'. The decree itself thus treats čl. 5 as the exception to the whole notice
  duty, without setting trainees apart.
* That čl. 16 then only makes clear what čl. 4 st. 1 already covers does not count against this. The cantonal Zakon o radu (10/22)
  has a separate rule for a trainee's contract (čl. 32), a reason to say that the notice applies to it as well.

So wherever čl. 5 allows an admission without a notice, čl. 16 asks for none (`not_genuine`). The reading not taken, čl. 16 as a rule
of its own without exceptions, would be a genuine conflict (`genuine_if_no_exceptions`): čl. 5 is an exception 'od odredbe članka
4.' by its words, and neither norm is the narrower.

Modelling choices. Situation: an admission by an employer of the decree, under no special regime (čl. 1). Conduct: whether the
notice was carried out. Čl. 5 tač. a (dismissal with an offer of a changed contract) concerns no new trainee and is left out.
-/

namespace BihLaw.Findings.Bih1473

/-- An admission by an employer of the decree (čl. 1 st. 1). -/
structure Admission where
  /-- 'vježbenik' (cantonal Zakon o radu čl. 32 st. 2). -/
  trainee : Bool
  fixedTerm : Bool
  months : Nat
  /-- 'jednokratno u tijeku jedne kalendarske godine za konkretno radno mjesto' (tač. b). -/
  firstThisYearForPost : Bool
  /-- Under a programme of a public employment service (tač. c). -/
  employmentProgramme : Bool
  /-- During a declared disaster, epidemic or state of emergency (tač. d). -/
  declaredEmergency : Bool
  /-- 'ukupno za konkretno radno mjesto' (tač. d). -/
  totalMonthsForPost : Nat
  deriving Repr

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw,
    act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 4/23", article }

/-- Čl. 5 tač. b: "prijema u radni odnos na određeno vrijeme najdulje do šest (6) mjeseci, jednokratno u tijeku jedne kalendarske
godine za konkretno radno mjesto"; tač. c: "prijema u radni odnos na određeno vrijeme po programima zapošljavanja javnih službi za
upošljavanje, …"; tač. d: "prijem u radni odnos na određeno vrijeme najdalje do dvanaest (12) mjeseci ukupno za konkretno radno
mjesto, za vrijeme proglašenog stanja prirodne ili druge nesreće ili epidemije …". -/
def Article5 (s : Admission) : Prop :=
  s.fixedTerm = true ∧
    ((s.months ≤ 6 ∧ s.firstThisYearForPost = true) ∨ s.employmentProgramme = true ∨
      (s.totalMonthsForPost ≤ 12 ∧ s.declaredEmergency = true))

/-- Čl. 5: "Iznimno od odredbe članka 4. ove Uredbe, … prijem u radni odnos vrši se bez provedene procedure obveznog javnog
oglašavanja u slučaju: …". -/
def withoutNotice : Norm Admission Bool :=
  { source := decreeSource "čl. 5 tač. b–d"
    enacted := 20230420
    scope := Article5
    deontic := .permission fun _ notice => notice = false }

/-- Čl. 5 as an exception to the notice duty, confirmed by čl. 19 st. 1 tač. a: "izvrši prijem u radni odnos bez provedene procedure
javnog oglašavanja, osim u slučajevima predviđenim odredbom članka 5. ove uredbe". -/
def article5Exception : Exception Admission :=
  { source := decreeSource "čl. 5, čl. 19 st. 1 tač. a", holds := Article5 }

/-- Čl. 16 read as a rule of its own, without exceptions (the reading not taken): "Postupak prijema u radni odnos propisan ovom
uredbom, podrazumijeva i provođenje procedure obveznog javnog oglašavanja i u slučajevima prijema vježbenika." -/
def traineeNoticeAlways : Norm Admission Bool :=
  { source := decreeSource "čl. 16"
    enacted := 20230420
    scope := fun s => s.trainee = true
    deontic := .duty fun _ notice => notice = true }

/-- Čl. 16 as the act means it: the procedure the decree prescribes, with its exceptions. -/
def traineeNotice : Norm Admission Bool :=
  { traineeNoticeAlways with exceptions := [article5Exception] }

/-- The rejection of BIH-1473: where čl. 5 governs, it removes the case from čl. 16. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt withoutNotice traineeNotice s := by
  intro s h
  exact not_genuine_of_defeated (Or.inr ⟨article5Exception, List.Mem.head _, h.1.1.1⟩) h

/-- A trainee with secondary education admitted for six months, the first to that post this year. -/
def shortTraineeship : Admission :=
  { trainee := true, fixedTerm := true, months := 6, firstThisYearForPost := true, employmentProgramme := false,
    declaredEmergency := false, totalMonthsForPost := 6 }

/-- A traineeship of a year outside the cases of čl. 5. -/
def yearTraineeship : Admission := { shortTraineeship with months := 12, totalMonthsForPost := 12 }

theorem year_outside_article5 : ¬ Article5 yearTraineeship := by
  simp [Article5, yearTraineeship, shortTraineeship]

/-- Čl. 16 keeps its effect outside čl. 5: a year's traineeship needs the notice. -/
theorem notice_for_year : traineeNotice.applies yearTraineeship := by
  refine ⟨rfl, ?_⟩
  intro e he hs
  simp [traineeNotice] at he
  subst he
  exact year_outside_article5 hs

/-- On the reading not taken the conflict is genuine: one act, conditions that cross, no clause on priority. -/
theorem genuine_if_no_exceptions : GenuineConflict withoutNotice traineeNoticeAlways :=
  ⟨shortTraineeship,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨by decide, rfl⟩⟩, Norm.applies_of_no_exceptions rfl rfl,
      false, rfl, fun h => Bool.false_ne_true h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { shortTraineeship with trainee := false }) ⟨rfl, Or.inl ⟨by decide, rfl⟩⟩
        (fun h => Bool.false_ne_true h))
      (not_moreSpecific_of (t := yearTraineeship) rfl year_outside_article5)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1473
