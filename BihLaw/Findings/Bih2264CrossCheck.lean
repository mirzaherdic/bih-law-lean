import BihLaw.Defeasible

/-!
# BIH-2264, blind cross-check (MH-1971)

Independent second formalization, from the claim and the corpus text only. Čl. 325 st. 2 (a responsible person at a place of work who
ignores the rules on protective measures) runs from three months to five years; čl. 326 st. 1 (a responsible person who builds
against the rules) from one year to five. Only the floors differ. Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane
za to krivično djelo'. Mitigation (čl. 50, 51 st. 1 tač. d) can lower the floor of one year to three months, so it is written as an
exception and the witness has no ground for it.
-/

namespace BihLaw.Findings.Bih2264CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The sentence for the offence: a fine ('novčana kazna', čl. 47) or prison in full months ('kazna zatvora', čl. 43). -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison from `lo` to `hi` months, no fine. Where an article names no minimum, `lo` is the one month (30 days) of čl. 43 st. 1. -/
def PrisonBand (lo hi : Nat) : Sentence → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- One responsible person's conduct at one place of work and the danger it caused. -/
structure Situation where
  /-- 'odgovorna osoba' (čl. 2 st. 6) -/
  responsible : Bool
  /-- 'u rudniku, tvornici, radionici ili na drugom mjestu gdje se obavlja rad' -/
  placeOfWork : Bool
  /-- 'pri projektiranju, upravljanju ili izvođenju gradnje ili građevinskih radova' -/
  construction : Bool
  /-- 'ne postavi zaštitne naprave ili ih ne održava u ispravnom stanju ili ih u slučaju potrebe ne stavi u rad' -/
  neglectsDevices : Bool
  /-- 'uopće ne postupa po propisima ili tehničkim pravilima o zaštitnim mjerama' -/
  ignoresProtectionRules : Bool
  /-- 'postupi protivno propisima ili općepriznatim tehničkim pravilima' -/
  breaksBuildingRules : Bool
  /-- the conduct caused danger to 'život ljudi' -/
  lifeEndangered : Bool
  /-- to 'tijelo ljudi' (only čl. 326) -/
  bodyEndangered : Bool
  /-- to 'imovinu većeg opsega' -/
  largePropertyEndangered : Bool
  /-- intent as to the danger, also accepting it (čl. 37 st. 3); negligence is čl. 325 st. 3 and čl. 326 st. 2 -/
  intent : Bool
  /-- 'teško tjelesno ozlijeđena' or 'imovinska šteta velikih razmjera' (čl. 328 st. 1) -/
  graveInjuryOrHugeDamage : Bool
  /-- 'smrt jedne ili više osoba' (čl. 328 st. 2) -/
  death : Bool
  /-- a ground for going below the limits (čl. 50): 'naročito olakšavajuće okolnosti', or a provision that allows a milder sentence -/
  mitigationGround : Bool

/-- What takes a case out of both bands: the graver forms of čl. 328, and mitigation. -/
def outside : List (Exception Situation) :=
  [{ source := kz "čl. 328 st. 1", holds := fun s => s.graveInjuryOrHugeDamage = true },
   { source := kz "čl. 328 st. 2", holds := fun s => s.death = true },
   { source := kz "čl. 50, čl. 51 st. 1", holds := fun s => s.mitigationGround = true }]

/-- Čl. 325 st. 2: 'Odgovorna osoba u rudniku, tvornici, radionici ili na drugom mjestu gdje se obavlja rad, koja ne postavi zaštitne
naprave ili ih ne održava u ispravnom stanju ili ih u slučaju potrebe ne stavi u rad ili uopće ne postupa po propisima ili tehničkim
pravilima o zaštitnim mjerama i na taj način izazove opasnost za život ljudi ili imovinu većeg opsega, kaznit će se kaznom zatvora od
tri mjeseca do pet godina'. -/
def workProtection : Norm Situation Sentence where
  source := kz "čl. 325 st. 2, čl. 49 st. 1"
  scope s := s.responsible = true ∧ s.placeOfWork = true ∧ (s.neglectsDevices = true ∨ s.ignoresProtectionRules = true) ∧
    (s.lifeEndangered = true ∨ s.largePropertyEndangered = true) ∧ s.intent = true
  exceptions := outside
  deontic := .permission fun _ c => PrisonBand 3 60 c

