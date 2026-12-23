import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1033: educators with viša or secondary education and more than 15 but not more than 20 years of service in Bosansko-podrinjski kanton Goražde: may stay in educational work until retirement (Zakon o predškolskom odgoju i obrazovanju čl. 78 st. 3, as amended by 7/14) vs must have higher education in preschool education, only those with more than 20 years being let stay (state Okvirni zakon čl. 54 st. 1–2)

Formalized in MH-914.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07, of 20 November 2007,
in force the next day, čl. 55), čl. 54 (title 'Prijelazni period za uspostavljanje stručnih standarda') st. 1:
'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu
spremu u oblasti predškolskog odgoja.' st. 2: 'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom
školskom spremom mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju.' st. 3: 'Prijelazni period za zaposlene s
neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne obrazovne vlasti.' čl. 3 binds the cantons'
education authorities and the registered institutions; čl. 51: cantonal laws to be aligned within six months.

Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 15/09, in force 30 December 2009, and 7/14, in force on the eighth day after its publication on 30 April
2014; applied by hand in MH-759), čl. 78 (the same title) st. 2: 'Stupanjem na snagu ovog Zakona odgajatelji-učitelji koji
rade sa djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu spremu u oblasti predškolskog odgoja i
obrazovanja.' st. 3 ('20 godina' until 7/14 čl. 6): 'Odgajatelji-učitelji koji imaju više od 15 godina staža sa višom ili
srednjom stručnom spremom stupanjem na snagu ovog Zakona mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju.'
st. 4: 'Zaposlenici sa neodgovarajućom stručnom spremom dužni su ispuniti uslove iz stava 2. ovog člana najkasnije do
31.08.2014. godine.' st. 5: who does not is moved to an assistant's post or loses the job.

Modelling choices.
* Situation: an educator in post in a preschool institution of the canton, on a given day: her education, her completed
  months of service on that day and on the days from which either act may count, whether a period to qualify still runs,
  whether she has reached retirement. Conduct: whether she stays in educational work with the children.
* **Does framework st. 3 cover the cantonal st. 3?** (`Transition`; the question MH-914 was to decide first.) Read as
  `.period`: st. 3 leaves to the cantons a *period* for unqualified staff, which ends; what comes after it is st. 1, and
  who may stay for good is fixed by st. 2. Reasons: 'prijelazni period' names a time with an end; st. 2 grants exactly the
  right in issue ('do odlaska u penziju') and sets its threshold, which would bind nothing if st. 3 let the cantons grant
  the same right to anyone; and the cantonal article keeps the two apart as well, st. 3 repeating st. 2 of the framework
  and st. 4 setting the period (to 31 August 2014). On the other reading (`.anyTransitionalRule`), for which the common
  title of the article speaks, whatever the cantonal law grants staff in post is the transition, and nothing collides
  (`no_collision_anyTransitionalRule`). The finding rests on the first reading.
* **The day the years are counted** is open in both acts: in the framework its entry into force or any day
  (`FrameworkCount`), in the canton the entry into force of the law of 2009 or of the amendment of 2014 (`CantonCount`).
  The witness has more than 15 and not more than 20 years on every one of them that matters, so the conflict holds on all
  four combinations (`conflict_anyCount`).
* **The collision today.** An educator who had 15 to 20 years by 2014 and has worked on has more than 20 now. If the
  framework counts the years on any day, she is covered by both acts since then (`no_collision_today_anyDay`), and the
  collision belongs to the years after August 2014; if it counts them on its entry into force, it lasts until she retires
  (`conflict_today`).
* 'sa višom i srednjom' (framework) and 'sa višom ili srednjom' (canton) are both read as either level.
* Binding force: framework čl. 3, čl. 51, čl. 1 st. 2. No provision in corpus ranks the framework law above cantonal law;
  whether the State could bind the cantons in preschool education is a constitutional question this module does not
  decide. No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1033

/-- The level of education. -/
inductive Level where
  | secondary
  /-- VI, 'viša'. -/
  | visa
  /-- VII, 'visoka stručna sprema'. -/
  | visoka
  | other
  deriving Repr, DecidableEq

