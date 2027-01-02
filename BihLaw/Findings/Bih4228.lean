import BihLaw.Patterns.HouseRules

/-!
# BIH-4228: a prisoner sentenced to up to one year who has worked six months: no annual rest (house rules of the prison in Sarajevo čl. 61 st. 12) vs at least 18 working days (FBiH law on the execution of sanctions čl. 79 st. 1)

Formalized in MH-3682.

**The law**, čl. 79 st. 1: 'Osuđeni koji su proveli na redovnom radu ukupno šest mjeseci, uključujući i vrijeme provedeno na liječenju, osim u
slučaju namjernog samopovređivanja, imaju pravo na neprekidni odmor najmanje 18, a najviše do 30 radnih dana tokom jedne godine.' St. 3:
'Visina i način korištenja godišnjeg odmora propisuje se pravilnikom o kućnom redu ustanove.'

**The house rules**, čl. 61 st. 12: 'Osobe osuđene na kaznu zatvora do jedne godine nemaju pravo na godišnji odmor.'

**The doubts.**
* *Is it left to the house rules?* St. 3 leaves them the length and the way of using the rest. The length has a floor in st. 1, so it cannot be
  nothing. `conflict_whatever_length`: the conflict stays for every length the house rules may set. `no_collision_if_length_may_be_zero` and
  `no_conflict_if_left` are the other readings.
* *One rest or two?* 'Neprekidni odmor' (st. 1) is the 'godišnji odmor' of st. 3, which speaks of the same rest; čl. 61 st. 2 of the house rules
  repeats st. 1 in an article that calls it 'godišnji odmor' (an inference). `no_collision_if_two_rests` is the other reading.

**Priority.** A bylaw against its law: *specialis* and *posterior* do not reach across ranks, so dates are not given.
-/

namespace BihLaw.Findings.Bih4228

open BihLaw BihLaw.Patterns.HouseRules

/-- A prisoner who asks for the rest. Work is regular work ('redovni rad'), in months; work in another prison counts too (house rules čl. 61 st. 13). -/
structure Prisoner where
  /-- the prison sentence, in months -/
  sentence : Nat
  /-- months worked before the last interruption without a good reason (0 when there was none) -/
  workedBefore : Nat
  /-- days of interruption without a good reason, added up -/
  interruption : Nat
  /-- months worked since work was last resumed, or in all when there was no interruption -/
  workedSince : Nat
  /-- months of treatment since then, other than for self-injury -/
  treatment : Nat
  /-- the rest of this year has been used already -/
  restUsed : Bool
  deriving Repr

/-- Regular work in all ('ukupno'), with the time of treatment the law counts. -/
def Prisoner.total (s : Prisoner) : Nat := s.workedBefore + s.workedSince + s.treatment

/-- Čl. 79 st. 1 (quoted above), for a rest of `days` working days. Conditions: six months of regular work in all, treatment included except for
self-injury; once in a year. It names no length of the sentence. Allowed: taking the rest, in working days. -/
def restOf (days : Nat) : Norm Prisoner Nat :=
  { source := executionLaw "čl. 79 st. 1"
    scope := fun s => 6 ≤ s.total ∧ s.restUsed = false
    deontic := .permission fun _ taken => taken = days }

/-- The rest no length set by the house rules can go below: 'najmanje 18'. -/
def lawRest : Norm Prisoner Nat := restOf 18

/-- A rule of the house rules under which a prisoner in `cond` has no right to the rest: the days taken are none. -/
def noRest (article : String) (cond : Prisoner → Prop) : Norm Prisoner Nat :=
  { source := sarajevo article
    scope := cond
    deontic := .duty fun _ taken => taken = 0 }

/-- Čl. 61 st. 12 (quoted above). Condition: a sentence of up to one year. -/
def shortSentence : Norm Prisoner Nat := noRest "čl. 61 st. 12" fun s => s.sentence ≤ 12