/-- Čl. 326 st. 1: 'Odgovorna osoba koja pri projektiranju, upravljanju ili izvođenju gradnje ili građevinskih radova postupi protivno
propisima ili općepriznatim tehničkim pravilima i time izazove opasnost za život ili tijelo ljudi ili za imovinu većeg opsega, kaznit
će se kaznom zatvora od jedne do pet godina'. 'Propisi' is not limited to rules on the structure: the rules on protection at the
building site are among them. -/
def buildingRules : Norm Situation Sentence where
  source := kz "čl. 326 st. 1, čl. 49 st. 1"
  scope s := s.responsible = true ∧ s.construction = true ∧ s.breaksBuildingRules = true ∧
    (s.lifeEndangered = true ∨ s.bodyEndangered = true ∨ s.largePropertyEndangered = true) ∧ s.intent = true
  exceptions := outside
  deontic := .duty fun _ c => PrisonBand 12 60 c

/-- The site manager of a building company lets the workers build at a height without the guard rails the regulations require, aware that
somebody may fall to their death and accepting it. Nobody is hurt, and nothing calls for mitigation. -/
def witness : Situation :=
  { responsible := true, placeOfWork := true, construction := true, neglectsDevices := true, ignoresProtectionRules := true
    breaksBuildingRules := true, lifeEndangered := true, bodyEndangered := true, largePropertyEndangered := false
    intent := true, graveInjuryOrHugeDamage := false, death := false, mitigationGround := false }

/-- Only čl. 325: the same in a factory. -/
def factory : Situation := { witness with construction := false, breaksBuildingRules := false }

/-- Only čl. 326: the protective measures are in order, but the building goes up against the technical rules and may collapse. -/
def badStructure : Situation := { witness with neglectsDevices := false, ignoresProtectionRules := false }

/-- The conditions cross: any place of work against building only, and protective measures against every rule of building. -/
theorem unsettled : ¬ Settled workProtection buildingRules ∧ ¬ Settled buildingRules workProtection :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := factory)
      (by simp [workProtection, factory, witness]) (by simp [buildingRules, factory]))
    (not_moreSpecific_of (t := badStructure)
      (by simp [buildingRules, badStructure, witness]) (by simp [workProtection, badStructure]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The site manager of `witness` puts up no protective devices at a place of work (čl. 325) and thereby builds against the regulations
(čl. 326). Čl. 325 st. 2 allows six months of prison; čl. 326 st. 1 starts at a year. -/
theorem conflict : GenuineConflict workProtection buildingRules := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 6, ?_, ?_⟩, unsettled⟩
  · simp [workProtection, witness]
  · simp [workProtection, outside, witness]
  · simp [buildingRules, witness]
  · simp [buildingRules, outside, witness]
  · simp [PrisonBand]
  · simp [PrisonBand]

/-- Čl. 326 st. 1 cut down to protective measures at the site that endanger life or property. -/
def siteProtectionOnly : Norm Situation Sentence :=
  { buildingRules with scope := fun s => workProtection.scope s ∧ s.construction = true ∧ s.breaksBuildingRules = true }

/-- Control: only if čl. 326 is cut down to protective measures at the site is it the narrower rule, and then it prevails. The article names
every regulation and technical rule of building, so the finding compares it whole. -/
theorem settled_if_only_site_protection : Settled siteProtectionOnly workProtection :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, factory, by simp [workProtection, factory, witness], by simp [siteProtectionOnly, factory]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one omission two offences (čl. 54 st. 1), each would have its own sentence and both bands could be honoured. -/
theorem no_collision_if_two : ∃ a b : Sentence, PrisonBand 3 60 a ∧ PrisonBand 12 60 b :=
  ⟨.prison 6, .prison 12, by simp [PrisonBand], by simp [PrisonBand]⟩

end BihLaw.Findings.Bih2264CrossCheck
