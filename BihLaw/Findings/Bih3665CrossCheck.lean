import BihLaw.Defeasible

/-!
# BIH-3665, blind cross-check (MH-2727)

Independent second formalization, from the claim and the corpus text only. Čl. 319 st. 2 punishes the responsible person at any place of work who
does not follow the rules on protective measures; čl. 320 st. 1 the responsible person who in directing or carrying out building works acts
against regulations or recognised technical rules. Both ask for danger to life or to property of larger extent.

The ranges end at the same maximum, so the collision is at the minimum: čl. 319 allows three to eleven months, čl. 320 does not. The court may go
below a minimum only with 'naročito olakšavajuće okolnosti' (čl. 50, 51 st. 1: one year down to three months), an exception of the higher minimum.
Sentences are counted in full months (čl. 49 st. 1).
-/

namespace BihLaw.Findings.Bih3665CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- One responsible person's conduct at one place of work. -/
structure Situation where
  /-- 'Odgovorno lice' (čl. 2 st. 5: entrusted with directing a production or other business process or with supervising it) -/
  responsible : Bool
  /-- 'u rudniku, tvornici, radionici ili na drugom mjestu gdje se obavlja rad' -/
  placeOfWork : Bool
  /-- 'pri projektiranju, upravljanju ili izvođenju gradnje ili građevinskih radova' -/
  construction : Bool
  /-- protective devices not set up, not maintained or not used, or 'uopće ne postupa po propisima ili tehničkim pravilima o zaštitnim mjerama' -/
  breaksSafetyRules : Bool
  /-- another breach of building regulations or 'općepriznatim tehničkim pravilima' -/
  breaksOtherBuildingRules : Bool
  /-- 'opasnost za život ljudi' caused by the breach -/
  dangerToLife : Bool
  /-- danger 'za imovinu većeg obima' caused by it -/
  dangerToProperty : Bool
  /-- danger only to the body (čl. 320: 'za život ili tijelo ljudi') -/
  dangerToBody : Bool
  /-- done with intent as to the danger (čl. 37), not from negligence (čl. 319 st. 3, čl. 320 st. 2) -/
  intentional : Bool
  /-- a result čl. 322 st. 1 or 2 grades: grave injury, property damage of large extent, hatred, death -/
  graver : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 319 st. 2: 'Odgovorno lice u rudniku, tvornici, radionici ili na drugom mjestu gdje se obavlja rad, koje ne postavi zaštitne sprave ili ih
ne održava u ispravnom stanju ili ih u slučaju potrebe ne stavi u rad ili uopće ne postupa po propisima ili tehničkim pravilima o zaštitnim mjerama
i na taj način izazove opasnost za život ljudi ili imovinu većeg obima, kaznit će se kaznom zatvora od tri mjeseca do pet godina.' -/
def workSafety : Norm Situation Nat where
  source := kz "čl. 319 st. 2, čl. 2 st. 5, čl. 49 st. 1"
  scope s := s.responsible = true ∧ s.placeOfWork = true ∧ s.breaksSafetyRules = true ∧
    (s.dangerToLife = true ∨ s.dangerToProperty = true) ∧ s.intentional = true
  exceptions := [{ source := kz "čl. 322 st. 1 i 2", holds := fun s => s.graver = true }]
  deontic := .permission fun _ p => 3 ≤ p ∧ p ≤ 60

