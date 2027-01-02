import BihLaw.Defeasible

/-!
# BIH-4257: personal number of an official in the log of the Kanton Sarajevo anti-corruption Office: entered (decree on the Register čl. 4 st. 4) vs entered in records only where a law expressly prescribes it (state Zakon o jedinstvenom matičnom broju čl. 18 st. 1)

Formalized in MH-3688. Same shape as BIH-2348 (certified) and BIH-4162, but here a law does name the number, for the declaration form.

* **Decree** (Službene novine Kantona Sarajevo 25/19, 19/22) čl. 4 st. 3: the forms received 'evidentiraju se u djelovodniku'; st. 4: 'U djelovodnik se unose broj i datum prijema Obrasca prijave imovine i elektronskog obrasca i lični podaci o nosiocu javne funkcije, i
  to: ime i prezime, matični broj, prebivalište i/ili boravište.'
* **Number law** čl. 18 st. 1: 'Samo ako je to zakonom izričito propisano, JMB se upisuje u ličnu kartu, … kao i druge evidencije i javne isprave građana.'

**What the cantonal law prescribes** (18/19, 12/22). Čl. 17 st. 1 tač. c: the 'Obrazac prijave obavezno sadrži … matični broj, koji se ne objavljuje javno'; the form annexed to it has a field 'JMBG'. The form goes into the Register (čl. 6 st. 2 tač. b, st. 3) and the file (st. 4).
The law names no log. Čl. 24 has the Government regulate 'oblik, sadržaj i način vođenja Registra, kao i druga pitanja od značaja za vođenje Registra'.

**The reading taken.** Čl. 18 st. 1 asks for the law record by record: it lists single documents and records, and 'izričito' is about the entry in each. A law that puts the number in the form does not thereby put it in another book kept beside the Register.
An inference. The other readings are controls: the number prescribed for the same declaration is enough (`no_collision_if_form_suffices`); the power of čl. 24 is enough (`no_collision_if_power_suffices`), against which 'izričito' speaks (BIH-4162).

**Is the log an 'evidencija'?** The FBiH rulebook on office work (96/19, 91/23), which binds cantonal bodies (čl. 1), counts the 'djelovodnik predmeta i akata' among the 'osnovne knjige evidencija' (čl. 6 st. 2 tač. c). That is a record of cases and papers;
čl. 18 st. 1 may mean only records of persons ('evidencije … građana'). Čl. 4 st. 4 makes this log list persons, by name, number and residence, so it is read as one. If not, nothing collides (`no_collision_if_log_is_no_record_of_citizens`).

**Čl. 18 st. 2** is about how the number is processed in the records of st. 1, not whether. **Čl. 20** ('JMB upisan u ličnu kartu služi kao osnov za upisivanje JMB u sve druge javne isprave i evidencije') says from which document the number is copied; as a
general permission it would leave 'samo' without effect (`no_collision_if_card_suffices`).

**Dates and priority.** The decree: in force 28. 6. 2019, čl. 4 as amended 20. 5. 2022. A cantonal bylaw and a law of the state: no clause orders them, and the later date of the decree does not help it.
-/

namespace BihLaw.Findings.Bih4257

open BihLaw

/-- A declaration received by the Office, with the official who made it. -/
structure Declaration where
  /-- a property form or an electronic form was received (decree čl. 4 st. 3) -/
  received : Bool
  /-- the official has a personal number -/
  hasNumber : Bool
  /-- a law expressly prescribes the number for the log itself -/
  lawPrescribesForLog : Bool
  /-- a law prescribes the number in the declaration form (cantonal law čl. 17 st. 1 tač. c) -/
  lawPrescribesInForm : Bool
  /-- a law leaves other questions on keeping the Register to the Government (cantonal law čl. 24) -/
  lawLeavesKeeping : Bool
  /-- the log is kept by person as well as by paper: name, number, residence (decree čl. 4 st. 4) -/
  logListsPersons : Bool
  /-- the official has an identity card with the number -/
  hasCard : Bool
  deriving Repr