/-- An educator in post in a preschool institution of the canton, on the day in question. -/
structure Educator where
  level : Level
  /-- Her education is in preschool education. -/
  preschoolBranch : Bool
  /-- Completed months of service when the framework law entered into force (21 November 2007). -/
  monthsAtFramework : Nat
  /-- Completed months of service when the cantonal law entered into force (30 December 2009). -/
  monthsAtCantonLaw : Nat
  /-- Completed months of service when the amendment 7/14 entered into force (May 2014). -/
  monthsAtAmendment : Nat
  /-- Completed months of service on the day in question. -/
  monthsNow : Nat
  /-- A period the cantonal law gives unqualified staff to qualify still runs (BPK čl. 78 st. 4: to 31 August 2014). -/
  periodRunning : Bool
  /-- She has gone into retirement. -/
  retired : Bool
  deriving Repr

/-- The day on which framework čl. 54 st. 2 counts the years of service. -/
inductive FrameworkCount where
  | entryIntoForce
  | anyDay
  deriving Repr, DecidableEq

/-- The day meant by 'stupanjem na snagu ovog Zakona' in BPK čl. 78 st. 3 as amended. -/
inductive CantonCount where
  | law2009
  | amendment2014
  deriving Repr, DecidableEq

/-- The two readings of framework čl. 54 st. 3. -/
inductive Transition where
  /-- A period with an end, in which unqualified staff may work and qualify. -/
  | period
  /-- Whatever a cantonal law grants unqualified staff in post, also a right to stay until retirement. -/
  | anyTransitionalRule
  deriving Repr, DecidableEq

def Educator.frameworkMonths (e : Educator) : FrameworkCount → Nat
  | .entryIntoForce => e.monthsAtFramework
  | .anyDay => e.monthsNow

def Educator.cantonMonths (e : Educator) : CantonCount → Nat
  | .law2009 => e.monthsAtCantonLaw
  | .amendment2014 => e.monthsAtAmendment

/-- 'sa višom ili srednjom stručnom spremom'. -/
def Educator.visaOrSecondary (e : Educator) : Prop := e.level = .visa ∨ e.level = .secondary

/-- The conditions of BPK čl. 78 st. 3: more than 15 years (180 months) of service, viša or secondary education, not yet
retired. -/
def Educator.meetsCanton (e : Educator) (k : CantonCount) : Prop :=
  15 * 12 < e.cantonMonths k ∧ e.visaOrSecondary ∧ e.retired = false

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14",
    article := article }

/-- Framework čl. 54 st. 2: 'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu
ostati u odgojno-obrazovnom procesu do odlaska u penziju.' -/
def longService (d : FrameworkCount) : Exception Educator :=
  { source := frameworkSource "čl. 54 st. 2"
    holds := fun e => 20 * 12 < e.frameworkMonths d ∧ e.visaOrSecondary }

/-- Framework čl. 54 st. 3: 'Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji
utvrde nadležne obrazovne vlasti.' -/
def transition (k : CantonCount) : Transition → Exception Educator
  | .period =>
    { source := frameworkSource "čl. 54 st. 3"
      holds := fun e => e.periodRunning = true }
  | .anyTransitionalRule =>
    { source := frameworkSource "čl. 54 st. 3"
      holds := fun e => e.periodRunning = true ∨ e.meetsCanton k }

/-- Framework čl. 54 st. 1: 'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom
procesu moraju imati visoku stručnu spremu u oblasti predškolskog odgoja.'

Conditions encoded: an educator in post. Compliant: she does not work with the children, or she has a higher (visoka)
education in preschool education. Exceptions: st. 2, st. 3 on the reading `t`. -/
def frameworkQualification (t : Transition) (d : FrameworkCount) (k : CantonCount) : Norm Educator Bool :=
  { source := frameworkSource "čl. 54 st. 1"
    scope := fun _ => True
    exceptions := [longService d, transition k t]
    deontic := .duty fun e stays => stays = true → e.level = .visoka ∧ e.preschoolBranch = true }

/-- BPK čl. 78 st. 3: 'Odgajatelji-učitelji koji imaju više od 15 godina staža sa višom ili srednjom stručnom spremom
stupanjem na snagu ovog Zakona mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju.'

Conditions encoded: `meetsCanton`. Allowed: staying in educational work. -/
def bpkStay (k : CantonCount) : Norm Educator Bool :=
  { source := bpkSource "čl. 78 st. 3"
    scope := fun e => e.meetsCanton k
    deontic := .permission fun _ stays => stays = true }

