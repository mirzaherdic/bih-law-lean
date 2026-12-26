import BihLaw.Defeasible

/-!
# BIH-3023: who appoints the judges of the cantonal and municipal courts in Srednjobosanski kanton: the Council of the Federation (Constitution of the canton čl. 66, 87) vs the Council of Bosnia and Herzegovina (Zakon o VSTV BiH čl. 17 tač. 1; FBiH Constitution čl. IV.C.4 st. 4)

Formalized in MH-2102.

Ustav Srednjobosanskog kantona:
* čl. 66: 'Sudije Kantonalnog suda, uključujući i predsjednika Kantonalnog suda, bira, imenuje, provodi disciplinski postupak i smjenjuje Visoko sudsko i
  tužilačko vijeće Federacije Bosne i Hercegovine (u daljnjem tekstu: Visoko sudsko i tužilačko vijeće) u skladu sa zakonom.'
* čl. 87: 'Sudije općinskih sudova, uključujući i predsjednike sudova, bira, imenuje, provodi disciplinski postupak i smjenjuje Visoko sudsko i tužilačko
  vijeće u skladu sa zakonom Federacije.' The short name is the one čl. 66 fixes.

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (in force 1. 6. 2004):
* čl. 17 tač. 1: the Council 'imenuje sudije, uključujući predsjednike sudova, sudije porotnike i dodatne sudije u sve sudove na državnom, entitetskom,
  kantonalnom, okružnom, osnovnom i općinskom nivou …, sa izuzetkom ustavnih sudova entitetâ'. Čl. 1 st. 2: it is an organ of BiH.
* čl. 91 st. 1 abolishes the councils of the time, that of the Federation among them; st. 2: 'Vijeće je pravni sljednik bivših Visokih sudskih i tužilačkih
  vijeća iz stava (1) ovog člana.'

Ustav Federacije BiH čl. IV.C.4 st. 4: 'Visoko sudsko i tužilačko vijeće Bosne i Hercegovine, kao tijelo na državnom nivou, …', with 'imenovanje, vođenje
disciplinskog postupka protiv i smjenjivanja sudija, osim sudija Ustavnog suda Federacije'.

**The reading that decides.** Whom do čl. 66 and 87 name today?
* As written (`conflict`): the Council of the Federation. Čl. 91 st. 2 makes the new Council successor of the abolished bodies; it does not say that their
  name in other acts now means the new one, and a state law does not change the words of a canton's constitution.
* As a name that has passed to the successor: all the texts name one body and nothing collides (`no_collision_if_successor`).

Modelling choices.
* Situation: a vacant post of judge. Conduct: whose decision fills it; one post is filled by one appointment.
* 'U skladu sa zakonom' ('zakonom Federacije') governs how the Council appoints, not who appoints.
* Čl. 93 of the state law ends provisions of *laws*; a constitution is not named, so no exception is written. Different legal orders: `unsettled_of_order_ne`.
* Discipline and dismissal are left out; the appointment suffices.
-/

namespace BihLaw.Findings.Bih3023

open BihLaw

inductive Court where
  /-- The cantonal court of Srednjobosanski kanton. -/
  | cantonal
  /-- A municipal court in Srednjobosanski kanton. -/
  | municipal
  /-- The Constitutional Court of the Federation. -/
  | constitutionalFederation
  /-- Any other court in the Federation. -/
  | otherInFederation
  deriving Repr, DecidableEq

inductive Office where
  /-- 'sudije, uključujući predsjednike sudova'. -/
  | judge
  /-- 'sudije porotnike i dodatne sudije', named only by the state law. -/
  | layOrAdditionalJudge
  deriving Repr, DecidableEq

/-- A vacant post in a court of the Federation. -/
structure Post where
  court : Court
  office : Office
  deriving Repr, DecidableEq

/-- Whose decision fills the post. -/
inductive AppointedBy where
  | councilOfFederation
  | councilOfBiH
  | otherBody
  deriving Repr, DecidableEq

