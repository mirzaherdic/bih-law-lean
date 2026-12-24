import BihLaw.Defeasible

/-!
# BIH-1090, cross-check: enrolling a child who comes from a school abroad during the school year (Srednjobosanski kanton)

Second formalization, written from the claim and the articles only (MH-1226).
-/

namespace BihLaw.Findings.Bih1090CrossCheck

/-- A child on a day of the school year, before the primary school of the enrolment area of its home. -/
structure Case where
  /-- The child lives ('nastanjen') in the enrolment area of a public primary school of the canton. -/
  livesInSchoolAreaInCanton : Bool
  /-- Age in years; a child is a person under 18 (state law čl. 16 st. 6). -/
  age : Nat
  /-- Compulsory education has begun: the calendar year in which the child is six by 1 April (state law čl. 16 st. 2). -/
  compulsoryBegun : Bool
  /-- Years of compulsory education behind the child; the period is at least eight (state law čl. 16 st. 2). -/
  yearsBehind : Nat
  /-- The child attends a private school (state law čl. 12 st. 2). -/
  privateSchool : Bool
  /-- The ministry has exempted the child from attending the school of the area (state law čl. 12 st. 2–3). -/
  exempted : Bool
  /-- The child was schooled abroad and continues here on a foreign school document. -/
  foreignDocument : Bool
  /-- An international agreement binding BiH makes the document accepted automatically (čl. 4 st. 2). -/
  automaticallyAccepted : Bool
  /-- Days since the request for recognition was filed. -/
  daysSinceRequest : Nat
  /-- The Ministry has issued the final decision on recognition. -/
  finalDecision : Bool
  /-- The Ministry has issued the certificate of čl. 26 that the request is pending. -/
  certificate : Bool

/-- What the school does on that day: it has the child enrolled, or not. -/
structure Conduct where
  enrolled : Bool

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o priznavanju inostranih obrazovnih isprava"
    gazette := "Službene novine Srednjobosanskog kantona 8/26"
    article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03"
    article := article }

/-- Cantonal law čl. 29 st. 1: 'Obrazovne ustanove s područja Srednjobosanskog kantona ne mogu upisivati učenike u osnovnu
i srednju školu … bez konačnog rješenja o priznavanju koje izdaje nadležni ogan u skladu s ovim Zakonom'; its title
limits it to a pupil 's obrazovnom ispravom koja podliježe obavezi priznavanja'.

Exceptions: čl. 4 st. 2, no recognition of 'isprave čije je automatsko prihvatanje regulisano posebnim međunarodnim
sporazumima' (the other case there, qualifications acquired by 6 April 1992, cannot be a child's); and, read in the
school's favour, čl. 26: when the procedure 'ne okonča u roku od 60 dana, ili do početka školske godine' the Ministry
issues a certificate, which 'služi samo kao osnova za nastavak obrazovanja do okočanja postupka'.
Čl. 23 st. 6 ('Djeci se ne smije otežavati pristup obaveznom osnovnom obrazovanju') names no case in which a school may
enrol without the decision, and čl. 37 st. 1 tač. a) fines the school that enrols contrary to čl. 29: it is no
exception. -/
def canton : Norm Case Conduct :=
  { source := cantonSource "čl. 29 st. 1"
    enacted := 20260804
    scope := fun s => s.livesInSchoolAreaInCanton = true ∧ s.foreignDocument = true
    exceptions :=
      [ { source := cantonSource "čl. 4 st. 2", holds := fun s => s.automaticallyAccepted = true },
        { source := cantonSource "čl. 26", holds := fun s => s.certificate = true } ]
    deontic := .duty fun s c => c.enrolled = true → s.finalDecision = true }

/-- State law čl. 12 st. 1: 'Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u
kojem su nastanjeni'; čl. 16 st. 1: 'Osnovno obrazovanje obavezno je za svu djecu'; st. 2: it begins 'u kalendarskoj
godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez prekida tokom perioda koji ne može biti kraći
od osam godina'. Since it runs without interruption, the enrolment is due on every day of the period, not after a
procedure of up to 60 days. Čl. 1 [16] binds the cantons' authorities and the schools.

Exceptions: čl. 12 st. 2, 'osim ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole' (st. 3). The
one-year delay of čl. 16 st. 4 concerns the beginning, so `compulsoryBegun` covers it. -/
def state : Norm Case Conduct :=
  { source := stateSource "čl. 12 st. 1, čl. 16 st. 1–2"
    enacted := 20030701
    scope := fun s => s.livesInSchoolAreaInCanton = true ∧ s.age < 18 ∧ s.compulsoryBegun = true ∧ s.yearsBehind < 8
    exceptions :=
      [ { source := stateSource "čl. 12 st. 2", holds := fun s => s.privateSchool = true },
        { source := stateSource "čl. 12 st. 2–3", holds := fun s => s.exempted = true } ]
    deontic := .duty fun _ c => c.enrolled = true }

/-- A ten-year-old who finished four years of school abroad moves to the canton during the school year. The request for
recognition was filed ten days ago: no decision yet (čl. 28 allows 60 days), and no certificate, which čl. 26 provides
only once the 60 days have passed or a school year begins. -/
def witness : Case :=
  { livesInSchoolAreaInCanton := true, age := 10, compulsoryBegun := true, yearsBehind := 4
    privateSchool := false, exempted := false, foreignDocument := true, automaticallyAccepted := false
    daysSinceRequest := 10, finalDecision := false, certificate := false }

/-- For the child of `witness` the school may not enrol (no final decision) and must (compulsory age, no interruption). The
state law and the cantonal law are different legal orders and neither text yields to the other; the canton's duty to
align its laws (state law čl. 59 st. 3) makes the collision a defect, it does not remove it. -/
theorem conflict : GenuineConflict canton state := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨rfl, by decide, rfl, by decide⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  · simp [canton, witness]
  · simp [state, witness]
  · intro c ⟨h, h'⟩
    have e : witness.finalDecision = true := h h'
    cases e

/-- Once the certificate of čl. 26 is issued, or the decision is, the two laws no longer collide: the defect is the
time before. -/
theorem no_collision_after (s : Case) (h : s.certificate = true ∨ s.finalDecision = true) :
    ¬ Collide canton state s := by
  intro ⟨ha, _, hc⟩
  cases h with
  | inl h => exact ha.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h
  | inr h => exact hc ⟨true⟩ ⟨fun _ => h, rfl⟩

end BihLaw.Findings.Bih1090CrossCheck
