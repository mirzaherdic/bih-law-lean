import BihLaw.Patterns.HouseRules

/-!
# BIH-4247: reward leave of a prisoner in group A: seven days a year (house rules of the prison in Zenica čl. 162) vs at most six days a year (FBiH law on the execution of sanctions čl. 89 st. 1 c)

Formalized in MH-3686.

**The law**, čl. 89 st. 1: 'Osuđenoj osobi se mogu odobriti sljedeće pogodnosti koje se koriste van ustanove, i to: … c) dopust do šest dana u toku jedne godine izdržavanja kazne
zatvora. Nakon svakih dva mjeseca provedenih na izdržavanju kazne zatvora osuđenom se može odobriti do jedan dan dopusta; d) dopust do sedam dana u toku jedne godine … u slučaju
teške bolesti ili smrti člana porodice, elementarnih nepogoda ili teških socijalnih slučajeva'.

**The house rules**, čl. 162: 'Osuđene osobe koje su raspoređene u klasifikacionu grupu „A“ mogu koristiti pogodnosti: … - nagradni dopust u trajanju od 7 dana u toku godine'.
Čl. 160: the director may give privileges 'za dobro ponašanje, zalaganje na radu, kada se ocijeni da bi to moglo pozitivno uticati na osuđene osobe …'. Leave for the illness or death of
a relative, up to seven days, stands apart in čl. 159.

**Inferences.** 'Nagradni dopust' is the 'dopust' of item c: the only leave of the law that needs no misfortune. 'Do šest dana' forbids a seventh.

**The doubts**, each a control.
* *Is the number a limit?* Read as a bare permission it meets another permission and nothing collides (`no_collision_if_only_granted`). Then 'do' would say nothing.
* *Is the seventh day one of the 'druge pogodnosti utvrđene pravilnikom o kućnom redu' (law čl. 91 st. 2)*, or left to the house rules by čl. 91 st. 1 and 100 st. 1 ('uvjeti i način korištenja',
  'vrste pogodnosti')? 'Druge' are privileges other than those of čl. 89, and neither article names the length of leave. `no_conflict_if_left`.
* *Do the house rules give way themselves?* Čl. 165 st. 3 has the treatment sector watch over 'ispunjavanju svih zakonskih pretpostavki za odobravanje i korištenje pogodnosti'. That is about the conditions of a
  grant; čl. 162 writes the seven days itself. `no_conflict_if_rules_yield`.
-/

namespace BihLaw.Findings.Bih4247

open BihLaw BihLaw.Patterns.HouseRules

/-- A prisoner of the prison in Zenica in one year of the sentence. -/
structure Prisoner where
  /-- placed in classification group A -/
  groupA : Bool
  /-- months of the sentence served in that year -/
  months : Nat
  /-- a grave illness or death in the family, a natural disaster or a grave social case (law čl. 89 st. 1 d) -/
  misfortune : Bool
  /-- the part of the sentence that čl. 90 asks for before the first privilege outside is served -/
  partServed : Bool
  deriving Repr

/-- Conduct: days of leave the director grants in that year. -/
abbrev Days := Nat

