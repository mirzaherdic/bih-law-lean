import BihLaw.Defeasible

/-!
# BIH-2348: register of the registrar's exam: the candidate's personal number is entered (FBiH Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara čl. 21 st. 1) vs entered in records only where a law expressly prescribes it (state Zakon o jedinstvenom matičnom broju čl. 18 st. 1)

Formalized in MH-1769.

* Rulebook čl. 20 st. 1: the Federal Ministry 'vodi evidenciju lica koja su polagala posebni ispit za matičara'; čl. 21 st. 1: it 'sadrži sljedeće podatke: … 2) jedinstveni
  matični broj'.
* Number law čl. 18 st. 1: 'Samo ako je to zakonom izričito propisano, JMB se upisuje u ličnu kartu, … kao i druge evidencije i javne isprave građana.' A register of
  persons who sat an exam is such an 'other record'.

**Why this pair.** The candidate was found against the data protection law (čl. 54 st. 1, 8 st. 3). Those paragraphs say what a law is to lay down and speak to the
lawmaker; they forbid the ministry nothing by themselves. Čl. 18 st. 1 forbids the entry itself, was in force long before the rulebook, and has no time for alignment.

**No law prescribes it.** Register law čl. 10 names the exam and the certificate, no register and no number; its st. 4 lets the minister prescribe the procedure and
content of the exam and the form of the certificate. A power to regulate is not an express rule in a law (exception `lawPrescribes`).

**Čl. 20** ('JMB upisan u ličnu kartu služi kao osnov za upisivanje JMB u sve druge javne isprave i evidencije') says from which document the number is copied. Read as a
general permission it would leave 'samo' in čl. 18 st. 1 without effect (`no_collision_if_card_suffices`).

**Priority.** A bylaw of one legal order against a law of another: nothing reconciles them, and the later date of the rulebook does not help it.
-/

namespace BihLaw.Findings.Bih2348

open BihLaw

/-- A person who sat the registrar's exam. -/
structure Candidate where
  /-- has a personal number -/
  hasNumber : Bool
  /-- a law expressly prescribes the number for this register -/
  lawPrescribes : Bool
  /-- has an identity card with the number -/
  hasCard : Bool
  deriving Repr

/-- What the ministry enters. -/
structure Conduct where
  entersNumber : Bool
  deriving Repr

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara",
    gazette := "Službene novine Federacije BiH 83/14, 101/14, 32/17", article := "čl. 21 st. 1" }

def numberLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju", gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article }

/-- Rulebook čl. 21 st. 1 with čl. 20 st. 1 (quoted above). -/
def enterNumber : Norm Candidate Conduct :=
  { source := rulebook
    enacted := 20141018
    scope := fun k => k.hasNumber = true
    deontic := .duty fun _ c => c.entersNumber = true }

/-- Number law čl. 18 st. 1 (quoted above). -/
def onlyByLaw (more : List (Exception Candidate)) : Norm Candidate Conduct :=
  { source := numberLaw "čl. 18 st. 1"
    enacted := 20020328
    scope := fun k => k.hasNumber = true
    exceptions := { source := numberLaw "čl. 18 st. 1", holds := fun k => k.lawPrescribes = true } :: more
    deontic := .duty fun _ c => c.entersNumber = false }

def witness : Candidate := { hasNumber := true, lawPrescribes := false, hasCard := true }

/-- The witness in words: a citizen with a personal number sits the registrar's exam. The rulebook has the ministry enter the number in the exam register; no law
prescribes it, so the number law forbids the entry. -/
theorem conflict : GenuineConflict enterNumber (onlyByLaw []) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [enterNumber, onlyByLaw, rulebook, numberLaw]) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [onlyByLaw, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [witness]
  · intro c hc
    have h1 : c.entersNumber = true := hc.1
    have h2 : c.entersNumber = false := hc.2
    simp [h1] at h2

/-! ## Controls -/

/-- If a law expressly prescribed the number for the register, nothing would collide. -/
theorem no_collision_if_law (k : Candidate) (h : k.lawPrescribes = true) : ¬ Collide enterNumber (onlyByLaw []) k :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

/-- The reading of čl. 20 not taken: a number on the identity card may be entered everywhere. -/
def cardSuffices : Exception Candidate := { source := numberLaw "čl. 20", holds := fun k => k.hasCard = true }

theorem no_collision_if_card_suffices (k : Candidate) (h : k.hasCard = true) : ¬ Collide enterNumber (onlyByLaw [cardSuffices]) k :=
  fun hc => hc.2.1.2 cardSuffices (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h

end BihLaw.Findings.Bih2348
