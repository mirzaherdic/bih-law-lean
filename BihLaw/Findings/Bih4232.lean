import BihLaw.Patterns.HouseRules

/-!
# BIH-4232: letters to a prisoner from a court or another authority: opened and checked for money and drugs (house rules of the prison in Sarajevo čl. 51 st. 2) vs received without limit and control (FBiH law on the execution of sanctions čl. 85 st. 1)

Formalized in MH-3682.

**The law**, čl. 85 st. 1: 'Osuđene osobe imaju pravo primati pismena od organa vlasti i drugih institucija i upućivati im podneske u svrhu zaštite svojih
prava i zakonom zaštićenih interesa, bez ograničenja i kontrole.'

**The house rules**, čl. 51 st. 1: '… imaju pravo da primaju pisma i pismene podneske od nadležnih organa i organizacija …'; st. 2: 'Pisma se zatvaraju i
otvaraju u prisustvu osuđene osobe i vrši se samo kontrola sadržaja pisma (mogućnost slanja i primanja novca, droge i sl.) ali ne i sadržaj
teksta u pismu.'

**The doubts.**
* *Which letters?* 'Pisma' of st. 2 takes up 'pisma … od nadležnih organa' of st. 1, the only paragraph before it (an inference). Čl. 101 st. 1 of the
  house rules repeats the law's words; read as the special rule for the letters of authorities, it takes them out of čl. 51 and nothing collides
  (`no_collision_if_authorities_excepted`). Not taken: čl. 51 speaks of those very letters.
* *What is 'kontrola'?* The law does not limit the word, and the house rules themselves call the check of the contents 'kontrola sadržaja'. If the law
  meant only reading, nothing would collide (`no_collision_if_control_is_reading`).
* *Is it left to the house rules?* Čl. 100 st. 1 lets them regulate 'dopisivanje' more closely, without naming limits; čl. 85 excludes them.
  `no_conflict_if_left` is the other reading.
-/

namespace BihLaw.Findings.Bih4232

open BihLaw BihLaw.Patterns.HouseRules

/-- A letter that arrives for a prisoner of the prison in Sarajevo. -/
structure Letter where
  /-- sent by an authority or another institution ('organi vlasti i druge institucije', 'nadležni organi i organizacije') -/
  fromAuthority : Bool
  /-- it concerns the protection of the prisoner's rights and interests (read, in the house rules' favour, as a condition of received letters too) -/
  protectsRights : Bool
  deriving Repr

/-- What the prison does with the letter before the prisoner has it. -/
structure Handling where
  /-- opens it in the prisoner's presence and looks for money, drugs and the like -/
  contentsChecked : Bool
  /-- reads the text -/
  textRead : Bool
  deriving DecidableEq, Repr

/-- Čl. 85 st. 1 (quoted above). Conditions: a letter of an authority or institution, for the protection of rights. The prisoner's right is the
prison's duty. Compliant: no control, neither of the contents nor of the text. -/
def noControl : Norm Letter Handling :=
  { source := executionLaw "čl. 85 st. 1"
    scope := fun s => s.fromAuthority = true ∧ s.protectsRights = true
    deontic := .duty fun _ c => c.contentsChecked = false ∧ c.textRead = false }

/-- Čl. 51 st. 2 with st. 1 (quoted above). Conditions: the letters of st. 1. Compliant: the contents are checked, the text is not read. -/
def contentsCheck : Norm Letter Handling :=
  { source := sarajevo "čl. 51 st. 1, 2"
    scope := fun s => s.fromAuthority = true ∧ s.protectsRights = true
    deontic := .duty fun _ c => c.contentsChecked = true ∧ c.textRead = false }

/-- Witness: a court's letter on the prisoner's case. -/
def witness : Letter := { fromAuthority := true, protectsRights := true }

theorem collide : Collide noControl contentsCheck witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => Bool.noConfusion (h.1.1.symm.trans h.2.1)⟩

/-- A court's letter arrives for a prisoner. Under the house rules it is opened in the prisoner's presence and searched for money and drugs; the law has
it received without control. -/
theorem conflict : GenuineConflict noControl contentsCheck :=
  genuine collide rfl rfl (fun h => h) (fun h => h)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails noControl contentsCheck witness :=
  Patterns.HouseRules.law_prevails collide rfl rfl rfl (fun h => h) (fun h => h)

/-- The reading not taken: čl. 51 st. 2 covers all letters, and čl. 101 st. 1 takes those of authorities out of it. -/
def contentsCheckExceptAuthorities : Norm Letter Handling :=
  { contentsCheck with
    scope := fun _ => True
    exceptions := [{ source := sarajevo "čl. 101 st. 1", holds := fun s => s.fromAuthority = true ∧ s.protectsRights = true }] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_authorities_excepted : ¬ GenuineConflict noControl contentsCheckExceptAuthorities :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- The reading not taken: 'kontrola' of the law is only reading the text. -/
def noReading : Norm Letter Handling :=
  { noControl with deontic := .duty fun _ c => c.textRead = false }

/-- Control: on that reading a letter checked for objects and not read honours both. -/
theorem no_collision_if_control_is_reading : ¬ GenuineConflict noReading contentsCheck :=
  fun ⟨_, h⟩ => h.1.2.2 ⟨true, false⟩ ⟨rfl, rfl, rfl⟩

/-- Control, the reading not taken: the law leaves the control of letters to the house rules. -/
theorem no_conflict_if_left : ¬ GenuineConflict (leftToHouseRules noControl) contentsCheck :=
  not_genuine_if_left rfl rfl rfl (fun h => h)

end BihLaw.Findings.Bih4232