/-- The assessment of house rules čl. 160 (the law's čl. 91 st. 2 has nearly the same words). -/
def deserving : OpenTerm Prisoner :=
  { term := "za dobro ponašanje, zalaganje na radu, kada se ocijeni da bi to moglo pozitivno uticati na osuđene osobe"
    source := zenica "čl. 160"
    decidedBy := "the director of the prison, on the proposal of the treatment sector"
    why := "the house rules leave the assessment of the prisoner to the director" }

/-- Item d (quoted above): leave after a misfortune has its own limit. -/
def misfortuneLeave : Exception Prisoner := { source := executionLaw "čl. 89 st. 1 tač. d", holds := fun s => s.misfortune = true }

/-- Čl. 89 st. 1 c (quoted above). Condition: none but that the person serves a sentence; exception: item d. Compliant: at most six days in the year, and at most one for every two months served;
none before the part of the sentence of čl. 90 is served. -/
def law : Norm Prisoner Days :=
  { source := executionLaw "čl. 89 st. 1 tač. c"
    scope := fun _ => True
    exceptions := [misfortuneLeave]
    deontic := .duty fun s d => d ≤ 6 ∧ d ≤ s.months / 2 ∧ (s.partServed = false → d = 0) }

/-- Čl. 162 with čl. 160 (quoted above). Conditions: group A and the director's assessment. Allowed: leave of seven days in the year. -/
def rules : Norm Prisoner Days :=
  { source := zenica "čl. 162"
    scope := fun s => s.groupA = true ∧ deserving.Holds s
    deontic := .permission fun _ d => d = 7 }

/-- Witness: group A, the whole year served, no misfortune, every waiting time of čl. 90 over. -/
def witness : Prisoner := { groupA := true, months := 12, misfortune := false, partServed := true }

/-- Seven days collide for every prisoner of group A, however long they have served. -/
theorem collide {s : Prisoner} (hg : s.groupA = true) (hm : s.misfortune = false) (hd : deserving.Holds s) : Collide law rules s := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hg, hd⟩, 7, rfl, fun h => absurd h.1 (by decide)⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Bool.noConfusion (hm.symm.trans h)

/-- A prisoner in group A has served the whole year and behaves well. The house rules let the director grant seven days of reward leave; the law allows leave of up to six days a year. -/
theorem conflict (h : Determined [deserving] witness) : GenuineConflict law rules :=
  genuine (collide rfl rfl (h _ (List.mem_singleton.2 rfl))) rfl rfl (fun h => h) (fun h => h)

/-- The law is the norm to apply. -/
theorem law_prevails (h : Determined [deserving] witness) : Prevails law rules witness :=
  Patterns.HouseRules.law_prevails (collide rfl rfl (h _ (List.mem_singleton.2 rfl))) rfl rfl rfl (fun h => h) (fun h => h)

/-- Six days, as in the house rules of Sarajevo (čl. 85), would keep the law for the witness. -/
theorem six_days_lawful : (6 : Days) ≤ 6 ∧ 6 ≤ witness.months / 2 ∧ (witness.partServed = false → (6 : Days) = 0) := by decide

/-- Čl. 89 st. 1 c read as a permission without a limit. -/
def lawGrant : Norm Prisoner Days := { law with deontic := .permission fun _ d => d ≤ 6 }

/-- Control, the reading not taken: two permissions never collide. -/
theorem no_collision_if_only_granted : ¬ GenuineConflict lawGrant rules := fun ⟨_, h⟩ => h.1.2.2

/-- Control, the reading not taken: the law leaves the length of reward leave to the house rules (čl. 91 st. 1, 2, čl. 100 st. 1). -/
theorem no_conflict_if_left : ¬ GenuineConflict (leftTo (zenica "").act law) rules :=
  not_genuine_if_left_to rfl rfl rfl (fun h => h)

/-- The house rules read as giving way to the law (čl. 165 st. 3). -/
def rulesYielding : Norm Prisoner Days := { rules with yields := fun src => src.act = (executionLaw "").act }

/-- Control, the reading not taken: then the law prevails by the house rules' own words and nothing is left to report. -/
theorem no_conflict_if_rules_yield : ¬ GenuineConflict law rulesYielding := by
  intro ⟨_, h⟩
  refine h.2.1 ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  have hne : rulesYielding.source.rank ≠ law.source.rank := by decide
  cases β with
  | specialis => exact hne hp.2.1
  | posterior => exact hne hp.2.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact hne h.2.2

/-- Control: leave after a misfortune is not touched. -/
theorem no_collision_after_misfortune (s : Prisoner) (h : s.misfortune = true) : ¬ Collide law rules s :=
  not_collide_of_defeated_left ⟨misfortuneLeave, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih4247
