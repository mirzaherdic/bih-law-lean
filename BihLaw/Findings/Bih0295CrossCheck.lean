import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0295, cross-check (MH-561)

Second formalization, written without reading `BihLaw.Findings.Bih0295` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law 1.** Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 18/03):

* čl. 51 st. 1: "Svaka škola ima školski odbor."
* čl. 51 st. 5: "Vršenje dužnosti člana školskog odbora je dobrovoljno i bez naknade."
* čl. 1 st. 16: the authorities competent for the education system "u Brčko Distriktu BiH" and the
  institutions registered for primary and secondary education ("škole") "obavezni su primjenjivati i
  poštivati principe i norme utvrđene ovim zakonom". So the rule binds the District and its schools.
* čl. 1 st. 17: "Principi i standardi utvrđeni ovim zakonom i na osnovu ovog zakona ne mogu se smanjivati."

**State law 2.** Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni
glasnik BiH 63/08):

* čl. 16 st. 4: "Obavljanje dužnosti članova školskog odbora je dobrovoljno i besplatno."
* čl. 2 tač. b: "škole" are institutions of secondary vocational education and training (secondary
  technical and vocational schools, art schools, special-purpose schools …).

**Brčko law.** Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine
(Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)):

* čl. 1: the law governs the primary and secondary schools of the District, among other things their
  management.
* čl. 125 st. 1: "Školski odbor je organ upravljanja u školi."
* čl. 125 st. 12: "Dužnost člana školskog odbora vrši se uz naknadu putnih troškova i prisutnosti na
  sjednicama školskog odbora."
* čl. 125 st. 13: "Način obračuna navedenih troškova, uređuje se odlukom gradonačelnika, a na prijedlog
  Odjeljenja." Encoded as a condition of the Brčko permission (the mayor's decision exists); it only
  narrows it.

**The conduct.** Whether the board member receives a payment for attending a board session.

**Reading.** "Bez naknade" (and "besplatno") forbids paying the member for holding the office. The
reimbursement of travel costs (putni troškovi) is read as a reimbursement of an expense, not a naknada
for the office, and is left out: the conflict does not depend on it. The payment for attendance at
sessions ("naknada … prisutnosti na sjednicama") is a payment for doing the office, so it is what the
state law excludes. Neither Brčko čl. 125 nor the state articles yield to the other; the Brčko law
does not say it applies notwithstanding the Okvirni zakon. Different legal orders, so neither specialis
nor posterior settles the collision.
-/

namespace BihLaw.Findings.Bih0295CrossCheck

open BihLaw

/-- A member of the school board of a school in the Brčko District. -/
structure Situation where
  /-- a school of the Brčko District under the Brčko law (čl. 1) -/
  brckoSchool : Bool
  /-- an institution registered in BiH for primary or secondary education (Okvirni zakon čl. 1 st. 16) -/
  registeredSchool : Bool
  /-- a school of secondary vocational education and training (OZSSOO čl. 2 tač. b) -/
  vetSchool : Bool
  /-- the person is a member of the school board -/
  boardMember : Bool
  /-- the mayor's decision on the method of calculation exists (Brčko čl. 125 st. 13) -/
  mayorDecision : Bool
  deriving Repr, DecidableEq

/-- Whether the member is paid for attending a session of the board. -/
structure Conduct where
  paidForAttendance : Bool
  deriving Repr, DecidableEq

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def ozssoo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08", article }

def brcko (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
    article }

/-- Okvirni zakon čl. 51 st. 5: "Vršenje dužnosti člana školskog odbora je dobrovoljno i bez naknade."
Conditions: a school registered for primary or secondary education (čl. 1 st. 16), a member of its board.
Compliance: no payment for attending. -/
def stateUnpaid : Norm Situation Conduct :=
  { source := ozoso "čl. 51 st. 5",
    scope := fun s => s.registeredSchool = true ∧ s.boardMember = true,
    deontic := .duty fun _ c => c.paidForAttendance = false }

/-- OZSSOO čl. 16 st. 4: "Obavljanje dužnosti članova školskog odbora je dobrovoljno i besplatno."
Conditions: a school of secondary vocational education and training (čl. 2 tač. b), a board member. -/
def stateUnpaidVet : Norm Situation Conduct :=
  { source := ozssoo "čl. 16 st. 4",
    scope := fun s => s.vetSchool = true ∧ s.boardMember = true,
    deontic := .duty fun _ c => c.paidForAttendance = false }

/-- Brčko čl. 125 st. 12-13: "Dužnost člana školskog odbora vrši se uz naknadu putnih troškova i
prisutnosti na sjednicama školskog odbora", calculated as the mayor's decision provides. Conditions: a
school of the District, a board member, the mayor's decision. -/
def brckoFee : Norm Situation Conduct :=
  { source := brcko "čl. 125 st. 12",
    scope := fun s => s.brckoSchool = true ∧ s.boardMember = true ∧ s.mayorDecision = true,
    deontic := .permission fun _ c => c.paidForAttendance = true }

/-- The witness: a member of the board of a secondary technical school in Brčko (registered for
secondary education, a VET school), paid the attendance fee fixed by the mayor's decision. -/
def witness : Situation :=
  { brckoSchool := true, registeredSchool := true, vetSchool := true, boardMember := true,
    mayorDecision := true }

theorem state_applies : stateUnpaid.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem vet_applies : stateUnpaidVet.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem brcko_applies : brckoFee.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- An attendance fee for a board member of a Brčko school: allowed by Brčko čl. 125 st. 12, excluded
by Okvirni zakon čl. 51 st. 5. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateUnpaid brckoFee :=
  ⟨witness, ⟨state_applies, brcko_applies, ⟨⟨true⟩, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same fee in a Brčko vocational school against OZSSOO čl. 16 st. 4. -/
theorem conflict_vet : GenuineConflict stateUnpaidVet brckoFee :=
  ⟨witness, ⟨vet_applies, brcko_applies, ⟨⟨true⟩, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0295CrossCheck
