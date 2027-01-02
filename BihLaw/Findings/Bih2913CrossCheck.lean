import BihLaw.Defeasible

/-!
# BIH-2913, cross-check (MH-3533)

Second formalization, made from the claim and the articles alone.

Bosansko-podrinjski kanton: a drunk person shouts and quarrels in the street. The public order law fixes the fine for a
quarrel at 100 KM and fines whoever drinks so much that public order is disturbed with 250 to 1.000 KM.
-/

namespace BihLaw.Findings.Bih2913CrossCheck

open BihLaw

/-- Where the person acts: a public place (čl. 3 st. 1), or a place in view of one or whose consequence comes about in one
(st. 2). -/
inductive Place where
  | publicPlace
  | visibleOrConsequence
  | elsewhere
  deriving DecidableEq, Repr

/-- One adult and one event in the canton, under the law in force. -/
structure Case where
  place : Place
  /-- The person quarrels, shouts or behaves insolently or indecently. -/
  quarrels : Bool
  /-- That conduct disturbs public order ('narušava javni red i mir'). -/
  quarrelDisturbs : Bool
  /-- The person has drunk alcohol 'у већим количинама'. The witness is a clear case, visibly drunk (čl. 4 tač. h); where the
  quantity begins does not matter to the proof. -/
  drunk : Bool
  /-- A disturbance of public order comes about because of the drinking ('usljed čega', 'usljed koga'), by whatever
  conduct. -/
  disturbanceFromDrink : Bool
  /-- Zakon o prekršajima čl. 19: no graver consequences, and mitigating circumstances. -/
  mitigation : Bool
  /-- Zakon o prekršajima čl. 27: grounds for a reprimand. -/
  reprimandGrounds : Bool

/-- What the court does with the person found liable (Zakon o prekršajima čl. 21 st. 1): a fine in KM, a conditional
sentence with the fine it determines (čl. 25 st. 1), or a reprimand (čl. 27). -/
inductive Sanction where
  | fine (km : Nat)
  | conditional (km : Nat)
  | reprimand

/-- The sanction keeps to a fine of `lo` to `hi` KM, read with čl. 19 (below the range only in mitigation, and never below
the 30 KM of čl. 22 st. 4) and čl. 27. -/
def Within (lo hi : Nat) (c : Case) : Sanction → Prop
  | .fine n | .conditional n => (lo ≤ n ∧ n ≤ hi) ∨ (c.mitigation = true ∧ 30 ≤ n ∧ n < lo)
  | .reprimand => c.reprimandGrounds = true

def quarrelSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/14",
    article := "čl. 7 st. 1 tač. a" }

def drinkSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/14",
    article := "čl. 7 st. 4 tač. b" }

/-- Čl. 7 st. 1 tač. a: "Новчаном казном од 100,00 КМ ће се казнити за прекршај: а) ко на јавном мјесту нарушава јавни ред
и мир свађом, виком, непристојним или дрским понашањем": one fixed amount. Čl. 4 tač. b counts "свађа, вика" as insolent. -/
def quarrel : Norm Case Sanction where
  source := quarrelSource
  scope c := c.place ≠ .elsewhere ∧ c.quarrels = true ∧ c.quarrelDisturbs = true
  deontic := .duty (Within 100 100)

/-- Čl. 7 st. 4 tač. b: "Новчаном казном од 250,00 до 1.000,00 КМ ће се казнити за прекршај: … б) ко конзумира алкохол у
већим количинама усљед чега долази до нарушавања јавног реда и мира". The item names no place. -/
def drink : Norm Case Sanction where
  source := drinkSource
  scope c := c.drunk = true ∧ c.disturbanceFromDrink = true
  deontic := .duty (Within 250 1000)

/-- A drunk person shouts and quarrels in the street because of the drink and so disturbs public order. No mitigating
circumstances, no grounds for a reprimand. -/
def witness : Case :=
  { place := .publicPlace, quarrels := true, quarrelDisturbs := true, drunk := true, disturbanceFromDrink := true,
    mitigation := false, reprimandGrounds := false }

/-- A sober person quarrels. -/
def sober : Case := { witness with drunk := false, disturbanceFromDrink := false }

/-- A drunk person lies across the road and stops the traffic, without quarrel, shouting or insolence. -/
def quietDrunk : Case := { witness with quarrels := false, quarrelDisturbs := false }

theorem quarrel_applies : quarrel.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [quarrel, witness])

theorem drink_applies : drink.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [drink, witness])

/-- No sanction keeps to both fines where there is no mitigation and no ground for a reprimand. -/
theorem no_common_sanction : ∀ x, ¬ (Within 100 100 witness x ∧ Within 250 1000 witness x) := by
  intro x ⟨h, h'⟩
  cases x <;> simp [Within, witness] at h h' <;> omega

/-- **The conflict**, where the disturbance is one misdemeanour that two items describe (a reading, see
`no_collision_if_two`). The witness falls under both items: the first fixes the fine at 100 KM, the second asks for at
least 250 KM. The conditions cross (a sober quarrel; a drunk person's disturbance without one), both stand in one act, and
no clause says which prevails. -/
theorem conflict : GenuineConflict quarrel drink :=
  ⟨witness, ⟨quarrel_applies, drink_applies, no_common_sanction⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := sober) (by simp [quarrel, sober, witness]) (by simp [drink, sober, witness]))
      (not_moreSpecific_of (t := quietDrunk) (by simp [drink, quietDrunk, witness])
        (by simp [quarrel, quietDrunk, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- If there are two misdemeanours, each fine keeps to its own item (Zakon o prekršajima čl. 24 st. 1: 'novčana kazna
utvrdit će se za svaki pojedini prekršaj') and nothing collides. The items name different acts, the quarrel and the
drinking, and čl. 2 st. 2 ties a misdemeanour to the act done; the harm is the same disturbance. No words decide. -/
theorem no_collision_if_two (c : Case) :
    ∃ forQuarrel forDrink : Sanction, Within 100 100 c forQuarrel ∧ Within 250 1000 c forDrink :=
  ⟨.fine 100, .fine 250, Or.inl (by decide), Or.inl (by decide)⟩

/-- The item on drinking, with only the disturbances made by a quarrel at the places of the first item. -/
def drinkByQuarrel : Norm Case Sanction :=
  { drink with scope := fun c => drink.scope c ∧ quarrel.scope c }

/-- If those disturbances were compared alone, the item on drinking would be the narrower one and prevail. Not adopted: it
names a disturbance of any kind, so it is compared whole. An inference. -/
theorem settled_if_quarrels_apart : Settled drinkByQuarrel quarrel := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, sober, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · simp [quarrel, sober, witness]
  · simp [drinkByQuarrel, drink, sober, witness]

/-- With mitigating circumstances (čl. 19) a fine of 100 KM keeps to both items. -/
theorem no_clash_if_mitigated (c : Case) (h : c.mitigation = true) :
    ¬ Deontic.Clash quarrel.deontic drink.deontic c :=
  fun hc => hc (.fine 100) ⟨Or.inl (by decide), Or.inr ⟨h, by decide, by decide⟩⟩

end BihLaw.Findings.Bih2913CrossCheck
