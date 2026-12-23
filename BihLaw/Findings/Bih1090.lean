import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1090: child of compulsory school age who comes to Srednjobosanski kanton from a school abroad: no enrolment without a final decision on recognition (Zakon o priznavanju inostranih obrazovnih isprava čl. 29 st. 1) vs all pupils of compulsory age are enrolled in the school of their area, and compulsory education runs without interruption (state Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1, čl. 16 st. 1–2)

The cantonal recognition law is read as published (Službene novine Srednjobosanskog kantona 8/26, in force 4 August 2026),
the framework law as adopted (Službeni glasnik BiH 18/03, in force 1 July 2003). Formalized in MH-923.

The provisions.
* Recognition law čl. 29 st. 1 (title 'Upis učenika i studenata s obrazovnom ispravom koja podliježe obavezi
  priznavanja'): 'Obrazovne ustanove s područja Srednjobosanskog kantona ne mogu upisivati učenike u osnovnu i srednju školu
  … bez konačnog rješenja o priznavanju …'. A school that does is fined 1.000 to 2.000 KM (čl. 37 st. 1 tač. a).
* Čl. 28: the procedure ends within 60 days of the request. Čl. 26 st. 1: 'Ukoliko se postupak priznavanja … ne okonča u
  roku od 60 dana, ili do početka školske godine, Ministarstvo će izdati potvrdu …'; st. 2: 'Potvrda … služi samo kao osnova
  za nastavak obrazovanja do okočanja postupka.' Čl. 23 st. 6: 'Djeci se ne smije otežavati pristup obaveznom osnovnom
  obrazovanju.'
* Framework čl. 12 st. 1: 'Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u kojem su
  nastanjeni.' St. 2: attendance there is compulsory, 'osim ako učenik ne pohađa privatnu školu ili je izuzet'. Čl. 16 st. 1:
  'Osnovno obrazovanje obavezno je za svu djecu.' St. 2: it 'traje bez prekida tokom perioda koji ne može biti kraći od osam
  godina'. Čl. 1 st. 16: 'škole … obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'.

What the framework asks of the school. Čl. 16 alone states how long education is compulsory, not who enrols whom. The
school's duty is that of čl. 12 st. 1, which čl. 1 st. 16 makes binding on schools: a pupil of compulsory age living in its
area is enrolled. The sentence has no condition about documents. Čl. 12 st. 1 names no day; 'bez prekida' (čl. 16 st. 2)
supplies it: on a school day inside the compulsory period the child is at school. BIH-1063 reads the words the same way.

Readings (each with the result of the other).
* `Continuity.everyDay` (taken): as above. On `Continuity.design`, 'bez prekida' concerns only how compulsory schooling is
  laid out, so the enrolment may wait for the decision: `no_collision_if_design`.
* `YearStart.next` (taken): 'do početka školske godine' in čl. 26 st. 1 is a date still ahead when the request is filed. On
  `YearStart.any` a request filed after the year has begun is also 'not finished by its beginning', the certificate is due
  at once, and nothing collides on a school day: `no_collision_if_any_start`. That reading would leave the 60 days almost
  without use: every procedure open during the school year would have its certificate without them.
* 'upisivati' in čl. 29 st. 1 is admission to the school, not only the entry in the register ('matična knjiga', st. 2). If a
  child could attend before the decision anyway, the certificate of čl. 26, 'osnova za nastavak obrazovanja', would have no
  use.

Modelling choices.
* Situation: one school day for one child. Conduct: whether the school has the child enrolled on that day. So a procedure
  that ends later than 60 days is a case of both kinds: the exception takes only the days after the sixtieth.
* The certificate of čl. 26 is an `Exception` to čl. 29 st. 1. It is taken to hold from the day it is due, in the school's
  favour; a Ministry that is late with it only adds days.
* Čl. 23 st. 6 is not modelled as an exception: čl. 29 st. 1 names the primary school expressly, and čl. 37 fines the
  enrolment. It supports the finding from inside the cantonal act.
* The framework's exemptions (a private school, an exemption by the ministry) are conditions of čl. 12 st. 2, encoded in
  the scope.
* Priority: two legal orders and no clause by which either act yields (`unsettled_of_order_ne`). Whether the State could bind
  the cantons in education is a constitutional question not decided here, as in BIH-1063.
-/

namespace BihLaw.Findings.Bih1090

/-- A child and a day. -/
structure ChildDay where
  /-- Years of age. -/
  age : Nat
  /-- Compulsory education has begun for the child, here or abroad. -/
  begun : Bool
  /-- Full years since it began. -/
  yearsSinceStart : Nat
  /-- The child lives in the enrolment area of the school ('u kojem su nastanjeni'). -/
  livesInArea : Bool
  /-- The child attends a private school (framework čl. 12 st. 2). -/
  privateSchool : Bool
  /-- The ministry has exempted the child (framework čl. 12 st. 2, 3). -/
  exempted : Bool
  /-- Teaching is held on the day. -/
  schoolDay : Bool
  /-- The child continues education on a foreign school document subject to recognition (čl. 29, title; čl. 4 st. 2). -/
  foreignDocument : Bool
  /-- The Ministry has given the final decision on recognition. -/
  finalDecision : Bool
  /-- A request for recognition has been filed. -/
  requestFiled : Bool
  /-- Days since the request. -/
  daysSinceRequest : Nat
  /-- A school year has begun since the request was filed. -/
  yearBeganSinceRequest : Bool
  deriving Repr

/-- What the school does. -/
structure Conduct where
  /-- The child is enrolled on the day. -/
  enrolled : Bool
  deriving DecidableEq, Repr

/-- The reading of 'traje bez prekida' (framework čl. 16 st. 2). -/
inductive Continuity where
  | everyDay
  | design
  deriving DecidableEq, Repr

/-- The reading of 'do početka školske godine' (recognition law čl. 26 st. 1). -/
inductive YearStart where
  | next
  | any
  deriving DecidableEq, Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def recognitionSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o priznavanju inostranih obrazovnih isprava",
    gazette := "Službene novine Srednjobosanskog kantona 8/26", article }

