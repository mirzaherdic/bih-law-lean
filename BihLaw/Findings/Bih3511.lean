import BihLaw.Defeasible

/-!
# BIH-3511: who appoints and dismisses the judges of the cantonal and municipal courts in Bosansko-podrinjski kanton: the Council of the Federation (Constitution of the canton čl. 45, 57 st. 3) vs the Council of Bosnia and Herzegovina (FBiH Constitution čl. IV.C.4 st. 4; Zakon o VSTV BiH čl. 17 tač. 1)

Formalized in MH-2427, as its twin BIH-3023 (Srednjobosanski kanton).

Ustav Bosansko-podrinjskog kantona Goražde (amendments of 5/03):
* čl. 45 st. 1: 'Sudije Kantonalnog suda, uključujući i predsjednika suda, odabira, imenuje, provodi disciplinski postupak i smjenjuje Visoko sudsko i
  tužilačko vijeće Federacije u skladu sa Zakonom.'
* čl. 57 st. 3: the same for 'Sudije općinskih sudova, uključujući i predsjednike sudova'.
* čl. 39 st. 2 has the full name: 'Visoko sudsko i tužilačko vijeće Federacije Bosne i Hercegovine'. Čl. 2 fixes 'Federacija' for the Federation.

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (in force 1. 6. 2004):
* čl. 17 tač. 1: the Council 'imenuje sudije, uključujući predsjednike sudova, sudije porotnike i dodatne sudije u sve sudove na državnom, entitetskom,
  kantonalnom, okružnom, osnovnom i općinskom nivou …, sa izuzetkom ustavnih sudova entitetâ'.
* čl. 17 tač. 4: it 'vodi disciplinske postupke, utvrđuje disciplinsku odgovornost i izriče disciplinske mjere sudijama'; čl. 88 st. 1 tač. e: the mandate ends
  'u slučaju njegovog razrješenja od strane Vijeća kao rezultat disciplinskog postupka'. Čl. 18 tač. f: its courts include the cantonal and municipal ones.
* čl. 91 st. 1 abolishes the councils of the time, that of the Federation among them; st. 2: 'Vijeće je pravni sljednik bivših Visokih sudskih i tužilačkih
  vijeća iz stava (1) ovog člana.'

Ustav Federacije BiH čl. IV.C.4 st. 4: 'Visoko sudsko i tužilačko vijeće Bosne i Hercegovine, kao tijelo na državnom nivou, …', with 'imenovanje, vođenje
disciplinskog postupka protiv i smjenjivanja sudija, osim sudija Ustavnog suda Federacije'.

**The reading that decides.** Whom do čl. 45 and 57 name today?
* As written (`conflict`): the Council of the Federation. Čl. 91 st. 2 makes the new Council successor of the abolished bodies; it does not say that their
  name in other acts now means the new one, and a state law does not change the words of a canton's constitution.
* As a name that has passed to the successor: all the texts name one body and nothing collides (`no_collision_if_successor`).

Modelling choices.
* Situation: a judge's post on which a decision is to be made, an appointment or a dismissal in disciplinary proceedings. Conduct: whose decision it is; one
  decision is made by one body.
* 'U skladu sa Zakonom' governs how the Council decides, not who decides.
* The state law's rules on the other ends of a mandate (čl. 88 st. 1 a–d, f, g) are no dismissal and are left out.
* Čl. 93 of the state law ends provisions of *laws*; a constitution is not named, so no exception is written. Different legal orders: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih3511

open BihLaw

inductive Court where
  /-- The cantonal court in Goražde. -/
  | cantonal
  /-- The municipal court in Goražde. -/
  | municipal
  /-- The Constitutional Court of the Federation. -/
  | constitutionalFederation
  /-- Any other court in the Federation. -/
  | otherInFederation
  deriving Repr, DecidableEq

inductive Decision where
  | appointment
  /-- Dismissal as the result of disciplinary proceedings. -/
  | dismissal
  deriving Repr, DecidableEq

/-- A decision to be made on a judge's (or court president's) post in a court of the Federation. -/
structure Post where
  court : Court
  decision : Decision
  deriving Repr, DecidableEq

/-- Whose decision it is. -/
inductive DecidedBy where
  | councilOfFederation
  | councilOfBiH
  | otherBody
  deriving Repr, DecidableEq

def cantonConstitution (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution, act := "Ustav Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04",
    article }

def councilLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- Čl. 45 st. 1 (quoted above). Condition encoded: a judge or the president of the cantonal court; both decisions. `named` is the body the words mean. -/
def cantonalCourtJudges (named : DecidedBy) : Norm Post DecidedBy :=
  { source := cantonConstitution "čl. 45 st. 1"
    scope := fun p => p.court = .cantonal
    deontic := .duty fun _ by_ => by_ = named }

