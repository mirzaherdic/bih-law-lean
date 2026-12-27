import BihLaw.Defeasible

/-!
# BIH-3935 (rejected): a juvenile sentenced to one year: release after two thirds (state law on the execution of sanctions čl. 201 st. 1 with 212) vs not before a year in the institution (Krivični zakon BiH čl. 109 st. 5)

Formalized in MH-2636. The execution law's rule is the later one and the code's is not the narrower one, so it prevails.

**The execution law** (Službeni glasnik BiH 22/16, official consolidated text).
* Čl. 201 st. 1: 'U pogledu izrečenih kazni zatvora do dvije godine, zatvorenik će nakon izdržane dvije trećine kazne dobiti obavezni uslovni otpust koji podrazumijeva ispunjenje zakonskih uslova iz člana 44. Krivičnog zakona, odnosno kriterija iz člana 194. ovog zakona.'
* St. 3: prisoners who did not use benefits outside the prison, were disciplined, broke the house rules, did not follow the treatment or acted against orders 'automatski ne dobivaju obavezni uslovni otpust'.
* Čl. 212: 'Odredbe ovog zakona primjenjuju se i na izvršenje kazne maloljetničkog zatvora, osim ako odredbama čl. 213. do 219. ovog zakona nije drugačije propisano.' Čl. 213 to 219 say nothing on conditional release.
* Čl. 201 was added by 100/13 čl. 22 (there čl. 178a), in force 31. 12. 2013.

**The code** (3/03, in force 1. 3. 2003). Čl. 109 st. 5: 'Osuđeni maloljetnik može biti uvjetno otpušten s izdržavanja kazne ako je izdržao trećinu kazne, ali ne prije nego što je proveo jednu godinu u kazneno-popravnoj ustanovi.' No amendment changed it. Čl. 96 st. 1: juvenile prison lasts at least one year.

**Priority.** The code's rule is for juveniles with a sentence of any length up to ten years; the release is for sentences of up to two years, of adults and juveniles. The conditions cross, so *lex specialis* does not order them, and the later law prevails: `settled`.
Its čl. 212 also says which rules of its own displace the general ones for juveniles, and conditional release is not among them.

**The other readings.**
1. *'Zakonskih uslova iz člana 44.'* If these words, applied to a juvenile through čl. 212, take over the code's rule for juveniles, the release waits for the year and nothing collides: `no_collision_if_conditions_taken_over`. So this reading gives no finding either.
2. Only if the code's ban were cut down to the very cases in which it meets čl. 201 would it be the narrower and earlier rule, and the conflict genuine: `conflict_if_ban_cut_to_short_sentences`. Nothing in čl. 109 is so limited.
-/

namespace BihLaw.Findings.Bih3935

open BihLaw

/-- A person serving a sentence of the Court of BiH. Time in months. -/
structure Prisoner where
  /-- sentenced to juvenile prison -/
  juvenile : Bool
  sentence : Nat
  served : Nat
  /-- none of the obstacles of čl. 201 st. 3 -/
  cleanRecord : Bool
  deriving Repr

/-- Whether the person is conditionally released now. -/
abbrev Released := Bool

def executionLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)", article }

