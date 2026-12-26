import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2394: temporary connection of an inhabited dwelling built without a building permit to the electricity network in Bosansko-podrinjski kanton: 'može' (BPK Zakon o prostornom uređenju i građenju čl. 118a st. 2 tač. b) vs 'nije dozvoljeno' (FBiH Zakon o električnoj energiji čl. 78 st. 1)

Canton: Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 7/13
(Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26; amendments applied in `corpus/`; čl. 118a inserted by 16/13).
Federation: Zakon o električnoj energiji (E; Službene novine Federacije BiH 60/23). Formalized in MH-1802.

**Three cases against two.** Both laws forbid connecting a building without a permit and except a temporary connection. The canton has three
cases, joined by 'ili': no planning documents, an inhabited dwelling, legalisation. E čl. 78 st. 2 has only the first and the third. So the
collision is the inhabited dwelling that is neither. The canton's čl. 180 st. 3 lifts its fine in all three of its cases.

**'Planski dokumenti'.** E does not define the term; the canton explains its own as '(urbanistički planovi)'. The two readings of
`BihLaw.Findings.Bih2390`, `Reading`, are kept. The witness has an urban plan of its area, so the federal case a is not met on either.

**Which buildings.** A building that needs a building permit and has none (canton čl. 109: auxiliary buildings and kiosks need none).

**Until when.** The owner may start the subsequent procedure until 31. 12. 2027 (čl. 188 st. 1), and then E čl. 78 st. 2 tač. b is met. The
collision is about a dwelling for which it was not started.

**Priority.** Two legal orders, so *lex specialis* and *lex posterior* do not order the norms (`unsettled_of_order_ne`), and neither text
yields to the other. The federal law may prevail; that names the norm to apply and does not settle the conflict
(`docs/method/conflicts.md`). The cantonal provision is a permission ('može'): an operator that refuses breaks neither law.
-/

namespace BihLaw.Findings.Bih2394

open BihLaw

/-- The planning documents that cover the area of the building. -/
inductive Plans where
  /-- no planning document of any level -/
  | none
  /-- only one of a wider area, such as the canton's spatial plan -/
  | widerOnly
  /-- also an urban or detailed plan of the area itself -/
  | ofTheArea
  deriving DecidableEq, Repr

/-- What 'planski dokumenti' means in E čl. 78 st. 2 tač. a (see the header). -/
inductive Reading where
  | anyDocument
  | ofTheArea
  deriving DecidableEq, Repr

/-- The area is one 'gdje nisu doneseni planski dokumenti'. -/
def Reading.noPlans : Reading → Plans → Prop
  | .anyDocument, p => p = .none
  | .ofTheArea, p => p ≠ .ofTheArea

/-- A request to connect a building in the canton to the electricity distribution network. -/
structure Request where
  /-- the building may be built only with a building permit -/
  permitRequired : Bool
  permitIssued : Bool
  /-- the building is finished ('izgrađen') -/
  finished : Bool
  plans : Plans
  /-- the building is in the procedure of legalisation, or the subsequent procedure for a permit (canton čl. 188) -/
  legalisationPending : Bool
  dwelling : Bool
  /-- people have moved in ('useljen') -/
  inhabited : Bool
  /-- the written consent of the body competent for building permits (canton čl. 118a st. 2) -/
  consent : Bool
  /-- the certificate of that body (E čl. 78 st. 2) -/
  certificate : Bool
  /-- what the procedure for a permanent connection asks is met (canton čl. 118a st. 3, E čl. 78 st. 3) -/
  procedureMet : Bool
  deriving Repr

/-- What the operator of the distribution system does with the request. -/
inductive Decision where
  | connectTemporarily
  | connectPermanently
  | refuse
  deriving DecidableEq, Repr

def eSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- BPK čl. 118a st. 2: "Izuzetno od stava (1) ovog člana, Operator distributivnog sistema može izvršiti privremeno priključenje bespravno
izgrađenih objekata na distributivnu mrežu, uz pisanu saglasnost organa uprave nadležnog za izdavanje građevinske dozvole, u slijedećim
slučajevima: a) ako je izgrađeni objekat na području gdje nisu doneseni planski dokumenti (urbanistički planovi); b) ako je izgrađeni
stambeni objekat useljen ili c) ako je izgrađeni objekat u postupku legalizacije odnosno naknadnog postupka za odobravanje građenja u skladu
sa članom 188. ovog Zakona." St. 3: the procedure for a permanent connection.

