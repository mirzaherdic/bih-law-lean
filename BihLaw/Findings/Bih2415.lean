import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2415: a USK police officer with a final security obstacle: the director may declare the officer surplus (KU čl. 21 st. 1 c, st. 2) vs a surplus only from reorganisation or less work, and the employment ends (ZPS čl. 68 st. 1, 122 st. 1 i)

Formalized in MH-1826.

Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije … i Sindikata policijskih službenika … (Službeni glasnik Unsko-sanskog
kantona 13/24; "KU"), čl. 21:
* st. 1: 'Prekobrojnost policijskih službenika nastaje u slučajevima: a) smanjenja obima posla policijskog organa; b) reorganizacije policijskog organa; c) kada je
  konačnom odlukom nadležnog organa utvrđeno postojanje sigurnosne smetnje za pristup tajnim podacima …'
* st. 2: 'Direktor Uprave policije može rješenjem proglasiti policijskog službenika prekobrojnim u slučajevima iz stava (1) ovog člana samo onda kada taj policijski
  službenik ne može biti interno premješten …'
* st. 3: 'Policijski službenik koji je proglašen prekobrojnim može biti premješten unutar policijskog organa uz vlastiti pristanak i na upražnjeno radno mjesto za koje je
  predviđen niži čin.' Čl. 35: five or ten salaries for an officer dismissed 'u slučaju prekobrojnosti'.

Zakon o policijskim službenicima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst; "ZPS"):
* čl. 68 st. 1: 'Višak policijskih službenika može se pojaviti isključivo u slučaju reorganizacije ili smanjenja obima posla policijskog organa.'
* čl. 122 st. 1: 'Radni odnos policijskog službenika prestaje u sljedećim slučajevima: … i) osobe kojima je konačnom odlukom nadležnog organa utvrđeno postojanje sigurnosne
  smetnje za pristup tajnim podacima u skladu sa Zakonom o zaštiti tajnih podataka'. Tač. f is a ground of its own: 'proglašen viškom u skladu sa članom 68.'
* čl. 97 st. 1: agreements apply to police officers 'ukoliko nije drugačije određeno ovim Zakonom'.
* čl. 97 st. 2: 'Ukoliko je neko pravo iz radnog odnosa drugačije uređeno ovim Zakonom, kolektivnim ugovorom ili Zakonom o radu primjenjuje se za policijskog službenika
  najpovoljnije pravo.'

**The question that decides the finding: does čl. 97 st. 2 reach this case?** The text does not say; it is the open term `aRightFromEmployment`, written as an exception to
the law's two provisions, which then leave the case to the agreement.
* For it: the officer has a right 'na stalni radni odnos' (čl. 39 a); by the agreement the officer can keep the employment on another post, or gets severance; by the law neither.
  Severance was held to be such a right in BIH-0392. The agreement is the more favourable one.
* Against it: when a surplus arises and when the employment ends are conditions for the employer's act, not a right given in two sizes; čl. 39 a gives the permanent employment only
  'ako nije drugačije regulirano ovim Zakonom', and čl. 122 regulates it; čl. 68 says 'isključivo'; and a clause that reached every ground of termination would leave little of čl. 97
  st. 1. BIH-0392 differs: there the law itself gave the right, in two amounts.
Neither side is decisive. `conflict` and `conflict_end` take 'not reached' as a hypothesis; `not_genuine_if_right` proves the other side. BIH-1759 rests on the same question.

Čl. 97 st. 1 names the norm to apply and leaves the lower rule in the text as one that collides (`docs/method/conflicts.md`, "A collective agreement against a law"); read as an
exception it removes the collision (`not_genuine_if_excluded`).

Modelling choices.
* Situation: an officer of the canton while KU applies, what the final decision says, whether the police body is reorganised or has less work, whether an internal transfer is possible,
  and whether a vacant post exists to which the officer agrees to be moved.
* 'Višak' and 'prekobrojnost' are one thing: KU čl. 35 pays 'u slučaju prekobrojnosti' by the salary received 'kada je proglašen viškom'.
* 'Može se pojaviti isključivo' forbids declaring an officer surplus on another ground. If it only described the surplus of čl. 68 and left room for another, `conflict` would fail, but
  not `conflict_end`, which rests on čl. 122 alone.
-/

namespace BihLaw.Findings.Bih2415

open BihLaw

/-- A police officer of Unsko-sanski kanton while the agreement applies. -/
structure Officer where
  /-- a final decision found a security obstacle to access to secret data -/
  finalObstacle : Bool
  /-- 'reorganizacija policijskog organa' -/
  reorganisation : Bool
  /-- 'smanjenje obima posla policijskog organa' -/
  lessWork : Bool
  /-- the officer can be transferred internally (ZPS čl. 64) -/
  internalTransferPossible : Bool
  /-- a vacant post in the police body, also of a lower rank, to which the officer agrees to be moved (KU čl. 21 st. 3) -/
  agreedVacantPost : Bool
  deriving DecidableEq, Repr

/-- What the director of the Police Administration does. -/
structure Act where
  declaresSurplus : Bool
  movesToVacantPost : Bool
  employmentEnds : Bool
  deriving DecidableEq, Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24", article }

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article }

