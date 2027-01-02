import BihLaw.Patterns.HouseRules

/-!
# BIH-4218: the intimate visit of a prisoner serving life imprisonment: up to five hours once a month (RS house rules for prison sentences čl. 19 st. 1, 4) vs at most two hours, twice in a classification period (RS law on the execution of sanctions čl. 98 st. 4)

Formalized in MH-3679.

* **House rules** (58/20; read from the prison's site) čl. 19 st. 1: 'По одобрењу директора установе, затворенику се, зависно од класификационо-стимулативне групе у коју је распоређен, може дозволити интимна посјета брачног или
  ванбрачног друга.' St. 4: 'Посјета из става 1. овог члана може се одобрити једном мјесечно, у намјенској просторији установе у трајању до пет часова, без надзора службених лица.'
* **Law** (63/18, 55/23, 29/26) čl. 98 st. 4, added by 55/23: 'Posjeta iz stava 1. ovog člana, na zajednički prijedlog službe tretmana i službe obezbjeđenja, može se odobriti zatvoreniku koji izdržava kaznu doživotnog zatvora,
  najviše dva puta u klasifikacionom periodu, u trajanju do dva sata, ako je prethodno najmanje dva puta uzastopno bio klasifikovan u najbolju klasifikaciono-stimulativnu grupu.'

**The house rules cover life imprisonment.** Čl. 196 of the law applies čl. 72 to 196, čl. 98 st. 3 on the house rules among them, to it, and čl. 98 st. 4 calls this person 'zatvorenik'. `no_collision_if_not_life`: other prisoners are not
touched, for whom čl. 98 st. 1 has the same five hours once a month.

**The doubt.** House rules čl. 55 st. 1: 'Погодности које затвореник може да користи у складу са Законом и Правилником о класификацији … одобрава директор', and čl. 60 tač. 9 lists this stay, 'у трајању до пет часова', among the
benefits. Read as a reference that lets the law's own rule in, it takes life imprisonment out of čl. 19 (`no_conflict_if_reference`). It may as well only say who approves and that the law must be kept; no words decide. Nor does
anything collide if the five hours were only an upper limit and no power (`no_conflict_if_only_limit`).
-/

namespace BihLaw.Findings.Bih4218

open BihLaw.Patterns

/-- A request for an intimate visit of the spouse or partner, proved as čl. 19 st. 2, 3 ask, in the month in which it is to take place. -/
structure Request where
  /-- serves life imprisonment -/
  life : Bool
  /-- the classification group allows the visit (čl. 19 st. 1) -/
  groupAllows : Bool
  /-- such visits already approved in this month -/
  thisMonth : Nat
  /-- such visits already approved in this classification period -/
  thisPeriod : Nat
  /-- classified at least twice in a row in the best group before -/
  bestTwice : Bool
  /-- the treatment and security services propose the visit together -/
  jointProposal : Bool

/-- Minutes of visit approved; 0: none. -/
abbrev Minutes := Nat

/-- House rules čl. 19 st. 1, 4 (quoted above). Conditions: the group allows it; none yet in this month. Allowed: a visit of up to five hours. -/
def houseRules : Norm Request Minutes :=
  { source :=
      { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора"
        gazette := "Službeni glasnik Republike Srpske 58/20", article := "čl. 19 st. 1, 4" }
    scope := fun s => s.groupAllows = true ∧ s.thisMonth = 0
    deontic := .permission fun _ c => c ≤ 300 }

/-- Law čl. 98 st. 4 (quoted above). Condition: life imprisonment. Complying: no visit, or one of up to two hours, on the joint proposal, after two classifications in the best group, and not the third in the period. -/
def lifeLimit : Norm Request Minutes :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske"
        gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article := "čl. 98 st. 4" }
    scope := fun s => s.life = true
    deontic := .duty fun s c => c = 0 ∨ (c ≤ 120 ∧ s.thisPeriod < 2 ∧ s.bestTwice = true ∧ s.jointProposal = true) }

/-- A prisoner serving life who meets every condition of the law; the first visit of the period. -/
def witness : Request :=
  { life := true, groupAllows := true, thisMonth := 0, thisPeriod := 0, bestTwice := true, jointProposal := true }

theorem collide : Collide lifeLimit houseRules witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 300, Nat.le_refl 300,
    fun h => h.elim (by decide) fun h => absurd h.1 (by decide)⟩

/-- A prisoner serving life, twice in a row in the best group, is proposed by both services for the first visit of the period, and the director approves five hours. The house rules allow it for every prisoner whose group allows the
visit; the law allows two hours to this one. The house rules rank below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict lifeLimit houseRules :=
  HouseRules.genuine collide rfl rfl id id

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails lifeLimit houseRules witness :=
  HouseRules.law_prevails collide rfl rfl rfl id id

/-- The same for the number: a third visit in the period, in a month without one, is allowed by the house rules for any length and by the law for none. -/
theorem third_visit (s : Request) (hl : s.life = true) (hg : s.groupAllows = true) (hm : s.thisMonth = 0) (hp : 2 ≤ s.thisPeriod) :
    Collide lifeLimit houseRules s :=
  ⟨Norm.applies_of_no_exceptions rfl hl, Norm.applies_of_no_exceptions rfl ⟨hg, hm⟩, 60, (by decide : 60 ≤ 300),
    fun h => h.elim (by decide) fun h => Nat.not_lt.2 hp h.2.1⟩

/-- Control: no other prisoner falls under čl. 98 st. 4. -/
theorem no_collision_if_not_life (s : Request) (h : s.life = false) : ¬ Collide lifeLimit houseRules s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1)

/-- The house rules read with čl. 55 st. 1 as a reference to the law's own rule on this prisoner. -/
def houseRulesWithReference : Norm Request Minutes :=
  { houseRules with exceptions := [{ source := { houseRules.source with article := "čl. 55 st. 1" }, holds := fun s => s.life = true }] }

/-- Control, the first reading not taken: on it čl. 19 gives way to the law by itself. -/
theorem no_conflict_if_reference : ¬ GenuineConflict lifeLimit houseRulesWithReference :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.Mem.head _) h.1.1.1

/-- Čl. 19 st. 4 read as an upper limit alone. -/
def onlyLimit : Norm Request Minutes := { houseRules with deontic := .duty fun _ c => c ≤ 300 }

/-- Control, the second reading not taken: two upper limits never clash. -/
theorem no_conflict_if_only_limit : ¬ GenuineConflict lifeLimit onlyLimit :=
  fun ⟨_, h⟩ => h.1.2.2 0 ⟨.inl rfl, Nat.zero_le 300⟩

end BihLaw.Findings.Bih4218
