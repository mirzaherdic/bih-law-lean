import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1035: who pays for examinations in preschool institutions of Bosansko-podrinjski kanton Goražde (Zakon o predškolskom odgoju i obrazovanju čl. 66 st. 3–4) vs the health ministry or institutions secure the examinations (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 45 tač. e–f): no collision

Rejected in MH-915.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 45: 'Nadležno
ministarstvo za zdravlje i/ili institucije, u skladu s odgovarajućim zakonima entiteta, kantona i Brčko Distrikta,
osiguravaju: a) finansiranje preventivnih programa i programa zaštite i unapređivanja zdravlja djece, b) plaće ljekara, …
e) sanitarne preglede svih zaposlenih i f) preglede djece pred upis u predškolsku ustanovu.'

Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 15/09, 7/14; 7/14 did not touch the article), čl. 66 st. 1: the ministry for social policy and health
'osigurava u skladu sa Zakonom o zdravstvenom osiguranju i Zakonom o zdravstvenoj zaštiti: … b) redovno provođenje
sanitarnih pregleda zaposlenih, c) zdravstvene preglede djece u zdravstvenim ustanovama primarne zdravstvene zaštite pred
upis u predškolsku ustanovu, …'. st. 3: 'Finansijska sredstva za sanitarne preglede zaposlenih u smislu tačke b) stava 1
ovog člana … osigurat će osnivač.' st. 4: 'za djecu koja imaju obavezu uključivanja u predškolsku ustanovu (obavezni
predškolski odgoj i obrazovanje) troškove zdravstvenog pregleda snosi Ministartsvo za obrazovanje, a za ostalu djecu
sredstva obezbijeđuje korisnik usluga.'

The question is what 'osiguravaju … preglede' asks (`Reading`).
* `Reading.provision`, taken here: the health side sees to it that the examinations are carried out; who bears their
  cost is not said. Reasons: (1) the part on financing names money where it means money: tač. a of the same article
  'finansiranje', tač. b 'plaće', čl. 42 'Sredstva … osiguravaju korisnici usluga', čl. 44 'sufinansira dio troškova',
  čl. 46 'osiguravaju se sredstva', čl. 47 'finansira se'; tač. e and f name the examinations themselves. The same verb
  stands before things that are done and not paid out ('evaluaciju predškolskih programa rada', čl. 43 tač. d). (2) The
  examinations are secured 'u skladu s odgovarajućim zakonima … kantona', so how it is done is for those laws. (3) The
  cantonal article takes over the same duty with the same verb (st. 1 tač. b–c) and then divides the cost (st. 3–4),
  which shows the verb is used in this field for provision apart from cost.
* `Reading.cost`: the health side also bears the cost. The article's place in the part on financing speaks for it.
  `cost_reading_collides` records that the texts would then clash. The words 'u skladu s' are not encoded as a clause
  yielding to cantonal law (as in BIH-0416 and BIH-0853); they count only as a reason for the first reading.
* A duty silent on cost gives nobody a right to a free examination and forbids no division of the cost.
-/

namespace BihLaw.Findings.Bih1035

/-- An examination to be made in connection with a preschool institution of the canton. -/
inductive Examination where
  /-- a sanitary examination of an employee (framework tač. e; BPK čl. 66 st. 1 tač. b, st. 3) -/
  | staff
  /-- of a child enrolled for the compulsory year before school (framework tač. f; BPK st. 4) -/
  | childCompulsory
  /-- of any other child before enrolment (framework tač. f; BPK st. 4) -/
  | childOther
  deriving Repr, DecidableEq

inductive Party where
  /-- the health ministry or the (health) institutions of framework čl. 45 -/
  | healthSide
  | educationMinistry
  | founder
  | user
  deriving Repr, DecidableEq

/-- Who sees to it that the examination is carried out, and who bears its cost. -/
structure Conduct where
  provider : Party
  payer : Party
  deriving Repr

inductive Reading where
  | provision
  | cost
  deriving Repr, DecidableEq

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14",
    article := article }

/-- 88/07 čl. 45 tač. e–f. Conditions encoded: a sanitary examination of an employee or an examination of a child before
enrolment (the whole situation type). Compliant: the health side provides it; on the cost reading it also pays. -/
def framework (r : Reading) : Norm Examination Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07",
        article := "čl. 45 tač. e–f" }
    scope := fun _ => True
    deontic := .duty fun _ c =>
      match r with
      | .provision => c.provider = .healthSide
      | .cost => c.provider = .healthSide ∧ c.payer = .healthSide }

/-- BPK čl. 66 st. 3. Conditions encoded: a sanitary examination of an employee. Compliant: the founder pays. -/
def staffCost : Norm Examination Conduct :=
  { source := bpkSource "čl. 66 st. 3"
    scope := fun e => e = .staff
    deontic := .duty fun _ c => c.payer = .founder }

/-- BPK čl. 66 st. 4. Conditions encoded: an examination of a child for enrolment. Compliant: the education ministry pays
for a child in the compulsory year, the user of services for any other. -/
def childCost : Norm Examination Conduct :=
  { source := bpkSource "čl. 66 st. 4"
    scope := fun e => e ≠ .staff
    deontic := .duty fun e c =>
      (e = .childCompulsory → c.payer = .educationMinistry) ∧ (e = .childOther → c.payer = .user) }

/-- The health side has the employee examined and the founder pays: both are honoured. -/
theorem no_collision_staff (e : Examination) : ¬ Collide (framework .provision) staffCost e :=
  fun ⟨_, _, h⟩ => h { provider := .healthSide, payer := .founder } ⟨rfl, rfl⟩

/-- The health side has the child examined and the payer of čl. 66 st. 4 pays: both are honoured. -/
theorem no_collision_child (e : Examination) : ¬ Collide (framework .provision) childCost e := by
  intro ⟨_, _, h⟩
  cases e with
  | staff =>
    exact h { provider := .healthSide, payer := .user }
      ⟨rfl, ⟨fun h => Examination.noConfusion h, fun h => Examination.noConfusion h⟩⟩
  | childCompulsory =>
    exact h { provider := .healthSide, payer := .educationMinistry }
      ⟨rfl, ⟨fun _ => rfl, fun h => Examination.noConfusion h⟩⟩
  | childOther =>
    exact h { provider := .healthSide, payer := .user }
      ⟨rfl, ⟨fun h => Examination.noConfusion h, fun _ => rfl⟩⟩

/-- The candidate's pair (čl. 66 st. 4) is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict (framework .provision) childCost :=
  fun ⟨e, h⟩ => no_collision_child e h.1

/-- Nor is its second half, the examinations of staff (čl. 66 st. 3). -/
theorem not_genuine_staff : ¬ GenuineConflict (framework .provision) staffCost :=
  fun ⟨e, h⟩ => no_collision_staff e h.1

/-- On the reading not taken, that the health side must also bear the cost, the texts clash: for a child of two enrolled
in a kindergarten the health side and the user would each have to pay. -/
theorem cost_reading_collides : Collide (framework .cost) childCost .childOther :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (fun h => Examination.noConfusion h),
    fun _ ⟨h1, h2⟩ => Party.noConfusion (h1.2.symm.trans (h2.2 rfl))⟩

end BihLaw.Findings.Bih1035
