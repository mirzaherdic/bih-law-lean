import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1168, cross-check (MH-1236)

Second formalization, written without reading `BihLaw.Findings.Bih1168` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in
`corpus/canton-srednjobosanski/zakon-o-unutarnjim-poslovima/` (3/97 with the amendments to 4/05 applied) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (49/05, 103/21).

**Why both laws govern the employee.** Canton čl. 1 regulates the "radni odnosi, disciplinska odgovornost i stručno
osposobljavanje i usavršavanje djelatnika Ministarstva", every employee. Federal čl. 1 regulates the status of employees
(namještenici) in the administrative bodies "Federacije …, kantona, grada i općina"; čl. 79 told the cantons to repeal
their laws on it. A police official is not a namještenik (čl. 3, 6) and has a law of their own (12/06).

**Readings.**

* Same exam: both laws speak of the one "stručni ispit" a trainee takes as a trainee. Canton čl. 59: "Djelatnici Ministarstva
  u svojstvu pripravnika polažu stručni ispit"; federal čl. 37 st. 3: the trainee's exam "polaže se … prema propisu koji se
  donosi na osnovu člana 32. stav 6". Neither law provides for a second one. If the canton's exam were a separate exam in
  internal affairs, taken besides the federal one, the two could both be honoured; čl. 59 and čl. 79 do not say so.
* "Program i način polaganja" (canton) and "Sadržaj i način polaganja" (federal) are the same subject: what is examined and
  how. Each article gives it to one minister, so the exam is held under that minister's regulation.
* Federal scope: only employees on supplementary tasks of the core activity ("dopunski poslovi osnovne djelatnosti") take
  the exam (čl. 31 st. 1); in a cantonal body, those of secondary and of higher ("više") school (čl. 31 st. 2, 37 st. 3).
* The police trainees of canton čl. 78 are no namještenici and fall outside the federal norm.

**Priority.** Two legal orders: `unsettled_of_order_ne`. Canton čl. 55 applies the laws on the labour relations of the
canton's administration to the Ministry's employees "ako zakonom nije drugačije propisano"; it makes those general laws
subsidiary to a special provision such as this one, and does not make this article yield. The federal law has a clause of
that kind only for other bodies (čl. 73: "ako posebnim zakonom nije drugačije određeno"; legislative, executive, judicial
bodies and prisons), not for the administrative bodies of čl. 1. `enacted` of the federal law is left unset (the day of
publication of 49/05 is not in the corpus); between two legal orders no date matters.
-/

namespace BihLaw.Findings.Bih1168CrossCheck

open BihLaw

def sbkSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The trainee's schooling. -/
inductive Schooling where
  /-- "srednja školska sprema" -/
  | secondary
  /-- "viša školska sprema" -/
  | higher
  | other
  deriving Repr, DecidableEq

/-- A person in the Ministry whose professional exam is to be held. -/
structure Situation where
  /-- employed in the SBK Ministry of Internal Affairs, a cantonal administrative body -/
  sbkMinistry : Bool
  /-- "u svojstvu pripravnika": employed for the first time after school -/
  trainee : Bool
  /-- a namještenik (federal čl. 3, 6) -/
  namjestenik : Bool
  /-- federal čl. 31 st. 1: a post with "dopunski poslovi osnovne djelatnosti" -/
  supplementaryTasks : Bool
  schooling : Schooling
  deriving Repr, DecidableEq

/-- Whose regulation sets the content (programme) and manner of the trainee's exam. -/
inductive Prescriber where
  /-- the minister of internal affairs of the canton (canton čl. 17 st. 1, 59) -/
  | cantonalInteriorMinister
  /-- "federalni ministar pravde" -/
  | federalJusticeMinister
  deriving Repr, DecidableEq

/-- Canton čl. 59: "Djelatnici Ministarstva u svojstvu pripravnika polažu stručni ispit. Program i način polaganja stručnog
ispita propisuje ministar." -/
def cantonMinister : Norm Situation Prescriber :=
  { (fixes (sbkSrc "čl. 59") (fun s : Situation => s.sbkMinistry = true ∧ s.trainee = true)
      Prescriber.cantonalInteriorMinister).toNorm with enacted := 19970314 }

/-- Federal čl. 32 st. 6: "Sadržaj i način polaganja stručnog ispita namještenika iz člana 31. st. 1. i 2. ovog Zakona
uređuje se propisom federalnog ministra pravde"; čl. 37 st. 3: the trainee's exam is taken "prema propisu koji se donosi na
osnovu člana 32. stav 6. ovog Zakona". -/
def federalMinister : Norm Situation Prescriber :=
  (fixes (fbihSrc "čl. 1; čl. 32 st. 6; čl. 37 st. 3")
    (fun s : Situation => s.sbkMinistry = true ∧ s.trainee = true ∧ s.namjestenik = true ∧ s.supplementaryTasks = true ∧
      (s.schooling = .secondary ∨ s.schooling = .higher))
    Prescriber.federalJusticeMinister).toNorm

/-- A trainee of secondary school in the Ministry's administration, a namještenik on administrative-technical tasks. -/
def witness : Situation :=
  { sbkMinistry := true, trainee := true, namjestenik := true, supplementaryTasks := true, schooling := .secondary }

/-- The two collide wherever the federal norm governs. -/
theorem collide_of (s : Situation) (h : federalMinister.applies s) : Collide cantonMinister federalMinister s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h.1.1, h.1.2.1⟩, h, ?_⟩
  intro c ⟨h1, h2⟩
  have h : Prescriber.cantonalInteriorMinister = .federalJusticeMinister := Eq.trans (Eq.symm h1) h2
  cases h

theorem unsettled : ¬ Settled cantonMinister federalMinister ∧ ¬ Settled federalMinister cantonMinister :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- The trainee takes the professional exam: canton čl. 59 has its programme and manner set by the canton's minister of
internal affairs, federal čl. 32 st. 6 and 37 st. 3 by the federal minister of justice. One exam has one of them. -/
theorem conflict : GenuineConflict cantonMinister federalMinister :=
  ⟨witness, collide_of witness (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩), unsettled⟩

/-! ## Control -/

/-- A trainee police officer, no namještenik, takes the exam under the canton's rules only. -/
theorem no_collision_other_trainee (s : Situation) (h : s.namjestenik = false) :
    ¬ Collide cantonMinister federalMinister s := by
  intro ⟨_, hb, _⟩
  have := hb.1.2.2.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih1168CrossCheck
