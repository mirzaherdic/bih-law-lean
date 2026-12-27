import BihLaw.Defeasible

/-!
# BIH-3789, blind cross-check (MH-2561)

Independent second formalization, from the claim and the corpus text only. The mayor of Brčko District is elected from the deputies of the
Assembly (Statut čl. 56 st. 1). The Statute ends the office of deputy; the state election law, since 24/24 čl. 7, lets the mandate rest and be
taken up again.
-/

namespace BihLaw.Findings.Bih3789CrossCheck

/-- Where the person was elected. -/
inductive Legislature where
  /-- 'zakonodavno tijelo Distrikta' (Statut čl. 22 st. 1) -/
  | brckoAssembly
  | other
  deriving DecidableEq

/-- The office taken during the term. -/
inductive Office where
  /-- 'gradonačelnik' is named in čl. 1.1a tač. 2; the mayor also chairs the Government of the District (Statut čl. 52 st. 1) -/
  | mayorOfDistrict
  /-- another executive office of čl. 1.1a tač. 2 -/
  | otherExecutive
  | notExecutive
  deriving DecidableEq

structure Situation where
  legislature : Legislature
  office : Office
  /-- a written request that the mandate rest was filed with the Central Election Commission (čl. 1.8c st. 1) -/
  restRequested : Bool
  /-- the mandate has not rested before in this term (čl. 1.8c st. 1) -/
  firstRest : Bool
  /-- the executive office ends during the term, and the person asks for the mandate in writing within eight days (čl. 1.8b st. 1) -/
  asksBack : Bool

inductive Mandate where
  | exercised
  | resting
  | ended
  deriving DecidableEq

/-- How the mandate is treated by the Assembly and the Central Election Commission: while the office is held, and after it. -/
structure Treatment where
  during : Mandate
  after : Mandate
  deriving DecidableEq

/-- Statut čl. 57 st. 5: 'Nakon izbora gradonačelnika, prestaje mu funkcija zastupnika i vrši se njegova zamjena u skladu sa zakonima Bosne i
Hercegovine i Distrikta.' The reference to the laws of BiH is on the replacement, not on the end of the office, so it is no clause that gives
way. The Statute has no way back into the seat. -/
def officeEnds : Norm Situation Treatment where
  source :=
    { jurisdiction := .brcko, rank := .constitution
      act := "Statut Brčko distrikta Bosne i Hercegovine"
      gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)"
      article := "čl. 57 st. 5" }
  scope s := s.legislature = .brckoAssembly ∧ s.office = .mayorOfDistrict
  deontic := .duty fun _ t => t.during = .ended ∧ t.after = .ended

/-- Izborni zakon čl. 1.8a st. 1: 'Lice koje je izabrano u zakonodavni organ bilo kojeg nivoa vlasti u Bosni i Hercegovini može obavljati izvršnu
funkciju za vrijeme trajanja njegovog mandata. Za vrijeme obavljanja njegove izvršne funkcije mandat lica u zakonodavnom organu ostaje u
mirovanju.' Čl. 1.8b st. 1: 'Po prestanku obavljanja izvršne funkcije … može ponovo obavljati svoj mandat, pod uslovom da podnese pisani zahtjev
… najkasnije u roku od osam dana'. Čl. 1.1a tač. 2 lists the executive offices, 'gradonačelnik' and 'član Vlade Brčko Distrikta BiH' among
them. Čl. 1.8c st. 1 adds the request and the limit to one rest. -/
def mandateRests : Norm Situation Treatment where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Izborni zakon Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
      article := "čl. 1.8a st. 1, čl. 1.8b st. 1, čl. 1.1a tač. 2, čl. 1.8c st. 1" }
  scope s := s.office ≠ .notExecutive ∧ s.restRequested = true ∧ s.firstRest = true
  deontic := .duty fun s t => t.during = .resting ∧ (s.asksBack = true → t.after = .exercised)

/-- A deputy of the Assembly is elected mayor and asks, for the first time, that the mandate rest; later resigns as mayor and asks for it back
in time. -/
def witness : Situation :=
  { legislature := .brckoAssembly, office := .mayorOfDistrict, restRequested := true, firstRest := true, asksBack := true }

/-- Norms of two legal orders, neither giving way in words. -/
theorem unsettled : ¬ Settled officeEnds mandateRests ∧ ¬ Settled mandateRests officeEnds :=
  unsettled_of_order_ne (by simp [officeEnds, mandateRests]) (fun h => h) (fun h => h)

/-- The Assembly is a legislative body and the mayor holds an executive office, so the state law keeps the mandate at rest and gives it back; the
Statute ends the office of deputy on the election. -/
theorem conflict : GenuineConflict officeEnds mandateRests := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, unsettled⟩
  · simp [officeEnds, witness]
  · simp [mandateRests, witness]
  · intro t h
    have h1 := h.1.1
    have h2 := h.2.1
    rw [h1] at h2
    cases h2

/-- The collision does not need the return to the seat: also a mayor who never asks for it back has a resting mandate under one text and none
under the other. -/
theorem collides_without_return : Collide officeEnds mandateRests { witness with asksBack := false } := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · simp [officeEnds, witness]
  · simp [mandateRests, witness]
  · intro t h
    have h1 := h.1.1
    have h2 := h.2.1
    rw [h1] at h2
    cases h2

/-- Čl. 57 st. 5 if 'prestaje funkcija' meant only that the mayor does not act as a deputy while in office. -/
def onlyStopsActing : Norm Situation Treatment :=
  { officeEnds with deontic := .duty fun _ t => t.during ≠ .exercised }

/-- Control: a resting mandate would honour that. The words say that the office ends and nothing of a pause, so the finding does not take this
reading. -/
theorem no_collision_if_only_stops : ¬ GenuineConflict onlyStopsActing mandateRests := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  exact h ⟨.resting, .exercised⟩ ⟨by simp, rfl, fun _ => rfl⟩

/-- Čl. 1.10 st. 1 tač. 8 (the mandate ends 'danom kada je izabran ili imenovan na funkciju čije je vršenje nespojivo sa funkcijom izabranog člana
…, kao što je predviđeno zakonom') read as leaving the matter to the Statute. -/
def leftToStatute : Norm Situation Treatment :=
  { mandateRests with exceptions := [{ source := { mandateRests.source with article := "čl. 1.10 st. 1 tač. 8" },
                                       holds := fun s => s.legislature = .brckoAssembly ∧ s.office = .mayorOfDistrict }] }

/-- Control: then the state law would not collide. Čl. 1.8a is the later and narrower rule for executive offices 'bilo kojeg nivoa vlasti', and
would be empty if incompatibility ended the mandate, so the finding does not take this reading. -/
theorem no_collision_if_left_to_statute : ¬ GenuineConflict officeEnds leftToStatute := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h.1.1.1⟩) h

end BihLaw.Findings.Bih3789CrossCheck
