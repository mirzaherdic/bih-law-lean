import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1363, cross-check (MH-1328)

Second formalization, written without reading `BihLaw.Findings.Bih1363` or the finding's explanation
(`docs/method/cross-check.md`).

* Kanton 10 čl. 28 st. 4: "Protiv rješenja iz stavka 2. ovog članka državni službenik i namještenik ima pravo u roku
  od osam (8) dana od dana prijema rješenja izjaviti žalbu Žalbenom vijeću Vlade Hercegbosanske županije …, ako za
  pojedina pitanja ovim Zakonom nije određen drugi rok i drugi organ."
* FBiH čl. 16 st. 1: "Protiv rješenja iz stava 2. član 15. ovog Zakona namještenik ima pravo da u roku od 15 dana od
  dana prijema rješenja izjavi žalbu Odboru državne službe za žalbe iz člana 65. Zakona o državnoj službi …, ako ovim
  Zakonom nije drugačije određeno."

**Exceptions.** Kanton 10: "ako za pojedina pitanja ovim Zakonom nije određen drugi rok i drugi organ": termination
(čl. 67 st. 2: 15 days, Odbor za žalbe), redundancy (čl. 49 st. 2: Odbor za žalbe) and decisions of the disciplinary
council (čl. 73 st. 3: Odbor za žalbe), applied to employees by čl. 98. FBiH: "ako ovim Zakonom nije drugačije
određeno": admission to employment (čl. 26 st. 1: eight days), discipline (čl. 59: the second-instance commission),
suspension (čl. 68 st. 2: eight days, that commission) and damage (čl. 69 st. 2: as the Zakon o državnoj službi says).
An ordinary decision, as on annual leave, falls under none of them.

**Reading.** Kanton 10 čl. 110 lets the federal Odbor za žalbe and the Žalbeno vijeće decide appeals of employees
"svako u granicama svoje mjerodavnost, sukladno ovom Zakonu": it shares out the appeals as the law's other articles
do (the exceptions below go to the Odbor), and gives the Odbor no ordinary decision, so it does not remove the clash.
FBiH čl. 16 names the Odbor of čl. 65 of the Zakon o državnoj službi, a body of the Federation's Government (čl. 65
st. 1). That law itself no longer covers the cantons (its čl. 1 after 4/12), but čl. 16 is a provision of the Zakon o
namještenicima, whose čl. 1 does, and the reference only says which body is meant. One appeal is decided in second
instance by one body: both laws make its decision final (Kanton 10 čl. 109 st. 4; FBiH čl. 16 st. 3).

**Priority.** Two legal orders (canton and Federation), one rank; *specialis* and *posterior* do not reach across
them. FBiH čl. 79 told the cantons to repeal their own laws on employees; Kanton 10 čl. 118 ends the application in
the canton of "drugi propisi koji su u suprotnosti s odredbama ovog Zakona" (encoded as `overrides`, which has no
effect across legal orders). Neither law yields to the other.
-/

namespace BihLaw.Findings.Bih1363CrossCheck

open BihLaw

