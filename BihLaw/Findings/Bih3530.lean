import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3530: ill-treatment of a child by a parent: six months to five years (RS čl. 187 st. 2) vs two to ten years as domestic violence (čl. 190 st. 3)

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2464.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* Which is special: neither. Čl. 187 names 'roditelj, usvojilac, staralac ili drugo lice', so a teacher too; čl. 190 only family, but also threats and
  insolent conduct that are no ill-treatment. The code uses 'zlostavljanje' and 'nasilje' side by side (čl. 362 st. 1: 'zlostavljanjem drugog, vršenjem nasilja').
* Neglect, forced work and begging of čl. 187 are left out of the situation.
* One act is enough for 'zlostavlja' and 'ugrožava', and several acts are still one offence (čl. 123 st. 1 tač. 22). The witness is a single evening, so čl. 57
  (continued offence, ceiling plus half) is not met; `conflict_if_continued` shows that it would change nothing.
* Mitigation (čl. 53, 54) lowers floors only; the witness sentence is above a ceiling.
* One offence described twice, or two (čl. 56)? The code has no test. Read as one: the same person, act and victim, and both articles, in the chapter on
  marriage and the family, grade the hurt done to a child. The other reading: `no_collision_if_two`.
-/

namespace BihLaw.Findings.Bih3530

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- An act against one person. -/
structure Case where
  /-- The victim is under eighteen (čl. 123 st. 1 tač. 7). -/
  child : Bool
  /-- The victim is a member of the offender's family or family community (čl. 190 st. 6). -/
  family : Bool
  /-- The offender has the care of the victim. -/
  carer : Bool
  /-- The offender ill-treats the victim ('zlostavlja', čl. 187 st. 2). -/
  illTreats : Bool
  /-- By violence, a threat to life or body, or insolent or reckless conduct the offender endangers the victim's peace, bodily integrity or mental
  health (čl. 190 st. 1). -/
  endangers : Bool
  /-- Grievous injury or grave harm to health came of it, by negligence (čl. 187 st. 3, čl. 190 st. 3; čl. 34). -/
  grievous : Bool
  /-- The child took to prostitution, alcohol or other asocial behaviour because of it (čl. 187 st. 3). -/
  strayed : Bool
  /-- The victim died of it (čl. 190 st. 4). -/
  death : Bool

/-- Conduct: the prison sentence fixed for the act, in months. -/
abbrev Months := Nat

/-- Čl. 190 st. 1: 'Ko primjenom nasilja, prijetnjom da će napasti na život ili tijelo, drskim ili bezobzirnim ponašanjem ugrožava spokojstvo, tjelesni
integritet ili duševno zdravlje člana svoje porodice ili porodične zajednice …'; st. 3: 'Ako je usljed djela iz st. 1. i 2. ovog člana nastupila teška
tjelesna povreda ili teško narušavanje zdravlja ili su djela učinjena prema djetetu ili u prisustvu djeteta, učinilac će se kazniti kaznom zatvora od
dvije do deset godina.' The act in the presence of another child is left out. Exception: death (st. 4, three to fifteen years). -/
def domesticViolence : Norm Case Months :=
  { source := kzSource "čl. 190 st. 1, st. 3"
    scope := fun s => s.endangers = true ∧ s.family = true ∧ (s.grievous = true ∨ s.child = true)
    exceptions := [{ source := kzSource "čl. 190 st. 4", holds := fun s => s.death = true }]
    deontic := .permission fun _ m => 24 ≤ m ∧ m ≤ 120 }

/-- St. 2: six months to five years; st. 3: one to eight years. -/
def range187 (s : Case) (m : Months) : Prop :=
  if s.grievous = true ∨ s.strayed = true then 12 ≤ m ∧ m ≤ 96 else 6 ≤ m ∧ m ≤ 60

/-- Čl. 187 st. 2: 'Roditelj, usvojilac, staralac ili drugo lice koje zlostavlja dijete … kazniće se kaznom zatvora od šest mjeseci do pet godina.' St. 3:
'Ako je usljed djela iz st. 1. i 2. ovog člana nastupila teška tjelesna povreda ili teško narušenje zdravlja djeteta, ili se dijete odalo prostituciji,
alkoholu ili drugim oblicima asocijalnog ponašanja, učinilac će se kazniti kaznom zatvora od jedne do osam godina.' -/
def illTreatment : Norm Case Months :=
  { source := kzSource "čl. 187 st. 2, st. 3"
    scope := fun s => s.child = true ∧ s.illTreats = true
    deontic := .duty range187 }

/-- Witness: a father beats and humiliates his daughter of eight on one evening, without a grievous injury. -/
def witness : Case :=
  { child := true, family := true, carer := true, illTreats := true, endangers := true, grievous := false, strayed := false, death := false }

