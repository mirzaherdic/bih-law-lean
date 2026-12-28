import BihLaw.Defeasible

/-!
# BIH-2891, cross-check (MH-2736)

Second formalization, made from the claim and the articles alone. Županija Posavska: the parent of a child under 14
who quarrels loudly in public for want of supervision is fined 250 to 750 KM for the neglect, while the FBiH law has the
parent punished as if the act were the parent's own, and that costs 100 KM.

The FBiH Zakon o prekršajima covers the misdemeanours of cantonal laws too (čl. 1, čl. 12 st. 1 and 2, čl. 15 st. 1). Both
norms are read as fixing the fine for one misdemeanour, the parent's omission; `no_collision_if_two_misdemeanours` is the
other reading. Neither depends on the other's words, and they stand in two legal orders.
-/

namespace BihLaw.Findings.Bih2891CrossCheck

/-- The child's misdemeanour, by the provision of the cantonal law that fines it. -/
inductive Offence where
  /-- čl. 8 st. 1: 'tko na javnom mjestu narušava javni red i mir svađom, vikom, nepristojnim ili drskim ponašanjem'. -/
  | quarrel
  /-- A misdemeanour of čl. 8 st. 2. -/
  | st2
  /-- A misdemeanour of čl. 8 st. 3. -/
  | st3
  /-- A misdemeanour of čl. 8 st. 5. -/
  | st5
  deriving DecidableEq

