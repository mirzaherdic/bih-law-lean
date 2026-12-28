import BihLaw.Defeasible

/-!
# BIH-3674, cross-check (MH-2728): six months in the correctional home, or until 23

Written from the articles, before the first module was opened.

Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 44/11):

* čl. 42 st. 3: 'U vaspitno-popravnom domu maloljetnik ostaje najmanje šest mjeseci, a najduže četiri godine, s tim da sud svakih šest mjeseci razmatra da li postoje osnovi za obustavu izvršenja ove mjere ili za njenu zamjenu nekom drugom vaspitnom mjerom prema članu 45 stavu 2 tački c) ovog zakona.'
* čl. 168 st. 4: 'Lice kome je izrečena zavodska mjera upućivanja u vaspitno-popravni dom, u njemu može ostati do navršene 23 godine.' It is a limit, not only a permission: čl. 162 st. 3 and 4 take
  it away for a person finishing school, which would be needless if one could stay on anyway.
* čl. 45 st. 2 tač. c): 'izvršenje mjere upućivanja u vaspitno-popravni dom ne može obustaviti prije isteka roka od šest mjeseci, a do isteka ovog roka može se zamijeniti samo mjerom iz člana 44 ovog zakona.'
* čl. 45 st. 1: 'Ako se, poslije donošenja odluke o izricanju posebne obaveze, mjere pojačanog nadzora ili zavodske mjere pojave okolnosti kojih nije bilo u vrijeme donošenja odluke ili se za njih nije znalo, a one bi značajno uticale na izbor mjere ili ako se odluka ne može izvršiti usljed odbijanja maloljetnika ili njegovih roditelja, usvojioca, odnosno staraoca da postupe po izrečenoj vaspitnoj mjeri ili po nalogu onoga ko mjeru izvršava ili nastupe druge okolnosti predviđene zakonom, a one bi bile od uticaja za donošenje odluke, sud može obustaviti izvršenje ili izrečenu mjeru zamijeniti drugom mjerom.'

**Same persons.** A person tried before 23 for an offence committed as a juvenile can be sent to the home (čl. 69 st. 1). 'Maloljetnik' goes by the age at the time of the
offence (čl. 2 st. 3), so čl. 42 st. 3 covers them. Younger adults (čl. 71) are covered by both too (čl. 70), but there čl. 71 st. 3 ends the measure at 23: an exception.

**The weak point: čl. 45 st. 1.** It stands outside the six months of st. 2 ('Osim u slučajevima iz stava 1') and lets the court stop the measure when 'other circumstances provided
for by law' occur that would bear on the decision. Reaching 23 occurs during the measure, the law provides for it (čl. 168 st. 4), and it bears on the decision: at 23 no
educational measure can be imposed (čl. 69 st. 1, 2). On that reading the minimum gives way and nothing collides (`no_conflict_if_ground`). On the other reading a
birthday known when the court decided is no such circumstance, and the conflict is genuine (`conflict`). The words decide neither.

**Changed after the comparison with the first module.** The version committed blind had the two readings as a parameter of čl. 42 st. 3 (`ageCounts`), with the same two
results. The court decides whether a circumstance is one of čl. 45 st. 1, so it is now an open term here too (`otherCircumstance`), and `conflict` assumes it is not met.
-/

namespace BihLaw.Findings.Bih3674CrossCheck

/-- A person admitted to the correctional home under the measure. Days are counted from admission. -/
structure Case where
  /-- The measure of čl. 42 was imposed and the person was admitted. -/
  inHome : Bool
  /-- The offence was committed at 18 to 21 (čl. 3 st. 3, 71), not as a juvenile. -/
  youngerAdult : Bool
  /-- The day six months end. -/
  sixMonths : Nat
  /-- The day four years end. -/
  fourYears : Nat
  ordered : sixMonths ≤ fourYears
  /-- The day the person turns 23. -/
  turns23 : Nat
  /-- The court replaced the measure with the special institution of čl. 44 (čl. 45 st. 2). -/
  replacedByTreatment : Bool
  /-- Another ground of čl. 45 st. 1: a new or unknown circumstance, or a refusal that ground covers. -/
  newCircumstance : Bool
  /-- The person begins to serve a prison sentence that ends the measure (čl. 47). -/
  sentenceBegins : Bool
  /-- The institution lets the person finish school or training (čl. 162 st. 3). -/
  finishesSchool : Bool

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11", article }

