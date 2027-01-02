import BihLaw.Patterns.HouseRules

/-!
# BIH-4248: a juvenile aged 17 sentenced to juvenile prison: served in a department of the prison for adults in Zenica (house rules of that prison čl. 193) vs in a separate prison for juveniles without contact with one for adults (FBiH law on juveniles in criminal proceedings čl. 176 st. 1)

Formalized in MH-3686.

**The laws.**
* 7/14 čl. 176 st. 1: 'Kazna maloljetničkog zatvora izvršava se u posebnom kazneno-popravnom zavodu za maloljetnike koji ne može imati dodira sa kazneno-popravnim zavodom u kojem odrasle osobe izdržavaju kaznu
  zatvora.' St. 2: women serve in a separate prison 'ili odvojenom odjeljenju' of the juveniles' prison. St. 3 and 4: those who come of age, and young adults.
* Criminal code čl. 113 st. 1: 'Prema osobi koja je navršila 16 godina, kazna maloljetničkog zatvora izvršava se u posebnim kazneno-popravnim ustanovama za maloljetnike.' From 18 to 23 also 'u posebnom odjeljenju
  ustanove u kojoj se kazna izvršava prema punoljetnim osobama'.

**The house rules**, čl. 193: 'Kazna maloljetničkog zatvora se izvršava u Odjeljenju maloljetničkog zatvora za maloljetnike u sklopu Kazneno-popravnog zavoda zatvorenog tipa Zenica.'

**Why a department is no separate prison.** The code sets the two against each other in one paragraph, and so does 7/14 (st. 1 against st. 2). An inference for st. 1; control `no_collision_if_department_is_separate`.

**The doubts**, each a control. The first two are open: no words decide, so the finding stays a candidate.
* *Do the house rules give way themselves?* Čl. 194: the sentence 'se izvršava u skladu sa' 7/14. Čl. 195: on questions those rules do not settle, the law on execution, 'Pravilnika o kućnom redu Kazneno-popravnog zavoda
  zatvorenog tipa Zenica' and others apply 'ukoliko nisu u suprotnosti sa' 7/14. If čl. 195 also means čl. 193, the house rules yield and the pair is settled (`no_conflict_if_rules_yield`). Against it: čl. 195 brings in the
  rules written for adults, while čl. 193 is the chapter's own rule on the place, made for 'maloljetnike', and for them nothing would be left of it.
* *Has the Government's decree 11/18 displaced čl. 193?* Čl. 2: juveniles serve 'u posebnom Odjeljenju za maloljetnike' of the prison in Orašje; čl. 5 orders the transfer from Zenica. It repeals nothing, and the day the house
  rules came into force is not known, so which is later is not either. If it displaces čl. 193, nothing collides under it (`no_collision_under_decree`), and only earlier cases are left (`conflict_before_decree`).
* *Does the law on execution cover the department* (čl. 102 st. 1, 120 st. 2, 232 st. 1)? It applies 'ako ovim zakonom nije drugačije propisano' (7/14 čl. 11, also čl. 179 st. 2), so it gives way (`execution_law_gives_way`).
* *Is it left to the house rules?* Law on execution čl. 100 st. 1 does not name the place; 7/14 čl. 179 st. 1 leaves the regime of the stay to the Minister. `no_conflict_if_left`.
-/

namespace BihLaw.Findings.Bih4248

open BihLaw BihLaw.Patterns.HouseRules

def juvenileLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article }

