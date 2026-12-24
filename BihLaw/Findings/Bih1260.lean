import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1260: driving exams in Zapadnohercegovački kanton: carried out by the Ministry of Internal Affairs (ŽZH Zakon o unutarnjim poslovima čl. 2, čl. 3 st. 1, čl. 10) vs by the cantonal authority for education, before its commission (state Zakon o osnovama sigurnosti saobraćaja na putevima čl. 179 st. 1–2)

Formalized in MH-968.

ŽZH Zakon o unutarnjim poslovima (12/03 with 1/04, 16/08, 14/16 and 15/21 applied in this project):
* čl. 2: 'Unutarnji poslovi prema ovom Zakonu su poslovi koji se odnose na: … obavljanje poslova koji se odnose na osobne iskaznice,
  osobno ime, registraciju vozila, polaganje vozačkih ispita, izdavanje vozačkih dozvola i drugih poslova koji se odnose na
  rješavanje u upravnim stvarima koji su ovim Zakonom i drugim propisima stavljeni u ovlasti Ministarstva.'
* čl. 3 st. 1: 'Unutarnje poslove iz članka 2. ovog Zakona obavlja Ministarstvo.' čl. 10 repeats the item among what the Ministry does.

Zakon o osnovama sigurnosti saobraćaja na putevima u BiH (ZOBS):
* čl. 179 st. 1: 'Za poslove provođenja i organiziranja polaganja vozačkog ispita odgovorni su organi entiteta, kantona i Brčko
  Distrikta Bosne i Hercegovine, nadležni za obrazovanje.' St. 2: 'Polaganje vozačkog ispita vrši se pred komisijom koju imenuju
  organi iz stava (1) ovog člana …'.
* čl. 255 st. 1: the competent bodies align their laws within six months; čl. 256 st. 1: applied six months after entry into force.

The question the issue asks first: does 'poslovi koji se odnose na … polaganje vozačkih ispita' mean holding the exam? Read so here:
* The same words introduce identity cards, names, vehicle registration and driving licences, where the Ministry itself does the thing
  named (it issues the card, registers the vehicle), not something beside it.
* The connected task that remains if the exam is taken out, checking the certificate of the exam (ZOBS čl. 179 st. 3) before a licence
  is issued, belongs to 'izdavanje vozačkih dozvola', which the item names separately; the supervision of driving schools has its own
  indent in čl. 10. On the narrow reading 'polaganje vozačkih ispita' would say nothing.
* 'koji su ovim Zakonom i drugim propisima stavljeni u ovlasti Ministarstva' qualifies 'drugih poslova', the other administrative
  matters, not the ones listed by name (čl. 10 sets them apart with a comma: ', i druge poslove … koji su …').
`compatible_if_connected` shows that the narrow reading leaves no collision.

Modelling choices.
* Situation: one driving exam to be held in the canton. Conduct: which body carries it out and organises it, which appoints the
  commission, and which does the connected administrative tasks.
* The cantonal authority for education is another body than the Ministry of Internal Affairs (the canton's pay law 14/26 čl. 52 st. 2
  names the 'Ministarstvo obrazovanja, znanosti, kulture i športa'). ZOBS čl. 9 tač. 37 leaves it to the canton's law which body is
  competent 'za' a field; the interior law does not make the Ministry of Internal Affairs competent for education.
* One exam is carried out by one body. Interior law čl. 3 st. 2 lets the Ministry work 'zajednički s drugim ovlaštenim tijelima na
  način i opseg utvrđen zakonom'; ZOBS provides no joint holding of the exam.
* Čl. 3 st. 2 also says the Ministry acts 'na temelju Ustava i zakona Županije, Federacije, BiH'. That names the basis of its work and
  does not make čl. 3 st. 1 give way; `settled_if_deferring` shows what the opposite reading would give.
* Priority: a cantonal and a state law, two legal orders. The state law is the one to apply; that does not settle the collision.
-/

namespace BihLaw.Findings.Bih1260

open BihLaw

