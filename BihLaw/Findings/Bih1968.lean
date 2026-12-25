import BihLaw.Defeasible

/-!
# BIH-1968: entrusting municipal tasks to a local community in Unsko-sanski kanton: only on the mayor's proposal (USK čl. 45 st. 1) vs by a decision of the council (FBiH 49/06 čl. 30)

Formalized in MH-1408. Federal law: Službene novine Federacije BiH 49/06, in force on 7. 9. 2006. Cantonal law: Službeni glasnik Unsko-sanskog kantona 8/11, in force on 28. 5. 2011.

Modelling choices.
* Situation: a task of the municipality's own sphere that the council wants to entrust to a local community. Conduct: the act by which it is entrusted.
* The cantonal article covers 'određeni stručni poslovi' of direct interest for citizens' rights and duties, with examples (delivering data for the payment of
  communal fees, keeping certain records); the federal one covers every task of the own sphere. The conflict needs a task of the narrower class
  (`no_collision_other_task`), so the witness is the first cantonal example.
* 'a na prijedlog načelnika' is read as a condition of the decision: without it the clause would do nothing, since the mayor may propose any decision anyway
  (49/06 čl. 15 st. 1 alineja 4, USK čl. 27). If it only described the usual course, nothing would collide (`no_collision_if_usual_course`).
* The federal power has one condition besides the council's decision, the funds. A cantonal condition that lets the mayor stop the decision forbids part of what
  the federal law allows. That the canton may only be filling in the procedure is the doubt kept in the finding.
* Both are laws, of two legal orders. The cantonal law is later than 49/06, so čl. 58 st. 4 of 49/06, which ended contrary cantonal provisions on its entry into
  force, does not reach it.
-/

namespace BihLaw.Findings.Bih1968

open BihLaw

structure Task where
  /-- a task of the municipality's own sphere ('izvorni', 'samoupravni djelokrug') -/
  ownSphere : Bool
  /-- a 'stručni posao' of direct interest for the rights and duties of citizens (USK čl. 45 st. 1) -/
  professional : Bool
  deriving Repr

/-- How the task is entrusted. -/
structure Entrusting where
  councilDecision : Bool
  mayorProposed : Bool
  fundsSecured : Bool
  deriving DecidableEq, Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article }

/-- 49/06 čl. 30: "Odlukom vijeća jedinice lokalne samouprave može se svim ili pojedinim mjesnim zajednicama povjeriti obavljanje određenih poslova iz
izvornog djelokruga lokalne samouprave, uz osiguranje za to potrebnih sredstava." -/
def councilMay : Norm Task Entrusting :=
  { source := fbih "čl. 30"
    enacted := 20060907
    scope := fun t => t.ownSphere = true
    deontic := .permission fun _ e => e.councilDecision = true ∧ e.fundsSecured = true }

/-- USK čl. 45 st. 1: "Posebnom odlukom vijeća, a na prijedlog načelnika, mogu se na mjesnu zajednicu prenijeti određeni stručni poslovi iz samoupravnog
djelokruga jedinice lokalne samouprave, a koji su od neposrednog interesa za prava i obaveze građana, kao što su: dostavljanje podataka za plaćanje komunalnih
naknada …". St. 2: the funds are secured in the municipality's budget. Read as what such a transfer must satisfy. -/
def onProposal : Norm Task Entrusting :=
  { source := canton "čl. 45 st. 1, 2"
    enacted := 20110528
    scope := fun t => t.ownSphere = true ∧ t.professional = true
    deontic := .duty fun _ e => e.councilDecision = true ∧ e.mayorProposed = true ∧ e.fundsSecured = true }

theorem collide {t : Task} (ho : t.ownSphere = true) (hp : t.professional = true) : Collide councilMay onProposal t :=
  ⟨Norm.applies_of_no_exceptions rfl ho, Norm.applies_of_no_exceptions rfl ⟨ho, hp⟩,
    ⟨true, false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.false_ne_true h.2.1⟩

def witness : Task := { ownSphere := true, professional := true }

/-- The witness in words: on a councillor's proposal and with the funds in the budget, the council decides that a local community delivers the data for the payment
of communal fees. The mayor has not proposed it. The federal law allows the decision; the cantonal law does not. -/
theorem conflict : GenuineConflict councilMay onProposal :=
  ⟨witness, collide rfl rfl, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Other tasks of the own sphere are outside the cantonal article. -/
theorem no_collision_other_task {t : Task} (h : t.professional = false) : ¬ Collide councilMay onProposal t :=
  fun hc => Bool.false_ne_true (h.symm.trans hc.2.1.1.2)

/-- The reading not taken: the proposal is the usual course, not a condition. -/
def usualCourse : Norm Task Entrusting :=
  { onProposal with deontic := .duty fun _ e => e.councilDecision = true ∧ e.fundsSecured = true }

theorem no_collision_if_usual_course (t : Task) : ¬ Collide councilMay usualCourse t :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp


end BihLaw.Findings.Bih1968