/-- A child's misdemeanour and the parent who is to be punished for it. -/
structure Case where
  /-- 'roditelj, usvojitelj, odnosno staratelj' (each norm's list holds the parent). -/
  isParent : Bool
  /-- The child's age in completed years at the time of the act. -/
  age : Nat
  /-- The child did what this provision of the cantonal law describes. -/
  offence : Offence
  /-- The act follows from the parent's omission of due supervision ('dužnog nadzora'). -/
  lackOfSupervision : Bool
  /-- The act follows from the parent's omission of other due care ('dužnog staranja', 'dužne skrbi'). -/
  lackOfOtherCare : Bool
  /-- 'u mogućnosti … da takav nadzor vrši'. -/
  ableToSupervise : Bool
  /-- čl. 8 st. 5 tač. k: 'u periodu od 23,00 do 06,00 sati'. -/
  atNight : Bool
  /-- FBiH čl. 19: no graver consequences, and mitigating circumstances that allow a fine below the least one. -/
  mitigation : Bool
  /-- FBiH čl. 27: the grounds for a reprimand instead of a fine. -/
  reprimandGrounds : Bool
  /-- FBiH čl. 20: the parent has removed the unlawful state or repaired the damage before the hearing. -/
  repaired : Bool
  deriving DecidableEq

/-- How the court ends the proceedings against a parent found answerable. A conditional sentence fixes a fine too
(čl. 25 st. 1), so it is no fourth way. -/
inductive Outcome where
  | fine (km : Nat)
  | reprimand
  | discontinued
  deriving DecidableEq

/-- A fine laid down from `lo` to `hi` KM, with the ways the general law opens below it: čl. 19 (not under the 30 KM of
čl. 22 st. 4), čl. 27 and čl. 20. They are open under both norms. -/
def Punished (lo hi : Nat) (s : Case) : Outcome → Prop
  | .fine k => (lo ≤ k ∨ (s.mitigation = true ∧ 30 ≤ k)) ∧ k ≤ hi
  | .reprimand => s.reprimandGrounds = true
  | .discontinued => s.repaired = true

/-- The fine the cantonal law lays down for the child's act. St. 1 has one fixed sum
('Novčanom kaznom od 100,00 KM'), allowed by FBiH čl. 22 st. 1. -/
def range : Offence → Nat × Nat
  | .quarrel => (100, 100)
  | .st2 => (150, 450)
  | .st3 => (200, 600)
  | .st5 => (300, 900)

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira"
    gazette := "Narodne novine Županije Posavske 2/16, 18/21", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- Čl. 8 st. 4 tač. e: 'roditelj, usvojitelj, odnosno staratelj maloljetnika koji je učinio prekršaj protiv javnog reda i
mira propisan ovim zakonom, ako je izvršenje prekršaja posljedica njegovog propuštanja dužnog staranja o maloljetniku, a u
mogućnosti je da takav nadzor vrši': 250 to 750 KM. St. 5 tač. k takes out the child under 14 at night.
The act does not define 'maloljetnik'. It is read as anyone under 18, as FBiH čl. 40 st. 2 and 7 use the word ('maloljetnik
koji … nije navršio 14 godina'). St. 4 tač. a and st. 5 tač. b name 'dijete' beside it: see `neglectFrom14`. -/
def neglect : Norm Case Outcome :=
  { source := cantonal "čl. 8 st. 4 tač. e"
    scope := fun s => s.isParent = true ∧ s.age < 18 ∧
      (s.lackOfSupervision = true ∨ s.lackOfOtherCare = true) ∧ s.ableToSupervise = true
    exceptions := [{ source := cantonal "čl. 8 st. 5 tač. k", holds := fun s => s.age < 14 ∧ s.atNight = true }]
    deontic := .duty (Punished 250 750) }

/-- FBiH čl. 40 st. 7: 'Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog propuštanja dužnog nadzora
roditelja, usvojitelja, odnosno staratelja, a ove osobe su bile u mogućnosti da takav nadzor vrše, roditelj, usvojitelj ili
staratelj maloljetnika bit će kažnjen za prekršaj kao da ga je sam učinio': the fine is the one for the child's act.
Čl. 113 st. 2 ('U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon') is
its clause on priority. It names the norm to apply; across two legal orders it does not settle the pair. -/
def asOwnAct : Norm Case Outcome :=
  { source := federal "čl. 40 st. 7"
    scope := fun s => s.isParent = true ∧ s.age < 14 ∧ s.lackOfSupervision = true ∧ s.ableToSupervise = true
    overrides := fun src => src.jurisdiction = .canton "Posavski"
    deontic := .duty fun s => Punished (range s.offence).1 (range s.offence).2 s }

/-- A boy of twelve quarrels and shouts in the square by day. His parent, who could have watched over him, did not. No
mitigating circumstances, no grounds for a reprimand, nothing to repair. -/
def witness : Case :=
  { isParent := true, age := 12, offence := .quarrel, lackOfSupervision := true, lackOfOtherCare := false
    ableToSupervise := true, atNight := false, mitigation := false, reprimandGrounds := false, repaired := false }

theorem asOwnAct_applies : asOwnAct.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl⟩

theorem collide : Collide neglect asOwnAct witness := by
  refine ⟨⟨⟨rfl, by decide, Or.inl rfl, rfl⟩, ?_⟩, asOwnAct_applies, ?_⟩
  · intro e he; simp [neglect] at he; subst he; simp [witness]
  · intro c ⟨h₁, h₂⟩
    cases c <;> simp [Punished, range, witness] at h₁ h₂
    omega

/-- In `witness` st. 4 tač. e asks for 250 to 750 KM and čl. 40 st. 7 for the 100 KM of st. 1. No sum is both, and the two norms belong to two legal orders, so
neither *specialis* nor *posterior* nor a clause of one of them reconciles them. -/
theorem conflict : GenuineConflict neglect asOwnAct :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 8 st. 5 tač. k: 'roditelj, usvojitelj i staratelj djeteta koje nije navršilo 14 godina, koje je u periodu od 23,00
do 06,00 sati učinilo prekršaj …', with the same words on neglect: 300 to 900 KM. -/
def neglectAtNight : Norm Case Outcome :=
  { source := cantonal "čl. 8 st. 5 tač. k"
    scope := fun s => s.isParent = true ∧ s.age < 14 ∧ s.atNight = true ∧
      (s.lackOfSupervision = true ∨ s.lackOfOtherCare = true) ∧ s.ableToSupervise = true
    deontic := .duty (Punished 300 900) }

/-- At night the graver point collides with čl. 40 st. 7 in the same way. It names the child under 14, so this does not
depend on what 'maloljetnik' means in st. 4 tač. e. -/
theorem conflict_at_night : GenuineConflict neglectAtNight asOwnAct := by
  refine ⟨{ witness with atNight := true }, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, Or.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  cases c <;> simp [Punished, range, witness] at h₁ h₂
  omega

/-! ## Controls: the readings not taken -/

/-- The cantonal rule if 'maloljetnik' meant only one of 14 to 18, the age for which FBiH čl. 40 st. 8 lets a law
punish the parent. -/
def neglectFrom14 : Norm Case Outcome :=
  { neglect with scope := fun s => neglect.scope s ∧ 14 ≤ s.age }

theorem not_genuine_if_minor_from_14 : ¬ GenuineConflict neglectFrom14 asOwnAct := by
  intro ⟨s, h, _⟩
  have h₁ : 14 ≤ s.age := h.1.1.2
  have h₂ : s.age < 14 := h.2.1.1.2.1
  omega

/-- If the parent answered for two misdemeanours (the neglect and the child's act), FBiH čl. 24 would have a fine fixed for
each, and each fine could keep to its own provision. -/
theorem no_collision_if_two_misdemeanours :
    ∃ forNeglect forAct : Outcome, Punished 250 750 witness forNeglect ∧
      Punished (range witness.offence).1 (range witness.offence).2 witness forAct :=
  ⟨.fine 250, .fine (range witness.offence).1, by simp [Punished], by simp [Punished, range, witness]⟩

/-- Mitigating circumstances (čl. 19) would let one fine meet both norms: they must be absent. -/
theorem fine_meets_both_if_mitigated : ∃ c, Punished 250 750 { witness with mitigation := true } c ∧
    Punished (range .quarrel).1 (range .quarrel).2 { witness with mitigation := true } c :=
  ⟨.fine (range .quarrel).1, by simp [Punished, range], by simp [Punished, range]⟩

end BihLaw.Findings.Bih2891CrossCheck
