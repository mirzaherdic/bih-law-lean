import BihLaw.Defeasible

/-!
# BIH-3933, cross-check (MH-2639)

Second formalization, written from the claim and the articles in `corpus/` only.

The Court of BiH sentences someone to prison and orders compulsory psychiatric treatment or treatment of an addiction. Čl. 232 st. 1 and
233 st. 1 have the measure carried out in the prison ('u zavodu'); čl. 234 st. 1 and 2 have it carried out before the sentence, in the
Institute for Forensic Psychiatry.

* `conflict`: the two places exclude each other where the person can be sent to the Institute.
* `fallback_meets_both`: where that is impossible, the forensic department of the prison meets both.
* `rule_of_234_covers_no_more`: every case of čl. 234 is a case of čl. 232 st. 1 or 233 st. 1, so neither side is the special rule.
* `settled_if_one_measure_compared`: čl. 232 st. 1 compared alone would be the narrower rule; not the reading taken.
* `no_collision_if_zavod_is_any_establishment`: control for the word 'zavod'.
-/

namespace BihLaw.Findings.Bih3933CrossCheck

def stateLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera"
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)"
    article := article }

inductive Measure where
  /-- 'obavezno psihijatrijsko liječenje' -/
  | psychiatric
  /-- 'obavezno liječenje od ovisnosti' -/
  | addiction
  /-- Any other security measure (a ban on an occupation, forfeiture of objects). -/
  | other
  deriving DecidableEq

inductive Sentence where
  /-- Prison to be served. A suspended sentence that was revoked counts here too (čl. 233 st. 3). -/
  | prison
  | suspended
  /-- 'rad za opće dobro na slobodi' -/
  | communityWork
  deriving DecidableEq

