import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0840, cross-check (MH-1149)

Second formalization, written without reading `BihLaw.Findings.Bih0840` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1149 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/` (Službene novine Kantona Sarajevo 36/22, 28/25).

**The texts.**

* Framework law čl. 23 st. 2: "Bez odobrenja rektora univerziteta, direktora visoke škole ili lica koje su oni ovlastili,
  policija i drugi organi za gonjenje i sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj školi."
* Framework law čl. 23 st. 3: "Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela mogu
  se preduzeti neophodne mjere …".
* Cantonal law čl. 11 st. 2: "Bez odobrenja rektora univerziteta, dekana organizacione jedinice, direktora visoke škole ili lica
  koje su oni posebno ovlastili, policija i drugi organi za gonjenje i sprečavanje krivičnih djela ne smiju ući u objekte i
  prostore visokoškolskih ustanova, osim u slučaju kada imaju validan sudski nalog."
* Framework law čl. 63 st. 1: "… kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona
  …"; st. 2 leaves to the cantons only "pitanja … koja nisu regulirana ovim zakonom". So the framework law binds the
  canton's, and as the two are laws of different legal orders with no clause yielding, nothing reconciles them.
* Framework law čl. 65: it does not apply to "teološke fakultete, visoke teološke škole i akademije" (an exception to
  each of its norms below). The cantonal law has no such clause (čl. 170 only keeps the faculties' legal personality).

**Readings.**

* The cantonal sentence forbids entry without an approval or an order; with either it lets the police in ('osim u slučaju
  kada imaju validan sudski nalog'). That is the permission formalized. The framework sentence lists its approvals and has
  one exception, st. 3; it names no court order.
* A dean the rector has authorised is a 'lice koje su oni ovlastili' under the framework law too. The clash over deans
  is therefore only where the dean approves without such an authorisation.
* St. 3 is an exception for measures to prevent a crime or stop one being committed; false in both witnesses, where the
  police look into a crime already completed.
* Cantonal st. 4 (searches in the presence of the rector, dean or director) limits how a search is made, not entry. The
  criminal procedure codes, under which a court gives its order, are outside this pair: whether they displace the
  framework law is another question than whether the canton's law agrees with it.

**The witnesses.** Police with a valid court order, and police with the approval of a dean the rector has not authorised,
at a faculty building of a university of the canton, investigating a completed crime.
-/

namespace BihLaw.Findings.Bih0840CrossCheck

open BihLaw

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- The kind of institution (framework law čl. 10 st. 1). -/
inductive Institution where
  | university
  /-- 'visoka škola' -/
  | college
  deriving DecidableEq, Repr

/-- The police, or another body for prosecuting and preventing crimes, wants to enter a higher education institution. -/
structure Situation where
  institution : Institution
  /-- the head approved: the rector of a university, the director of a college -/
  headApproved : Bool
  /-- a person the head authorised (a dean too, if so authorised) approved -/
  authorisedApproved : Bool
  /-- the dean of the organisational unit approved, or a person the dean authorised, without the rector's authorisation -/
  deanApproved : Bool
  /-- 'imaju validan sudski nalog' -/
  courtOrder : Bool
  /-- the entry is a necessary measure to prevent a crime or stop one being committed -/
  preventsOrStopsCrime : Bool
  /-- the institution is one the canton's law governs (čl. 1) -/
  inCanton : Bool
  /-- a theological faculty, school or academy -/
  theological : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | enter
  | stayOut
  deriving DecidableEq, Repr

/-- Framework law čl. 23 st. 2: without the approval of the rector, the director or a person they authorised, no access.
Exceptions: st. 3 (preventing or stopping a crime) and čl. 65 (theological institutions). -/
def stateNoAccess : Norm Situation Conduct where
  source := stateSrc "čl. 23 st. 2"
  enacted := 20070815
  scope s := s.headApproved = false ∧ s.authorisedApproved = false
  exceptions :=
    [{ source := stateSrc "čl. 23 st. 3", holds := fun s => s.preventsOrStopsCrime = true },
     { source := stateSrc "čl. 65", holds := fun s => s.theological = true }]
  deontic := .duty fun _ c => c = .stayOut

/-- Cantonal law čl. 11 st. 2: entry is open with the approval of the rector, the dean of the unit (a university has them),
the director or a person they authorised, or with a valid court order. -/
def cantonEntry : Norm Situation Conduct where
  source := cantonSrc "čl. 11 st. 2"
  enacted := 20220916
  scope s := s.inCanton = true ∧
    (s.headApproved = true ∨ s.authorisedApproved = true ∨
      (s.institution = .university ∧ s.deanApproved = true) ∨ s.courtOrder = true)
  deontic := .permission fun _ c => c = .enter

/-- A court order and no approval from anyone. -/
def withOrder : Situation :=
  { institution := .university, headApproved := false, authorisedApproved := false, deanApproved := false
    courtOrder := true, preventsOrStopsCrime := false, inCanton := true, theological := false }

/-- The approval of a dean the rector has not authorised, and no court order. -/
def withDean : Situation := { withOrder with deanApproved := true, courtOrder := false }

/-- Wherever both norms govern, the canton lets the police in and the framework law keeps them out. -/
theorem collide_everywhere (s : Situation) (hc : cantonEntry.applies s) (hs : stateNoAccess.applies s) :
    GenuineConflictAt cantonEntry stateNoAccess s :=
  ⟨⟨hc, hs, .enter, rfl, fun h => nomatch (show Conduct.enter = .stayOut from h)⟩,
    unsettled_of_order_ne (by simp [cantonEntry, stateNoAccess, stateSrc, cantonSrc]) (fun h => h) (fun h => h)⟩

/-- Police with a valid court order and no approval, investigating a completed crime at a university of the canton. -/
theorem conflict : GenuineConflict cantonEntry stateNoAccess :=
  ⟨withOrder, collide_everywhere _
    (Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr (Or.inr rfl))⟩)
    ⟨⟨rfl, rfl⟩, by simp [stateNoAccess, withOrder]⟩⟩

/-- The same police without an order, let in by a dean the rector has not authorised. -/
theorem conflict_dean : GenuineConflict cantonEntry stateNoAccess :=
  ⟨withDean, collide_everywhere _
    (Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩))⟩)
    ⟨⟨rfl, rfl⟩, by simp [stateNoAccess, withDean, withOrder]⟩⟩

end BihLaw.Findings.Bih0840CrossCheck
