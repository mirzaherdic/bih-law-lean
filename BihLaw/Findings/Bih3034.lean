import BihLaw.Defeasible

/-!
# BIH-3034: the personal number in the registers of driving licences and vehicles: recorded (state Pravilnik o sadržaju i načinu vođenja evidencija čl. 27 tač. a, 33 tač. aa) vs entered in records only where a law expressly prescribes it (state Zakon o jedinstvenom matičnom broju čl. 18 st. 1)

Formalized in MH-2862. The same shape as BIH-2348 and BIH-2360.

* Rulebook of the Council of Ministers (Službeni glasnik BiH 55/15) čl. 27: 'Evidencija vozačkih dozvola sadrži sljedeće podatke u svakom pojedinačnom zapisu: a) JMB; …'; čl. 33: the record of
  registered vehicles holds '… aa) JMB/JIB vlasnika'. JMB is the number of a natural person, JIB that of a legal person.
* Number law (32/01 to 84/15) čl. 18 st. 1: 'Samo ako je to zakonom izričito propisano, JMB se upisuje u … vozačku dozvolu, … kao i druge evidencije i javne isprave građana.'

**No law read prescribes it.**
* Road traffic law: čl. 9 tač. 9, 10, 187, 207, 244 and 252a speak of the registers and never of the number; čl. 10 st. 3 and 252a leave the content to a rulebook. Čl. 207 st. 1 has vehicles recorded
  'u skladu s odgovarajućim zakonom o centralnoj evidenciji i razmjeni podataka', now the Agency law.
* Agency law (56/08): čl. 20 lists the registers; čl. 21 tač. b leaves their content and links to the Council. It names no number for them. A power to regulate is not an express rule in a law: read as one
  (`no_collision_if_power_suffices`), 'izričito' would mean nothing.
* Number law čl. 18 st. 2 leaves only the way of processing to the authority, and only for the records of st. 1.

**Čl. 20 of the number law** ('JMB upisan u ličnu kartu služi kao osnov za upisivanje JMB u sve druge javne isprave i evidencije') says from which document the number is copied. Read as a general
permission it would empty 'samo' in čl. 18 (`no_collision_if_card_suffices`).

**Priority.** A bylaw against a law: *lex superior* names the law and does not settle, and the later date of the bylaw does not help it.
-/

namespace BihLaw.Findings.Bih3034

open BihLaw

inductive Register where
  | drivingLicences
  | vehicles
  deriving DecidableEq, Repr

/-- An entry in one of the two registers: the holder of the licence or the owner of the vehicle. -/
structure Entry where
  register : Register
  naturalPerson : Bool
  hasNumber : Bool
  /-- a law expressly prescribes the number for the register -/
  lawPrescribes : Bool
  /-- has an identity card with the number -/
  hasCard : Bool
  deriving Repr

structure Conduct where
  entersNumber : Bool
  deriving DecidableEq, Repr

def numberLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju", gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article }

/-- Rulebook čl. 27 tač. a and čl. 33 tač. aa (quoted above). Conditions: an entry in either register, for a natural person who has a number. -/
def enterNumber : Norm Entry Conduct :=
  { source := { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o sadržaju i načinu vođenja evidencija", gazette := "Službeni glasnik BiH 55/15",
                article := "čl. 27 tač. a, čl. 33 tač. aa" }
    enacted := 20150721
    scope := fun e => (e.register = .drivingLicences ∨ e.register = .vehicles) ∧ e.naturalPerson = true ∧ e.hasNumber = true
    deontic := .duty fun _ c => c.entersNumber = true }

/-- Number law čl. 18 st. 1 (quoted above). Condition: a person with a number. Exception: a law expressly prescribes the entry. `more`: the readings not taken. -/
def onlyByLaw (more : List (Exception Entry)) : Norm Entry Conduct :=
  { source := numberLaw "čl. 18 st. 1"
    enacted := 20020328
    scope := fun e => e.naturalPerson = true ∧ e.hasNumber = true
    exceptions := { source := numberLaw "čl. 18 st. 1", holds := fun e => e.lawPrescribes = true } :: more
    deontic := .duty fun _ c => c.entersNumber = false }

/-- A citizen with a number, in either register. -/
def witness (r : Register) : Entry := { register := r, naturalPerson := true, hasNumber := true, lawPrescribes := false, hasCard := true }

theorem collide (r : Register) : Collide enterNumber (onlyByLaw []) (witness r) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨by cases r <;> simp [witness], rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [onlyByLaw, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [witness]
  · intro c hc
    exact Bool.noConfusion ((show c.entersNumber = true from hc.1).symm.trans hc.2)

/-- The witness in words: a citizen is issued a driving licence. The rulebook has the record begin with the personal number; no law read prescribes it there, so the number law forbids the entry.
`collide .vehicles` is the same for the owner of a car. -/
theorem conflict : GenuineConflict enterNumber (onlyByLaw []) :=
  ⟨witness .drivingLicences, collide .drivingLicences,
    unsettled_of_rank_ne (by simp [enterNumber, onlyByLaw, numberLaw]) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If a law expressly prescribed the number for the register, nothing would collide. -/
theorem no_collision_if_law (e : Entry) (h : e.lawPrescribes = true) : ¬ Collide enterNumber (onlyByLaw []) e :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

/-- The reading of čl. 20 not taken: a number on the identity card may be entered everywhere. -/
def cardSuffices : Exception Entry := { source := numberLaw "čl. 20", holds := fun e => e.hasCard = true }

theorem no_collision_if_card_suffices (e : Entry) (h : e.hasCard = true) : ¬ Collide enterNumber (onlyByLaw [cardSuffices]) e :=
  fun hc => hc.2.1.2 cardSuffices (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h

/-- The reading of the Agency law not taken: the Council's power over the content of the registers is enough. -/
def powerSuffices : Exception Entry :=
  { source := { jurisdiction := .state, rank := .law,
                act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 56/08", article := "čl. 21 tač. b" }
    holds := fun _ => True }

theorem no_collision_if_power_suffices (e : Entry) : ¬ Collide enterNumber (onlyByLaw [powerSuffices]) e :=
  fun hc => hc.2.1.2 powerSuffices (List.mem_cons_of_mem _ (List.mem_cons_self ..)) trivial

end BihLaw.Findings.Bih3034
