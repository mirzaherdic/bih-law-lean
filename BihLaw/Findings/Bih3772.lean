import BihLaw.Defeasible

/-!
# BIH-3772 (rejected): rights suspended in an emergency declared in Republika Srpska for a flood (Ustav Republike Srpske čl. 81 st. 3, 70 st. 4) and the conditions for departing from the European Convention (čl. 15 st. 1)

Formalized in MH-2657.

* Ustav RS čl. 81 st. 3: 'Aktima Narodne skupštine, odnosno aktima predsjednika Republike ako Narodna skupština ne može da se sastane, za vrijeme ratnog stanja koje proglase institucije Bosne i Hercegovine i vanrednog stanja mogu se, izuzetno, dok
  to stanje traje, obustaviti pojedine odredbe Ustava koje se odnose na … pojedine ljudske slobode i prava, osim sloboda i prava iz čl. 10, 11, 13, 14, 15, 17, 18, 19, 20, 24. i 25. Ustava'. Čl. 70 st. 4: an emergency also 'usljed elementarnih
  nepogoda (poplava, zemljotresa i požara)', for the Republic or a part of it.
* Convention čl. 15 st. 1: 'U doba rata ili druge javne opasnosti koja prijeti opstanku nacije, svaka visoka strana ugovornica može preduzeti mjere koje odstupaju od njenih obaveza po ovoj konvenciji, i to u najnužnijoj mjeri …'. Without such a
  danger the obligations stand (čl. 1, for example čl. 5 and 11).
* Ustav BiH čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini'; st. 6: bodies in the entities apply them.

**Why nothing collides.** The two texts speak of different acts. Čl. 81 st. 3 lets the Assembly suspend 'odredbe Ustava', provisions of that Constitution. It does not name the Convention and does not say that a body may then do what the Convention
forbids. The Convention speaks of 'mjere koje odstupaju' from its obligations; it does not ask that a right also stand in an entity's constitution. While čl. 30 of the Constitution of RS is suspended, čl. 11 of the Convention goes on applying
directly, and every measure has to keep to it. An inference from the words 'odredbe Ustava': `conflict_if_departure_covered` proves the reading not taken, on which the suspension also covers departures from the Convention.

A measure taken under a suspension may well breach the Convention. That is a question about the measure.
-/

namespace BihLaw.Findings.Bih3772

open BihLaw

/-- A state of emergency declared by the National Assembly of Republika Srpska. War is left out: it is the case čl. 15 names first. -/
structure Emergency where
  /-- 'dok to stanje traje' -/
  inForce : Bool
  /-- declared for a natural disaster (čl. 70 st. 4) -/
  disaster : Bool
  /-- only for a part of the Republic -/
  partOnly : Bool
  deriving Repr, DecidableEq

/-- What the Assembly, or the President in its place, lays down for the emergency. -/
structure Act where
  /-- provisions of the Constitution of RS on freedoms and rights are suspended -/
  suspends : Bool
  /-- one of them is a right čl. 81 st. 3 keeps out of reach -/
  touchesListed : Bool
  /-- the act orders or allows a measure that the Convention's ordinary rules (its own limits included) forbid -/
  departs : Bool
  deriving Repr, DecidableEq

def rsSource : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05", article := "čl. 81 st. 3, čl. 70 st. 4" }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: European Court of Human Rights, Bosnian translation)", article := "čl. 1, čl. 15 st. 1" }

/-- `Holds`: the emergency is a public danger that threatens the life of the nation. -/
def threat : OpenTerm Emergency :=
  { term := "javne opasnosti koja prijeti opstanku nacije", source := conventionSource
    decidedBy := "the state that departs from the Convention, under review by the European Court of Human Rights"
    why := "the Convention gives no measure of the danger" }

/-- Ustav RS čl. 81 st. 3 (quoted above). Condition: the emergency is in force. Allowed: an act that suspends provisions of this Constitution, none of the listed ones. The words cover the suspension alone, so an act that also departs from the
Convention is not what they allow. -/
def suspension : Norm Emergency Act :=
  { source := rsSource
    scope := fun s => s.inForce = true
    deontic := .permission fun _ c => c.suspends = true ∧ c.touchesListed = false ∧ c.departs = false }

/-- The Convention where čl. 15 st. 1 gives no way out. Compliant: no departure. `outranks` covers laws only (Ustav BiH čl. II st. 2, 'prioritet nad svim ostalim zakonima'). -/
def noDeparture : Norm Emergency Act :=
  { source := conventionSource
    scope := fun _ => True
    exceptions := [{ source := conventionSource, holds := threat.Holds }]
    outranks := fun src => src.rank = .law
    deontic := .duty fun _ c => c.departs = false }

theorem no_collision (s : Emergency) : ¬ Collide suspension noDeparture s :=
  fun ⟨_, _, _, ha, hn⟩ => hn ha.2.2

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict suspension noDeparture :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- The permission is not empty: an act that only suspends is allowed and keeps the Convention. -/
theorem both_met (s : Emergency) (h : s.inForce = true) :
    suspension.applies s ∧ (∃ c : Act, c.suspends = true ∧ c.touchesListed = false ∧ c.departs = false) :=
  ⟨Norm.applies_of_no_exceptions rfl h, ⟨true, false, false⟩, rfl, rfl, rfl⟩

/-! ## The reading not taken -/

/-- Čl. 81 st. 3 read as covering whatever is then done against the suspended right, a departure from the Convention included. -/
def suspensionWithMeasures : Norm Emergency Act :=
  { suspension with deontic := .permission fun _ c => c.suspends = true ∧ c.touchesListed = false }

/-- A flood in one part of the Republic. -/
def flood : Emergency := { inForce := true, disaster := true, partOnly := true }

/-- On that reading the two collide, if the flood is no danger to the life of the nation. -/
theorem conflict_if_departure_covered (h : ¬ threat.Holds flood) : GenuineConflict suspensionWithMeasures noDeparture :=
  ⟨flood, ⟨Norm.applies_of_no_exceptions rfl rfl,
      ⟨trivial, fun e he => by rw [List.mem_singleton.mp he]; exact h⟩,
      ⟨true, false, true⟩, ⟨rfl, rfl⟩, fun hd => Bool.noConfusion hd⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

end BihLaw.Findings.Bih3772
