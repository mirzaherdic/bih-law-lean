import BihLaw.Defeasible

/-!
# BIH-3660, cross-check (MH-2726)

A drunk driver, manifestly unfit to drive, who by negligence endangers people on the road and causes another a
damage of 6.000 KM: prison up to three years (čl. 326 st. 3), or a fine or at most one year (čl. 327 st. 2). With intent, up
to five years (čl. 326 st. 1) or up to three (čl. 327 st. 1).
-/

namespace BihLaw.Findings.Bih3660CrossCheck

/-- A provision of the Krivični zakon Brčko distrikta Bosne i Hercegovine. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article := article }

/-- The principal sentence for one offence: a fine, or prison in months. Čl. 41 st. 4: 'Ako je za jedno krivično
djelo propisano više kazni, samo se jedna može izreći kao glavna'. -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison between two limits. Čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su
zakonom propisane za to krivično djelo'. Čl. 43 st. 1: prison is never under 30 days (one month here) or over 20
years, which fills in a limit the article leaves out. Mitigation (čl. 50, 51) only lowers a sentence, so it does
not touch the ceilings the theorems below rest on. -/
def prisonFrom (lo hi : Nat) : Sentence → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- A fine, or prison up to a limit. -/
def fineOrPrison (hi : Nat) : Sentence → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

inductive Guilt where
  | intent
  | negligence
  deriving DecidableEq

/-- An endangering of road traffic. -/
structure Case where
  /-- 'Učesnik u saobraćaju na putevima' -/
  onRoad : Bool
  drivesMotorVehicle : Bool
  /-- 'koji se ne pridržava saobraćajnih propisa' -/
  breaksTrafficRules : Bool
  /-- 'pod uticajem alkohola ili drugih omamljujućih sredstava' -/
  intoxicated : Bool
  /-- 'zbog toga očito nesposoban za sigurnu vožnju' -/
  unfit : Bool
  dangerToLife : Bool
  /-- čl. 327 has 'život ili tijelo', čl. 326 st. 1 only 'život' -/
  dangerToBody : Bool
  /-- 'imovinu većih razmjera', 'imovinu većeg obima' -/
  dangerToLargeProperty : Bool
  /-- serious bodily injury of another -/
  seriousInjury : Bool
  /-- damage to another, in KM -/
  damage : Nat
  death : Bool
  guilt : Guilt

/-- Čl. 330: 'imovinska šteta velikih razmjera'. The code gives no amount. -/
def largeDamage : OpenTerm Case :=
  { term := "imovinska šteta velikih razmjera"
    source := kz "čl. 330 st. 1, 3"
    decidedBy := "sud"
    why := "the code does not say from what amount a damage is of large extent" }

/-- Čl. 326 st. 1, and st. 3 'iz nehata': prison up to `hi` months. Čl. 330 takes a damage of large extent (st. 1, 3) and
a death (st. 2, 4). -/
def art326 (article : String) (g : Guilt) (hi : Nat) : Norm Case Sentence :=
  { source := kz article
    scope := fun s => s.guilt = g ∧ s.onRoad = true ∧ s.breaksTrafficRules = true ∧
      (s.dangerToLife = true ∨ s.dangerToLargeProperty = true) ∧ (s.seriousInjury = true ∨ 5000 < s.damage)
    exceptions := [⟨kz "čl. 330 st. 1, 3", largeDamage.Holds⟩, ⟨kz "čl. 330 st. 2, 4", fun s => s.death = true⟩]
    deontic := .permission fun _ => prisonFrom 1 hi }

/-- The conditions of čl. 327 st. 1, and st. 2 'iz nehata'. -/
def Scope327 (g : Guilt) (s : Case) : Prop :=
  s.guilt = g ∧ s.onRoad = true ∧ s.drivesMotorVehicle = true ∧ s.intoxicated = true ∧ s.unfit = true ∧
    (s.dangerToLife = true ∨ s.dangerToBody = true ∨ s.dangerToLargeProperty = true)

/-- What čl. 330 takes from čl. 327: a serious injury or a damage of large extent (st. 1, 3) and a death (st. 2, 4). -/
def exceptions327 : List (Exception Case) :=
  [⟨kz "čl. 330 st. 1, 3", largeDamage.Holds⟩, ⟨kz "čl. 330 st. 1, 3", fun s => s.seriousInjury = true⟩,
    ⟨kz "čl. 330 st. 2, 4", fun s => s.death = true⟩]

/-- Čl. 326 st. 3: 'kaznom zatvora do tri godine'. -/
def art326_3 : Norm Case Sentence := art326 "čl. 326 st. 3" .negligence 36

/-- Čl. 326 st. 1: 'kaznom zatvora do pet godina'. -/
def art326_1 : Norm Case Sentence := art326 "čl. 326 st. 1" .intent 60

