import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0330, cross-check (MH-535)

Second formalization, written without reading `BihLaw.Findings.Bih0330` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09), čl. 23 ("Pravni subjektivitet i institucionalna autonomija"):

* st. 1: "Objekti licenciranih visokoškolskih ustanova su nepovredivi."
* st. 2: "Bez odobrenja rektora univerziteta, direktora visoke škole ili lica koje su oni ovlastili,
  policija i drugi organi za gonjenje i sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj
  školi."
* st. 3: "Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela mogu
  se preduzeti neophodne mjere, s tim da se o preduzetim radnjama odmah obavijesti uprava univerziteta,
  odnosno visoke škole." An exception to st. 2.
* čl. 63 st. 1: "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se
  s odredbama ovog zakona u periodu od šest mjeseci nakon njegovog stupanja na snagu." The state law
  governs higher education in the RS; it names no court order as a ground for access.

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24), čl. 7:

* st. 1: "Prostor visokoškolske ustanove je nepovrediv."
* st. 2: "Policijski službenici mogu ući u prostorije visokoškolske ustanove, bez dozvole nadležnog organa
  visokoškolske ustanove, na osnovu naloga suda."
* st. 3: entry without permission and without a court order "ako je to neophodno radi lišavanja slobode
  učinioca krivičnog djela ili radi spasavanja ljudi i imovine". Not formalized (the claim leaves it out);
  the witness is outside it, so it changes nothing here.

**The conduct.** Whether the police enter the institution's premises.

**Reading.** The rector's or director's approval (state) and the permission of the institution's
competent body (RS) are taken as one fact: the institution has consented. A court order is not the
institution's approval, and a search or other order executed for an offence already committed is neither
preventing nor stopping a crime (st. 3). Neither law gives way to the other (no 'ako zakonom nije drugačije
određeno' in čl. 23 or in čl. 7).
-/

namespace BihLaw.Findings.Bih0330CrossCheck

open BihLaw

/-- A police attempt to enter the premises of a higher education institution. -/
structure Situation where
  /-- a licensed university or visoka škola (Okvirni zakon čl. 23 st. 1, 2) -/
  licensedInstitution : Bool
  /-- the institution is a higher education institution in the RS (RS Zakon čl. 1) -/
  rsInstitution : Bool
  /-- those who would enter are police officers ("policija", "policijski službenici") -/
  police : Bool
  /-- the rector, the director, a person they authorised, or the institution's competent body has
  approved the entry -/
  institutionApproval : Bool
  /-- the police hold a court order ("nalog suda") for the entry -/
  courtOrder : Bool
  /-- the entry aims to prevent a crime or stop one being committed (Okvirni zakon čl. 23 st. 3) -/
  preventOrStopCrime : Bool
  /-- the entry is needed to arrest an offender or to rescue people and property (RS čl. 7 st. 3) -/
  arrestOrRescue : Bool
  deriving Repr, DecidableEq

/-- What the police do. -/
structure Conduct where
  enter : Bool
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoRs (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

/-- Okvirni zakon čl. 23 st. 3: "Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja
izvršenja krivičnog djela mogu se preduzeti neophodne mjere". -/
def crimePrevention : Exception Situation :=
  { source := ozvo "čl. 23 st. 3", holds := fun s => s.preventOrStopCrime = true }

/-- Okvirni zakon čl. 23 st. 2: "Bez odobrenja rektora univerziteta, direktora visoke škole ili lica koje
su oni ovlastili, policija … nemaju pristup univerzitetu ili visokoj školi." Conditions: a licensed
university or visoka škola (st. 1), the police, no approval. Exception: preventing or stopping a crime
(st. 3). -/
def stateNoAccess : Norm Situation Conduct :=
  { source := ozvo "čl. 23 st. 2",
    scope := fun s => s.licensedInstitution = true ∧ s.police = true ∧ s.institutionApproval = false,
    exceptions := [crimePrevention],
    deontic := .duty fun _ c => c.enter = false }

/-- RS čl. 7 st. 2: "Policijski službenici mogu ući u prostorije visokoškolske ustanove, bez dozvole
nadležnog organa visokoškolske ustanove, na osnovu naloga suda." Conditions: an RS higher education
institution, police officers, no permission of the institution, a court order. -/
def rsCourtOrder : Norm Situation Conduct :=
  { source := zvoRs "čl. 7 st. 2",
    scope := fun s => s.rsInstitution = true ∧ s.police = true ∧ s.institutionApproval = false ∧
      s.courtOrder = true,
    deontic := .permission fun _ c => c.enter = true }

/-- The witness: police officers hold a court order to search a licensed university in the RS for
evidence of an offence already committed; the rector has not approved the entry; nobody is to be
arrested or rescued and no crime is being prevented or stopped. -/
def witness : Situation :=
  { licensedInstitution := true, rsInstitution := true, police := true, institutionApproval := false,
    courtOrder := true, preventOrStopCrime := false, arrestOrRescue := false }

theorem state_applies : stateNoAccess.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateNoAccess, List.mem_singleton] at he
  subst he
  simp [crimePrevention, witness]

theorem rs_applies : rsCourtOrder.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

/-- Entering is allowed by the RS law and forbidden by the state law. -/
theorem clash : Deontic.Clash stateNoAccess.deontic rsCourtOrder.deontic witness :=
  ⟨⟨true⟩, rfl, by decide⟩

/-- A court-ordered police entry into an RS university without the rector's approval: the RS law allows
it, the Okvirni zakon denies access. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateNoAccess rsCourtOrder :=
  ⟨witness, ⟨state_applies, rs_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0330CrossCheck
