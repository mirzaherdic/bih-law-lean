import BihLaw.Defeasible

/-!
# BIH-4172: the mother's personal number in the report of a birth

Formalized in MH-3668. The shape is that of BIH-2348.

* FBiH Pravilnik o obliku, sadržaju i načinu vođenja individualnih izvještajnih obrazaca … (61/18, 72/22) čl. 2 st. 2 tač. j, st. 3: the report of a birth is filled in on the form of Prilog 1, a part of the rulebook; čl. 3: institutions 'obavezni su popunjavati i dostavljati' it to the cantonal public health institute. Obrazac 10 (10-I-PP), 'PODACI O
  MAJCI', field 11: 'Prezime /ime oca/ ime', 'Matični broj'. Čl. 8a (applied from 1. 1. 2023): the institutions enter the data of the form in the Institute's electronic system RegiZ.
* State Zakon o jedinstvenom matičnom broju (32/01 … 84/15) čl. 18 st. 1: 'Samo ako je to zakonom izričito propisano, JMB se upisuje u ličnu kartu, …, kao i druge evidencije i javne isprave građana.'

**'Matični broj' is the personal number.** The printed form (61/18 p. 76) has thirteen boxes for it, and the JMB 'sastoji se od 13 brojeva' (number law čl. 4).

**Is the law on records the express law? The reading adopted is no.** FBiH Zakon o evidencijama u oblasti zdravstva (37/12) čl. 39 st. 1 tač. a has the 'osnovna medicinska dokumentacija' contain the JMBG. Čl. 42 st. 1 lists that documentation and the report is not on the list; čl. 54 st. 1 calls the report forms 'dijela medicinske dokumentacije', without
'osnovne', and lists them on their own (st. 3). The article on the record of births (čl. 19 st. 1) names health data only, no name and no number. Čl. 55 lets the minister regulate the form and content of the report, which is no express rule in a law on the number. Against it: čl. 54 stands in the same part as čl. 39, and čl. 39 st. 3 forbids the identity data only in collective
reports. If čl. 39 reaches the report, nothing collides (`no_collision_if_art39_reaches_reports`).

**Is the report a record ('evidencija')?** It is filled in from the documentation, sent to the institute and entered in RegiZ, and the law calls such forms the basis for entries in the records (čl. 54 st. 2). The reading adopted is yes; otherwise nothing collides (`no_collision_if_no_record`).

**Čl. 20 of the number law** ('JMB upisan u ličnu kartu služi kao osnov za upisivanje JMB u sve druge javne isprave i evidencije') says from which document the number is copied. As a general permission it would empty 'samo' (so BIH-2348).

**Priority.** A bylaw of one legal order against a law of another: nothing reconciles them.
-/

namespace BihLaw.Findings.Bih4172

open BihLaw

/-- A birth in a hospital in the Federation. -/
structure Birth where
  /-- the mother has a personal number -/
  motherHasNumber : Bool
  /-- a law, other than čl. 39 of the records law, expressly prescribes the number for this report -/
  lawPrescribes : Bool
  deriving Repr

/-- How the hospital fills in field 11. -/
structure Conduct where
  entersNumber : Bool
  deriving Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o obliku, sadržaju i načinu vođenja individualnih izvještajnih obrazaca i drugih pomoćnih obrazaca za vođenje evidencija"
    gazette := "Službene novine Federacije BiH 61/18, 72/22", article := article }

def numberLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju", gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article := article }

def recordsLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o evidencijama u oblasti zdravstva", gazette := "Službene novine Federacije BiH 37/12", article := article }

/-- Rulebook čl. 2 st. 3, čl. 3 and Obrazac 10 (quoted above). Condition: a mother with a number; for one without, the field stays empty. -/
def fillInNumber : Norm Birth Conduct :=
  { source := rulebook "Obrazac 10"
    enacted := 20180811
    scope := fun b => b.motherHasNumber = true
    deontic := .duty fun _ c => c.entersNumber = true }

/-- Number law čl. 18 st. 1 (quoted above). Condition: a person with a number; the record is the report of the birth. Exception: a law that expressly prescribes the number. `more` holds what a further reading adds. -/
def onlyByLaw (more : List (Exception Birth)) : Norm Birth Conduct :=
  { source := numberLaw "čl. 18 st. 1"
    enacted := 20020328
    scope := fun b => b.motherHasNumber = true
    exceptions := { source := numberLaw "čl. 18 st. 1", holds := fun b => b.lawPrescribes = true } :: more
    deontic := .duty fun _ c => c.entersNumber = false }

/-- Witness: a citizen with a personal number gives birth in a hospital in the Federation, which fills in the report. No law expressly prescribes the number for it. -/
def witness : Birth := { motherHasNumber := true, lawPrescribes := false }

/-- The form has the hospital enter the mother's number; the number law forbids it in a record for which no law expressly prescribes it. -/
theorem conflict : GenuineConflict fillInNumber (onlyByLaw []) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [fillInNumber, onlyByLaw, rulebook, numberLaw]) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [onlyByLaw, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [witness]
  · intro c hc
    have h1 : c.entersNumber = true := hc.1
    have h2 : c.entersNumber = false := hc.2
    simp [h1] at h2

/-! ## Controls -/

/-- If a law expressly prescribed the number for the report, nothing would collide. -/
theorem no_collision_if_law (b : Birth) (h : b.lawPrescribes = true) : ¬ Collide fillInNumber (onlyByLaw []) b :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- The reading not taken: čl. 39 st. 1 tač. a also covers the report forms. -/
def art39Reaches : Exception Birth := { source := recordsLaw "čl. 39 st. 1 tač. a", holds := fun _ => True }

theorem no_collision_if_art39_reaches_reports (b : Birth) : ¬ Collide fillInNumber (onlyByLaw [art39Reaches]) b :=
  not_collide_of_defeated_right ⟨art39Reaches, by simp [onlyByLaw], trivial⟩

/-- The reading not taken: a report sent to an institute is no 'evidencija' of citizens. -/
def noRecord : Exception Birth := { source := numberLaw "čl. 18 st. 1", holds := fun _ => True }

theorem no_collision_if_no_record (b : Birth) : ¬ Collide fillInNumber (onlyByLaw [noRecord]) b :=
  not_collide_of_defeated_right ⟨noRecord, by simp [onlyByLaw], trivial⟩

end BihLaw.Findings.Bih4172
