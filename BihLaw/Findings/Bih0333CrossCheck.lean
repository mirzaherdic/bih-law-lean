import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0333, cross-check (MH-535)

Second formalization, written without reading `BihLaw.Findings.Bih0333` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09), čl. 23:

* st. 1: "Objekti licenciranih visokoškolskih ustanova su nepovredivi."
* st. 2: "Bez odobrenja rektora univerziteta, direktora visoke škole ili lica koje su oni ovlastili,
  policija i drugi organi za gonjenje i sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj
  školi."
* st. 3: "Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela mogu
  se preduzeti neophodne mjere, …". The only exception to st. 2.

**Brčko law.** Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko
distrikta BiH 21/24 (prečišćeni tekst), 4/26), čl. 8:

* st. 2: "Bez odobrenja rektora univerziteta, direktora visoke škole, rukovodioca organizacione jedinice,
  lica koja su oni ovlastili ili drugih ovlaštenih lica, pripadnici policije i drugih organa za gonjenje i
  sprečavanje krivičnih djela nemaju pravo ulaska u objekte visokoškolske ustanove."
* st. 3: "Izuzetno, da bi se spriječilo krivično djelo, zaustavilo izvršenje krivičnog djela ili
  spriječilo nastupanje štetnih posljedica od prirodnih nepogoda ili drugih nesreća, organi iz stava 2
  ovog člana i druge nadležne institucije mogu preduzeti neophodne mjere unutar objekta visokoškolske
  ustanove, s tim da se o preduzetim radnjama odmah obavijesti rukovodstvo visokoškolske ustanove."
* čl. 158: "Na pitanja koja nisu propisana ovim zakonom primjenjuje se Okvirni zakon, …". The Okvirni
  zakon fills gaps of the Brčko law; this is a Brčko clause and says nothing about which law prevails
  where both speak, so it is not a `yields` of either norm.

**Statut Brčko distrikta** (Službeni glasnik Brčko distrikta BiH 17/08, 39/09), čl. 1 st. 4: "Ustav Bosne
i Hercegovine, kao i važeći zakoni i odluke institucija Bosne i Hercegovine, direktno su primjenljivi na
cijeloj teritoriji Distrikta. Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima
i odlukama institucija Bosne i Hercegovine." The state law applies in the District and the District's
highest act gives it priority over District laws: the state norm `outranks` Brčko norms. That decides
which norm to apply (`Prevails`, superior) but does not reconcile them (docs/method.md).

**The conduct.** Whether the police enter the institution's building (taking measures *inside* it is
entering it).

**Reading.** The approval of the rector, director, head of a unit or persons they authorised is one fact,
the institution's approval. Preventing harm from a natural disaster or another accident is neither
preventing nor stopping a crime. 'neophodne mjere' (Brčko st. 3) is an open term: the police decide
which measures are necessary, under court review; the conflict is proved on its determination
(`Determined [necessaryMeasures] witness`). (The blind version of this module encoded it as a `Bool` the
witness set to true; changed to an `OpenTerm` after the comparison with `BihLaw.Findings.Bih0333`, as
docs/method.md "Open terms" requires.)
-/

namespace BihLaw.Findings.Bih0333CrossCheck

open BihLaw

/-- Police in front of a higher education institution's building. -/
structure Situation where
  /-- a licensed university or visoka škola (Okvirni zakon čl. 23 st. 1, 2) -/
  licensedInstitution : Bool
  /-- a higher education institution in Brčko District (Brčko Zakon čl. 1) -/
  brckoInstitution : Bool
  /-- those who would enter are members of the police -/
  police : Bool
  /-- the institution's rector, director, head of unit or a person they authorised has approved -/
  institutionApproval : Bool
  /-- the aim is to prevent a crime or stop one being committed -/
  preventOrStopCrime : Bool
  /-- the aim is to prevent harmful consequences of a natural disaster or another accident -/
  disasterOrAccident : Bool
  deriving Repr, DecidableEq