/-- A teacher ill-treats a pupil: čl. 187 only. -/
def teacher : Case := { witness with family := false }

/-- A father once threatens to hit his son, which frightens the boy but is no ill-treatment: čl. 190 only. -/
def threat : Case := { witness with illTreats := false }

/-- An uncle without care of the child ill-treats it. -/
def uncle : Case := { witness with carer := false }

theorem violence_applies (s : Case) (h : domesticViolence.scope s) (hd : s.death = false) : domesticViolence.applies s :=
  ⟨h, fun e he => by
    simp only [domesticViolence, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he; simp [hd]⟩

theorem unsettled : ¬ Settled domesticViolence illTreatment ∧ ¬ Settled illTreatment domesticViolence :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := threat) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (t := teacher) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a father beats and humiliates his daughter of eight. That is violence in the family against a child (čl. 190 st. 3), for which
the court may impose nine years, and ill-treatment of a child by a parent (čl. 187 st. 2), for which it may not go above five. -/
theorem conflict : GenuineConflict domesticViolence illTreatment :=
  ⟨witness,
    ⟨violence_applies _ ⟨rfl, rfl, Or.inr rfl⟩ rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      108, ⟨by decide, by decide⟩, by simp [illTreatment, range187, witness]⟩,
    unsettled⟩

/-- The same with a grievous injury: nine years are also above the eight of čl. 187 st. 3. -/
theorem conflict_grievous : GenuineConflictAt domesticViolence illTreatment { witness with grievous := true } :=
  ⟨⟨violence_applies _ ⟨rfl, rfl, Or.inr rfl⟩ rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      108, ⟨by decide, by decide⟩, by simp [illTreatment, range187, witness]⟩,
    unsettled⟩

/-! ## The other readings -/

/-- Čl. 57 st. 5: a continued offence may be punished by half more than the ceiling, so seven and a half years under čl. 187 st. 2. -/
def illTreatmentContinued : Norm Case Months :=
  { illTreatment with deontic := .duty fun _ m => 6 ≤ m ∧ m ≤ 90 }

/-- Were repeated ill-treatment a continued offence under čl. 187, nine years would still be above its ceiling. -/
theorem conflict_if_continued : GenuineConflict domesticViolence illTreatmentContinued :=
  ⟨witness,
    ⟨violence_applies _ ⟨rfl, rfl, Or.inr rfl⟩ rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      108, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := threat) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := teacher) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 187 if 'drugo lice' meant only a person with care of the child. -/
def illTreatmentByCarer : Norm Case Months :=
  { illTreatment with scope := fun s => s.child = true ∧ s.illTreats = true ∧ s.carer = true }

/-- On that reading the conditions still cross: the teacher on one side, the uncle on the other. -/
theorem conflict_if_carer_only : GenuineConflict domesticViolence illTreatmentByCarer :=
  ⟨witness,
    ⟨violence_applies _ ⟨rfl, rfl, Or.inr rfl⟩ rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      108, ⟨by decide, by decide⟩, by simp [illTreatmentByCarer, illTreatment, range187, witness]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := uncle) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := teacher) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 190 st. 3, only its alternative of a child victim. -/
def violenceAgainstChild : Norm Case Months :=
  { domesticViolence with scope := fun s => s.endangers = true ∧ s.family = true ∧ s.child = true }

/-- Čl. 187 if every act of čl. 190 against a child were ill-treatment. -/
def illTreatmentOrViolence : Norm Case Months :=
  { illTreatment with scope := fun s => s.child = true ∧ (s.illTreats = true ∨ s.endangers = true) }

/-- Not taken: then čl. 190 st. 3 (family only) would be the narrower rule and prevail. -/
theorem settled_if_violence_is_ill_treatment : Settled violenceAgainstChild illTreatmentOrViolence :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2, Or.inr h.1⟩, teacher, ⟨rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 187 if it bound only the child's family and all its ill-treatment were an act of čl. 190. -/
def illTreatmentInFamily : Norm Case Months :=
  { illTreatment with scope := fun s => s.child = true ∧ s.illTreats = true ∧ s.family = true ∧ s.endangers = true }

/-- Not taken: then čl. 187 would be the narrower rule and prevail. Its words 'ili drugo lice' exclude it. -/
theorem settled_if_family_only : Settled illTreatmentInFamily violenceAgainstChild :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.2, h.2.2.1, h.1⟩, threat, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno
utvrditi kazne za svako od tih djela …'. -/

/-- A norm bounding only the sentence fixed for its own offence; `own` tells which of the two offences that is. -/
def ifTwo (own : Bool) (n : Norm Case Months) : Norm Case (Bool × Months) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .duty f => .duty fun s c => c.1 = own → f s c.2
      | .permission p => .permission fun s c => c.1 = own ∧ p s c.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true domesticViolence) (ifTwo false illTreatment) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3530
