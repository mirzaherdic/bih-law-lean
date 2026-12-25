import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1355, cross-check (MH-1328)

Second formalization, written without reading `BihLaw.Findings.Bih1355` or the finding's explanation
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

**Reading.** A time limit binds the body deciding on the appeal: an appeal in time is taken up, a late one is
dismissed. The witness appeals on the 14th day, so that neither a last day moved from a weekend or holiday (at most a
few days after the 8th) nor the count of the first day matters. Which body decides is BIH-1363; this module is only
about time.

**Priority.** Two legal orders (canton and Federation), one rank; *specialis* and *posterior* do not reach across
them. FBiH čl. 79 told the cantons to repeal their own laws on employees; Kanton 10 čl. 118 ends the application in
the canton of "drugi propisi koji su u suprotnosti s odredbama ovog Zakona" (encoded as `overrides`, which has no
effect across legal orders). Neither law yields to the other.
-/

namespace BihLaw.Findings.Bih1355CrossCheck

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

/-- A decision on an employee's rights or duties from employment
and an appeal against it on the `day`-th day after the employee received it. `byHead`: a written decision (rješenje) of the head of
the body (Kanton 10 čl. 28 st. 1 and 2; FBiH čl. 15 st. 1 and 2). -/
structure Appeal where
  body : Body
  work : Work
  specialLocalLaw : Bool
  byHead : Bool
  matter : Matter
  day : Nat
  deriving Repr, DecidableEq

/-- Whether the appeal is taken up as made in time. -/
structure Handling where
  inTime : Bool
  deriving Repr, DecidableEq

/-- Kanton 10 čl. 28 st. 4: in time exactly up to the 8th day. -/
def canton : Norm Appeal Handling :=
  { source := cantonSrc "čl. 28 st. 4", enacted := 20140121,
    scope := fun s => cantonLaw s.body s.work s.specialLocalLaw ∧ s.byHead = true,
    exceptions := [
      { source := cantonSrc "čl. 67 st. 2, čl. 98", holds := fun s => s.matter = .termination },
      { source := cantonSrc "čl. 49 st. 2, čl. 98", holds := fun s => s.matter = .redundancy },
      { source := cantonSrc "čl. 73 st. 3, čl. 98", holds := fun s => s.matter = .discipline }],
    overrides := fun _ => True,
    deontic := .duty fun s c => c.inTime = true ↔ s.day ≤ 8 }

/-- FBiH čl. 16 st. 1 with čl. 1, 3, 6, 15: in time exactly up to the 15th day. -/
def federal : Norm Appeal Handling :=
  { source := fbihSrc "čl. 16 st. 1, čl. 1", enacted := 20050816,
    scope := fun s => fbihLaw s.body s.work ∧ s.byHead = true,
    exceptions := [
      { source := fbihSrc "čl. 26 st. 1", holds := fun s => s.matter = .hiring },
      { source := fbihSrc "čl. 59", holds := fun s => s.matter = .discipline },
      { source := fbihSrc "čl. 68 st. 2", holds := fun s => s.matter = .suspension },
      { source := fbihSrc "čl. 69 st. 2", holds := fun s => s.matter = .damage }],
    deontic := .duty fun s c => c.inTime = true ↔ s.day ≤ 15 }

/-- An employee of a Kanton 10 ministry on supplementary work appeals against the head's decision on annual leave on
the 14th day after receiving it. -/
def witness : Appeal :=
  { body := .canton10, work := .supplementary, specialLocalLaw := false, byHead := true, matter := .ordinary,
    day := 14 }

/-- By the canton's law the appeal is late and must be dismissed; by the FBiH law it is in time and must be taken
up. -/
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
    have h := hf.2 (by simp [witness])
    have h' := hk.1 h
    simp [witness] at h'

end BihLaw.Findings.Bih1355CrossCheck