/-- What the police do. -/
structure Conduct where
  enter : Bool
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoBd (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26", article }

/-- Brčko čl. 8 st. 3: 'neophodne mjere'. -/
def necessaryMeasures : OpenTerm Situation :=
  { term := "neophodne mjere", source := zvoBd "čl. 8 st. 3",
    decidedBy := "the police taking the measures, reviewed by the courts",
    why := "the law does not say which measures are necessary" }

/-- Okvirni zakon čl. 23 st. 3: "Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja
izvršenja krivičnog djela mogu se preduzeti neophodne mjere". -/
def crimePrevention : Exception Situation :=
  { source := ozvo "čl. 23 st. 3", holds := fun s => s.preventOrStopCrime = true }

/-- Okvirni zakon čl. 23 st. 2: without the rector's or director's approval "policija … nemaju pristup
univerzitetu ili visokoj školi". Conditions: a licensed university or visoka škola (st. 1), the police,
no approval. Exception: preventing or stopping a crime (st. 3). Statut Brčko distrikta čl. 1 st. 4:
"Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija
Bosne i Hercegovine" (`outranks` Brčko norms). -/
def stateNoAccess : Norm Situation Conduct :=
  { source := ozvo "čl. 23 st. 2",
    scope := fun s => s.licensedInstitution = true ∧ s.police = true ∧ s.institutionApproval = false,
    exceptions := [crimePrevention],
    outranks := fun src => src.jurisdiction = .brcko,
    deontic := .duty fun _ c => c.enter = false }

/-- Brčko čl. 8 st. 3: "da bi se … spriječilo nastupanje štetnih posljedica od prirodnih nepogoda ili
drugih nesreća, organi iz stava 2 ovog člana … mogu preduzeti neophodne mjere unutar objekta
visokoškolske ustanove". Conditions: a Brčko higher education institution, the police (an organ of
st. 2), no approval (the case st. 3 excepts from st. 2), the disaster or accident aim, necessary
measures (open term). -/
def brckoDisaster : Norm Situation Conduct :=
  { source := zvoBd "čl. 8 st. 3",
    scope := fun s => s.brckoInstitution = true ∧ s.police = true ∧ s.institutionApproval = false ∧
      s.disasterOrAccident = true ∧ necessaryMeasures.Holds s,
    deontic := .permission fun _ c => c.enter = true }

/-- The witness: a flood reaches a licensed university in Brčko District at night; the police must go in
to move equipment and close off the building to prevent harm; nobody has reached the rector for approval;
no crime is involved. -/
def witness : Situation :=
  { licensedInstitution := true, brckoInstitution := true, police := true, institutionApproval := false,
    preventOrStopCrime := false, disasterOrAccident := true }

theorem state_applies : stateNoAccess.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateNoAccess, List.mem_singleton] at he
  subst he
  simp [crimePrevention, witness]

theorem brcko_applies (h : Determined [necessaryMeasures] witness) : brckoDisaster.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h _ (List.mem_singleton.mpr rfl)⟩

theorem clash : Deontic.Clash stateNoAccess.deontic brckoDisaster.deontic witness :=
  ⟨⟨true⟩, rfl, by decide⟩

/-- Police entering a Brčko university to prevent harm from a flood without the rector's approval: if the
entry is determined necessary, the Brčko law allows it and the Okvirni zakon denies access. Different
legal orders, neither yielding: genuine. -/
theorem conflict (h : Determined [necessaryMeasures] witness) :
    GenuineConflict stateNoAccess brckoDisaster :=
  ⟨witness, ⟨state_applies, brcko_applies h, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Under Statut čl. 1 st. 4 the state norm is the one to apply (superior); the Brčko norm is the one out
of line with the state law. -/
theorem state_prevails (h : Determined [necessaryMeasures] witness) :
    Prevails stateNoAccess brckoDisaster witness := by
  refine ⟨state_applies, brcko_applies h, ⟨.superior, ?_⟩, ?_⟩
  · exact ⟨Or.inr (Or.inr rfl), fun h => h⟩
  · intro β h
    cases β with
    | specialis => exact Jurisdiction.noConfusion (h.1 : Jurisdiction.brcko = Jurisdiction.state)
    | posterior => exact Jurisdiction.noConfusion (h.1 : Jurisdiction.brcko = Jurisdiction.state)
    | superior =>
      rcases h.1 with h | h | h
      · exact Jurisdiction.noConfusion (h.1 : Jurisdiction.brcko = Jurisdiction.state)
      · exact Jurisdiction.noConfusion (h.1 : Jurisdiction.brcko = Jurisdiction.state)
      · exact h
    | express =>
      rcases h with h | h
      · exact h
      · exact h.1

end BihLaw.Findings.Bih0333CrossCheck