/-- Witness: an educator of the public kindergarten in Goražde with a two-year pedagogical academy (viša, preschool
education), in service without a break since 1 October 1994, on 15 September 2014: 13 years and 1 month of service on
21 November 2007, 15 years and 2 months on 30 December 2009, 19 years and 7 months in May 2014, 19 years and 11 months on
the day. The cantonal period to qualify ended on 31 August 2014. She goes on working with her group. -/
def witness : Educator :=
  { level := .visa, preschoolBranch := true, monthsAtFramework := 157, monthsAtCantonLaw := 182,
    monthsAtAmendment := 235, monthsNow := 239, periodRunning := false, retired := false }

theorem witness_meetsCanton (k : CantonCount) : witness.meetsCanton k :=
  ⟨by cases k <;> decide, Or.inl rfl, rfl⟩

theorem framework_applies (d : FrameworkCount) (k : CantonCount) :
    (frameworkQualification .period d k).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [frameworkQualification, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · cases d <;> simp [longService, witness, Educator.frameworkMonths]
  · simp [transition, witness]

/-- On whichever days the two acts count the years, both norms govern the witness: the cantonal law lets her stay until
retirement; the framework requires higher education, she has at most twenty years of service, and no period to qualify
runs any more. Different legal orders and no deferring clause: genuine. -/
theorem conflict_anyCount (d : FrameworkCount) (k : CantonCount) :
    GenuineConflict (frameworkQualification .period d k) (bpkStay k) :=
  ⟨witness, ⟨framework_applies d k, Norm.applies_of_no_exceptions rfl (witness_meetsCanton k),
      ⟨true, rfl, fun h => Level.noConfusion (h rfl).1⟩⟩,
    unsettled_of_order_ne (show Jurisdiction.state ≠ .canton "Bosansko-podrinjski" by decide) (fun h => h) (fun h => h)⟩

/-- The theorem the finding names: framework st. 3 as a period with an end, and on the counting days least favourable to
the conflict (the framework's twenty years reached on any day; the canton's fifteen already in 2009). -/
theorem conflict : GenuineConflict (frameworkQualification .period .anyDay .law2009) (bpkStay .law2009) :=
  conflict_anyCount .anyDay .law2009

/-- On the other reading of framework st. 3 nothing collides: whoever the cantonal law lets stay is in the transition the
framework leaves to it. -/
theorem no_collision_anyTransitionalRule (d : FrameworkCount) (k : CantonCount) (e : Educator) :
    ¬ Collide (frameworkQualification .anyTransitionalRule d k) (bpkStay k) e := by
  intro ⟨⟨_, hx⟩, ⟨hc, _⟩, _⟩
  exact hx (transition k .anyTransitionalRule) (by simp [frameworkQualification]) (Or.inr hc)

/-- The same educator on 15 September 2026, still in post: 31 years and 11 months of service. -/
def witnessToday : Educator := { witness with monthsNow := 383 }

/-- If the framework counts the years on its entry into force, the collision lasts today. -/
theorem conflict_today (k : CantonCount) :
    GenuineConflictAt (frameworkQualification .period .entryIntoForce k) (bpkStay k) witnessToday :=
  ⟨⟨⟨trivial, by
      intro e he
      simp only [frameworkQualification, List.mem_cons, List.mem_nil_iff, or_false] at he
      rcases he with rfl | rfl
      · simp [longService, witnessToday, witness, Educator.frameworkMonths]
      · simp [transition, witnessToday, witness]⟩,
    Norm.applies_of_no_exceptions rfl ⟨by cases k <;> decide, Or.inl rfl, rfl⟩,
    ⟨true, rfl, fun h => Level.noConfusion (h rfl).1⟩⟩,
    unsettled_of_order_ne (show Jurisdiction.state ≠ .canton "Bosansko-podrinjski" by decide) (fun h => h) (fun h => h)⟩

/-- If it counts them on any day, she has passed twenty years since and both acts let her stay. -/
theorem no_collision_today_anyDay (t : Transition) (k : CantonCount) :
    ¬ Collide (frameworkQualification t .anyDay k) (bpkStay k) witnessToday := by
  intro ⟨⟨_, hx⟩, _⟩
  exact hx (longService .anyDay) (by simp [frameworkQualification]) ⟨by decide, Or.inl rfl⟩

/-- Control: while the cantonal period to qualify ran (to 31 August 2014), nothing collided. -/
theorem no_collision_in_period (t : Transition) (d : FrameworkCount) (k : CantonCount) :
    ¬ Collide (frameworkQualification t d k) (bpkStay k) { witness with periodRunning := true } := by
  intro ⟨⟨_, hx⟩, _⟩
  exact hx (transition k t) (by simp [frameworkQualification]) (by cases t <;> simp [transition])

end BihLaw.Findings.Bih1033