Conditions encoded: a finished building that needed a permit and has none; the written consent; one of the three cases (in case a the
canton's own gloss, no urban plan of the area); the procedure. Allowed: the temporary connection only. -/
def connectionAllowed : Norm Request Decision :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
                act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
                article := "čl. 118a st. 2" }
    scope := fun s => s.permitRequired = true ∧ s.permitIssued = false ∧ s.finished = true ∧ s.consent = true ∧ s.procedureMet = true ∧
      (s.plans ≠ .ofTheArea ∨ (s.dwelling = true ∧ s.inhabited = true) ∨ s.legalisationPending = true)
    deontic := .permission fun _ c => c = .connectTemporarily }

/-- E čl. 78 st. 1: "Priključenje na distributivnu mrežu objekata izgrađenih bez odobrenja za građenje nije dozvoljeno."

Conditions encoded: a finished building that needed a permit and has none. Exception, st. 2: with the certificate of the competent body, "a) ako
se izgrađeni objekat nalazi na području gdje nisu doneseni planski dokumenti, b) ako je izgrađeni objekat u postupku legalizacije." The
exception lifts the ban for a temporary connection; a permanent one is not at issue here. Compliant: refusing. -/
def connectionForbidden (r : Reading) : Norm Request Decision :=
  { source := eSource "čl. 78 st. 1"
    enacted := 20230817
    scope := fun s => s.permitRequired = true ∧ s.permitIssued = false ∧ s.finished = true
    exceptions :=
      [{ source := eSource "čl. 78 st. 2",
         holds := fun s => s.certificate = true ∧ s.procedureMet = true ∧ (r.noPlans s.plans ∨ s.legalisationPending = true) }]
    deontic := .duty fun _ c => c = .refuse }

/-- Witness: an inhabited family house in Goražde built without a permit, in an area with an urban plan, not being legalised; the competent
body gave its written consent. It also has the certificate of E čl. 78 st. 2, which does not help it: neither federal case is met. -/
def house : Request :=
  { permitRequired := true, permitIssued := false, finished := true, plans := .ofTheArea, legalisationPending := false, dwelling := true,
    inhabited := true, consent := true, certificate := true, procedureMet := true }

/-- The witness in words: a family lives in a house in Goražde built without a building permit; the area has an urban plan, no legalisation is
under way, and the competent body gave its written consent. BPK čl. 118a st. 2 tač. b lets the operator connect the house temporarily because
it is an inhabited dwelling. E čl. 78 st. 1 forbids the connection, and neither case of its st. 2 is met. -/
theorem conflict (r : Reading) : GenuineConflict connectionAllowed (connectionForbidden r) := by
  refine ⟨house, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, Or.inr (Or.inl ⟨rfl, rfl⟩)⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩,
      ⟨.connectTemporarily, rfl, fun h => Decision.noConfusion h⟩⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun h => h) (fun h => h)⟩
  intro e hm
  rw [List.mem_singleton.mp hm]
  intro ⟨_, _, h⟩
  rcases h with h | h
  · cases r <;> simp [Reading.noPlans, house] at h
  · exact Bool.noConfusion h

/-- Control: with the certificate, a building being legalised may be connected temporarily under both laws. -/
theorem no_collision_legalisation (r : Reading) (s : Request) (hc : s.certificate = true) (hl : s.legalisationPending = true) :
    ¬ Collide connectionAllowed (connectionForbidden r) s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_singleton.mpr rfl) ⟨hc, ha.1.2.2.2.2.1, Or.inr hl⟩

/-- Control: the same in an area without an urban plan, if the federal words are read as the canton explains its own. -/
theorem no_collision_noPlans (s : Request) (hc : s.certificate = true) (hp : s.plans ≠ .ofTheArea) :
    ¬ Collide connectionAllowed (connectionForbidden .ofTheArea) s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_singleton.mpr rfl) ⟨hc, ha.1.2.2.2.2.1, Or.inl hp⟩

/-- Control: a dwelling nobody lives in, with an urban plan and no legalisation, is no case of the canton's permission. -/
theorem no_collision_uninhabited (r : Reading) (s : Request) (hi : s.inhabited = false) (hp : s.plans = .ofTheArea)
    (hl : s.legalisationPending = false) : ¬ Collide connectionAllowed (connectionForbidden r) s := by
  intro ⟨ha, _, _⟩
  rcases ha.1.2.2.2.2.2 with h | h | h
  · exact h hp
  · exact Bool.noConfusion (hi.symm.trans h.2)
  · exact Bool.noConfusion (hl.symm.trans h)

end BihLaw.Findings.Bih2394
