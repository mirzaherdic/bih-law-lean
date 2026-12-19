import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0553, cross-check (MH-606)

Second formalization, written without reading `BihLaw.Findings.Bih0553` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
18/03):

* čl. 52 st. 1: "Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje zakonima
  entiteta, kantona, Brčko Distrikta BiH i općim aktima škole." The appointing body is fixed; only the
  procedure is left to the cantonal laws. That is no clause by which the state norm gives way ('ako zakonom
  nije drugačije određeno'): `yields` stays empty.
* čl. 1 st. 16: the competent education authorities of the cantons and the schools "obavezni su primjenjivati
  i poštivati principe i norme utvrđene ovim zakonom".

**Cantonal law.** Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst,
18/21, 11/22, 14/22, 7/23, 7/24). It calls the director "ravnatelj"; the office is the same.

* čl. 82 st. 1: the ravnatelj of a primary school "imenuje ga i razrješava Školski odbor uz suglasnost
  ministra".
* čl. 82 st. 2: "Ravnatelj se bira na temelju javnog natječaja koji raspisuje Školski odbor …".
* čl. 82 st. 5: "Ako prijedlog za imenovanje ne bude dostavljen ministru na suglasnost, najkasnije dva
  mjeseca od isteka natječajnog roka, odnosno kad ministar uskrati suglasnost, sam će imenovati
  ravnatelja." 'sam će imenovati' states what the minister does: a duty, read as making the minister the
  appointing body in those two cases.
* čl. 82 st. 3 (an acting director appointed by the board when nobody is chosen) and čl. 84 st. 2 (a
  commission replacing a dissolved board has no power to appoint the ravnatelj) are other cases.

**The conduct.** Which body appoints the director of the school.

The witness is a public primary school; the cantonal provision does not distinguish public schools, the
state one is limited to them, so the situation type records it and only the state norm tests it.
-/

namespace BihLaw.Findings.Bih0553CrossCheck

open BihLaw

/-- A primary school whose director is to be appointed after a public competition. -/
structure Situation where
  /-- a school in BiH, bound by the Okvirni zakon (čl. 1 st. 16) -/
  inBiH : Bool
  /-- a public school (Okvirni zakon čl. 52 st. 1 "javne škole") -/
  publicSchool : Bool
  /-- a primary school of Županija Posavska (ŽP čl. 1 st. 1, čl. 82) -/
  posavina : Bool
  /-- the board's proposal for appointment was sent to the minister for consent within two months of the
  end of the competition period (ŽP čl. 82 st. 5) -/
  proposalSentInTime : Bool
  /-- the minister refused consent to the board's proposal (ŽP čl. 82 st. 5) -/
  consentRefused : Bool
  deriving Repr, DecidableEq

/-- The body that appoints the director. -/
inductive Appointer where
  | schoolBoard
  | minister
  deriving Repr, DecidableEq

structure Conduct where
  appointer : Appointer
  deriving Repr, DecidableEq

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def zos (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
    article }

/-- Okvirni zakon čl. 52 st. 1: "Direktora javne škole imenuje školski odbor". Conditions: a public school
in BiH. -/
def boardAppoints : Norm Situation Conduct :=
  { source := ozoso "čl. 52 st. 1",
    enacted := 20030701,
    scope := fun s => s.inBiH = true ∧ s.publicSchool = true,
    deontic := .duty fun _ c => c.appointer = .schoolBoard }

/-- ŽP čl. 82 st. 5: "Ako prijedlog za imenovanje ne bude dostavljen ministru na suglasnost, najkasnije dva
mjeseca od isteka natječajnog roka, odnosno kad ministar uskrati suglasnost, sam će imenovati ravnatelja."
Conditions: a primary school of Županija Posavska, and the proposal not sent in time or consent refused. -/
def ministerAppoints : Norm Situation Conduct :=
  { source := zos "čl. 82 st. 5",
    scope := fun s => s.posavina = true ∧ (s.proposalSentInTime = false ∨ s.consentRefused = true),
    deontic := .duty fun _ c => c.appointer = .minister }

/-- The witness: a public primary school of Orašje whose board has not sent its proposal to the minister
two months after the competition closed. -/
def witness : Situation :=
  { inBiH := true, publicSchool := true, posavina := true, proposalSentInTime := false,
    consentRefused := false }

theorem state_applies : boardAppoints.applies witness :=
  ⟨⟨rfl, rfl⟩, by intro e he; cases he⟩

theorem canton_applies : ministerAppoints.applies witness :=
  ⟨⟨rfl, Or.inl rfl⟩, by intro e he; cases he⟩

theorem clash : Deontic.Clash boardAppoints.deontic ministerAppoints.deontic witness := by
  intro c ⟨h1, h2⟩
  have h : (Appointer.schoolBoard) = Appointer.minister := h1.symm.trans h2
  cases h

/-- A public primary school of Županija Posavska whose board has not sent the minister its proposal two
months after the competition closed: the Okvirni zakon makes the school board the body that appoints the
director, the cantonal law makes the minister appoint the director himself. Different legal orders,
neither yielding: genuine. -/
theorem conflict : GenuineConflict boardAppoints ministerAppoints :=
  ⟨witness, ⟨state_applies, canton_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0553CrossCheck