/-- Čl. 26: "Ukoliko se postupak priznavanja obrazovnih isprava za osnovnu i srednju školu ne okonča u roku od 60 dana, ili do
početka školske godine, Ministarstvo će izdati potvrdu da je podnesen zahtjev"; it serves "kao osnova za nastavak
obrazovanja do okočanja postupka".

Holds: a request is filed, there is no decision, and more than 60 days have passed or the school year has begun: since the
request (`next`), or at all, as on every school day (`any`). -/
def certificate (y : YearStart) : Exception ChildDay :=
  { source := recognitionSource "čl. 26"
    holds := fun s => s.requestFiled = true ∧ s.finalDecision = false ∧
      (60 < s.daysSinceRequest ∨ s.yearBeganSinceRequest = true ∨ (y = .any ∧ s.schoolDay = true)) }

/-- Recognition law čl. 29 st. 1: "Obrazovne ustanove s područja Srednjobosanskog kantona ne mogu upisivati učenike u osnovnu
i srednju školu … bez konačnog rješenja o priznavanju koje izdaje nadležni ogan u skladu s ovim Zakonom."

Conditions encoded: the child has a foreign document subject to recognition; there is no final decision. Exception: the
certificate of čl. 26. Compliant: the child is not enrolled. -/
def noEnrolment (y : YearStart) : Norm ChildDay Conduct :=
  { source := recognitionSource "čl. 29 st. 1"
    enacted := 20260804
    scope := fun s => s.foreignDocument = true ∧ s.finalDecision = false
    exceptions := [certificate y]
    deontic := .duty fun _ c => c.enrolled = false }

/-- Framework čl. 12 st. 1: "Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u kojem su
nastanjeni", with čl. 16 st. 1 and 2 ("obavezno je za svu djecu"; "traje bez prekida tokom perioda koji ne može biti kraći
od osam godina").

