import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1660: who gives the grade for a secondary-school teacher's work after the expert supervision: the teachers' council (Zakon o srednjoj školi čl. 98 st. 2) vs the director (Pravilnik o ocjenjivanju 7/21 čl. 16 st. 2)

Formalized in MH-1227. Srednjobosanski kanton.

Zakon o srednjoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; the amending law 15/12 is not in corpus):
* čl. 98 st. 2: 'Na osnovu izvještaja o stručnom nadzoru, nastavničko vijeće srednje škole donosi ocjenu rada i napredovanja nastavnika,
  stručnog saradnika i saradnika.'
* čl. 103: the director 'odlučuje o raspoređivanju nastavnika i radnika srednje škole na određene poslove i zadatke i vrši njihovo
  ocjenjivanje u skladu s rezultatima njihovoga rada'.
* čl. 108 st. 1: the teachers' council 'analizira rad nastavnika, stručnih saradnika i saradnika i predlaže ocjenu o njihovom radu i
  unapređivanju'.
* čl. 97 st. 1: 'Stručni nadzor obavlja se najmanje jedanput u dvije godine.' Čl. 90 st. 1: staff are assessed once in two years.

Pravilnik o ocjenjivanju … (Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25):
* čl. 16 st. 2: 'Ocjenu rada nastavnika i stručnih saradnika u odgojno-obrazovnim ustanovama, prema elementima iz članova 11. i 12. ovoga
  pravilnika, donosi rješenjem direktor odgojno-obrazovne ustanove na prijedlog komisije.' St. 1: the commission's proposal must first be
  accepted by the teachers' council. St. 3 and čl. 11 st. 1 tač. f): the grade takes in the supervision report.

**How the law's own provisions stand to one another.** Čl. 103 covers the assessment of all the staff, by the results of their work. Čl. 98
st. 2 covers fewer persons (teachers and associates) and one case (a grade given on the supervision report): it is the special rule and
settles the pair within the law (`within_law_settled`). Čl. 108 says 'predlaže' where čl. 98 st. 2 says 'donosi'; read together, the council
proposes the grade where there is no supervision report and gives it where there is one, and every provision keeps a use.

**The reading that decides it** (`Reading`).
* `.gives` (taken): 'donosi ocjenu' means that the council gives the grade. The rulebook uses the same words for the director.
* `.proposes`: čl. 98 st. 2 is read down to the proposal of čl. 108. Then the rulebook, which has the council accept the proposal before
  the director decides, fits the law (`no_collision_proposes`).

Modelling choices.
* Situation: the grade for the work of one member of staff, and whether čl. 4 of the rulebook lets it be given. Conduct: who puts the grade forward and who gives it; one grade has one giver.
* Priority: a bylaw against its law. Čl. 90 st. 3 leaves the procedure to the Ministry's regulation 'bliže', with no clause that lets it depart
  from the law, so neither norm yields.
-/

namespace BihLaw.Findings.Bih1660

inductive School where
  | primary
  | secondary
  deriving Repr, DecidableEq

inductive Person where
  | teacher
  | professionalAssociate
  | associate
  | otherWorker
  deriving Repr, DecidableEq

/-- The grade for the work of one member of staff is due. -/
structure Grading where
  school : School
  person : Person
  /-- There is a report on the expert supervision on which the grade is based. -/
  supervisionReport : Bool
  /-- The rulebook lets the person be assessed: čl. 4 st. 1 (permanent, or engaged for more than six months in a school year; the
  prescribed profile and qualification; the professional examination) is met and st. 2 (less than six months' work in a teaching
  year: 'ne ocjenjuje se') does not apply. Added in MH-1499. -/
  assessable : Bool
  deriving Repr, DecidableEq

inductive Body where
  | teachersCouncil
  | director
  | other
  deriving Repr, DecidableEq

structure Grade where
  proposedBy : Body
  givenBy : Body
  deriving Repr, DecidableEq