def cantonConstitution (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .constitution, act := "Ustav Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
    article := article }

/-- Čl. 66 (quoted above). Conditions encoded: a judge or the president of the cantonal court. `named` is the body the words mean. -/
def cantonalCourtJudges (named : AppointedBy) : Norm Post AppointedBy :=
  { source := cantonConstitution "čl. 66"
    scope := fun p => p.court = .cantonal ∧ p.office = .judge
    deontic := .duty fun _ by_ => by_ = named }

/-- Čl. 87 (quoted above). Conditions encoded: a judge or a president of a municipal court. -/
def municipalCourtJudges (named : AppointedBy) : Norm Post AppointedBy :=
  { source := cantonConstitution "čl. 87"
    scope := fun p => p.court = .municipal ∧ p.office = .judge
    deontic := .duty fun _ by_ => by_ = named }

/-- State law čl. 17 tač. 1 (quoted above). Condition encoded: a judge of any kind, in any court but an entity's constitutional court. -/
def stateLaw : Norm Post AppointedBy :=
  { source := { jurisdiction := .state, rank := .law,
                act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article := "čl. 17 tač. 1" }
    enacted := 20040601
    scope := fun p => p.court ≠ .constitutionalFederation
    deontic := .duty fun _ by_ => by_ = .councilOfBiH }

/-- FBiH Constitution čl. IV.C.4 st. 4 (quoted above). Conditions encoded: a judge in the Federation, not of its Constitutional Court. -/
def federalConstitution : Norm Post AppointedBy :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. IV.C.4 st. 4" }
    scope := fun p => p.court ≠ .constitutionalFederation ∧ p.office = .judge
    deontic := .duty fun _ by_ => by_ = .councilOfBiH }

/-- A vacant post of judge at the cantonal court. -/
def cantonalPost : Post := { court := .cantonal, office := .judge }

/-- A vacant post of judge at a municipal court, say in Travnik. -/
def municipalPost : Post := { court := .municipal, office := .judge }

/-- A post of judge at the cantonal court falls vacant. The canton's Constitution has the Council of the Federation fill it, the state law the Council of
BiH, and one appointment cannot be made by both. -/
theorem conflict : GenuineConflict (cantonalCourtJudges .councilOfFederation) stateLaw :=
  ⟨cantonalPost, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => Court.noConfusion h),
    fun _ ⟨h1, h2⟩ => AppointedBy.noConfusion (h1.symm.trans h2)⟩,
   unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same for a municipal court (čl. 87). -/
theorem conflict_municipal : GenuineConflict (municipalCourtJudges .councilOfFederation) stateLaw :=
  ⟨municipalPost, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => Court.noConfusion h),
    fun _ ⟨h1, h2⟩ => AppointedBy.noConfusion (h1.symm.trans h2)⟩,
   unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same against čl. IV.C.4 st. 4 of the federal Constitution, taken alone (its čl. V.11 tač. 2 has the old name: BIH-0029). -/
theorem conflict_federal : GenuineConflict (cantonalCourtJudges .councilOfFederation) federalConstitution :=
  ⟨cantonalPost, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨fun h => Court.noConfusion h, rfl⟩,
    fun _ ⟨h1, h2⟩ => AppointedBy.noConfusion (h1.symm.trans h2)⟩,
   unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if the name now means the legal successor (state law čl. 91 st. 2), an appointment by the Council of BiH honours all the texts. -/
theorem no_collision_if_successor (p : Post) :
    ¬ Collide (cantonalCourtJudges .councilOfBiH) stateLaw p ∧ ¬ Collide (municipalCourtJudges .councilOfBiH) stateLaw p ∧
      ¬ Collide (cantonalCourtJudges .councilOfBiH) federalConstitution p :=
  ⟨fun ⟨_, _, h⟩ => h .councilOfBiH ⟨rfl, rfl⟩, fun ⟨_, _, h⟩ => h .councilOfBiH ⟨rfl, rfl⟩,
    fun ⟨_, _, h⟩ => h .councilOfBiH ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih3023
