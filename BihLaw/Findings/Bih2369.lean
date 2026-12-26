import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2369: which Council appoints judges and prosecutors in Republika Srpska: the one 'Republike Srpske' (Ustav Republike Srpske čl. 121a st. 2, 130) vs the state Council, which replaced it (Zakon o VSTV čl. 17 tač. 1, 2, čl. 91 st. 1)

Formalized in MH-1784.

Ustav Republike Srpske:
* čl. 121a st. 2: 'Visoki sudski i tužilački savjet Republike Srpske obezbjeđuje samostalnost … sudstva i tužilačke funkcije u Republici Srpskoj.
  Nadležnosti Visokog sudskog i tužilačkog savjeta, između ostalog, uključuju imenovanje, sprovođenje disciplinskog postupka i razrješenje sudija, osim
  sudija Ustavnog suda Republike Srpske i obuhvataju i javne tužioce i zamjenike javnih tužilaca u Republici Srpskoj. Sastav i dodatne nadležnosti …
  utvrđuju se zakonom.'
* čl. 130: 'Sudije, uključujući i predsjednike sudova, javne tužioce i zamjenike javnih tužilaca odabira, imenuje, provodi disciplinski postupak protiv i
  razrješava Visoki sudski i tužilački savjet u skladu sa zakonom.'

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (in force 1. 6. 2004):
* čl. 17: 'Vijeće ima sljedeće nadležnosti: (1) imenuje sudije, uključujući predsjednike sudova, sudije porotnike i dodatne sudije u sve sudove na državnom,
  entitetskom, kantonalnom, okružnom, osnovnom i općinskom nivou …, sa izuzetkom ustavnih sudova entitetâ …; (2) imenuje glavne tužioce, zamjenike glavnog
  tužioca i tužioce u sva tužilaštva na državnom, entitetskom, kantonalnom i okružnom nivou …'. Čl. 1 st. 2: the Council is an organ of BiH.
* čl. 91 st. 1 abolishes, among others, the council set up by the Zakon o Visokom sudskom i tužilačkom savjetu Republike Srpske; st. 2: 'Vijeće je pravni
  sljednik bivših Visokih sudskih i tužilačkih vijeća'.

**The reading that decides.** Whom does the Constitution name today?
* As written (`conflict`): the Council of Republika Srpska. A state law cannot change the words of an entity's constitution, and čl. 91 st. 2 makes the new
  Council successor of the abolished bodies, not of the name in the Constitution.
* As a name that has passed to the legal successor: both texts then name one body and nothing collides (`no_collision_if_successor`).

Modelling choices.
* Situation: a vacant post. Conduct: whose decision fills it; one post is filled by one appointment.
* 'U skladu sa zakonom' (čl. 130) governs how the Council appoints. It is no clause by which čl. 130 gives way, since the same sentence says who appoints.
* Čl. 93 of the state law ends provisions of *laws* of the entities that do not agree with it. The Constitution is not a law in those words, so no
  exception is written. Two legal orders: `unsettled_of_order_ne`.
* Dismissal is left out: the state law gives it as a disciplinary measure (čl. 58 st. 1 tač. f), and the appointment suffices.
-/

namespace BihLaw.Findings.Bih2369

inductive Office where
  /-- 'sudije, uključujući predsjednike sudova'. -/
  | judge
  /-- 'sudije porotnike i dodatne sudije', named only by the state law. -/
  | layOrAdditionalJudge
  /-- Chief prosecutors, their deputies and prosecutors; in the Constitution 'javne tužioce i zamjenike javnih tužilaca'. -/
  | prosecutor
  deriving Repr, DecidableEq

/-- A vacant post in a court or a prosecutor's office. -/
structure Post where
  office : Office
  /-- The court or the prosecutor's office is one of Republika Srpska. -/
  inRS : Bool
  /-- The court is the constitutional court of an entity. -/
  constitutionalCourt : Bool
  deriving Repr, DecidableEq

/-- Whose decision fills the post. -/
inductive AppointedBy where
  | councilOfRS
  | councilOfBiH
  | otherBody
  deriving Repr, DecidableEq