/-- Whether the clerk enters the number in the log. -/
abbrev Entry := Bool

def decree : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Uredba o uspostavljanju i vođenju Registra ličnih podataka o imovini i postupku provjere imovine nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 25/19, 19/22", article := "čl. 4 st. 4" }

def numberLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju", gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article }

/-- Decree čl. 4 st. 4 with st. 3 (quoted above). -/
def enterNumber : Norm Declaration Entry :=
  { source := decree
    enacted := 20190628
    scope := fun d => d.received = true ∧ d.hasNumber = true
    deontic := .duty fun _ c => c = true }

/-- Number law čl. 18 st. 1 (quoted above), for a record that lists persons; `more`: exceptions on readings not taken. -/
def onlyByLaw (more : List (Exception Declaration)) : Norm Declaration Entry :=
  { source := numberLaw "čl. 18 st. 1"
    enacted := 20020328
    scope := fun d => d.hasNumber = true ∧ d.logListsPersons = true
    exceptions := { source := numberLaw "čl. 18 st. 1", holds := fun d => d.lawPrescribesForLog = true } :: more
    deontic := .duty fun _ c => c = false }

def witness : Declaration :=
  { received := true, hasNumber := true, lawPrescribesForLog := false, lawPrescribesInForm := true, lawLeavesKeeping := true, logListsPersons := true, hasCard := true }

/-- The witness in words: a municipal councillor, a citizen with a personal number, files the yearly declaration of property. The decree has the clerk enter the number in the log; the law prescribes it for the form and for no log, so the number law
forbids this entry. -/
theorem conflict : GenuineConflict enterNumber (onlyByLaw []) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩, fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [onlyByLaw, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.noConfusion h

/-! ## Controls -/

/-- Where a law expressly prescribes the number for the log, nothing collides. -/
theorem no_collision_if_law (more : List (Exception Declaration)) (d : Declaration) (h : d.lawPrescribesForLog = true) : ¬ Collide enterNumber (onlyByLaw more) d :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

/-- The main reading not taken: it is enough that a law prescribes the number for the declaration which the log records. -/
def formSuffices : Exception Declaration := { source := numberLaw "čl. 18 st. 1", holds := fun d => d.lawPrescribesInForm = true }

theorem no_collision_if_form_suffices (d : Declaration) (h : d.lawPrescribesInForm = true) : ¬ Collide enterNumber (onlyByLaw [formSuffices]) d :=
  fun hc => hc.2.1.2 formSuffices (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h

/-- The reading not taken: the power of čl. 24 of the cantonal law is express enough. -/
def powerSuffices : Exception Declaration := { source := numberLaw "čl. 18 st. 1", holds := fun d => d.lawLeavesKeeping = true }

theorem no_collision_if_power_suffices (d : Declaration) (h : d.lawLeavesKeeping = true) : ¬ Collide enterNumber (onlyByLaw [powerSuffices]) d :=
  fun hc => hc.2.1.2 powerSuffices (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h

/-- If the log is a record of papers and no record of citizens, čl. 18 st. 1 does not reach it. -/
theorem no_collision_if_log_is_no_record_of_citizens (more : List (Exception Declaration)) (d : Declaration) (h : d.logListsPersons = false) :
    ¬ Collide enterNumber (onlyByLaw more) d :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- The reading of čl. 20 not taken: a number on the identity card may be entered everywhere. -/
def cardSuffices : Exception Declaration := { source := numberLaw "čl. 20", holds := fun d => d.hasCard = true }

theorem no_collision_if_card_suffices (d : Declaration) (h : d.hasCard = true) : ¬ Collide enterNumber (onlyByLaw [cardSuffices]) d :=
  fun hc => hc.2.1.2 cardSuffices (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h

end BihLaw.Findings.Bih4257