/-- Čl. 57 st. 3 (quoted above). Condition encoded: a judge or a president of a municipal court; both decisions. -/
def municipalCourtJudges (named : DecidedBy) : Norm Post DecidedBy :=
  { source := cantonConstitution "čl. 57 st. 3"
    scope := fun p => p.court = .municipal
    deontic := .duty fun _ by_ => by_ = named }

/-- State law čl. 17 tač. 1 (quoted above). Conditions encoded: an appointment, in any court but an entity's constitutional court. -/
def stateAppoints : Norm Post DecidedBy :=
  { source := councilLaw "čl. 17 tač. 1"
    enacted := 20040601
    scope := fun p => p.court ≠ .constitutionalFederation ∧ p.decision = .appointment
    deontic := .duty fun _ by_ => by_ = .councilOfBiH }

/-- State law čl. 17 tač. 4 with čl. 88 st. 1 tač. e (quoted above). Conditions encoded: a dismissal in disciplinary proceedings, in any court but an
entity's constitutional court (čl. 18 tač. c leaves those only the powers of čl. 17 tač. 3). -/
def stateDismisses : Norm Post DecidedBy :=
  { source := councilLaw "čl. 17 tač. 4, čl. 88 st. 1 tač. e"
    enacted := 20040601
    scope := fun p => p.court ≠ .constitutionalFederation ∧ p.decision = .dismissal
    deontic := .duty fun _ by_ => by_ = .councilOfBiH }

/-- FBiH Constitution čl. IV.C.4 st. 4 (quoted above). Condition encoded: a judge in the Federation, not of its Constitutional Court; both decisions. -/
def federalConstitution : Norm Post DecidedBy :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. IV.C.4 st. 4" }
    scope := fun p => p.court ≠ .constitutionalFederation
    deontic := .duty fun _ by_ => by_ = .councilOfBiH }

/-- A post of judge at the cantonal court falls vacant. The canton's Constitution has the Council of the Federation fill it, the state law the Council of
BiH, and one appointment cannot be made by both. -/
theorem conflict : GenuineConflict (cantonalCourtJudges .councilOfFederation) stateAppoints :=
  ⟨{ court := .cantonal, decision := .appointment },
   ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨fun h => Court.noConfusion h, rfl⟩,
    fun _ ⟨h1, h2⟩ => DecidedBy.noConfusion (h1.symm.trans h2)⟩,
   unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same for the municipal court (čl. 57 st. 3). -/
theorem conflict_municipal : GenuineConflict (municipalCourtJudges .councilOfFederation) stateAppoints :=
  ⟨{ court := .municipal, decision := .appointment },
   ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨fun h => Court.noConfusion h, rfl⟩,
    fun _ ⟨h1, h2⟩ => DecidedBy.noConfusion (h1.symm.trans h2)⟩,
   unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same for the dismissal of a judge of the cantonal court in disciplinary proceedings. -/
theorem conflict_dismissal : GenuineConflict (cantonalCourtJudges .councilOfFederation) stateDismisses :=
  ⟨{ court := .cantonal, decision := .dismissal },
   ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨fun h => Court.noConfusion h, rfl⟩,
    fun _ ⟨h1, h2⟩ => DecidedBy.noConfusion (h1.symm.trans h2)⟩,
   unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same against čl. IV.C.4 st. 4 of the federal Constitution, taken alone (its čl. V.11 tač. 2 and VI.7 tač. 3 have the old name: BIH-0029). -/
theorem conflict_federal : GenuineConflict (cantonalCourtJudges .councilOfFederation) federalConstitution :=
  ⟨{ court := .cantonal, decision := .appointment },
   ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (fun h => Court.noConfusion h),
    fun _ ⟨h1, h2⟩ => DecidedBy.noConfusion (h1.symm.trans h2)⟩,
   unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if the name now means the legal successor (state law čl. 91 st. 2), a decision of the Council of BiH honours all the texts. -/
theorem no_collision_if_successor (p : Post) :
    ¬ Collide (cantonalCourtJudges .councilOfBiH) stateAppoints p ∧ ¬ Collide (municipalCourtJudges .councilOfBiH) stateAppoints p ∧
      ¬ Collide (cantonalCourtJudges .councilOfBiH) stateDismisses p ∧ ¬ Collide (municipalCourtJudges .councilOfBiH) stateDismisses p ∧
      ¬ Collide (cantonalCourtJudges .councilOfBiH) federalConstitution p :=
  ⟨fun ⟨_, _, h⟩ => h .councilOfBiH ⟨rfl, rfl⟩, fun ⟨_, _, h⟩ => h .councilOfBiH ⟨rfl, rfl⟩,
    fun ⟨_, _, h⟩ => h .councilOfBiH ⟨rfl, rfl⟩, fun ⟨_, _, h⟩ => h .councilOfBiH ⟨rfl, rfl⟩,
    fun ⟨_, _, h⟩ => h .councilOfBiH ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih3511