Conditions encoded: a child (under eighteen, čl. 16 st. 6); compulsory education has begun and eight years have not passed;
the child lives in the area; no private school, no exemption (čl. 12 st. 2); a school day. Compliant: the child is enrolled;
on the reading `design` also a child whose recognition is pending may wait. -/
def enrolment (k : Continuity) : Norm ChildDay Conduct :=
  { source := frameworkSource "čl. 12 st. 1"
    enacted := 20030701
    scope := fun s => s.age < 18 ∧ s.begun = true ∧ s.yearsSinceStart < 8 ∧ s.livesInArea = true ∧
      s.privateSchool = false ∧ s.exempted = false ∧ s.schoolDay = true
    deontic := .duty fun s c => c.enrolled = true ∨ (k = .design ∧ s.foreignDocument = true ∧ s.finalDecision = false) }

/-- Witness: a child of ten, with four years of compulsory education behind, moves from Germany to Jajce. The parents file for
recognition on Monday 5 October 2026. It is Thursday 15 October, a school day; the Ministry has not decided. -/
def witness : ChildDay :=
  { age := 10, begun := true, yearsSinceStart := 4, livesInArea := true, privateSchool := false, exempted := false,
    schoolDay := true, foreignDocument := true, finalDecision := false, requestFiled := true, daysSinceRequest := 10,
    yearBeganSinceRequest := false }

theorem collide : Collide (noEnrolment .next) (enrolment .everyDay) witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, by decide, rfl, rfl, rfl, rfl⟩, ?_⟩
  · intro e he hh
    have he' : e = certificate .next := by simpa [noEnrolment] using he
    subst he'
    obtain ⟨_, _, h | h | h⟩ := hh
    · exact absurd h (by decide)
    · exact Bool.noConfusion h
    · exact YearStart.noConfusion h.1
  · intro c ⟨h1, h2⟩
    have h1' : c.enrolled = false := h1
    rcases h2 with h | h
    · rw [h1'] at h; exact Bool.noConfusion h
    · exact Continuity.noConfusion h.1

/-- The witness in words: on the tenth day after the request no certificate is due (60 days have not passed and no school year
has begun since), so čl. 29 st. 1 forbids the school to enrol the child, on pain of a fine; the framework law has every pupil
of compulsory age enrolled in the school of the area, without a break. The school cannot do both, and it does not control
when the Ministry decides. Different legal orders, no clause that yields: genuine. -/
theorem conflict : GenuineConflict (noEnrolment .next) (enrolment .everyDay) :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The exception at work: from the sixty-first day the certificate is due and nothing collides, on any reading. -/
theorem no_collision_after_60_days (y : YearStart) (k : Continuity) (s : ChildDay) (hr : s.requestFiled = true)
    (hd : 60 < s.daysSinceRequest) : ¬ Collide (noEnrolment y) (enrolment k) s := by
  intro ⟨⟨⟨_, hf⟩, he⟩, _⟩
  exact he (certificate y) (by simp [noEnrolment]) ⟨hr, hf, Or.inl hd⟩

/-- Control: with the final decision the prohibition does not apply. -/
theorem no_collision_with_decision (y : YearStart) (k : Continuity) (s : ChildDay) (h : s.finalDecision = true) :
    ¬ Collide (noEnrolment y) (enrolment k) s := by
  intro ⟨⟨⟨_, hf⟩, _⟩, _⟩
  rw [h] at hf
  exact Bool.noConfusion hf

/-- The reading of čl. 26 not taken: if the certificate is due for every request open during a school year, nothing collides
once the request is filed. -/
theorem no_collision_if_any_start (k : Continuity) (s : ChildDay) (hr : s.requestFiled = true) :
    ¬ Collide (noEnrolment .any) (enrolment k) s := by
  intro ⟨⟨⟨_, hf⟩, he⟩, ⟨⟨_, _, _, _, _, _, hs⟩, _⟩, _⟩
  exact he (certificate .any) (by simp [noEnrolment]) ⟨hr, hf, Or.inr (Or.inr ⟨rfl, hs⟩)⟩

/-- The reading of 'bez prekida' not taken: if the enrolment may wait for the decision, nothing collides. -/
theorem no_collision_if_design (y : YearStart) (s : ChildDay) :
    ¬ Collide (noEnrolment y) (enrolment .design) s :=
  fun ⟨h, _, hc⟩ => hc ⟨false⟩ ⟨rfl, Or.inr ⟨rfl, h.1.1, h.1.2⟩⟩

end BihLaw.Findings.Bih1090