/-- Two readings of 'donosi ocjenu' in čl. 98 st. 2. -/
inductive Reading where
  | gives
  | proposes
  deriving Repr, DecidableEq

/-- Law čl. 98 st. 2 (quoted above). Conditions encoded: a secondary school; a teacher, professional associate or associate; a report on
the expert supervision. Compliant: the council gives the grade (on `.proposes`, puts it forward). In force 1 September 2001. -/
def councilGrades (r : Reading) : Norm Grading Grade :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 98 st. 2" }
    enacted := 20010901
    scope := fun g => g.school = .secondary ∧ g.person ≠ .otherWorker ∧ g.supervisionReport = true
    deontic := .duty fun _ c => match r with
      | .gives => c.givenBy = .teachersCouncil
      | .proposes => c.proposedBy = .teachersCouncil }

/-- Law čl. 103 (quoted above). Condition encoded: a secondary school, any member of staff ('nastavnika i radnika'). Compliant: the
director gives the grade. -/
def directorAssesses : Norm Grading Grade :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 103" }
    enacted := 20010901
    scope := fun g => g.school = .secondary
    deontic := .duty fun _ c => c.givenBy = .director }

/-- Rulebook čl. 16 st. 2 (quoted above). Conditions encoded: a primary or secondary school (all of `School`, čl. 1); a teacher or
professional associate; one whom čl. 4 st. 1 and 2 let be assessed. Compliant: the director gives the grade. In force 10 June 2021
(čl. 41). -/
def directorGrades : Norm Grading Grade :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
        act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu",
        gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25", article := "čl. 16 st. 2" }
    enacted := 20210610
    scope := fun g => (g.person = .teacher ∨ g.person = .professionalAssociate) ∧ g.assessable = true
    deontic := .duty fun _ c => c.givenBy = .director }

/-- Within the law čl. 98 st. 2 prevails over čl. 103 as the special rule, so čl. 103 is no ground in the law for the director's grade
after supervision. -/
theorem within_law_settled : Settled (councilGrades .gives) directorAssesses :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨.secondary, .otherWorker, true, true⟩, rfl, fun h => h.2.1 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

def witness : Grading := { school := .secondary, person := .teacher, supervisionReport := true, assessable := true }

theorem collide : Collide (councilGrades .gives) directorGrades witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Person.noConfusion h, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: a permanently employed, qualified secondary-school teacher who worked the whole period is due for the two-yearly grade, and the supervisor's report on his or her teaching has
come to the school. If the director gives the grade by decision, čl. 98 st. 2 of the law is broken; if the teachers' council gives it,
čl. 16 st. 2 of the rulebook is. -/
theorem conflict : GenuineConflict (councilGrades .gives) directorGrades :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law wherever both govern; it does not reconcile them. -/
theorem law_prevails (g : Grading) (ha : (councilGrades .gives).applies g) (hb : directorGrades.applies g) :
    Prevails (councilGrades .gives) directorGrades g :=
  (superior_beats_posterior (a := councilGrades .gives) (b := directorGrades) rfl (by decide) (fun h => h)
    (fun h => h) ha hb).2

/-- On the reading not taken nothing collides: the council puts the grade forward, the director gives it. -/
theorem no_collision_proposes (g : Grading) : ¬ Collide (councilGrades .proposes) directorGrades g :=
  fun ⟨_, _, h⟩ => h ⟨.teachersCouncil, .director⟩ ⟨rfl, rfl⟩

/-- Control: without a supervision report čl. 98 st. 2 is silent, and the director grades (čl. 103, čl. 16 st. 2). -/
theorem no_collision_without_report (r : Reading) (g : Grading) (h : g.supervisionReport = false) :
    ¬ Collide (councilGrades r) directorGrades g :=
  fun ⟨⟨hs, _⟩, _, _⟩ => Bool.noConfusion (h.symm.trans hs.2.2)

end BihLaw.Findings.Bih1660
