import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1815: dismissal of the judges of the cantonal and municipal courts in Hercegovačko-neretvanski kanton: by consensus of the judges of the higher court or by the Bosniak and Croat deputies (Ustav HNK čl. 63 st. 1, 83 st. 1) vs by the High Judicial and Prosecutorial Council (Ustav Federacije BiH čl. V.11 tač. 2, 3, VI.7 tač. 3, 4)

Formalized in MH-1333.

Ustav Hercegovačko-neretvanskog kantona:
* čl. 63 st. 1: 'Sudije kantonalnih sudova biće u službi do dobi od 70 godina, ukoliko ne podnesu ostavku, ili ne budu smijenjeni, iz
  razloga propisanih zakonom, konsenzusom sudija Vrhovnog suda Federacije, odnosno većinom glasova bošnjačkih i hrvatskih poslanika u
  Skupštini Kantona.'
* čl. 83 st. 1: 'Općinske sudije biće u službi do dobi od 70 godina života, osim ako ne podnesu ostavku ili ne budu u skladu sa zakonom
  smijenjeni konsenzusom sudija suda Kantona.'

Ustav Federacije Bosne i Hercegovine:
* čl. V.11 tač. 2: 'Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski postupak
  protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom.'
* čl. V.11 tač. 3: 'Sudije kantonalnih sudova, osim sudija u rezervi, imenuju se doživotno, osim ako ne podnesu ostavku, ako se ne
  penzionišu ili ne budu s razlogom smijenjeni od strane Visokog sudskog i tužilačkog vijeća u skladu sa zakonom Federacije.'
* čl. VI.7 tač. 3 and 4: the same for 'Sudije općinskih sudova' (tač. 4: 'smijenjeni od strane Visokog sudskog i tužilačkog vijeća u
  skladu sa zakonom').

Text of the cantonal Constitution: the Assembly's retyped copy with its amendments applied in the corpus, not the gazette pages; the issue
of Amendments XIII to XVIII (2. 8. 2021) is not confirmed.

Modelling choices.
* Situation: a judge of a cantonal or municipal court of the canton is to be dismissed; whether a ground the law lays down is
  established. Conduct: the body whose decision dismisses the judge.
* **The ground** ('iz razloga propisanih zakonom', 'u skladu sa zakonom') is a condition of all four norms: without one nobody dismisses.
* **'Odnosno' in čl. 63 st. 1** is read as 'or': either the consensus of the judges of the Supreme Court or the majority of the Bosniak
  and Croat deputies honours it. This is the reading easiest to comply with; if both were needed the clash would only be sharper.
* **The federal duty** is taken from tač. 2 (tač. 3 of čl. VI.7), whose 'smjenjuje' covers every judge; tač. 3 (tač. 4) names the same body
  again, for all but reserve judges.
* **A check beside the Council's decision?** Read so that both bodies must agree, the cantonal articles can be honoured together with the
  federal ones (`no_collision_if_joint`). The text does not say so: the judge is 'smijenjen konsenzusom sudija', with no word of another body.
* Unlike the constitution of Zapadnohercegovački kanton (BIH-1559), this one never names the Council, so there is no pair inside it.
  Which body the 'Vijeće Federacije' is today (BIH-0029) does not matter: it is none of the cantonal articles' bodies.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`). Cantonal constitutions must conform to the federal one
  (Ustav FBiH čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom'): that names the norm to apply, it does not remove the
  defect.
-/

namespace BihLaw.Findings.Bih1815

inductive Court where
  | cantonal
  | municipal
  deriving Repr, DecidableEq

/-- A judge of a court in the canton who is to be dismissed. -/
structure Judge where
  court : Court
  /-- A ground for dismissal laid down by law is established. -/
  legalGround : Bool
  deriving Repr, DecidableEq

/-- The body whose decision dismisses the judge. -/
inductive Body where
  /-- The judges of the Supreme Court of the Federation, by consensus. -/
  | supremeCourtJudges
  /-- The Bosniak and Croat deputies in the Assembly of the canton, by majority. -/
  | deputies
  /-- The judges of the cantonal court, by consensus. -/
  | cantonalCourtJudges
  /-- The High Judicial and Prosecutorial Council. -/
  | council
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav HNK čl. 63 st. 1 (quoted above). Conditions encoded: a judge of the cantonal court; a ground laid down by law. Compliant:
dismissed by the judges of the Supreme Court or by the deputies. -/
def cantonalJudge : Norm Judge Body :=
  { source := cantonal "čl. 63 st. 1"
    scope := fun j => j.court = .cantonal ∧ j.legalGround = true
    deontic := .duty fun _ b => b = .supremeCourtJudges ∨ b = .deputies }

/-- Ustav HNK čl. 83 st. 1 (quoted above). Conditions encoded: a judge of a municipal court; dismissal in accordance with the law.
Compliant: dismissed by the judges of the cantonal court. -/
def municipalJudge : Norm Judge Body :=
  { source := cantonal "čl. 83 st. 1"
    scope := fun j => j.court = .municipal ∧ j.legalGround = true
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

/-- A legal ground to dismiss a judge of the cantonal court is established: čl. 63 st. 1 has the judges of the Supreme Court or the
deputies do it, čl. V.11 tač. 2 the Council. -/
theorem conflict : GenuineConflict cantonalJudge byCouncilCantonal :=
  ⟨{ court := .cantonal, legalGround := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨ha, hb⟩ => ha.elim (fun h => Body.noConfusion (h.symm.trans hb)) (fun h => Body.noConfusion (h.symm.trans hb))⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A legal ground to dismiss a judge of a municipal court is established: čl. 83 st. 1 has the judges of the cantonal court do it, čl.
VI.7 tač. 3 the Council. -/
theorem conflict_municipal : GenuineConflict municipalJudge byCouncilMunicipal :=
  ⟨{ court := .municipal, legalGround := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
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

end BihLaw.Findings.Bih1815
