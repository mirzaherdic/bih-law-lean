import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1164, cross-check (MH-1236)

Second formalization, written without reading `BihLaw.Findings.Bih1164` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in
`corpus/canton-srednjobosanski/zakon-o-unutarnjim-poslovima/` (3/97 with the amendments to 4/05 applied) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (49/05, 103/21).

**Why both laws govern the employee.** Canton čl. 1 regulates the "radni odnosi, disciplinska odgovornost i stručno
osposobljavanje i usavršavanje djelatnika Ministarstva", every employee. Federal čl. 1 regulates the status of employees
(namještenici) in the administrative bodies "Federacije …, kantona, grada i općina"; čl. 79 told the cantons to repeal
their laws on it. A police official is not a namještenik (čl. 3, 6) and has a law of their own (12/06).

**Readings.**

* Canton čl. 56 is a ban without exception: "ne može se zasnivati bez javnog oglasa".
* The federal law keeps two advertisements apart: the internal one (čl. 21, 22), on the notice boards of all bodies and
  open only to employees already in a state body, and the public one (čl. 23), in three daily newspapers and used only
  if the internal one cannot fill the post. So an internal advertisement is not a "javni oglas". The canton's law does
  not define the term; read as any advertisement made known outside the Ministry, the collision would disappear.
* The choice from the internal list is "prijem u radni odnos" (čl. 22 st. 3), although čl. 21 st. 1 calls the way of
  filling "preuzimanje": the federal text itself makes it an entry into employment, which is what canton čl. 56 is about.
* Trainees (čl. 37 st. 2) and fixed-term employment (čl. 30 st. 7) go by the public advertisement: exceptions here. A
  transfer inside the body (čl. 19) comes first and needs no new employment.

**Priority.** Two legal orders: `unsettled_of_order_ne`. Canton čl. 55 applies the laws on the labour relations of the
canton's administration to the Ministry's employees "ako zakonom nije drugačije propisano"; it makes those general laws
subsidiary to a special provision such as this one, and does not make this article yield. The federal law has a clause of
that kind only for other bodies (čl. 73: "ako posebnim zakonom nije drugačije određeno"; legislative, executive, judicial
bodies and prisons), not for the administrative bodies of čl. 1. `enacted` of the federal law is left unset (the day of
publication of 49/05 is not in the corpus); between two legal orders no date matters.
-/

namespace BihLaw.Findings.Bih1164CrossCheck

open BihLaw

def sbkSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- A vacant post to be filled, and the person considered for it. -/
structure Situation where
  /-- the employer is the SBK Ministry of Internal Affairs, a cantonal administrative body -/
  sbkMinistry : Bool
  /-- the vacant post is a post of a namještenik (federal čl. 3, 6, 7) -/
  employeePost : Bool
  /-- čl. 19: the post is filled by a transfer within the body -/
  internalTransfer : Bool
  /-- čl. 21 st. 1, 2: the head published an internal advertisement for the post -/
  internalAd : Bool
  /-- čl. 21 st. 3: days it stayed open -/
  daysOpen : Nat
  /-- čl. 21 st. 2: the candidate is a namještenik of a state body in the Federation -/
  candidateFromStateBody : Bool
  /-- čl. 22 st. 2: the commission put the candidate on the list of those who meet all conditions -/
  onQualifiedList : Bool
  /-- čl. 37: a person employed for the first time after school -/
  trainee : Bool
  /-- čl. 30: employment for a fixed term -/
  fixedTerm : Bool
  deriving Repr, DecidableEq

/-- What the Ministry does. -/
structure Conduct where
  /-- the candidate is admitted to employment in the Ministry -/
  admitted : Bool
  /-- a public advertisement was published for the post -/
  publicAd : Bool
  deriving Repr, DecidableEq

/-- Canton čl. 56: "Radni odnos u Ministarstvu ne može se zasnivati bez javnog oglasa." Any employment in the Ministry;
a transfer within it founds none. -/
def cantonBan : Norm Situation Conduct :=
  { source := sbkSrc "čl. 56",
    enacted := 19970314,
    scope := fun s => s.sbkMinistry = true ∧ s.internalTransfer = false,
    deontic := .duty fun _ c => c.admitted = true → c.publicAd = true }

/-- Federal čl. 22 st. 3: "Rukovodilac organa državne službe odlučuje o prijemu namještenika u radni odnos sa liste
kandidata koji ispunjavaju sve uvjete internog oglasa", with čl. 21 st. 1 ("prvo se vrši putem preuzimanja namještenika
iz drugog organa državne službe o čemu se objavljuje interni oglas"), st. 2 and 3 (who may apply; at least 10 days) and
čl. 23 st. 1 (a public advertisement only "ako se … ne može popuniti putem internog oglasa"). -/
def federalMayAdmit : Norm Situation Conduct :=
  { source := fbihSrc "čl. 1; čl. 21 st. 1; čl. 22 st. 3; čl. 23 st. 1",
    scope := fun s => s.sbkMinistry = true ∧ s.employeePost = true ∧ s.internalTransfer = false ∧
      s.internalAd = true ∧ 10 ≤ s.daysOpen ∧ s.candidateFromStateBody = true ∧ s.onQualifiedList = true,
    exceptions :=
      [{ source := fbihSrc "čl. 37 st. 2", holds := fun s => s.trainee = true },
       { source := fbihSrc "čl. 30 st. 7", holds := fun s => s.fixedTerm = true }],
    deontic := .permission fun _ c => c.admitted = true ∧ c.publicAd = false }

/-- A namještenik of another cantonal body answers the Ministry's internal advertisement, open for 10 days, for a
permanent post and is on the list of the candidates who meet its conditions. -/
def witness : Situation :=
  { sbkMinistry := true, employeePost := true, internalTransfer := false, internalAd := true, daysOpen := 10,
    candidateFromStateBody := true, onQualifiedList := true, trainee := false, fixedTerm := false }

/-- The two collide wherever the federal permission governs. -/
theorem collide_of (s : Situation) (h : federalMayAdmit.applies s) : Collide federalMayAdmit cantonBan s :=
  ⟨h, Norm.applies_of_no_exceptions rfl ⟨h.1.1, h.1.2.2.1⟩, ⟨true, false⟩, ⟨rfl, rfl⟩,
    fun hc => by have := hc rfl; cases this⟩

theorem witness_applies : federalMayAdmit.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, by decide, rfl, rfl⟩, ?_⟩
  intro e he
  simp [federalMayAdmit] at he
  rcases he with rfl | rfl <;> intro h <;> cases h

theorem unsettled : ¬ Settled federalMayAdmit cantonBan ∧ ¬ Settled cantonBan federalMayAdmit :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- The head of the Ministry admits the namještenik chosen from the internal advertisement's list, no public one having
been published: federal čl. 22 st. 3 allows it, canton čl. 56 forbids it. -/
theorem conflict : GenuineConflict federalMayAdmit cantonBan :=
  ⟨witness, collide_of witness witness_applies, unsettled⟩

/-! ## Control -/

/-- A trainee, admitted only by a public advertisement under the federal law too, is no case of the conflict. -/
theorem no_collision_trainee (s : Situation) (h : s.trainee = true) : ¬ Collide federalMayAdmit cantonBan s :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1164CrossCheck
