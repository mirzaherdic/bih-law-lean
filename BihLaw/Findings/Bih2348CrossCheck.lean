import BihLaw.Defeasible

/-!
# BIH-2348, cross-check (MH-2167)

Second formalization, written from the claim and the articles in `corpus/` only.

The Federal Ministry of the Interior keeps a register of the persons who sat the special exam for registrars. The rulebook has it
enter each candidate's personal number (čl. 21 st. 1 tač. 2). The state law on the personal number has the number entered in
records of citizens only where a law expressly prescribes it (čl. 18 st. 1), and no law does so for this register.

`no_conflict_if_law_prescribes`: with such a law nothing collides.
-/

namespace BihLaw.Findings.Bih2348CrossCheck

structure Situation where
  /-- The person sat the special exam for registrars. -/
  satExam : Bool
  /-- The person has a personal number (JMB). -/
  hasNumber : Bool
  /-- A law, not a rulebook, expressly prescribes that the number is entered in this register. -/
  lawPrescribes : Bool

structure Conduct where
  numberEntered : Bool

/-- Rulebook čl. 20 st. 1: 'Federalno ministarstvo vodi evidenciju lica koja su polagala posebni ispit za matičara.' Čl. 21 st. 1: 'Evidencija iz člana 20.
ovog pravilnika sadrži sljedeće podatke: … 2) jedinstveni matični broj'. -/
def enterNumber : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih
        rank := .bylaw
        act := "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara"
        gazette := "Službene novine Federacije BiH 83/14, 101/14, 32/17"
        article := "čl. 21 st. 1" }
    scope := fun s => s.satExam = true ∧ s.hasNumber = true
    deontic := .duty fun _ c => c.numberEntered = true }

/-- State čl. 18 st. 1: 'Samo ako je to zakonom izričito propisano, JMB se upisuje u ličnu kartu, izvod iz matične knjige …, evidenciju o državljanstvu, kao i
druge evidencije i javne isprave građana.' A register of persons who sat an exam is a record of citizens. St. 2 leaves to bylaws only
the manner of processing. The law on registers (FBiH čl. 10 st. 4, čl. 79 st. 1 tač. 5) empowers the minister to regulate the exam and does not
mention the number; it prescribes the number for the registers themselves (čl. 12, 22, 23, 26, 35), not for this one. -/
def onlyByLaw : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state
        rank := .law
        act := "Zakon o jedinstvenom matičnom broju"
        gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15"
        article := "čl. 18 st. 1" }
    scope := fun s => s.hasNumber = true ∧ s.lawPrescribes = false
    deontic := .duty fun _ c => c.numberEntered = false }

def witness : Situation := { satExam := true, hasNumber := true, lawPrescribes := false }

/-- A citizen sits the exam. The rulebook has the ministry enter the personal number in the register of candidates; the state law
forbids it, since no law expressly prescribes it. Two legal orders, neither yields. -/
theorem conflict : GenuineConflict enterNumber onlyByLaw := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro c hc
    exact absurd (hc.1.symm.trans hc.2) (by decide)
  · exact unsettled_of_order_ne (by simp [enterNumber, onlyByLaw]) (fun h => h) (fun h => h)

/-- Control: where a law expressly prescribes the number, the prohibition does not reach it. -/
theorem no_conflict_if_law_prescribes (s : Situation) (h : s.lawPrescribes = true) : ¬ Collide enterNumber onlyByLaw s := by
  intro hc
  have := hc.2.1.1.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih2348CrossCheck