structure Situation where
  /-- Imposed by the Court of BiH (čl. 1 st. 1; st. 6: also when served in an entity's prison). -/
  byCourtOfBiH : Bool
  /-- The decision is final (čl. 4 st. 1). -/
  final : Bool
  measure : Measure
  sentence : Sentence
  /-- The person can be sent to the Institute or to another health institution (čl. 234 st. 2). -/
  referralPossible : Bool

inductive Place where
  /-- An ordinary part of the prison. -/
  | prison
  /-- 'posebni forenzički odjel zavoda u kojem se izdržava kazna zatvora' -/
  | prisonForensicDepartment
  /-- 'Zavod za forenzičku psihijatriju' -/
  | forensicInstitute
  /-- 'druga zdravstvena ustanova' -/
  | otherHealthInstitution
  deriving DecidableEq

structure Conduct where
  place : Place
  /-- The measure is carried out before the prison sentence. -/
  beforeSentence : Bool

/-- What čl. 232 to 234 share: a final decision of the Court (čl. 1 st. 1, čl. 4 st. 1) with prison to be served. -/
def common (s : Situation) : Prop :=
  s.byCourtOfBiH = true ∧ s.final = true ∧ s.sentence = .prison

/-- The place is in a prison. 'Zavod' is the place where detainees are held and prisoners serve their sentence (čl. 2 a and c, 'u zavodu služi
zatvorsku kaznu'; čl. 234 st. 2, 'zavoda u kojem se izdržava kazna zatvora'); the Institute is named in full. -/
def inPrison (p : Place) : Prop := p = .prison ∨ p = .prisonForensicDepartment

/-- Čl. 232 st. 1: 'Mjera sigurnosti obaveznog psihijatrijskog liječenja koja se izriče uz kaznu zatvora izvršava se u zavodu u skladu s
Pravilnikom koji donosi Ministarstvo pravde.' Čl. 233 st. 1: 'Mjera sigurnosti obaveznog liječenja od ovisnosti, izrečena uz bezuslovnu kaznu
zatvora, izvršava se u zavodu u skladu s Pravilnikom koji donosi ministar pravde.' They say nothing on the order. -/
def carriedOutInPrison : Norm Situation Conduct :=
  { source := stateLaw "čl. 232 st. 1; čl. 233 st. 1"
    scope := fun s => common s ∧ (s.measure = .psychiatric ∨ s.measure = .addiction)
    deontic := .duty fun _ c => inPrison c.place }

/-- Čl. 234 st. 1: 'Izvršenje mjera sigurnosti iz čl. 232. i 233. ovog zakona prethodi izdržavanju kazne zatvora, odnosno prvo se izvršava mjera
sigurnosti.' St. 2: 'Mjera iz stava (1) ovog člana izvršava se u Zavodu za forenzičku psihijatriju, a izuzetno u drugoj zdravstvenoj ustanovi i
samo u slučaju nemogućnosti takvog upućivanja, lice se može privremeno uputiti u posebni forenzički odjel zavoda u kojem se izdržava kazna
zatvora.' The text does not say when the exception for another health institution holds; it is allowed here always, which favours
compatibility. -/
def carriedOutBeforeInInstitute : Norm Situation Conduct :=
  { source := stateLaw "čl. 234 st. 1; čl. 234 st. 2"
    scope := fun s => common s ∧ (s.measure = .psychiatric ∨ s.measure = .addiction)
    deontic := .duty fun s c => c.beforeSentence = true ∧
      (c.place = .forensicInstitute ∨ c.place = .otherHealthInstitution ∨
        (s.referralPossible = false ∧ c.place = .prisonForensicDepartment)) }

/-- Two years of prison with compulsory psychiatric treatment; the Institute can take the person. -/
def witness : Situation :=
  { byCourtOfBiH := true, final := true, measure := .psychiatric, sentence := .prison, referralPossible := true }

/-- The measure was imposed with a prison sentence (čl. 232 st. 1) and is one of the measures čl. 234 names. Čl. 232 puts it in the prison,
čl. 234 in the Institute. One act, the same conditions, no clause on priority. -/
theorem conflict : GenuineConflict carriedOutInPrison carriedOutBeforeInInstitute := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, Or.inl rfl⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  rintro ⟨p, b⟩ ⟨h, _, h'⟩
  cases p <;> simp [inPrison, witness] at h h'

/-- Prison with treatment of an addiction collides in the same way (čl. 233 st. 1). -/
theorem conflict_addiction :
    GenuineConflictAt carriedOutInPrison carriedOutBeforeInInstitute { witness with measure := .addiction } := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, Or.inr rfl⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  rintro ⟨p, b⟩ ⟨h, _, h'⟩
  cases p <;> simp [inPrison, witness] at h h'

/-- Where nobody can take the person, the last case of čl. 234 st. 2 is in the prison and meets both. -/
theorem fallback_meets_both (s : Situation) (h : s.referralPossible = false) :
    ¬ Collide carriedOutInPrison carriedOutBeforeInInstitute s :=
  fun hc => hc.2.2 ⟨.prisonForensicDepartment, true⟩ ⟨Or.inr rfl, rfl, Or.inr (Or.inr ⟨h, rfl⟩)⟩

/-- Čl. 232 st. 1 without its counterpart for addictions. -/
def psychiatricInPrison : Norm Situation Conduct :=
  { carriedOutInPrison with source := stateLaw "čl. 232 st. 1", scope := fun s => common s ∧ s.measure = .psychiatric }

/-- Čl. 233 st. 1 without its counterpart for psychiatric treatment. -/
def addictionInPrison : Norm Situation Conduct :=
  { carriedOutInPrison with source := stateLaw "čl. 233 st. 1", scope := fun s => common s ∧ s.measure = .addiction }

/-- Čl. 234 has no case of its own beside čl. 232 st. 1 and 233 st. 1: if each displaced it, nothing of its rule on the place would be left. -/
theorem rule_of_234_covers_no_more (s : Situation) (h : carriedOutBeforeInInstitute.scope s) :
    psychiatricInPrison.scope s ∨ addictionInPrison.scope s := by
  rcases h with ⟨hc, h | h⟩
  · exact Or.inl ⟨hc, h⟩
  · exact Or.inr ⟨hc, h⟩

/-- Control: compared alone, čl. 232 st. 1 is narrower than čl. 234 and would prevail. The reading is not taken: čl. 234 names the measures of both
articles, and by `rule_of_234_covers_no_more` it would then never apply. -/
theorem settled_if_one_measure_compared : Settled psychiatricInPrison carriedOutBeforeInInstitute := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun t h => ⟨h.1, Or.inl h.2⟩, { witness with measure := .addiction }, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact ⟨⟨rfl, rfl, rfl⟩, Or.inr rfl⟩
  · intro h; cases h.2

/-- 'Zavod' read as any establishment, the Institute ('Zavod za forenzičku psihijatriju') among them. -/
def carriedOutInAnyZavod : Norm Situation Conduct :=
  { carriedOutInPrison with deontic := .duty fun _ c => inPrison c.place ∨ c.place = .forensicInstitute }

/-- Control: on that reading čl. 234 only says which establishment, and nothing collides. Čl. 2 and 234 st. 2 use the word for the prison. -/
theorem no_collision_if_zavod_is_any_establishment (s : Situation) :
    ¬ Collide carriedOutInAnyZavod carriedOutBeforeInInstitute s :=
  fun hc => hc.2.2 ⟨.forensicInstitute, true⟩ ⟨Or.inr rfl, rfl, Or.inl rfl⟩

end BihLaw.Findings.Bih3933CrossCheck