/-- ZPS čl. 97 st. 2. Held to be met when being treated as surplus after a security obstacle, and not simply losing the employment, is such a right. -/
def aRightFromEmployment : OpenTerm Officer :=
  { term := "neko pravo iz radnog odnosa"
    source := zpsSource "čl. 97 st. 2"
    decidedBy := "the Police Board (ZPS čl. 124) and the court deciding on the end of the officer's employment"
    why := "the law does not say whether the grounds on which a surplus arises and the employment ends are a right from employment, or only what an officer \
receives" }

/-- Čl. 97 st. 2 as an exception to a provision of the law, where the agreement gives the more favourable right. -/
def mostFavourable : Exception Officer := { source := zpsSource "čl. 97 st. 2", holds := aRightFromEmployment.Holds }

/-- KU čl. 21 st. 1 and 2 (quoted above).

Conditions: one of the three cases of st. 1; no internal transfer possible. Allowed: declaring the officer surplus. -/
def agreementSurplus : Norm Officer Act :=
  { source := kuSource "čl. 21 st. 1 tač. c, st. 2"
    enacted := 20240402
    scope := fun o => (o.lessWork = true ∨ o.reorganisation = true ∨ o.finalObstacle = true) ∧ o.internalTransferPossible = false
    deontic := .permission fun _ a => a.declaresSurplus = true }

/-- ZPS čl. 68 st. 1 (quoted above).

Conditions: neither a reorganisation nor less work. Compliant: the officer is not declared surplus. Exception: čl. 97 st. 2 (open term). -/
def lawSurplusOnly : Norm Officer Act :=
  { source := zpsSource "čl. 68 st. 1"
    scope := fun o => o.reorganisation = false ∧ o.lessWork = false
    exceptions := [mostFavourable]
    deontic := .duty fun _ a => a.declaresSurplus = false }

/-- KU čl. 21 st. 3 with st. 1 and 2 (quoted above): the officer declared surplus may be moved to the vacant post, and stays employed.

Conditions: as `agreementSurplus`, and a vacant post to which the officer agrees. -/
def agreementMove : Norm Officer Act :=
  { source := kuSource "čl. 21 st. 3"
    enacted := 20240402
    scope := fun o => agreementSurplus.scope o ∧ o.agreedVacantPost = true
    deontic := .permission fun _ a => a.declaresSurplus = true ∧ a.movesToVacantPost = true ∧ a.employmentEnds = false }

/-- ZPS čl. 122 st. 1 tač. i (quoted above).

Condition: a final decision on the obstacle. Compliant: the employment ends. Exception: čl. 97 st. 2 (open term). -/
def lawEnds : Norm Officer Act :=
  { source := zpsSource "čl. 122 st. 1 tač. i"
    scope := fun o => o.finalObstacle = true
    exceptions := [mostFavourable]
    deontic := .duty fun _ a => a.employmentEnds = true }

/-- A final obstacle; no reorganisation, no less work, no internal transfer; a vacant post of a lower rank the officer would take. -/
def witness : Officer :=
  { finalObstacle := true, reorganisation := false, lessWork := false, internalTransferPossible := false, agreedVacantPost := true }

theorem not_excepted {o : Officer} (h : ¬ aRightFromEmployment.Holds o) : ∀ e ∈ [mostFavourable], ¬ e.holds o := by
  intro e he
  cases List.mem_singleton.1 he
  exact h

/-- An officer with a final security obstacle in a police body that is not reorganised and has no less work: the agreement lets the director declare the officer surplus, the law lets a surplus
arise 'isključivo' in the two other cases. Genuine **if** čl. 97 st. 2 does not reach the case: the agreement stands below the law, and no reconciling rule decides. -/
theorem conflict (h : ¬ aRightFromEmployment.Holds witness) : GenuineConflict agreementSurplus lawSurplusOnly :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr rfl), rfl⟩, ⟨⟨rfl, rfl⟩, not_excepted h⟩,
    ⟨true, false, false⟩, rfl, fun hc => Bool.noConfusion hc⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same officer: the agreement lets the director move the officer to the vacant post and keep the employment, which by the law ends. -/
theorem conflict_end (h : ¬ aRightFromEmployment.Holds witness) : GenuineConflict agreementMove lawEnds :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨Or.inr (Or.inr rfl), rfl⟩, rfl⟩, ⟨rfl, not_excepted h⟩,
    ⟨true, true, false⟩, ⟨rfl, rfl, rfl⟩, fun hc => Bool.noConfusion hc⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other side of the open term: where čl. 97 st. 2 reaches the case, both provisions of the law give way and nothing is genuine. -/
theorem not_genuine_if_right (o : Officer) (h : aRightFromEmployment.Holds o) :
    ¬ GenuineConflictAt agreementSurplus lawSurplusOnly o ∧ ¬ GenuineConflictAt agreementMove lawEnds o :=
  ⟨not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h⟩), not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h⟩)⟩

/-- Control: in a reorganisation or with less work both texts let the officer be declared surplus. -/
theorem no_collision_common_grounds (o : Officer) (h : o.reorganisation = true ∨ o.lessWork = true) :
    ¬ Collide agreementSurplus lawSurplusOnly o := by
  intro hc
  obtain ⟨h₁, h₂⟩ := hc.2.1.1
  rcases h with h | h
  · exact Bool.noConfusion (h₁.symm.trans h)
  · exact Bool.noConfusion (h₂.symm.trans h)

/-- Control, the other reading of čl. 97 st. 1: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm Officer Act :=
  { agreementSurplus with exceptions := [{ source := zpsSource "čl. 97 st. 1", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded lawSurplusOnly :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih2415
