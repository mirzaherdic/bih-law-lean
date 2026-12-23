import BihLaw.Defeasible

/-!
# BIH-0843: an assistant's time for election extended 'iz drugih opravdanih razloga' (Kanton Sarajevo Zakon o visokom obrazovanju čl. 133 st. 1) vs four years 'bez mogućnosti reizbora', the contract only for the period of election (Okvirni zakon o visokom obrazovanju čl. 33 st. 1, 4)

Formalized in MH-818, on the binding force of the framework law taken by the certified BIH-0276, BIH-0279 and BIH-0280.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09).
* Čl. 33 st. 1: 'asistent na period od četiri godine bez mogućnosti reizbora'.
* St. 4: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na koji
  je izabran.' Its second sentence gives a new contract to those elected to the same or a higher title.
* Čl. 63 st. 1: cantonal higher education laws 'uskladit će se s odredbama ovog zakona'. Čl. 65: not theological faculties.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25).
* Čl. 117 st. 1 tač. a: 'asistent na period od četiri godine bez mogućnosti ponovnog izbora u isto zvanje'.
* Čl. 133 st. 1 ('Statusna pitanja akademskog osoblja', in the chapter on employment status): 'Rokovi za izbor u isto ili više
  zvanje akademskog osoblja produžit će se na lični zahtjev za vrijeme provedeno na porodiljskom odsustvu, bolovanju dužem od
  šest mjeseci, javnoj funkciji ili iz drugih opravdanih razloga, što se preciznije utvrđuje statutom visokoškolske ustanove.'
* Čl. 121 st. 2: the procedure for the same or a higher title starts at the latest four months 'prije isteka izbornog perioda'.
  Čl. 127 st. 1: a member of staff not elected 'nakon isteka izbornog perioda' loses the academic employment contract.

**What 'rokovi za izbor' are here.** The only time by which this law asks an assistant to be elected to a higher title is the
end of the election period (čl. 121 st. 2, čl. 127 st. 1). To extend it is to let the assistant stay in the title, and in
employment, past the four years. The certified BIH-0280 mentions a similar Unsko-sanski clause (čl. 91 st. 4), placed among
the conditions for election, only to say it does not reach that finding's witness.

**Absence and other reasons are kept apart.** For maternity leave, sick leave and public office the extension equals the
time the person did not serve. The framework is silent on interruptions, and time not served can fairly be left out of the
four years; the project recorded no finding on the pauses of other cantons (documentation/leads/mh-176-zdk-higher.md, C5).
`no_collision_absence` proves that then nothing collides. The theorem rests on the last ground, 'drugi opravdani
razlozi', where the assistant worked all the time. It is an open term: the law gives no criterion.

Modelling choices.
* Situation: an assistant (or another member of staff) of a university in the canton: the months of absence on the three
  named grounds, whether the extension was requested, and the months granted for another reason.
* Conduct: calendar months in the title since the election.
* The framework's four years are counted without the months of absence, the reading more favourable to the canton.
-/

namespace BihLaw.Findings.Bih0843

/-- A member of the academic staff whose election period runs. -/
structure Staff where
  /-- Employed at a university, not a college (framework čl. 33 st. 1). -/
  atUniversity : Bool
  /-- In the title of assistant. -/
  assistant : Bool
  /-- Has been elected to a higher title (framework čl. 33 st. 4, second sentence). -/
  electedHigher : Bool
  /-- Asked for the extension ('na lični zahtjev'). -/
  requested : Bool
  /-- Months spent on maternity leave, sick leave of over six months or in public office. -/
  monthsAbsent : Nat
  /-- Months by which the institution extends the time for another reason. -/
  monthsOther : Nat
  /-- At a theological faculty (framework čl. 65). -/
  theological : Bool
  deriving Repr

/-- The assistant's election period in months: four years, in both laws. -/
def period : Nat := 48

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- 'drugi opravdani razlozi' (KS čl. 133 st. 1). -/
def otherReasons : OpenTerm Staff :=
  { term := "iz drugih opravdanih razloga"
    source := ksSource "čl. 133 st. 1"
    decidedBy := "the higher education institution, under its statute"
    why := "the law gives no criterion for the reasons and leaves them to the statute" }

/-- Framework čl. 65. -/
def theologicalInstitution : Exception Staff :=
  { source := frameworkSource "čl. 65", holds := fun s => s.theological = true }

/-- Framework čl. 33 st. 1, first indent, with st. 4: 'asistent na period od četiri godine bez mogućnosti reizbora'; the
contract 'na period na koji je izabran'. Conditions encoded: an assistant at a university not elected to a higher title.
Exception: čl. 65. Compliant: in the title at most four years, months of absence left out. -/
def fourYears : Norm Staff Nat :=
  { source := frameworkSource "čl. 33 st. 1, st. 4"
    scope := fun s => s.atUniversity = true ∧ s.assistant = true ∧ s.electedHigher = false
    exceptions := [theologicalInstitution]
    deontic := .duty fun s months => months ≤ period + s.monthsAbsent }

/-- KS čl. 133 st. 1, its last ground. Conditions encoded: an assistant at a university not yet elected higher, who asked for
the extension, for a reason the institution holds justified. Allows: staying in the title for the four years, the months of
absence and the months granted. -/
def extension : Norm Staff Nat :=
  { source := ksSource "čl. 133 st. 1"
    scope := fun s => s.atUniversity = true ∧ s.assistant = true ∧ s.electedHigher = false ∧ s.requested = true ∧
      otherReasons.Holds s
    deontic := .permission fun s months => months ≤ period + s.monthsAbsent + s.monthsOther }

/-- KS čl. 133 st. 1, the three named grounds: the same without the open one. -/
def absenceExtension : Norm Staff Nat :=
  { source := ksSource "čl. 133 st. 1"
    scope := fun s => s.atUniversity = true ∧ s.assistant = true ∧ s.electedHigher = false ∧ s.requested = true ∧
      0 < s.monthsAbsent
    deontic := .permission fun s months => months ≤ period + s.monthsAbsent }

/-- Witness: an assistant at a faculty in Sarajevo who worked throughout the four years, asks for a year more, and is granted
it for a reason the institution holds justified (a hypothetical case). -/
def witness : Staff :=
  { atUniversity := true, assistant := true, electedHigher := false, requested := true, monthsAbsent := 0,
    monthsOther := 12, theological := false }

theorem framework_applies : fourYears.applies witness :=
  ⟨⟨rfl, rfl, rfl⟩, by simp [fourYears, theologicalInstitution, witness]⟩

/-- If the institution determines the reason to be justified, the assistant may stay in the title for 60 months under KS
čl. 133 st. 1. She was never absent, and the framework allows 48. Different legal orders, no yielding clause: genuine. -/
theorem conflict (h : Determined [otherReasons] witness) : GenuineConflict fourYears extension :=
  ⟨witness, ⟨framework_applies,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h otherReasons (List.mem_singleton.2 rfl)⟩,
      60, by decide, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Maternity leave, long sick leave and public office: the extension equals the absence, and with the absence left out of
the four years nothing collides. -/
theorem no_collision_absence (s : Staff) : ¬ Collide fourYears absenceExtension s :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp

/-- Control: no months granted for another reason, no collision. -/
theorem no_collision_none_granted (s : Staff) (h : s.monthsOther = 0) : ¬ Collide fourYears extension s := by
  intro ⟨_, _, m, hp, hn⟩
  apply hn
  show m ≤ period + s.monthsAbsent
  have hp' : m ≤ period + s.monthsAbsent + s.monthsOther := hp
  omega

end BihLaw.Findings.Bih0843
