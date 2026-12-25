import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1353, cross-check (MH-1328)

Second formalization, written without reading `BihLaw.Findings.Bih1353` or the finding's explanation
(`docs/method/cross-check.md`).

* Kanton 10 čl. 88 st. 1: "Prijave na javni oglas dostavljaju se tijelu u kojem se vrši popuna upražnjenog radnog
  mjesta u roku od osam (8) dana od dana objave u dnevnom tisku."; čl. 87: the advertisement goes to two daily papers
  when the internal one does not fill the post.
* FBiH čl. 23 st. 4: "Rok za javni oglas ne može biti kraći od 15 dana računajući od dana objavljivanja oglasa prema
  stavu 2. ovog člana."; st. 1: public advertisement when the internal one cannot fill the post; st. 2: in at least
  three daily papers.

**Reading.** "Rok za javni oglas" is the time in which applications may be made. Kanton 10 fixes the period
("u roku od osam (8) dana"), with no 'najmanje' (which čl. 85 st. 4 has for the internal advertisement), so the body
may not set a longer one. Both count calendar days from publication in the daily press; the publication dates each
law counts from are kept apart, since the two laws ask for two and three papers. A last day moved from a weekend or
holiday to the next working day does not close a gap of seven days between the ends.

**Priority.** Two legal orders (canton and Federation), one rank; *specialis* and *posterior* do not reach across
them. FBiH čl. 79 told the cantons to repeal their own laws on employees; Kanton 10 čl. 118 ends the application in
the canton of "drugi propisi koji su u suprotnosti s odredbama ovog Zakona" (encoded as `overrides`, which has no
effect across legal orders). Neither law yields to the other.
-/

namespace BihLaw.Findings.Bih1353CrossCheck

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

/-- A public advertisement for a vacant post. `publicAd`: the post, not filled by the internal advertisement, is
advertised publicly; `cantonDay`, `federalDay`: the day of publication in the daily press from which Kanton 10
čl. 88 st. 1 and FBiH čl. 23 st. 4 count (one calendar for both). -/
structure Advert where
  body : Body
  work : Work
  specialLocalLaw : Bool
  publicAd : Bool
  cantonDay : Nat
  federalDay : Nat
  deriving Repr, DecidableEq

/-- The last day on which the body takes applications. -/
structure Closing where
  day : Nat
  deriving Repr, DecidableEq

/-- Kanton 10 čl. 88 st. 1. Conditions: a post of an employee under the canton's law (čl. 1), a public advertisement
(čl. 87). Applications are taken for eight days from publication. -/
def canton : Norm Advert Closing :=
  { source := cantonSrc "čl. 88 st. 1", enacted := 20140121,
    scope := fun s => cantonLaw s.body s.work s.specialLocalLaw ∧ s.publicAd = true,
    overrides := fun _ => True,
    deontic := .duty fun s c => c.day = s.cantonDay + 8 }

/-- FBiH čl. 23 st. 4 with čl. 1, 3, 6. Conditions: a post of an employee in a body of the state service, a public
advertisement (čl. 23 st. 1). Applications are taken for at least 15 days from publication. -/
def federal : Norm Advert Closing :=
  { source := fbihSrc "čl. 23 st. 4, čl. 1", enacted := 20050816,
    scope := fun s => fbihLaw s.body s.work ∧ s.publicAd = true,
    deontic := .duty fun s c => s.federalDay + 15 ≤ c.day }

/-- A Kanton 10 ministry publishes the public advertisement for a vacant post of an employee with supplementary work
in three daily papers on one day. -/
def witness : Advert :=
  { body := .canton10, work := .supplementary, specialLocalLaw := false, publicAd := true,
    cantonDay := 0, federalDay := 0 }

/-- Counted from the same publication, the canton's law closes the advertisement on the 8th day, the FBiH law not
before the 15th. -/
theorem conflict : GenuineConflict canton federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [canton, cantonLaw, witness]
  · simp [federal, fbihLaw, witness]
  · intro c ⟨hk, hf⟩
    simp only [witness] at hk hf
    omega

/-- They clash in every advertisement both govern unless the canton's count starts at least seven days later. -/
theorem clash_iff (s : Advert) :
    Deontic.Clash canton.deontic federal.deontic s ↔ s.cantonDay < s.federalDay + 7 := by
  constructor
  · intro h
    have := h ⟨s.cantonDay + 8⟩
    simp only [true_and] at this
    omega
  · intro h c ⟨hk, hf⟩
    omega

end BihLaw.Findings.Bih1353CrossCheck
