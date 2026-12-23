import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0673: Competition for the members of a preschool institution's governing board: announced and conducted by the commission of the founder, the parents' council and the institution (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 36 st. 3) vs Tuzlanski kanton has the founder announce it and the commission conduct it (Zakon o predškolskom odgoju i obrazovanju čl. 64 st. 3)

Formalized in MH-733.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 36 st. 1:
'Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor.' st. 2: 'Članovi upravnog odbora biraju se na osnovu
javnog konkursa po principu paritetne zastupljenosti … u skladu s procedurom koja se utvrđuje propisima i aktima koje
donose nadležne obrazovne vlasti i predškolske ustanove.' st. 3: 'Konkurs raspisuje i provodi komisija u kojoj su po
jedan predstavnik osnivača, vijeća roditelja i predškolske ustanove, koju imenuje osnivač.' čl. 3: the education
authorities of the cantons and the institutions apply 'principe i norme utvrđene ovim zakonom'; čl. 51: harmonisation.

Закон о предшколском одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25,
18/25), čl. 63 st. 1: the governing board is the managing body of a public preschool institution. čl. 64 st. 2: 'Чланови
управног одбора бирају се на основу јавног конкурса …'. st. 3: 'Конкурс расписује оснивач, а проводи комисија у којој су
по један представник оснивача, вијећа родитеља и предшколске установе, коју именује оснивач.' st. 6–8: a provisional
board, for at most 90 days, named without a competition.

Modelling choices.
* Situation: the governing board of a preschool institution in Tuzlanski kanton is to be chosen: whether the institution
  is public, and whether the board is a regular one (chosen by competition) or a provisional one (TK st. 6–7).
* Conduct: who issues the act announcing the competition: the founder, the commission, or both (a joint announcement).
* **The reading of 'raspisuje'** (`Reading`). On the `author` reading the article names the body whose act the
  announcement is, and no other body issues it. Reasons: each article gives the verb one subject; TK st. 3 splits the
  framework's 'raspisuje i provodi komisija' into two acts and gives them to two bodies ('расписује оснивач, а проводи
  комисија'), which has a point only if 'расписује' allots the act; the same reading of 'imenuje' was certified in
  BIH-0344. On the `participates` reading it is enough that the named body is among those who announce, and a joint
  announcement honours both articles (`no_conflict_participates`).
* The commission is another body than the founder: the founder names it, but two of its three members represent the
  parents' council and the institution.
* Framework st. 2 leaves the procedure to the canton's regulations; that is not read as reaching the announcing body,
  because st. 3 itself names it. No clause of st. 3 yields to other rules.
* Binding force: framework čl. 3 and čl. 51. Whether the State could bind the cantons in preschool education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0673

/-- The choice of a governing board of a preschool institution in Tuzlanski kanton. -/
structure Selection where
  /-- A public preschool institution (framework čl. 36 st. 1; TK čl. 63 st. 1, čl. 64 st. 1). -/
  publicInstitution : Bool
  /-- A regular board, chosen by public competition, not a provisional one (TK čl. 64 st. 6–8). -/
  byCompetition : Bool
  deriving Repr

/-- Who issues the act announcing the competition. -/
structure Announcement where
  founder : Bool
  commission : Bool
  deriving Repr, DecidableEq

/-- What 'raspisuje' says about the body it names. -/
inductive Reading where
  /-- The announcement is that body's act, and no other body's. -/
  | author
  /-- That body is among those who announce. -/
  | participates
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о предшколском одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25",
    article := article }

/-- Framework čl. 36 st. 3: 'Konkurs raspisuje i provodi komisija u kojoj su po jedan predstavnik osnivača, vijeća
roditelja i predškolske ustanove, koju imenuje osnivač.'

Conditions encoded: a public institution (st. 1), a board chosen by public competition (st. 2). Compliant: the
commission announces the competition (on the `author` reading, and the founder does not). -/
def frameworkAnnounces (r : Reading) : Norm Selection Announcement :=
  { source := frameworkSource "čl. 36 st. 3"
    scope := fun s => s.publicInstitution = true ∧ s.byCompetition = true
    deontic := .duty fun _ a => a.commission = true ∧ (r = .author → a.founder = false) }

/-- TK čl. 64 st. 3: 'Конкурс расписује оснивач, а проводи комисија …'.

Conditions encoded: a public institution (st. 1), a board chosen by public competition (st. 2). Compliant: the founder
announces the competition (on the `author` reading, and the commission does not). -/
def tkAnnounces (r : Reading) : Norm Selection Announcement :=
  { source := tkSource "čl. 64 st. 3"
    scope := fun s => s.publicInstitution = true ∧ s.byCompetition = true
    deontic := .duty fun _ a => a.founder = true ∧ (r = .author → a.commission = false) }

/-- Witness: the term of the governing board of a public kindergarten founded by a municipality in the canton ends, and
its new members are to be chosen by public competition. -/
def witness : Selection := { publicInstitution := true, byCompetition := true }

/-- On the author reading both duties govern the witness and no announcement honours both: under the framework it is the
commission's act alone, under TK the founder's. Different legal orders, no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkAnnounces .author) (tkAnnounces .author) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion ((h1.2 rfl).symm.trans h2.1)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the participation reading a joint announcement honours both articles: no conflict. -/
theorem no_conflict_participates :
    ¬ GenuineConflict (frameworkAnnounces .participates) (tkAnnounces .participates) :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨true, true⟩ ⟨⟨rfl, fun h => nomatch h⟩, ⟨rfl, fun h => nomatch h⟩⟩

/-- Control: a provisional board (TK čl. 64 st. 6–8) is named without a competition; neither duty governs. -/
theorem no_collision_provisional (r : Reading) :
    ¬ Collide (frameworkAnnounces r) (tkAnnounces r) { witness with byCompetition := false } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0673