/-- Čl. 327 st. 2: 'novčanom kaznom ili kaznom zatvora do jedne godine'. -/
def art327_2 : Norm Case Sentence :=
  { source := kz "čl. 327 st. 2", scope := Scope327 .negligence, exceptions := exceptions327
    deontic := .duty fun _ => fineOrPrison 12 }

/-- Čl. 327 st. 1: 'kaznom zatvora do tri godine'. -/
def art327_1 : Norm Case Sentence :=
  { source := kz "čl. 327 st. 1", scope := Scope327 .intent, exceptions := exceptions327
    deontic := .duty fun _ => prisonFrom 1 36 }

/-- A drunk and unfit driver runs a red light, endangers a pedestrian and damages another's car by 6.000 KM. -/
def witness : Case :=
  { onRoad := true, drivesMotorVehicle := true, breaksTrafficRules := true, intoxicated := true, unfit := true
    dangerToLife := true, dangerToBody := true, dangerToLargeProperty := false, seriousInjury := false
    damage := 6000, death := false, guilt := .negligence }

/-- The same with intent as to the danger. -/
def intentWitness : Case := { witness with guilt := .intent }

/-- If 6.000 KM is no damage of large extent, čl. 326 st. 3 allows two years and čl. 327 st. 2 at most one. The
hypothesis is weak: čl. 326 already asks for more than 5.000 KM, and čl. 330 st. 1 and 3 grade that very offence
further. A sober driver falls under čl. 326 alone, a drunk one who causes no damage under čl. 327 alone. -/
theorem conflict (h : ¬ largeDamage.Holds witness) : GenuineConflict art326_3 art327_2 := by
  refine ⟨witness, ⟨⟨by simp [art326_3, art326, witness], ?_⟩, ⟨by simp [art327_2, Scope327, witness], ?_⟩,
    .prison 24, by simp [prisonFrom], by simp [fineOrPrison]⟩, ?_⟩
  · intro e he
    simp only [art326_3, art326, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact h
    · simp [witness]
  · intro e he
    simp only [art327_2, exceptions327, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact h
    · simp [witness]
    · simp [witness]
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with intoxicated := false, unfit := false })
      (by simp [art326_3, art326, witness]) (by simp [art327_2, Scope327, witness]))
    (not_moreSpecific_of (t := { witness with damage := 0 })
      (by simp [art327_2, Scope327, witness]) (by simp [art326_3, art326, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same with intent: four years against at most three. -/
theorem conflict_intent (h : ¬ largeDamage.Holds intentWitness) : GenuineConflict art326_1 art327_1 := by
  refine ⟨intentWitness, ⟨⟨by simp [art326_1, art326, intentWitness, witness], ?_⟩,
    ⟨by simp [art327_1, Scope327, intentWitness, witness], ?_⟩,
    .prison 48, by simp [prisonFrom], by simp [prisonFrom]⟩, ?_⟩
  · intro e he
    simp only [art326_1, art326, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact h
    · simp [intentWitness, witness]
  · intro e he
    simp only [art327_1, exceptions327, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact h
    · simp [intentWitness, witness]
    · simp [intentWitness, witness]
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { intentWitness with intoxicated := false, unfit := false })
      (by simp [art326_1, art326, intentWitness, witness]) (by simp [art327_1, Scope327, intentWitness, witness]))
    (not_moreSpecific_of (t := { intentWitness with damage := 0 })
      (by simp [art327_1, Scope327, intentWitness, witness]) (by simp [art326_1, art326, intentWitness, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- If the damage is of large extent, čl. 330 st. 3 takes the case from both articles and nothing collides. -/
theorem no_collision_if_large (h : largeDamage.Holds witness) : ¬ Collide art326_3 art327_2 witness :=
  not_collide_of_defeated_left ⟨⟨kz "čl. 330 st. 1, 3", largeDamage.Holds⟩, by simp [art326_3, art326], h⟩

/-- Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom … izvršio više krivičnih djela … sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. `which` says for which of the two the sentence is fixed. -/
def counted (n : Norm Case Sentence) (which : Bool) : Norm (Case × Bool) Sentence :=
  { source := n.source, scope := fun s => n.applies s.1 ∧ s.2 = which
    deontic := match n.deontic with
      | .duty f => .duty fun s => f s.1
      | .permission f => .permission fun s => f s.1 }

/-- Control: if the act were two offences, each band would bound its own sentence and nothing would collide. -/
theorem no_collision_if_two (a b : Norm Case Sentence) (s : Case × Bool) :
    ¬ Collide (counted a true) (counted b false) s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.2 = true := ha.1.2
  have h2 : s.2 = false := hb.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3660CrossCheck