/-- Čl. 320 st. 1: 'Odgovorno lice koje pri projektiranju, upravljanju ili izvođenju gradnje ili građevinskih radova postupi protivno propisima ili
općepriznatim tehničkim pravilima i time izazove opasnost za život ili tijelo ljudi ili za imovinu većeg obima, kaznit će se kaznom zatvora od
jedne do pet godina.' Rules on protective measures are 'propisi' too: the article does not limit them. -/
def improperBuilding : Norm Situation Nat where
  source := kz "čl. 320 st. 1, čl. 2 st. 5, čl. 49 st. 1"
  scope s := s.responsible = true ∧ s.construction = true ∧ (s.breaksSafetyRules = true ∨ s.breaksOtherBuildingRules = true) ∧
    (s.dangerToLife = true ∨ s.dangerToBody = true ∨ s.dangerToProperty = true) ∧ s.intentional = true
  exceptions :=
    [{ source := kz "čl. 322 st. 1 i 2", holds := fun s => s.graver = true },
     { source := kz "čl. 50, čl. 51 st. 1 tač. d", holds := fun s => s.mitigating = true }]
  deontic := .duty fun _ p => 12 ≤ p ∧ p ≤ 60

/-- The site manager of a contractor lets people work on the tenth floor without the rails and nets the rules prescribe, aware that somebody may
fall and accepting it. Nobody is hurt, and nothing speaks for a milder sentence. -/
def witness : Situation :=
  { responsible := true, placeOfWork := true, construction := true, breaksSafetyRules := true, breaksOtherBuildingRules := false
    dangerToLife := true, dangerToProperty := false, dangerToBody := false, intentional := true, graver := false, mitigating := false }

/-- Only čl. 319: a foreman in a factory takes no care of the guards on a press. -/
def factory : Situation := { witness with construction := false }

/-- Only čl. 320: a responsible designer miscalculates a beam knowingly; no rule on protective measures is broken. -/
def designer : Situation := { witness with placeOfWork := false, breaksSafetyRules := false, breaksOtherBuildingRules := true }

theorem unsettled : ¬ Settled workSafety improperBuilding ∧ ¬ Settled improperBuilding workSafety :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := factory) (by simp [workSafety, factory, witness]) (by simp [improperBuilding, factory, witness]))
    (not_moreSpecific_of (t := designer) (by simp [improperBuilding, designer, witness]) (by simp [workSafety, designer, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The site manager without rails. Čl. 319 st. 2 lets the court impose six months; čl. 320 st. 1 asks for a year at least. -/
theorem conflict : GenuineConflict workSafety improperBuilding := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 6, ?_, ?_⟩, unsettled⟩
  · simp [workSafety, witness]
  · simp [workSafety, witness]
  · simp [improperBuilding, witness]
  · simp [improperBuilding, witness]
  · simp
  · simp

/-- Čl. 319 st. 2 for building sites alone, compared as a case of its own. -/
def workSafetyOnSites : Norm Situation Nat :=
  { workSafety with scope := fun s => workSafety.scope s ∧ s.construction = true }

/-- Control: were čl. 319 compared only for building sites, it would be the narrower rule and prevail. Its text names every place of work as a
class and does not single out building sites. -/
theorem settled_if_sites_alone : Settled workSafetyOnSites improperBuilding :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨⟨hr, _, hb, hd, hi⟩, hc⟩ := h
      exact ⟨hr, hc, Or.inl hb, hd.elim Or.inl (fun h => Or.inr (Or.inr h)), hi⟩,
     designer, by simp [improperBuilding, designer, witness], by simp [workSafetyOnSites, workSafety, designer, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 320 st. 1 if its 'propisi' were only those on building, not those on protective measures. -/
def buildingRulesOnly : Norm Situation Nat :=
  { improperBuilding with scope := fun s => improperBuilding.scope s ∧ s.breaksOtherBuildingRules = true }

/-- Control: on that narrower reading of 'propisima' the site manager falls under čl. 319 alone. -/
theorem no_collision_if_building_rules_only : ¬ Collide workSafety buildingRulesOnly witness := by
  intro h
  have := h.2.1.1.2
  simp [witness] at this

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b : Nat, (3 ≤ a ∧ a ≤ 60) ∧ (12 ≤ b ∧ b ≤ 60) := ⟨6, 24, by omega⟩

end BihLaw.Findings.Bih3665CrossCheck