def criminalCode (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

def decree (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uredba o uspostavi maloljetničkog zatvora u Orašju"
    gazette := "Službene novine Federacije BiH 11/18", article }

/-- A person whom a court has sent to the prison in Zenica (house rules čl. 3). -/
structure Inmate where
  /-- the sentence is juvenile prison -/
  juvenilePrison : Bool
  age : Nat
  female : Bool
  /-- the decree 11/18 is in force -/
  underDecree : Bool
  deriving Repr

/-- Where the sentence is served. -/
inductive Place where
  /-- a separate prison for juveniles without contact with one for adults -/
  | juvenilesPrison
  /-- the department for juveniles in the prison for adults in Zenica -/
  | zenicaDepartment
  /-- the department for juveniles in the prison in Orašje -/
  | orasjeDepartment
  | amongAdults
  deriving DecidableEq, Repr

/-- St. 2 (quoted above): women have their own rule. -/
def women : Exception Inmate := { source := juvenileLaw "čl. 176 st. 2", holds := fun s => s.female = true }

/-- 7/14 čl. 176 st. 1 (quoted above). Conditions: juvenile prison, and still a juvenile (st. 3, 4); exception: women. Compliant: a place that is a separate prison; `separate` says which are. -/
def law (separate : Place → Prop) : Norm Inmate Place :=
  { source := juvenileLaw "čl. 176 st. 1"
    scope := fun s => s.juvenilePrison = true ∧ s.age < 18
    exceptions := [women]
    deontic := .duty fun _ p => separate p }

/-- The finding's reading: no department of a prison for adults is one. -/
def ownPrison (p : Place) : Prop := p = .juvenilesPrison

/-- Criminal code čl. 113 st. 1, first sentence (quoted above). Conditions: juvenile prison, 16 or older and, by the second sentence, under 18. -/
def code : Norm Inmate Place :=
  { source := criminalCode "čl. 113 st. 1"
    scope := fun s => s.juvenilePrison = true ∧ 16 ≤ s.age ∧ s.age < 18
    deontic := .duty fun _ p => ownPrison p }

/-- House rules čl. 193 (quoted above), with exceptions for the controls. Condition: juvenile prison. Compliant: served in the department in Zenica. -/
def rulesWith (ex : List (Exception Inmate)) : Norm Inmate Place :=
  { source := zenica "čl. 193"
    scope := fun s => s.juvenilePrison = true
    exceptions := ex
    deontic := .duty fun _ p => p = .zenicaDepartment }

def rules : Norm Inmate Place := rulesWith []

/-- Witness: a boy of 17 in juvenile prison, today. -/
def witness : Inmate := { juvenilePrison := true, age := 17, female := false, underDecree := true }

theorem law_applies {t : Place → Prop} {s : Inmate} (hj : s.juvenilePrison = true) (ha : s.age < 18) (hf : s.female = false) : (law t).applies s := by
  refine ⟨⟨hj, ha⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Bool.noConfusion (hf.symm.trans h)

/-- Whatever else counts as a separate prison, the conflict stands if the department in Zenica does not. -/
theorem collide_of {t : Place → Prop} (ht : ¬ t .zenicaDepartment) {ex : List (Exception Inmate)} {s : Inmate} (hj : s.juvenilePrison = true)
    (ha : s.age < 18) (hf : s.female = false) (hx : ∀ e ∈ ex, ¬ e.holds s) : Collide (law t) (rulesWith ex) s :=
  ⟨law_applies hj ha hf, ⟨hj, hx⟩, fun _ h => ht (h.2 ▸ h.1)⟩

theorem not_own : ¬ ownPrison .zenicaDepartment := fun h => Place.noConfusion h

theorem collision : Collide (law ownPrison) rules witness :=
  collide_of not_own rfl (by decide) rfl (fun _ h => by cases h)

/-- A boy of 17 serves juvenile prison. The house rules have him serve it in a department of the prison for adults; the law on juveniles in a separate prison that has no contact with one for adults. -/
theorem conflict : GenuineConflict (law ownPrison) rules :=
  genuine collision rfl rfl (fun h => h) (fun h => h)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (law ownPrison) rules witness :=
  Patterns.HouseRules.law_prevails collision rfl rfl rfl (fun h => h) (fun h => h)

/-- The criminal code alone is enough. -/
theorem conflict_code : GenuineConflict code rules :=
  genuine (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ h => not_own (h.2 ▸ h.1)⟩
    rfl rfl (fun h => h) (fun h => h)

/-- Control, the reading not taken: a department kept apart counts as a separate prison. -/
theorem no_collision_if_department_is_separate (t : Place → Prop) (h : t .zenicaDepartment) : ¬ GenuineConflict (law t) rules :=
  fun ⟨_, hg⟩ => hg.1.2.2 .zenicaDepartment ⟨h, rfl⟩

/-- The house rules read as giving way to the law on juveniles (čl. 195). -/
def rulesYielding : Norm Inmate Place := { rules with yields := fun src => src.act = (juvenileLaw "").act }

/-- Control, an open reading: čl. 195 also means čl. 193. Then the law prevails by the house rules' own words. -/
theorem no_conflict_if_rules_yield (t : Place → Prop) : ¬ GenuineConflict (law t) rulesYielding := by
  intro ⟨_, h⟩
  refine h.2.1 ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  have hne : rulesYielding.source.rank ≠ (law t).source.rank := by show Rank.bylaw ≠ Rank.law; decide
  cases β with
  | specialis => exact hne hp.2.1
  | posterior => exact hne hp.2.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact hne h.2.2

/-- Decree čl. 2 and 5 (quoted above), read as displacing čl. 193 for juveniles. -/
def displaced : Exception Inmate := { source := decree "čl. 2, 5", holds := fun s => s.underDecree = true ∧ s.age < 18 }

/-- Control, an open reading: on it nothing collides while the decree is in force. -/
theorem no_collision_under_decree (t : Place → Prop) (s : Inmate) (h : s.underDecree = true) : ¬ Collide (law t) (rulesWith [displaced]) s :=
  fun hc => hc.2.1.2 _ (List.mem_singleton.2 rfl) ⟨h, hc.1.1.2⟩

/-- On the same reading the conflict stands for the time before the decree, if the house rules were then in force. -/
theorem conflict_before_decree : GenuineConflict (law ownPrison) (rulesWith [displaced]) :=
  genuine (s := { witness with underDecree := false })
    (collide_of not_own rfl (by decide) rfl (fun _ he h => by
      rw [List.mem_singleton.1 he] at h; exact Bool.noConfusion h.1)) rfl rfl (fun h => h) (fun h => h)

/-- The law on execution čl. 102 st. 1: 'u posebnim ustanovama ili u posebnim odjeljenjima za maloljetnike u ustanovama'; it yields to the law on juveniles by that law's čl. 11 ('primjenjuju se ako ovim zakonom nije
drugačije propisano'). -/
def executionLawPlace : Norm Inmate Place :=
  { source := executionLaw "čl. 102 st. 1"
    scope := fun s => s.juvenilePrison = true
    yields := fun src => src.act = (juvenileLaw "").act
    deontic := .permission fun _ p => p ≠ .amongAdults }

/-- So the law on execution is no ground for the department. -/
theorem execution_law_gives_way : Settled (law ownPrison) executionLawPlace := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact absurd (hp.2.2.1 { witness with age := 20 } rfl).2 (by decide)
  | posterior => exact absurd hp.2.2.2.1 (by decide)
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control, the reading not taken: the law leaves the place to the house rules. -/
theorem no_conflict_if_left : ¬ GenuineConflict (leftTo (zenica "").act (law ownPrison)) rules :=
  not_genuine_if_left_to rfl rfl rfl (fun h => h)

/-- Control: for a person of 18 or older čl. 176 st. 1 does not apply. -/
theorem no_collision_of_age (t : Place → Prop) (s : Inmate) (h : 18 ≤ s.age) : ¬ Collide (law t) rules s :=
  fun hc => Nat.not_lt.2 h hc.1.1.2

end BihLaw.Findings.Bih4248