/-- A body of the canton. -/
inductive Authority where
  /-- 'Ministarstvo unutarnjih poslova' -/
  | interiorMinistry
  /-- 'organ kantona nadležan za obrazovanje' -/
  | education
  deriving DecidableEq, Repr

/-- A driving exam a candidate is to take. -/
structure Exam where
  /-- It is to be held in Zapadnohercegovački kanton. -/
  inCanton : Bool
  /-- The interior law is in force (since 8 January 2004). -/
  interiorLawInForce : Bool
  /-- ZOBS is applied (six months after its entry into force, čl. 256 st. 1). -/
  stateLawApplied : Bool
  deriving DecidableEq, Repr

/-- How the exam is handled. -/
structure Handling where
  /-- Who carries out and organises the exam. -/
  carriedOutBy : Authority
  /-- Who appoints the commission before which it is taken. -/
  commissionBy : Authority
  /-- Who does the connected administrative tasks (e.g. checks the certificate of the exam before a licence is issued). -/
  connectedTasksBy : Authority
  deriving DecidableEq, Repr

/-- Interior law čl. 2 (eighth indent) with čl. 3 st. 1 and čl. 10 (quoted above).

Conditions encoded: an exam in the canton while the law is in force. Compliant: the Ministry carries the exam out. -/
def cantonal : Norm Exam Handling :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o unutarnjim poslovima",
        gazette := "Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 (ispravka), 16/08, 14/16, 15/21",
        article := "čl. 2, čl. 3 st. 1, čl. 10" }
    enacted := 20040108
    scope := fun e => e.inCanton = true ∧ e.interiorLawInForce = true
    deontic := .duty fun _ h => h.carriedOutBy = .interiorMinistry }

/-- ZOBS čl. 179 st. 1 and 2 (quoted above).

Conditions encoded: an exam in a canton (here this one) once the law is applied. Compliant: the authority for education carries the
exam out and appoints the commission. -/
def stateLaw : Norm Exam Handling :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26",
        article := "čl. 179 st. 1–2" }
    enacted := 20060208
    scope := fun e => e.inCanton = true ∧ e.stateLawApplied = true
    deontic := .duty fun _ h => h.carriedOutBy = .education ∧ h.commissionBy = .education }

/-- Witness: a candidate living in the canton has finished driving school and applies for the exam today. -/
def witness : Exam := { inCanton := true, interiorLawInForce := true, stateLawApplied := true }

theorem collide : Collide cantonal stateLaw witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h, h', _⟩ => Authority.noConfusion (h.symm.trans h')⟩

/-- The exam of a candidate in the canton: by the interior law the Ministry of Internal Affairs carries it out, by the state law the
authority for education, before the commission it appoints. Two legal orders, no clause giving way: genuine. -/
theorem conflict : GenuineConflict cantonal stateLaw :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The interior law on the reading not followed: the Ministry does only the tasks connected with the exam. -/
def cantonalConnected : Norm Exam Handling :=
  { cantonal with deontic := .duty fun _ h => h.connectedTasksBy = .interiorMinistry }

/-- On that reading both laws are honoured: the authority for education holds the exam, the Ministry checks its certificate. -/
theorem compatible_if_connected (e : Exam) : ¬ Collide cantonalConnected stateLaw e :=
  fun ⟨_, _, h⟩ => h ⟨.education, .education, .interiorMinistry⟩ ⟨rfl, rfl, rfl⟩

/-- The interior law on another reading not followed: čl. 3 st. 2 ('na temelju … zakona … BiH') as giving way to state law. -/
def cantonalDeferring : Norm Exam Handling :=
  { cantonal with yields := fun src => src.jurisdiction = .state }

/-- On that reading the state law prevails expressly and there is no defect. -/
theorem settled_if_deferring : Settled stateLaw cantonalDeferring := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

/-- Control: before the state law was applied (2004 to August 2006) nothing collides. -/
theorem no_collision_before (e : Exam) (h : e.stateLawApplied = false) : ¬ Collide cantonal stateLaw e :=
  fun ⟨_, hs, _⟩ => Bool.noConfusion (h.symm.trans hs.1.2)

end BihLaw.Findings.Bih1260
