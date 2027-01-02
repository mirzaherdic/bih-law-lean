import BihLaw.Defeasible

/-!
# BIH-4162: personal number of foster carers and persons in care: entered in the central register (FBiH Pravilnik 35/18 čl. 5 tač. 2 e, čl. 6 tač. d, čl. 7 tač. 2 f) vs entered in records only where a law expressly prescribes it (state Zakon o jedinstvenom matičnom broju čl. 18 st. 1)

Formalized in MH-3665. Same shape as BIH-2348.

* **Rulebook** (Službene novine Federacije BiH 35/18). The forms of the central register are ones 'u koji se upisuju sljedeći podaci': čl. 5 tač. 2 'e) JMB' of a potential carer; čl. 6 the same data of a carer, and 'd) JMB smještenog hranjenika';
  čl. 7 tač. 2 'f) JMB' of a person in care. Čl. 3 st. 4: the centre enters the data.
* **Number law** čl. 18 st. 1: 'Samo ako je to zakonom izričito propisano, JMB se upisuje u ličnu kartu, … kao i druge evidencije i javne isprave građana.' The register is such an 'other record'.

**No law prescribes it.** The foster care law (Službene novine Federacije BiH 19/17) čl. 51 st. 1 orders the register and st. 4 says 'Sadržaj i način vođenja registra i evidencije iz stava (1) ovog člana propisuje federalni ministar'. It names the number
nowhere. A power to prescribe the content is not an express rule in a law on the number; if it were, 'izričito' would add nothing. An inference: `no_collision_if_power_suffices` is the other reading. Where the Federation wanted the number in records of
social protection its laws say so: law on institutions of social protection čl. 38 st. 4 tač. c ('JMB'), law 13/25 on support for persons with disabilities čl. 46 st. 3 ('uključujući i njihov jedinstveni matični broj').

**Law 13/25** covers the record of the Ministry on those who apply for or have a right under it. The witness is a carer with no such right (`lawPrescribes` false; `no_collision_if_law`).

**Čl. 18 st. 2** leaves the manner of processing the number 'u evidencijama i javnim ispravama iz prethodnog stava' to the body that regulates the record: that is how, not whether. **Čl. 20** ('JMB upisan u ličnu kartu služi kao osnov za upisivanje JMB u sve
druge javne isprave i evidencije') says from which document the number is copied; as a general permission it would leave 'samo' without effect (`no_collision_if_card_suffices`).

**Dates.** The number law: in force 90 days after 28. 12. 2001; the rulebook: 17. 5. 2018. Čl. 18 has no time for alignment.

**Priority.** A bylaw of the Federation and a law of the state: no clause orders them, and the later date of the rulebook does not help it.
-/

namespace BihLaw.Findings.Bih4162

open BihLaw

/-- A person entered in the central register. -/
structure Person where
  /-- a potential carer, a carer or a person in care (rulebook čl. 5, 6, 7) -/
  inRegister : Bool
  hasNumber : Bool
  /-- a law expressly prescribes the number for this record -/
  lawPrescribes : Bool
  /-- a law lets a body prescribe the content of this record (foster care law čl. 51 st. 4) -/
  lawLeavesContent : Bool
  /-- has an identity card with the number -/
  hasCard : Bool
  deriving Repr

/-- Whether the centre enters the number. -/
abbrev Entry := Bool

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o centralnom registru u oblasti hraniteljstva u Federaciji Bosne i Hercegovine", gazette := "Službene novine Federacije BiH 35/18", article := "čl. 5 tač. 2; čl. 6 tač. d; čl. 7 tač. 2" }

def numberLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju", gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article }

/-- Rulebook čl. 5 tač. 2 e, čl. 6 tač. d, čl. 7 tač. 2 f (quoted above). -/
def enterNumber : Norm Person Entry :=
  { source := rulebook
    enacted := 20180517
    scope := fun p => p.inRegister = true ∧ p.hasNumber = true
    deontic := .duty fun _ c => c = true }

/-- Number law čl. 18 st. 1 (quoted above); `more`: exceptions on readings not taken. -/
def onlyByLaw (more : List (Exception Person)) : Norm Person Entry :=
  { source := numberLaw "čl. 18 st. 1"
    enacted := 20020328
    scope := fun p => p.hasNumber = true
    exceptions := { source := numberLaw "čl. 18 st. 1", holds := fun p => p.lawPrescribes = true } :: more
    deontic := .duty fun _ c => c = false }

def witness : Person := { inRegister := true, hasNumber := true, lawPrescribes := false, lawLeavesContent := true, hasCard := true }

/-- The witness in words: the centre finds a citizen fit to be a foster carer; they have a personal number and no right under the law 13/25. The rulebook has the centre enter the number in the central register; no law expressly prescribes it
there, so the number law forbids the entry. -/
theorem conflict : GenuineConflict enterNumber (onlyByLaw []) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨rfl, ?_⟩, fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [onlyByLaw, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.noConfusion h

/-! ## Controls -/

/-- Where a law expressly prescribes the number for the record, nothing collides. -/
theorem no_collision_if_law (more : List (Exception Person)) (p : Person) (h : p.lawPrescribes = true) : ¬ Collide enterNumber (onlyByLaw more) p :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

/-- The reading not taken: a law that leaves the content of the record to a minister is express enough. -/
def powerSuffices : Exception Person := { source := numberLaw "čl. 18 st. 1", holds := fun p => p.lawLeavesContent = true }

theorem no_collision_if_power_suffices (p : Person) (h : p.lawLeavesContent = true) : ¬ Collide enterNumber (onlyByLaw [powerSuffices]) p :=
  fun hc => hc.2.1.2 powerSuffices (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h

/-- The reading of čl. 20 not taken: a number on the identity card may be entered everywhere. -/
def cardSuffices : Exception Person := { source := numberLaw "čl. 20", holds := fun p => p.hasCard = true }

theorem no_collision_if_card_suffices (p : Person) (h : p.hasCard = true) : ¬ Collide enterNumber (onlyByLaw [cardSuffices]) p :=
  fun hc => hc.2.1.2 cardSuffices (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h

end BihLaw.Findings.Bih4162
