import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1082: who appoints the director of a private preschool institution in Srednjobosanski kanton: the governing board (Zakon o predškolskom odgoju i obrazovanju čl. 56 tač. f) vs the founder (Okvirni zakon o predškolskom odgoju i obrazovanju u BiH čl. 37 st. 4)

Formalized in MH-922, on the shape of the certified BIH-0563.

Texts read: Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07, no
amending law known), 'framework'; Zakon o predškolskom odgoju i obrazovanju (Službene novine Srednjobosanskog kantona
10/17 with 11/21 applied in MH-767, not an official consolidated text), 'SBK'.

**The reading that decides it** (`Reach`): does SBK čl. 56 tač. f govern private institutions?
* Taken (`everyInstitution`): yes. Čl. 54 st. 1 gives every preschool institution a governing board; čl. 55 st. 2 and 4
  regulate the private institution's board; čl. 56 then lists the tasks of the 'Upravni odbor predškolske ustanove'
  without distinction, and is the only list a private institution's board has (statute, financial plan, staff
  complaints). Where the act means public institutions only it says 'javne' (čl. 57 st. 3 and 5, čl. 60), and tač. f does
  not. Čl. 58 st. 2, also without 'javne', has the board appoint the acting director.
* Not taken (`publicOnly`): čl. 57 st. 3 and 5 regulate the competition and the appointment, and čl. 60 the early
  dismissal, for public institutions only, so tač. f could be read as pointing to them. But what those paragraphs add
  for public institutions is the procedure (the competition, the founder's consent, the Ministry's opinion); they do not
  say that in a private one somebody other than the board appoints. `no_collision_publicOnly` shows that on this reading
  nothing collides.

Modelling choices.
* Situation: a preschool institution of the canton whose director is to be appointed.
* Conduct: the organ that issues the act of appointment. An appointment is one act of one organ.
* SBK čl. 24 st. 2 tač. b has the founding act contain provisions 'o imenovanju direktora predškolske ustanove'. It names
  no organ, applies to public institutions as well, and a founding act cannot set aside the law; it is not encoded as an
  exception. The witness is an appointment after the first director's term, so that a director named in the founding act
  itself is not in question.
* The framework's čl. 37 st. 1 (the board appoints, under a procedure the cantons set) is its general rule; st. 4 is its
  special rule for private institutions, and čl. 53 st. 2 extends the act to them.
* Binding force: framework čl. 3 binds the cantons' education authorities and the registered institutions to 'principe i
  norme utvrđene ovim zakonom'; čl. 51 obliged the cantons to align their laws within six months. No provision in corpus
  ranks the framework law above cantonal law; whether the State could bind the cantons in preschool education is a
  constitutional question this module does not decide.
  No clause of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1082

/-- A preschool institution in Srednjobosanski kanton whose director is to be appointed. -/
structure Institution where
  /-- A private preschool institution (SBK čl. 20 st. 6; framework čl. 18 st. 3). -/
  isPrivate : Bool
  deriving Repr

/-- The organ that issues the act appointing the director. -/
inductive Appointer where
  | governingBoard
  | founder
  deriving Repr, DecidableEq

/-- The two readings of SBK čl. 56 tač. f. -/
inductive Reach where
  /-- Every preschool institution, as the words say (taken). -/
  | everyInstitution
  /-- Only public ones, with čl. 57 st. 3 and 5 and čl. 60. -/
  | publicOnly

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21",
    article := article }

/-- Framework čl. 37 st. 4: 'Direktora privatne predškolske ustanove imenuje osnivač.' (with čl. 53 st. 2: 'Odredbe ovog
zakona odnose se i na privatne predškolske ustanove.').

Conditions encoded: a private preschool institution. Compliant: the founder appoints. -/
def framework : Norm Institution Appointer :=
  (fixes (frameworkSource "čl. 37 st. 4") (fun s => s.isPrivate = true) Appointer.founder).toNorm

/-- SBK čl. 56 tač. f: 'Upravni odbor predškolske ustanove, osim poslova utvrđenih Zakonom, obavlja i sljedeće poslove:
… f) imenuje i razrješuje direktora predškolske ustanove te vršioca dužnosti direktora predškolske ustanove'.

Conditions encoded: a preschool institution, on the reading `r` public or private, or public only. Compliant: the
governing board appoints. -/
def cantonLaw (r : Reach) : Norm Institution Appointer :=
  (fixes (cantonSource "čl. 56 tač. f")
    (fun s => match r with
      | .everyInstitution => True
      | .publicOnly => s.isPrivate = false) Appointer.governingBoard).toNorm

/-- Witness: a company founded a private kindergarten in Vitez; in 2026 its first director's term of four years (SBK
čl. 57 st. 6) has ended and a director is to be appointed. -/
def witness : Institution := { isPrivate := true }

/-- In the witness both norms govern: the institution is private (framework čl. 37 st. 4) and a preschool institution of
the canton with a governing board (SBK čl. 54 st. 1, čl. 55 st. 4, čl. 56 tač. f). The framework makes the founder the
appointing organ, the cantonal law the governing board; one appointment has one appointing organ. Different legal orders
and no deferring clause: genuine. -/
theorem conflict : GenuineConflict framework (cantonLaw .everyInstitution) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Appointer.noConfusion (h1.symm.trans h2)

/-- Control: for a public institution the framework's st. 4 does not govern (its st. 1 names the board, as SBK does). -/
theorem no_collision_public (r : Reach) : ¬ Collide framework (cantonLaw r) { isPrivate := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- On the reading not taken the two norms never govern one institution. -/
theorem no_collision_publicOnly (s : Institution) : ¬ Collide framework (cantonLaw .publicOnly) s := by
  intro ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩
  exact Bool.noConfusion ((show s.isPrivate = true from h1).symm.trans (show s.isPrivate = false from h2))

end BihLaw.Findings.Bih1082