/-- Whoever has the law's right and falls under a rule that takes the rest away is in a collision. Used by BIH-4229 too. -/
theorem collide_noRest {days : Nat} {article : String} {cond : Prisoner → Prop} {s : Prisoner} (hd : 0 < days)
    (hl : 6 ≤ s.total ∧ s.restUsed = false) (hc : cond s) : Collide (restOf days) (noRest article cond) s :=
  ⟨Norm.applies_of_no_exceptions rfl hl, Norm.applies_of_no_exceptions rfl hc, days, rfl,
    fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_eq hd h)⟩

/-- Witness: a prisoner sentenced to ten months who has worked for six without a break. -/
def witness : Prisoner :=
  { sentence := 10, workedBefore := 0, interruption := 0, workedSince := 6, treatment := 0, restUsed := false }

theorem collide : Collide lawRest shortSentence witness :=
  collide_noRest (by decide) (by decide) (show 10 ≤ 12 by decide)

/-- A prisoner sentenced to ten months has worked regularly for six. The law gives everyone with six months of work a rest of at least 18 working
days; the house rules give no rest to anyone sentenced to up to one year. -/
theorem conflict : GenuineConflict lawRest shortSentence :=
  genuine collide rfl rfl (fun h => h) (fun h => h)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails lawRest shortSentence witness :=
  Patterns.HouseRules.law_prevails collide rfl rfl rfl (fun h => h) (fun h => h)

/-- Whatever length the house rules set within the law's limits (čl. 79 st. 3), the conflict stays. -/
theorem conflict_whatever_length (days : Nat) (h : 18 ≤ days ∧ days ≤ 30) : GenuineConflict (restOf days) shortSentence :=
  genuine (collide_noRest (s := witness) (by omega) (by decide) (show 10 ≤ 12 by decide)) rfl rfl (fun h => h) (fun h => h)

/-- Control, the reading not taken: 'visina' lets the house rules set a length of nothing. -/
theorem no_collision_if_length_may_be_zero : ¬ GenuineConflict (restOf 0) shortSentence :=
  fun ⟨_, h⟩ => let ⟨_, hp, hn⟩ := h.1.2.2; hn hp

/-- Control, the reading not taken: the law leaves to the house rules also whether there is a rest. -/
theorem no_conflict_if_left : ¬ GenuineConflict (leftToHouseRules lawRest) shortSentence :=
  not_genuine_if_left rfl rfl rfl (fun h => h)

/-- The law's rest and the house rules' rest as two things: days of the one and of the other. -/
def lawRestApart : Norm Prisoner (Nat × Nat) :=
  { source := lawRest.source, scope := lawRest.scope, deontic := .permission fun _ c => c = (18, 0) }

def shortSentenceApart : Norm Prisoner (Nat × Nat) :=
  { source := shortSentence.source, scope := shortSentence.scope, deontic := .duty fun _ c => c.2 = 0 }

/-- Control, the reading not taken: the 'godišnji odmor' of st. 12 is not the 'neprekidni odmor' of the law. -/
theorem no_collision_if_two_rests : ¬ GenuineConflict lawRestApart shortSentenceApart := by
  intro ⟨_, h⟩
  obtain ⟨c, hp, hn⟩ := h.1.2.2
  have hc : c = (18, 0) := hp
  exact hn (show c.2 = 0 by rw [hc])

/-- Control: a sentence of more than one year does not fall under st. 12. -/
theorem no_collision_over_one_year (s : Prisoner) (h : 12 < s.sentence) : ¬ Collide lawRest shortSentence s :=
  fun hc => Nat.not_le.2 h hc.2.1.1

/-- Control: below six months of work the law gives no right either. -/
theorem no_collision_below_six_months (s : Prisoner) (h : s.total < 6) : ¬ Collide lawRest shortSentence s :=
  fun hc => Nat.not_le.2 h hc.1.1.1

end BihLaw.Findings.Bih4228
