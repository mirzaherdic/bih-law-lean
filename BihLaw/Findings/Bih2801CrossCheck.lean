import BihLaw.Defeasible

/-!
# BIH-2801, cross-check (MH-3533)

Second formalization, made from the claim and the articles alone.

Tuzlanski kanton: a drunk person shouts and quarrels in the street. The public order law fixes the fine for a quarrel at
100 KM and fines whoever drinks themselves drunk, so that public order is disturbed, with 150 to 1.500 KM.
-/

namespace BihLaw.Findings.Bih2801CrossCheck

open BihLaw

/-- Where the person acts: a public place (čl. 2 tač. 2, with places in view of one), or a place čl. 4 adds for items 1 to
10 (premises of authorities and companies, common rooms of buildings, other places near or in view). -/
inductive Place where
  | publicPlace
  | addedByCl4
  | elsewhere
  deriving DecidableEq, Repr

/-- One adult and one event in the canton, under the law in force. -/
structure Case where
  place : Place
  /-- The person quarrels, shouts or behaves insolently. -/
  quarrels : Bool
  /-- That conduct disturbs public order ('narušava javni red i mir'). -/
  quarrelDisturbs : Bool
  /-- The person has drunk alcohol and so brought themselves 'u pijano stanje'. -/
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
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21",
    article := "čl. 3 st. 1 tač. 1; čl. 7 st. 1 tač. 1" }

def drinkSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Tuzlanskog kantona 9/01, 11/01, 11/07, 14/11, 5/21",
    article := "čl. 3 st. 1 tač. 15; čl. 7 st. 1 tač. 3" }

/-- Čl. 3 st. 1 tač. 1: "ko na javnom mjestu narušava javni red i mir svađom, vikom ili drskim ponašanjem"; čl. 7 st. 1
tač. 1: "za prekršaj iz člana 3. stav 1. tačke 1. i 30. ovog zakona, novčanom kaznom od 100,00 KM": one fixed amount. -/
def quarrel : Norm Case Sanction where
  source := quarrelSource
  scope c := c.place ≠ .elsewhere ∧ c.quarrels = true ∧ c.quarrelDisturbs = true
  deontic := .duty (Within 100 100)

/-- Čl. 3 st. 1 tač. 15: "ko konzumirajući alkohol dovede sebe u pijano stanje, usljed koga dolazi do narušavanja javnog
reda i mira"; čl. 7 st. 1 tač. 3: "za prekršaj iz člana 3. stav 1. od tačke 2. do 19., … novčanom kaznom od 150,00 do
1.500,00 KM". The item names no place. -/
def drink : Norm Case Sanction where
  source := drinkSource
  scope c := c.drunk = true ∧ c.disturbanceFromDrink = true
  deontic := .duty (Within 150 1500)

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
theorem no_common_sanction : ∀ x, ¬ (Within 100 100 witness x ∧ Within 150 1500 witness x) := by
  intro x ⟨h, h'⟩
  cases x <;> simp [Within, witness] at h h' <;> omega

/-- **The conflict**, where the disturbance is one misdemeanour that two items describe (a reading, see
`no_collision_if_two`). The witness falls under both items: the first fixes the fine at 100 KM, the second asks for at
least 150 KM. The conditions cross (a sober quarrel; a drunk person's disturbance without one), both stand in one act, and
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
    ∃ forQuarrel forDrink : Sanction, Within 100 100 c forQuarrel ∧ Within 150 1500 c forDrink :=
  ⟨.fine 100, .fine 150, Or.inl (by decide), Or.inl (by decide)⟩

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

end BihLaw.Findings.Bih2801CrossCheck
