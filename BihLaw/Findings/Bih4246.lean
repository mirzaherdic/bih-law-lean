import BihLaw.Patterns.HouseRules

/-!
# BIH-4246: a prisoner who took part in a riot but was not at fault for the damage: owes it jointly regardless of fault (house rules of the prison in Zenica čl. 145 st. 2) vs damage collected only if caused on purpose or by gross negligence (FBiH law on the execution of sanctions čl. 77 st. 1)

Formalized in MH-3685.

**The law**, čl. 77 st. 1: 'Rukovodilac ustanove može donijeti rješenje da se od naknade za rad osuđene osobe, kao i novca … naplati šteta koju je osuđena osoba namjerno ili grubom
nepažnjom prouzrokovala za vrijeme izdržavanja kazne zatvora …'. Čl. 76 st. 1: 'Osuđena osoba slobodno raspolaže naknadom koju prima za svoj rad.'

**The law on obligations.** Čl. 154 st. 1: 'Ko drugome prouzrokuje štetu dužan je naknaditi je, ukoliko ne dokaže da je šteta nastala bez njegove krivice.' St. 3: 'Za štetu bez obzira na krivicu
odgovara se i u drugim slučajevima predviđenim zakonom.' Čl. 206 st. 4: 'Kad je nesumnjivo da je štetu prouzrokovalo neko od dva ili više određenih lica koja su na neki način međusobno
povezana, a ne može se utvrditi koje je od njih štetu prouzrokovalo, ta lica odgovaraju solidarno.'

**The house rules**, čl. 145 st. 2: 'Osuđene osobe koje su učestvovale u pobuni dužne su da nastalu štetu snose solidarno, ako se ne može utvrditi pojedinačna osobna odgovornost osuđene osobe,
bez obzira na krivicu.' Čl. 149 st. 1: 'Ako visina štete ne prelazi iznos od 300,00 KM i ako osuđena osoba ne pristaje da je izmiri, direktor Zavoda donosi rješenje o naplati …'.

**The doubts**, each a control.
* *Does čl. 77 st. 1 bar what it does not name?* It gives the head of the prison a power for two degrees of fault; that they may not collect in other cases is an inference, which čl. 76 st. 1 and 2
  support (pay is the prisoner's own, and is taken only as the law says). If it bars nothing, it collides with nothing (`no_collision_if_only_a_power`), and the law on obligations still does
  (`conflict_obligations`).
* *Is joining a riot itself the fault?* Then the damage is caused on purpose (`no_collision_if_riot_is_fault`). Not taken: čl. 145 st. 2 says 'bez obzira na krivicu', so it also reaches who has none.
* *The joint liability of the law on obligations.* Čl. 206 st. 4 settles who caused the damage, among those who could have. It is an exception here, and the witness proved that they could not have:
  no collision for the others (`no_collision_if_could_have_caused`).
* *Is it left to the house rules?* Čl. 100 st. 1 does not name damage. `no_conflict_if_left`.
-/

namespace BihLaw.Findings.Bih4246

open BihLaw BihLaw.Patterns.HouseRules

/-- The prisoner's fault for the damage. -/
inductive Fault where
  | none
  | slight
  | gross
  | intent
  deriving DecidableEq, Repr

/-- A prisoner from whom the prison wants damage made during the sentence. -/
structure Claim where
  /-- took part in a riot ('učestvovale u pobuni') in which the damage was made -/
  rioter : Bool
  /-- it can be established who is personally responsible -/
  culpritKnown : Bool
  fault : Fault
  /-- the prisoner is one of the linked persons one of whom certainly caused the damage (law on obligations čl. 206 st. 4) -/
  couldHaveCaused : Bool
  /-- a law, not a bylaw, makes the prisoner liable without fault (law on obligations čl. 154 st. 2, 3) -/
  liableByLaw : Bool
  /-- the amount, in KM -/
  amount : Nat
  /-- the prisoner agrees to pay -/
  agrees : Bool
  deriving Repr

/-- Whether the amount is taken from the prisoner by a ruling. -/
inductive Conduct where
  | collected
  | notCollected
  deriving DecidableEq, Repr

/-- Čl. 145 st. 2 with 149 st. 1 (quoted above). Conditions: part in the riot, nobody personally responsible can be found, at most 300 KM, no agreement to pay. Fault is no condition.
Compliant: the damage is collected. -/
def riotDamage : Norm Claim Conduct :=
  { source := zenica "čl. 145 st. 2, čl. 149 st. 1"
    scope := fun s => s.rioter = true ∧ s.culpritKnown = false ∧ s.amount ≤ 300 ∧ s.agrees = false
    deontic := .duty fun _ c => c = .collected }

def Culpable (f : Fault) : Prop := f = .gross ∨ f = .intent

/-- Čl. 77 st. 1 (quoted above), for a reading of what counts as the prisoner's fault. Condition: damage wanted from a prisoner. Compliant: nothing is collected by a ruling unless the prisoner
caused the damage on purpose or by gross negligence. -/
def onlyCulpable (fault : Claim → Fault) : Norm Claim Conduct :=
  { source := executionLaw "čl. 77 st. 1"
    scope := fun _ => True
    deontic := .duty fun s c => c = .collected → Culpable (fault s) }

/-- Witness: a prisoner joined the riot and proved that they stood in the yard while others burned the workshop; who set the fire cannot be found; 200 KM are asked. -/
def witness : Claim :=
  { rioter := true, culpritKnown := false, fault := .none, couldHaveCaused := false, liableByLaw := false, amount := 200, agrees := false }

theorem under_rules : riotDamage.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 200 ≤ 300), rfl⟩

