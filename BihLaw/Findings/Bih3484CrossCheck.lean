import BihLaw.Defeasible

/-!
# BIH-3484, blind cross-check (MH-2548)

Independent second formalization, from the claim and the corpus text only. The situations are the extortions of čl. 232 for which a
court sentences: both paragraphs compared presuppose that offence ('krivičnim djelom iznude', 'djela iz ovog člana'). St. 5 has no upper
limit, so čl. 46 st. 1 gives it: thirty years. Čl. 52 st. 1 binds the court to the range of the law.
-/

namespace BihLaw.Findings.Bih3484CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for the one offence. No prison: `months = 0`. -/
structure Sentence where
  months : Nat
  fine : Bool

/-- The offender's fault for the graver consequence (čl. 32, 33). -/
inductive Fault where
  | none
  | negligence
  | intent
  deriving DecidableEq

structure Situation where
  /-- 'prouzrokovana smrt nekog lica' by the extortion -/
  death : Bool
  /-- Fault for the death. -/
  fault : Fault
  /-- Whether an intended death is itself another offence (čl. 34); killing is (čl. 124 and following). -/
  otherOffence : Bool
  /-- 'se … bavi vršenjem djela' -/
  occupation : Bool
  /-- 'za nagradu' -/
  forReward : Bool
  /-- Several acts joined into one continuing offence (čl. 57 st. 1). -/
  joined : Bool

/-- Čl. 34: the graver penalty 'se može izreći ako je u odnosu na tu posljedicu učinilac postupao nehatno, a izuzetno i umišljajno
ako time nisu ostvarena obilježja nekog drugog krivičnog djela'. -/
def Answers (s : Situation) : Prop :=
  s.fault = .negligence ∨ (s.fault = .intent ∧ s.otherOffence = false)

/-- Čl. 57 st. 3: 'Ako produženo krivično djelo obuhvata različite oblike istog djela, produženo krivično djelo će se pravno
kvalifikovati kao najteže od tih krivičnih djela.' Acts joined into one continuing offence are judged by the graver form alone. -/
def continuing : Exception Situation where
  source := kz "čl. 57 st. 3"
  holds s := s.joined = true

/-- Čl. 232 st. 5: 'Ako je krivičnim djelom iznude prouzrokovana smrt nekog lica, učinilac će se kazniti kaznom zatvora najmanje osam
godina.' Čl. 46 st. 1: 'Kazna zatvora ne može biti kraća od tri mjeseca, ni duža od trideset godina.' -/
def fatal : Norm Situation Sentence where
  source := kz "čl. 232 st. 5, čl. 34, čl. 46 st. 1, čl. 52 st. 1"
  scope s := s.death = true ∧ Answers s
  deontic := .permission fun _ c => 96 ≤ c.months ∧ c.months ≤ 360

/-- Čl. 232 st. 6: 'Ko se za nagradu bavi vršenjem djela iz ovog člana, kazniće se kaznom zatvora od tri do dvadeset godina.'
One act is enough (čl. 123 st. 1 tač. 22). -/
def occupational : Norm Situation Sentence where
  source := kz "čl. 232 st. 6, čl. 52 st. 1"
  scope s := s.occupation = true ∧ s.forReward = true
  exceptions := [continuing]
  deontic := .duty fun _ c => 36 ≤ c.months ∧ c.months ≤ 240

/-- Someone who extorts for others, for reward and as an occupation, uses force in one extortion and by negligence causes a death. -/
def witness : Situation :=
  { death := true, fault := .negligence, otherOffence := false, occupation := true, forReward := true, joined := false }

/-- The conditions cross, both paragraphs stand in one act, and neither speaks of the other. -/
theorem unsettled : ¬ Settled fatal occupational ∧ ¬ Settled occupational fatal :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with occupation := false })
      (by simp [fatal, Answers, witness]) (by simp [occupational, Answers, witness]))
    (not_moreSpecific_of (t := { witness with death := false })
      (by simp [occupational, Answers, witness]) (by simp [fatal, Answers, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An extortioner by occupation, for reward, causes a death by negligence in one extortion: st. 5 applies by the death (čl. 34), st. 6
by the occupation for reward. Twenty-five years are within st. 5 and above the ceiling of st. 6. -/
theorem conflict : GenuineConflict fatal occupational := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨300, false⟩, ?_, ?_⟩, unsettled⟩
  · simp [fatal, Answers, witness]
  · simp [fatal]
  · simp [occupational, witness]
  · simp [occupational, continuing, witness]
  · simp
  · simp

/-- Control: a death the offender wanted, being a killing, is not under st. 5 (čl. 34): it is another offence with its own sentence. -/
theorem no_conflict_if_intended_killing (s : Situation) (h : s.fault = .intent) (h' : s.otherOffence = true) :
    ¬ GenuineConflictAt fatal occupational s := by
  intro hg
  have := hg.1.1.1.2
  simp [Answers, h, h'] at this

/-- Control: if the graver paragraph took its cases from the other, nothing would collide. The text has no such clause; the reference
to the acts of the article points the other way. -/
theorem no_conflict_if_graver_first (s : Situation) :
    ¬ GenuineConflictAt fatal
      { occupational with exceptions := [{ source := kz "čl. 232 st. 5", holds := fatal.scope }] } s :=
  fun h => h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- Control: nor if the paragraph on the occupation displaced the graver one. The text does not say so either. -/
theorem no_conflict_if_occupation_first (s : Situation) :
    ¬ GenuineConflictAt
      { fatal with exceptions := [{ source := kz "čl. 232 st. 6", holds := occupational.scope }] } occupational s :=
  fun h => h.1.1.2 _ (List.mem_singleton.2 rfl) h.1.2.1.1

end BihLaw.Findings.Bih3484CrossCheck