def rsConstitution (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24",
    article }

/-- Čl. 121a st. 2: 'osim sudija Ustavnog suda Republike Srpske'. -/
def notConstitutionalCourt : Exception Post :=
  { source := rsConstitution "čl. 121a st. 2", holds := fun p => p.constitutionalCourt = true }

/-- Ustav RS čl. 130 with čl. 121a st. 2 (quoted above). Conditions encoded: a post of judge, court president or prosecutor in Republika Srpska; the
Constitutional Court is excepted. `named` is the body the words 'Visoki sudski i tužilački savjet (Republike Srpske)' mean. -/
def constitutionAppoints (named : AppointedBy) : Norm Post AppointedBy :=
  { source := rsConstitution "čl. 130"
    scope := fun p => p.inRS = true ∧ (p.office = .judge ∨ p.office = .prosecutor)
    exceptions := [notConstitutionalCourt]
    deontic := .duty fun _ by_ => by_ = named }

/-- State law čl. 17 tač. 1 (quoted above). Conditions encoded: a judge of any kind, in any court but an entity's constitutional court. -/
def stateAppointsJudges : Norm Post AppointedBy :=
  { source := stateLaw "čl. 17 tač. 1"
    enacted := 20040601
    scope := fun p => p.office ≠ .prosecutor ∧ p.constitutionalCourt = false
    deontic := .duty fun _ by_ => by_ = .councilOfBiH }

/-- State law čl. 17 tač. 2 (quoted above). Condition encoded: a post in a prosecutor's office. -/
def stateAppointsProsecutors : Norm Post AppointedBy :=
  { source := stateLaw "čl. 17 tač. 2"
    enacted := 20040601
    scope := fun p => p.office = .prosecutor
    deontic := .duty fun _ by_ => by_ = .councilOfBiH }

/-- A vacant post of judge at a basic court in Republika Srpska. -/
def basicCourtJudge : Post := { office := .judge, inRS := true, constitutionalCourt := false }

/-- A vacant post of prosecutor at a district prosecutor's office in Republika Srpska. -/
def districtProsecutor : Post := { office := .prosecutor, inRS := true, constitutionalCourt := false }

theorem constitution_applies (named : AppointedBy) (p : Post) (h : (constitutionAppoints named).scope p)
    (hc : p.constitutionalCourt = false) : (constitutionAppoints named).applies p := by
  refine ⟨h, fun e he => ?_⟩
  cases he with
  | head => intro ht; exact Bool.noConfusion (hc.symm.trans ht)
  | tail _ he => cases he

/-- The post of a judge at a basic court falls vacant. The Constitution has the Council of Republika Srpska fill it, the state law the Council of
BiH, and one appointment cannot be made by both. -/
theorem conflict : GenuineConflict (constitutionAppoints .councilOfRS) stateAppointsJudges :=
  ⟨basicCourtJudge, ⟨constitution_applies _ _ ⟨rfl, Or.inl rfl⟩ rfl,
    Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩,
    fun _ ⟨h1, h2⟩ => AppointedBy.noConfusion (h1.symm.trans h2)⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a prosecutor (čl. 17 tač. 2). -/
theorem conflict_prosecutor : GenuineConflict (constitutionAppoints .councilOfRS) stateAppointsProsecutors :=
  ⟨districtProsecutor, ⟨constitution_applies _ _ ⟨rfl, Or.inr rfl⟩ rfl,
    Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => AppointedBy.noConfusion (h1.symm.trans h2)⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the name in the Constitution now means the legal successor (state law čl. 91 st. 2), an appointment by the Council of BiH honours both. -/
theorem no_collision_if_successor (p : Post) :
    ¬ Collide (constitutionAppoints .councilOfBiH) stateAppointsJudges p ∧
    ¬ Collide (constitutionAppoints .councilOfBiH) stateAppointsProsecutors p :=
  ⟨fun ⟨_, _, h⟩ => h .councilOfBiH ⟨rfl, rfl⟩, fun ⟨_, _, h⟩ => h .councilOfBiH ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih2369