theorem not_culpable_none : ¬ Culpable .none := by
  intro h; rcases h with h | h <;> exact Fault.noConfusion h

theorem collide : Collide (onlyCulpable Claim.fault) riotDamage witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, under_rules, fun _ h => not_culpable_none (h.1 h.2)⟩

/-- A prisoner joined a riot but had no part in the fire that made the damage, and the one who set it is not found. The house rules have the director collect the damage from them regardless of
fault; the law lets the director collect only damage the prisoner caused on purpose or by gross negligence. -/
theorem conflict : GenuineConflict (onlyCulpable Claim.fault) riotDamage :=
  genuine collide rfl rfl (fun h => h) (fun h => h)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (onlyCulpable Claim.fault) riotDamage witness :=
  Patterns.HouseRules.law_prevails collide rfl rfl rfl (fun h => h) (fun h => h)

def obligations (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima"
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- Čl. 206 st. 4 (quoted above). -/
def linkedPersons : Exception Claim := { source := obligations "čl. 206 st. 4", holds := fun s => s.couldHaveCaused = true }

/-- Čl. 154 st. 1 (quoted above): who proves that they are not at fault need not pay. Condition: no fault, and proof of it. Exceptions: liability without fault provided by a law (st. 2, 3), and
čl. 206 st. 4. Allowed: not paying. -/
def freeWithoutFault : Norm Claim Conduct :=
  { source := obligations "čl. 154 st. 1, 3"
    scope := fun s => s.fault = .none
    exceptions := [{ source := obligations "čl. 154 st. 2, 3", holds := fun s => s.liableByLaw = true }, linkedPersons]
    deontic := .permission fun _ c => c = .notCollected }

/-- The same prisoner against the law on obligations: without fault they owe nothing unless a law says otherwise, and house rules are no law. -/
theorem conflict_obligations : GenuineConflict freeWithoutFault riotDamage := by
  refine genuine (s := witness) ⟨⟨rfl, ?_⟩, under_rules, .notCollected, rfl, fun h => Conduct.noConfusion h⟩ rfl rfl (fun h => h) (fun h => h)
  intro e he h
  rcases List.mem_cons.1 he with he | he
  · rw [he] at h; exact Bool.noConfusion h
  · rw [List.mem_singleton.1 he] at h; exact Bool.noConfusion h

/-- Control: a rioter who could have caused the damage is liable jointly under the law on obligations too. -/
theorem no_collision_if_could_have_caused (s : Claim) (h : s.couldHaveCaused = true) : ¬ Collide freeWithoutFault riotDamage s :=
  not_collide_of_defeated_left ⟨linkedPersons, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h⟩

/-- Čl. 77 st. 1 read as a power only, which says nothing on other cases. -/
def powerOnly : Norm Claim Conduct :=
  { source := executionLaw "čl. 77 st. 1"
    scope := fun s => Culpable s.fault
    deontic := .permission fun _ c => c = .collected }

/-- Control, the reading not taken: čl. 77 st. 1 bars nothing. -/
theorem no_collision_if_only_a_power : ¬ GenuineConflict powerOnly riotDamage :=
  fun ⟨_, h⟩ => let ⟨_, hp, hn⟩ := h.1.2.2; hn hp

/-- Joining the riot counted as causing all its damage on purpose. -/
def riotFault (s : Claim) : Fault := if s.rioter then .intent else s.fault

/-- Control, the reading not taken: with it every rioter is at fault, and nothing collides. -/
theorem no_collision_if_riot_is_fault : ¬ GenuineConflict (onlyCulpable riotFault) riotDamage := by
  intro ⟨s, h⟩
  refine h.1.2.2 .collected ⟨fun _ => Or.inr ?_, rfl⟩
  show (if s.rioter then Fault.intent else s.fault) = .intent
  rw [if_pos h.1.2.1.1.1]

/-- Control, the reading not taken: the law leaves the question to the house rules. -/
theorem no_conflict_if_left : ¬ GenuineConflict (leftTo (zenica "").act (onlyCulpable Claim.fault)) riotDamage :=
  not_genuine_if_left_to rfl rfl rfl (fun h => h)

/-- Control: damage caused on purpose or by gross negligence is collected under both. -/
theorem no_collision_if_culpable (s : Claim) (h : Culpable s.fault) : ¬ Collide (onlyCulpable Claim.fault) riotDamage s :=
  fun hc => hc.2.2 .collected ⟨fun _ => h, rfl⟩

end BihLaw.Findings.Bih4246
