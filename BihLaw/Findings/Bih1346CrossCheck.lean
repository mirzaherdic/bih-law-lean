import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1346, cross-check (MH-1328)

Second formalization, written without reading `BihLaw.Findings.Bih1346` or the finding's explanation
(`docs/method/cross-check.md`).

* Kanton 10 čl. 85 st. 1: "Popuna upražnjenog radnog mjesta namještenika u tijelu državne službe prvo se vrši putem
  internog oglasa."; st. 3: "Pravo prijavljivanja na ovaj oglas imaju namještenici iz tijela državne službe u
  Županiji."; čl. 3 st. 2: employment without a public advertisement "moguće je samo u slučajevima i prema uvjetima
  izričito propisanim ovim Zakonom."
* FBiH čl. 21 st. 1: the vacancy is first filled by taking over an employee "iz drugog organa državne službe o čemu se
  objavljuje interni oglas"; st. 2: "Pravo prijavljivanja na ovaj oglas imaju namještenici iz organa državne službe
  svih nivoa vlasti u Federaciji."

**Reading.** Kanton 10 čl. 85 st. 3 alone grants a right; read with čl. 3 st. 2 it is exhaustive: engaging somebody by
an internal advertisement is an exception allowed only on the conditions the law writes, so an application from
outside the circle of st. 3 cannot be admitted. "iz tijela državne službe u Županiji" is read as the bodies the law
covers (čl. 1), not federal bodies that sit in the canton; the witness's employer is a federal body, and need not sit
in the canton. An internal transfer inside the body comes first in both laws (Kanton 10 čl. 83, FBiH čl. 19).

**Priority.** Two legal orders (canton and Federation), one rank; *specialis* and *posterior* do not reach across
them. FBiH čl. 79 told the cantons to repeal their own laws on employees; Kanton 10 čl. 118 ends the application in
the canton of "drugi propisi koji su u suprotnosti s odredbama ovog Zakona" (encoded as `overrides`, which has no
effect across legal orders). Neither law yields to the other.
-/

namespace BihLaw.Findings.Bih1346CrossCheck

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

/-- An application to the internal advertisement for a vacant post. `body`, `work`: the body with the vacancy and the
post's work; `internalAd`: the vacancy, not filled by a transfer inside the body, is advertised internally;
`employer`, `applicantWork`: the applicant's present body and post. -/
structure Application where
  body : Body
  work : Work
  specialLocalLaw : Bool
  internalAd : Bool
  employer : Body
  applicantWork : Work
  deriving Repr, DecidableEq

/-- Whether the body admits the application to the procedure as one the applicant had the right to make. -/
structure Handling where
  admits : Bool
  deriving Repr, DecidableEq

/-- Kanton 10 čl. 85 st. 3 with čl. 3 st. 2. Conditions: a post of an employee under the canton's law (čl. 1), the
internal advertisement of čl. 85 st. 1. The application is admitted exactly when the applicant is an employee
(namještenik) from a body of the state service in the canton. -/
def canton : Norm Application Handling :=
  { source := cantonSrc "čl. 85 st. 3, čl. 3 st. 2", enacted := 20140121,
    scope := fun s => cantonLaw s.body s.work s.specialLocalLaw ∧ s.internalAd = true,
    overrides := fun _ => True,
    deontic := .duty fun s c =>
      c.admits = true ↔ cantonLaw s.employer s.applicantWork s.specialLocalLaw }

/-- FBiH čl. 21 st. 2 with čl. 1, 3 and 6. Conditions: a post of an employee in a body of the Federation, a canton, a
city or a municipality; the internal advertisement of čl. 21 st. 1. The application is admitted exactly when the
applicant is an employee from a body of any level of government in the Federation. -/
def federal : Norm Application Handling :=
  { source := fbihSrc "čl. 21 st. 2, čl. 1", enacted := 20050816,
    scope := fun s => fbihLaw s.body s.work ∧ s.internalAd = true,
    deontic := .duty fun s c => c.admits = true ↔ fbihLaw s.employer s.applicantWork }

/-- A Kanton 10 ministry advertises internally a vacant post of an employee with supplementary work; an employee of
a federal body, on a post of the same kind, applies. -/
def witness : Application :=
  { body := .canton10, work := .supplementary, specialLocalLaw := false, internalAd := true,
    employer := .federation, applicantWork := .supplementary }

/-- The FBiH law gives the federal employee the right to apply, so the ministry must admit the application; the
canton's law gives the right only to employees of bodies in the canton, so it may not. Both govern the ministry's
advertisement: it is a canton's body, and the post is one of an employee under both definitions. -/
theorem conflict : GenuineConflict canton federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [canton, cantonLaw, witness]
  · simp [federal, fbihLaw, witness]
  · intro c ⟨hk, hf⟩
    have h := hf.2 (by simp [fbihLaw, witness])
    have h' := hk.1 h
    simp [cantonLaw, witness] at h'

/-- For an applicant from the canton's own bodies the two agree: admitting honours both. -/
theorem agree_inside : ∃ c : Handling, ∀ s : Application, cantonLaw s.employer s.applicantWork s.specialLocalLaw →
    (c.admits = true ↔ cantonLaw s.employer s.applicantWork s.specialLocalLaw) ∧
    (c.admits = true ↔ fbihLaw s.employer s.applicantWork) := by
  refine ⟨⟨true⟩, fun s h => ⟨by simp [h], ?_⟩⟩
  obtain ⟨hb, hw⟩ := h
  rcases hb with hb | ⟨hb, _⟩ <;> simp [fbihLaw, hb, hw]

end BihLaw.Findings.Bih1346CrossCheck
