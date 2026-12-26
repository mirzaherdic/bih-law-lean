import BihLaw.Defeasible

/-!
# BIH-2360: the personal number in the central record of citizens (Uputstvo 27/00 čl. 3 with čl. 1) and only where a law expressly orders it (Zakon o jedinstvenom matičnom broju čl. 18)

Formalized in MH-1772.

* Uputstvo 27/00 čl. 3: the Ministry 'upisuje u centralnu evidenciju slijedeće podatke: … jedinstveni matični broj (JMBG).' čl. 1 st. 2: the record is that of 'svih državljana
  BiH'; the title and čl. 1 st. 1 name those 'koja su stekla državljanstvo BiH nakon 6. aprila 1992. godine' by naturalisation.
* Zakon o jedinstvenom matičnom broju (32/01, later than the Uputstvo) čl. 18 st. 1: 'Samo ako je to zakonom izričito propisano, JMB se upisuje u … evidenciju o
  državljanstvu, kao i druge evidencije i javne isprave građana.'
* The law that does so: Zakon o državljanstvu BiH čl. 35 st. 3 ('Evidencije iz ovog člana i evidencije iz člana 36. sadrže jedinstveni matični broj, ako je određen'). Of
  persons who are citizens, the Ministry's records of čl. 35 hold those admitted under a treaty, those of special benefit, and those naturalised between
  6 April 1992 and 1 January 2006. The records of čl. 35 st. 2 are kept by the entities and Brčko, those of čl. 36 are files on consents and later entries: other records.

So for a citizen by birth, and for one naturalised by an entity body after 1 January 2006, no law read in `corpus/` orders the number in the central record.

**Which persons are in the record.** The witness was naturalised in 2010, so that the conflict holds on the narrow reading of the title too (`conflict_naturalised`).
On čl. 1 st. 2 it holds for a citizen by birth as well (`collide_by_birth`), though a list that begins with 'broj rješenja' suits such a person badly.

**Does the Uputstvo still govern?** No act repeals it expressly. The records rulebook 7/14 has the number only for the persons of its čl. 2, the same three groups; it
says nothing of others, so it does not displace the Uputstvo for them.

**Priority.** A bylaw against a law: *lex superior* names the law and does not settle.
-/

namespace BihLaw.Findings.Bih2360

open BihLaw

/-- How the person became a citizen. -/
inductive Ground where
  | birth
  | treaty
  | specialBenefit
  /-- naturalised by an entity body, on the day `YYYYMMDD` -/
  | naturalised (day : Nat)
  deriving DecidableEq, Repr

structure Person where
  ground : Ground
  /-- is a citizen (data of former citizens are not kept: Uputstvo čl. 6) -/
  citizen : Bool
  /-- a personal number was assigned -/
  numberAssigned : Bool
  deriving DecidableEq, Repr

/-- The person is in a record for which Zakon o državljanstvu čl. 35 st. 3 orders the number (st. 1 tač. a). -/
def LawOrders : Ground → Prop
  | .birth => False
  | .treaty => True
  | .specialBenefit => True
  | .naturalised d => 19920406 ≤ d ∧ d < 20060101

/-- The narrow reading of the record, by the title and čl. 1 st. 1. -/
def Naturalised : Ground → Prop
  | .specialBenefit => True
  | .naturalised d => 19920406 < d
  | _ => False

def instruction : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o vođenju centralne evidencije lica koja su stekla državljanstvo BiH putem naturalizacije",
    gazette := "Službeni glasnik BiH 27/00", article := "čl. 1 st. 2, čl. 3" }

/-- Uputstvo čl. 3 with čl. 1 st. 2 (quoted above). Conditions: a citizen; a number was assigned (there is something to enter). Compliant: the number is entered
(`true`) in the central record. -/
def enter : Norm Person Bool :=
  { source := instruction
    enacted := 20001027
    scope := fun p => p.citizen = true ∧ p.numberAssigned = true
    deontic := .duty fun _ entered => entered = true }

/-- The same on the narrow reading. -/
def enterNaturalised : Norm Person Bool :=
  { enter with scope := fun p => p.citizen = true ∧ p.numberAssigned = true ∧ Naturalised p.ground }

/-- Zakon o jedinstvenom matičnom broju čl. 18 st. 1 (quoted above), for the central record, a record of citizenship. Condition: no law expressly orders the number there.
Compliant: it is not entered. -/
def onlyByLaw : Norm Person Bool :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju",
        gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article := "čl. 18 st. 1" }
    scope := fun p => ¬ LawOrders p.ground
    deontic := .duty fun _ entered => entered = false }

/-- Naturalised by the Federal Ministry on 1 June 2010; a number was then assigned. -/
def ana : Person := ⟨.naturalised 20100601, true, true⟩

theorem clash (p : Person) : Deontic.Clash enter.deontic onlyByLaw.deontic p := by
  intro c ⟨h1, h2⟩
  have h1' : c = true := h1
  have h2' : c = false := h2
  rw [h1'] at h2'
  cases h2'

theorem ana_not_ordered : ¬ LawOrders ana.ground := by
  intro ⟨_, h⟩
  exact absurd h (by decide)

/-- Witness: `ana`. The Uputstvo has the number entered in the central record; no law orders it there, so the law on personal numbers forbids it. -/
theorem conflict : GenuineConflict enter onlyByLaw :=
  ⟨ana, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ana_not_ordered, clash ana⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same on the narrow reading of the record. -/
theorem conflict_naturalised : GenuineConflict enterNaturalised onlyByLaw :=
  ⟨ana, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by show 19920406 < 20100601; decide⟩, Norm.applies_of_no_exceptions rfl ana_not_ordered, clash ana⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A citizen by birth, on čl. 1 st. 2. -/
theorem collide_by_birth : Collide enter onlyByLaw ⟨.birth, true, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => h), clash _⟩

/-- Control: where the citizenship law orders the number, nothing collides. -/
theorem apart_if_ordered (p : Person) (h : LawOrders p.ground) : ¬ Collide enter onlyByLaw p :=
  fun hc => hc.2.1.1 h

end BihLaw.Findings.Bih2360
