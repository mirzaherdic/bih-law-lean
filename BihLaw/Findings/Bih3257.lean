import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3257: dismissal of the judges of the cantonal and municipal courts in Kanton 10: by consensus of the judges of the higher court (Constitution of the canton čl. 52 st. 1) vs by the High Judicial and Prosecutorial Council (FBiH Constitution čl. V.11 tač. 2, VI.7 tač. 3)

Formalized in MH-2262.

Ustav Hercegbosanske županije, čl. 52 st. 1: 'Suci Županijskog i općinskih sudova bit će u službi do dobi od 70 godina, ukoliko ne daju
ostavku ili budu smijenjeni, i to: a) suci Županijskog suda konsenzusom sudaca Vrhovnog suda Federacije, b) suci općinskih sudova
konsenzusom sudaca Županijskog suda.'

Ustav Federacije Bosne i Hercegovine:
* čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski postupak
  protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom.'
* čl. VI.7 tač. 3: the same words for 'Sudije općinskih sudova'.

Text of the cantonal Constitution: 3/96, transcribed by eye from the scan of the gazette, with the later amendments applied in the corpus; no
official consolidated text of today. No amendment touched the articles used here.

Modelling choices (as BIH-1559 and BIH-1815).
* Situation: a judge of a cantonal or municipal court of the canton is to be dismissed: age, whether the judge has resigned, whether a
  ground the law lays down is established. Conduct: the body whose decision dismisses the judge.
* **Age and resignation** are conditions of čl. 52 st. 1: at 70 or after resigning the judge's service ends without a dismissal.
* **The ground.** 'U skladu sa zakonom' is a condition of the federal norms. Čl. 52 st. 1 names no ground, unlike čl. 63 and 83 of the
  constitution of Hercegovačko-neretvanski kanton, so none is written into the cantonal norms; the witness has one.
* **'Ukoliko ne daju ostavku ili budu smijenjeni, i to: … konsenzusom'** is read as fixing how a judge is dismissed: the judge stays in
  service unless dismissed in the way named. The negation is not repeated before 'budu smijenjeni', but the list that follows says by whom they are dismissed.
* **The federal duty** is taken from tač. 2 and tač. 3, whose 'smjenjuje' covers every judge; čl. V.11 tač. 3 and VI.7 tač. 4 name the
  same body again.
* **A check beside the Council's decision?** Read so that both bodies must agree, the articles can be honoured together
  (`no_collision_if_joint`). The text does not say so: it names no other body.
* Which body the 'Vijeće Federacije' is today (BIH-0029) does not matter: it is none of the bodies the canton's Constitution names. That
  Constitution never mentions the Council.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`). Cantonal constitutions must conform to the federal one
  (Ustav FBiH čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom'): that names the norm to apply, it does not remove the
  defect.
-/

namespace BihLaw.Findings.Bih3257

inductive Court where
  | cantonal
  | municipal
  deriving Repr, DecidableEq

/-- A judge of a court in the canton who is to be dismissed. -/
structure Judge where
  court : Court
  /-- Age in completed years. -/
  age : Nat
  /-- The judge has resigned. -/
  resigned : Bool
  /-- A ground for dismissal laid down by law is established. -/
  legalGround : Bool
  deriving Repr, DecidableEq

/-- The body whose decision dismisses the judge. -/
inductive Body where
  /-- The judges of the Supreme Court of the Federation, by consensus. -/
  | supremeCourtJudges
  /-- The judges of the cantonal court, by consensus. -/
  | cantonalCourtJudges
  /-- The High Judicial and Prosecutorial Council. -/
  | council
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution,
    act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda U-11/97)",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav Hercegbosanske županije čl. 52 st. 1 tač. a (quoted above). Conditions encoded: a judge of the cantonal court, under 70, who has
not resigned. Compliant: dismissed by the judges of the Supreme Court. -/
def cantonalJudge : Norm Judge Body :=
  { source := cantonal "čl. 52 st. 1 tač. a"
    scope := fun j => j.court = .cantonal ∧ j.age < 70 ∧ j.resigned = false
    deontic := .duty fun _ b => b = .supremeCourtJudges }

/-- Ustav Hercegbosanske županije čl. 52 st. 1 tač. b (quoted above). Conditions encoded: a judge of a municipal court, under 70, who has
not resigned. Compliant: dismissed by the judges of the cantonal court. -/
def municipalJudge : Norm Judge Body :=
  { source := cantonal "čl. 52 st. 1 tač. b"
    scope := fun j => j.court = .municipal ∧ j.age < 70 ∧ j.resigned = false
    deontic := .duty fun _ b => b = .cantonalCourtJudges }

/-- Ustav FBiH čl. V.11 tač. 2 (quoted above), 'smjenjuje'. Conditions encoded: a judge of a cantonal court; 'u skladu sa zakonom'.
Compliant: dismissed by the Council. -/
def byCouncilCantonal : Norm Judge Body :=
  { source := federal "čl. V.11 tač. 2"
    scope := fun j => j.court = .cantonal ∧ j.legalGround = true
    deontic := .duty fun _ b => b = .council }

/-- Ustav FBiH čl. VI.7 tač. 3 (quoted above), the same for a judge of a municipal court. -/
def byCouncilMunicipal : Norm Judge Body :=
  { source := federal "čl. VI.7 tač. 3"
    scope := fun j => j.court = .municipal ∧ j.legalGround = true
    deontic := .duty fun _ b => b = .council }

/-- A legal ground to dismiss a judge of the cantonal court, aged 50 and still in service, is established: čl. 52 st. 1 tač. a has the
judges of the Supreme Court do it, čl. V.11 tač. 2 the Council. -/
theorem conflict : GenuineConflict cantonalJudge byCouncilCantonal :=
  ⟨{ court := .cantonal, age := 50, resigned := false, legalGround := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a judge of a municipal court: čl. 52 st. 1 tač. b has the judges of the cantonal court do it, čl. VI.7 tač. 3 the
Council. -/
theorem conflict_municipal : GenuineConflict municipalJudge byCouncilMunicipal :=
  ⟨{ court := .municipal, age := 50, resigned := false, legalGround := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨ha, hb⟩ => Body.noConfusion (ha.symm.trans hb)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A norm of this file read as asking only that its body agree, whoever else must agree too: the conduct is the set of bodies that
have agreed to the dismissal. -/
def asConsent (n : Norm Judge Body) (body : Body) : Norm Judge (Body → Bool) :=
  { source := n.source
    scope := n.scope
    deontic := .duty fun _ agreed => agreed body = true }

/-- Control: read as consents to one joint decision, the articles do not collide, for any bodies; all of them can agree. -/
theorem no_collision_if_joint (a b : Norm Judge Body) (x y : Body) (j : Judge) :
    ¬ Collide (asConsent a x) (asConsent b y) j :=
  fun ⟨_, _, h⟩ => h (fun _ => true) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3257
