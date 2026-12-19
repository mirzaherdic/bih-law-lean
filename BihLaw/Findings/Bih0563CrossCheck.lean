import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0563, cross-check (MH-608)

Second formalization, written without reading `BihLaw.Findings.Bih0563` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
88/07):

* čl. 37 st. 4: "Direktora privatne predškolske ustanove imenuje osnivač."
* čl. 37 st. 1: "Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje zakonima ili
  propisima … kantona u Federaciji Bosne i Hercegovine … i općim aktima predškolske ustanove." Within the act
  st. 4 is the special rule for private institutions; the cantons' power over the procedure is given in st. 1.
* čl. 53 st. 2: "Odredbe ovog zakona odnose se i na privatne predškolske ustanove."
* čl. 18 st. 3: a private preschool institution may be founded by domestic and foreign natural and legal persons.

*Reading.* St. 4 is a duty: the director of a private preschool institution is appointed by its founder. The
delegation of the procedure to cantonal law (st. 1) is not read as reaching st. 4: st. 4 names the appointing body
itself.

**Cantonal law.** Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije
Posavske 8/08, 10/16, 11/22, 6/26):

* čl. 66 st. 1: "Ravnatelj predškolske ustanove bira se na temelju javnog natječaja koji raspisuje Upravno vijeće
  predškolske ustanove sukladno važećim propisima, a sprovodi ga tročlano natječajno povjerenstvo koje imenuje
  Upravno vijeće."
* čl. 66 st. 2: "Ravnatelja predškolske ustanove imenuje i razrješava Upravno vijeće uz prethodnu suglasnost
  osnivača."
* čl. 64 tač. e: the Upravno vijeće "imenuje ravnatelja predškolske ustanove".
* čl. 16 st. 4: "Predškolsku ustanovu mogu osnovati i druga domaća i strana pravna i fizička lica te vjerske
  zajednice (u daljnjem tekstu: privatne predškolske ustanove) …".

*Reading.* Čl. 66 governs every preschool institution of the act, private ones included: čl. 16 st. 4 makes private
institutions preschool institutions of this law, and where the act treats them apart it says so (čl. 48 st. 5:
"Način izbora odgojitelja … u privatnoj predškolskoj ustanovi uređuje se aktom o osnivanju, Statutom …"); it says
nothing of the kind for the director. Čl. 2 st. 3 ("Predškolske ustanove su javne ustanove …") is not read as
taking private institutions out of the act, whose čl. 16, 17 and 48 st. 5 provide for them. Encoded as a duty: the
governing board appoints, after a public competition, with the founder's prior consent. The governing board is not
the founder: čl. 61 st. 1 has the founder appoint it, and čl. 63 st. 1 composes it of representatives of the
founder, the parents' council and the staff.

*Added after the comparison (MH-608).* Cantonal čl. 18 st. 1 tač. d has the founding act contain provisions "o
imenovanju ravnatelja, odnosno vršitelja dužnosti ravnatelja ustanove". It was not read when this module was written;
it asks the founding act to provide for the appointment, within the law, and does not set čl. 66 aside, so it is no
exception (the first module reads it the same way).

**Priority.** A cantonal and a state law: different legal orders; neither text yields to the other.

**Conduct.** Which body makes the appointment, whether a public competition preceded it, and whether the founder
consented beforehand.
-/

namespace BihLaw.Findings.Bih0563CrossCheck

open BihLaw

/-- The body that appoints the director. -/
inductive Body where
  | founder
  | governingBoard
  | other
  deriving Repr, DecidableEq

/-- The appointment of the director of a preschool institution in Županija Posavska. -/
structure Situation where
  /-- the institution is private: founded by another domestic or foreign legal or natural person or a religious
  community (cantonal čl. 16 st. 4; state čl. 18 st. 3) -/
  privateInstitution : Bool
  deriving Repr, DecidableEq

structure Conduct where
  appointedBy : Body
  /-- the appointment follows a public competition (cantonal čl. 66 st. 1) -/
  afterPublicCompetition : Bool
  /-- the founder gave prior consent (cantonal čl. 66 st. 2) -/
  founderConsent : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- State čl. 37 st. 4 (with čl. 53 st. 2): "Direktora privatne predškolske ustanove imenuje osnivač." Condition:
a private preschool institution. Duty: the founder appoints. -/
def stateFounder : Norm Situation Conduct :=
  { source := okvirni "čl. 37 st. 4",
    scope := fun s => s.privateInstitution = true,
    deontic := .duty fun _ c => c.appointedBy = .founder }

/-- Cantonal čl. 66 st. 1–2 (with čl. 64 tač. e, čl. 16 st. 4): "Ravnatelja predškolske ustanove imenuje i
razrješava Upravno vijeće uz prethodnu suglasnost osnivača", after a public competition the Upravno vijeće
announces. Condition: a preschool institution of the act (public or private: every situation of the type). Duty:
the governing board appoints, after a public competition, with the founder's prior consent. -/
def cantonBoard : Norm Situation Conduct :=
  { source := zakon "čl. 66 st. 2",
    scope := fun _ => True,
    deontic := .duty fun _ c =>
      c.appointedBy = .governingBoard ∧ c.afterPublicCompetition = true ∧ c.founderConsent = true }

/-- A private kindergarten founded by a company in Županija Posavska appoints its director. -/
def witness : Situation := { privateInstitution := true }

theorem clash (s : Situation) : Deontic.Clash stateFounder.deontic cantonBoard.deontic s := by
  intro c ⟨h1, h2, _⟩
  rw [h1] at h2
  exact absurd h2 (by decide)

theorem unsettled : ¬ Settled stateFounder cantonBoard ∧ ¬ Settled cantonBoard stateFounder :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a company founds a private kindergarten in Županija Posavska and its director is to be appointed.
State čl. 37 st. 4 has the founder appoint; cantonal čl. 66 st. 2 has the governing board appoint (after a public
competition, with the founder's prior consent). One appointment is made by one body, and the board is not the
founder: no appointment honours both. Different legal orders, no yielding clause: genuine. -/
theorem conflict : GenuineConflict stateFounder cantonBoard :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, clash witness⟩,
    unsettled⟩

/-- Control: in a public institution the state's st. 4 does not apply; no collision. -/
theorem no_collision_public :
    ¬ Collide stateFounder cantonBoard { privateInstitution := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion (h : false = true)

end BihLaw.Findings.Bih0563CrossCheck