/-- Čl. 45 st. 1 (quoted above). -/
def otherCircumstance : OpenTerm Case :=
  { term := "druge okolnosti predviđene zakonom", source := source "čl. 45 st. 1"
    decidedBy := "the judge who imposed the measure (čl. 121 st. 1, 3)"
    why := "the law does not list the circumstances, nor say whether reaching the age limit of čl. 168 st. 4 is one" }

/-- Čl. 42 st. 3. Condition: the person is in the home under the measure. Exceptions: čl. 45 st. 2 (replacement), 45 st. 1, 47 and 71 st. 3. Content (the conduct is the
day of leaving): not before six months, not after four years. -/
def minimumStay : Norm Case Nat :=
  { source := source "čl. 42 st. 3"
    scope := fun s => s.inHome = true
    exceptions := [
      { source := source "čl. 45 st. 2 tač. c)", holds := fun s => s.replacedByTreatment = true },
      { source := source "čl. 45 st. 1", holds := fun s => s.newCircumstance = true },
      { source := source "čl. 45 st. 1", holds := fun s => otherCircumstance.Holds s },
      { source := source "čl. 47", holds := fun s => s.sentenceBegins = true },
      { source := source "čl. 71 st. 3", holds := fun s => s.youngerAdult = true }]
    deontic := .duty fun s day => s.sixMonths ≤ day ∧ day ≤ s.fourYears }

/-- Čl. 168 st. 4. Condition: the person is in the home under the measure. Exception: čl. 162 st. 3 and 4. Content: leaves by the day of turning 23. -/
def until23 : Norm Case Nat :=
  { source := source "čl. 168 st. 4"
    scope := fun s => s.inHome = true
    exceptions := [{ source := source "čl. 162 st. 4", holds := fun s => s.finishesSchool = true }]
    deontic := .duty fun s day => day ≤ s.turns23 }

/-- Offence at 17, admitted at 22 years and nine months; nothing else happens. -/
def witness : Case :=
  { inHome := true, youngerAdult := false, sixMonths := 182, fourYears := 1461, ordered := by decide, turns23 := 91
    replacedByTreatment := false, newCircumstance := false, sentenceBegins := false, finishesSchool := false }

/-- **The conflict, if reaching 23 is no circumstance of čl. 45 st. 1.** The person must stay until day 182 and may stay only until day 91. -/
theorem conflict (h : ¬ otherCircumstance.Holds witness) : GenuineConflict minimumStay until23 := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, ⟨rfl, by simp [until23, witness]⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro e he
    simp only [minimumStay, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl | rfl
    · exact Bool.false_ne_true
    · exact Bool.false_ne_true
    · exact h
    · exact Bool.false_ne_true
    · exact Bool.false_ne_true
  · intro day hd
    have h1 : 182 ≤ day := hd.1.1
    have h2 : day ≤ 91 := hd.2
    omega

/-- The other reading: where the court finds such a circumstance, the minimum gives way and nothing collides. -/
theorem no_conflict_if_ground {s : Case} (h : otherCircumstance.Holds s) :
    ¬ GenuineConflictAt minimumStay until23 s :=
  not_genuine_of_defeated (Or.inl
    ⟨{ source := source "čl. 45 st. 1", holds := fun s => otherCircumstance.Holds s }, by simp [minimumStay], h⟩)

/-- Whoever turns 23 after six months or later can meet both. -/
theorem no_collision_if_early {s : Case} (h : s.sixMonths ≤ s.turns23) : ¬ Collide minimumStay until23 s :=
  fun hc => hc.2.2 s.sixMonths ⟨⟨Nat.le_refl _, s.ordered⟩, h⟩

end BihLaw.Findings.Bih3674CrossCheck