def cantonSrc (art : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22", article := art }

def fbihSrc (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article := art }

/-- Where a body of the state service belongs. Kanton 10 čl. 1 st. 1 and 2: the bodies of the canton and of the
local self-government units in it ("ako posebnim zakonom nije drugačije određeno"). FBiH čl. 1: "u organima državne
uprave Federacije Bosne i Hercegovine …, kantona, grada i općina". -/
inductive Body where
  | canton10 | localInCanton10 | federation | elsewhereInFederation | outsideFederation
  deriving Repr, DecidableEq

/-- The work of a post. `supplementary`: "dopunski poslovi temeljne djelatnosti" for which the professional exam is
prescribed (Kanton 10 čl. 1 st. 4, čl. 79 st. 1); `auxiliary`: "poslovi pomoćne djelatnosti". An employee
(namještenik) of the FBiH law does either (čl. 3, čl. 6 st. 1 and 2); of the Kanton 10 law only the first
(čl. 81 st. 1 leaves the second to the general labour rules). -/
inductive Work where
  | supplementary | auxiliary | civilServant
  deriving Repr, DecidableEq

/-- The Kanton 10 law governs the post: čl. 1 st. 1, 2 and 4. `specialLocalLaw`: a special law provides otherwise
for the local self-government units (čl. 1 st. 2). -/
def cantonLaw (b : Body) (w : Work) (specialLocalLaw : Bool) : Prop :=
  (b = .canton10 ∨ (b = .localInCanton10 ∧ specialLocalLaw = false)) ∧ w = .supplementary

/-- The FBiH law governs the post: čl. 1 and čl. 3 with čl. 6. -/
def fbihLaw (b : Body) (w : Work) : Prop :=
  b ≠ .outsideFederation ∧ (w = .supplementary ∨ w = .auxiliary)

/-- What a decision on an employee's rights and duties is about, as far as either law gives it its own appeal rule.
`ordinary`: any other decision of the head of the body (annual leave, assignment to a post, absence, …). -/
inductive Matter where
  | ordinary | hiring | termination | redundancy | discipline | suspension | damage
  deriving Repr, DecidableEq

/-- A decision on an employee's rights or duties from employment that is appealed. `byHead`: a written decision (rješenje) of the head of
the body (Kanton 10 čl. 28 st. 1 and 2; FBiH čl. 15 st. 1 and 2). -/
structure Appeal where
  body : Body
  work : Work
  specialLocalLaw : Bool
  byHead : Bool
  matter : Matter
  deriving Repr, DecidableEq

/-- The body that decides the appeal in second instance. -/
inductive Decider where
  /-- Žalbeno vijeće Vlade Hercegbosanske županije (Kanton 10 čl. 108) -/
  | cantonCouncil
  /-- Odbor državne službe za žalbe (FBiH Zakon o državnoj službi čl. 65) -/
  | federalBoard
  | other
  deriving Repr, DecidableEq

/-- Kanton 10 čl. 28 st. 4: the appeal goes to the Žalbeno vijeće. -/
def canton : Norm Appeal Decider :=
  { source := cantonSrc "čl. 28 st. 4", enacted := 20140121,
    scope := fun s => cantonLaw s.body s.work s.specialLocalLaw ∧ s.byHead = true,
    exceptions := [
      { source := cantonSrc "čl. 67 st. 2, čl. 98", holds := fun s => s.matter = .termination },
      { source := cantonSrc "čl. 49 st. 2, čl. 98", holds := fun s => s.matter = .redundancy },
      { source := cantonSrc "čl. 73 st. 3, čl. 98", holds := fun s => s.matter = .discipline }],
    overrides := fun _ => True,
    deontic := .duty fun _ c => c = .cantonCouncil }

/-- FBiH čl. 16 st. 1 with čl. 1, 3, 6, 15: the appeal goes to the Odbor za žalbe. -/
def federal : Norm Appeal Decider :=
  { source := fbihSrc "čl. 16 st. 1, čl. 1", enacted := 20050816,
    scope := fun s => fbihLaw s.body s.work ∧ s.byHead = true,
    exceptions := [
      { source := fbihSrc "čl. 26 st. 1", holds := fun s => s.matter = .hiring },
      { source := fbihSrc "čl. 59", holds := fun s => s.matter = .discipline },
      { source := fbihSrc "čl. 68 st. 2", holds := fun s => s.matter = .suspension },
      { source := fbihSrc "čl. 69 st. 2", holds := fun s => s.matter = .damage }],
    deontic := .duty fun _ c => c = .federalBoard }

/-- An employee of a Kanton 10 ministry on supplementary work appeals against the head's decision on annual leave. -/
def witness : Appeal :=
  { body := .canton10, work := .supplementary, specialLocalLaw := false, byHead := true, matter := .ordinary }

/-- The canton's law sends the appeal to the canton's council, the FBiH law to the federal board; no body is both. -/
theorem conflict : GenuineConflict canton federal := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [canton, cantonLaw, witness]
  · intro e he
    simp [canton] at he
    rcases he with rfl | rfl | rfl <;> simp [witness]
  · simp [federal, fbihLaw, witness]
  · intro e he
    simp [federal] at he
    rcases he with rfl | rfl | rfl | rfl <;> simp [witness]
  · intro c ⟨hk, hf⟩
    have hk' : c = Decider.cantonCouncil := hk
    have hf' : c = Decider.federalBoard := hf
    rw [hk'] at hf'
    cases hf'

end BihLaw.Findings.Bih1363CrossCheck