def code (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- `Holds`: the conditions of čl. 44 of the code on the person's conduct, or the criteria of čl. 194, are met. -/
def conductConditions : OpenTerm Prisoner :=
  { term := "ispunjenje zakonskih uslova iz člana 44. Krivičnog zakona, odnosno kriterija iz člana 194. ovog zakona", source := executionLaw "čl. 201 st. 1"
    decidedBy := "the prison director (čl. 201 st. 2)"
    why := "whether the person can be expected to behave well is an assessment" }

/-- Čl. 201 st. 1 and 3 with čl. 212 (quoted above): prison or juvenile prison of up to two years, two thirds served, no obstacle of st. 3, the conditions on conduct met. Compliant: released. -/
def mandatoryRelease : Norm Prisoner Released :=
  { source := executionLaw "čl. 201 st. 1, čl. 212"
    enacted := 20131231
    scope := fun s => s.sentence ≤ 24 ∧ 2 * s.sentence ≤ 3 * s.served ∧ s.cleanRecord = true ∧ conductConditions.Holds s
    deontic := .duty fun _ c => c = true }

/-- Code čl. 109 st. 5 (quoted above): a convicted juvenile. Compliant: not released before a third of the sentence and a year. -/
def notBeforeAYear : Norm Prisoner Released :=
  { source := code "čl. 109 st. 5"
    enacted := 20030301
    scope := fun s => s.juvenile = true
    deontic := .duty fun s c => c = true → s.sentence ≤ 3 * s.served ∧ 12 ≤ s.served }

/-- The later execution law prevails; the code's rule, which also covers long sentences, is not the narrower one. -/
theorem settled : Settled mandatoryRelease notBeforeAYear := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β hp => ?_⟩
  cases β with
  | specialis =>
    have h := hp.2.2.1 { juvenile := true, sentence := 60, served := 1, cleanRecord := true } rfl
    exact absurd h.1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Rank.noConfusion h
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

theorem not_genuine : ¬ GenuineConflict mandatoryRelease notBeforeAYear :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- One year of juvenile prison, eight months served. -/
def witness : Prisoner := { juvenile := true, sentence := 12, served := 8, cleanRecord := true }

/-- The two rules do collide there: it is the priority that decides. -/
theorem collision (h : Determined [conductConditions] witness) : Collide mandatoryRelease notBeforeAYear witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, h _ (by simp)⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => absurd (h2 h1).2 (by decide)⟩

/-- From a sentence of a year and a half on, two thirds are a year and nothing collides. -/
theorem no_collision_from_eighteen_months (s : Prisoner) (h : 18 ≤ s.sentence) : ¬ Collide mandatoryRelease notBeforeAYear s := by
  intro ⟨ha, _, hc⟩
  have h2 := ha.1.2.1
  exact hc true ⟨rfl, fun _ => ⟨by omega, by omega⟩⟩

/-- Reading 1: for a juvenile the statutory conditions are those of the code's čl. 109 st. 5. -/
def releaseUnderCode : Norm Prisoner Released :=
  { mandatoryRelease with scope := fun s => mandatoryRelease.scope s ∧ (s.juvenile = true → s.sentence ≤ 3 * s.served ∧ 12 ≤ s.served) }

theorem no_collision_if_conditions_taken_over (s : Prisoner) : ¬ Collide releaseUnderCode notBeforeAYear s := by
  intro ⟨ha, hb, hc⟩
  exact hc true ⟨rfl, fun _ => ha.1.2 hb.1⟩

/-- Reading 2: the ban cut down to the cases in which it meets čl. 201. -/
def banOnShortSentences : Norm Prisoner Released :=
  { notBeforeAYear with scope := fun s => s.juvenile = true ∧ mandatoryRelease.scope s }

theorem conflict_if_ban_cut_to_short_sentences (h : Determined [conductConditions] witness)
    (hAdult : ∃ s, mandatoryRelease.scope s ∧ s.juvenile = false) : GenuineConflict banOnShortSentences mandatoryRelease := by
  have hs : mandatoryRelease.scope witness := ⟨by decide, by decide, rfl, h _ (by simp)⟩
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, hs⟩, Norm.applies_of_no_exceptions rfl hs,
    fun _ ⟨h1, h2⟩ => absurd (h1 h2).2 (by decide)⟩, unsettled_specialis_posterior ?_ ?_⟩
  · obtain ⟨t, ht, hj⟩ := hAdult
    exact ⟨rfl, rfl, fun _ hx => hx.2, t, ht, fun hx => Bool.noConfusion (hj.symm.trans hx.1)⟩
  · exact ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih3935
