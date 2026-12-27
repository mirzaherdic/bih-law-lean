import BihLaw.Defeasible

/-!
# BIH-3910, blind cross-check (MH-2607)

Independent second formalization, from the claim and the corpus text only. A company in Republika Srpska wants a business name in a foreign
language that is the registered mark of one of its members. The company law of 2008 lists a member's mark among the grounds for foreign words;
the list the registration law got in 2026 (1/26 čl. 4) leaves it out.

Both rules are compared whole: 'a business name may be in a foreign language if one of these grounds is met'. The grounds stand in the
conduct each rule allows, not in its scope. With the ground in the scope the older permission would be 'special' only because it is a permission.
-/

namespace BihLaw.Findings.Bih3910CrossCheck

/-- The RS company law, at the article given. -/
def companyLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Закон о привредним друштвима"
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25"
    article }

/-- The RS registration law, at the article given. -/
def registrationLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj"
    gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26"
    article }

/-- One business name put forward for registration. -/
structure Situation where
  /-- the subject is a company (company law čl. 2); otherwise a cooperative, a public institution or another subject of registration law
  čl. 2 tač. b -/
  company : Bool
  /-- the name is in a foreign language or has foreign words -/
  foreign : Bool
  /-- the foreign words are the name or business name of a partner, member or shareholder -/
  memberName : Bool
  /-- they are such a person's trade or service mark ('њихов робни или услужни жиг') -/
  memberMark : Bool
  /-- they are usual in the language in official use -/
  usual : Bool
  /-- they are of a so-called dead language -/
  deadLanguage : Bool

/-- What is done with the name. -/
inductive Conduct where
  | useName | chooseOther
  deriving DecidableEq

/-- The grounds both laws have. -/
def SharedGround (s : Situation) : Prop :=
  s.memberName = true ∨ s.usual = true ∨ s.deadLanguage = true

/-- Company law čl. 23 st. 2: 'Пословно име привредног друштва може бити и на страном језику, односно може да садржи и поједине стране ријечи, ако оне чине име,
односно пословно име ортака, члана или акционара или њихов робни или услужни жиг, односно ако су уобичајене …, односно ако су у питању ријечи на
такозваном мртвом језику.' In force on the eighth day after 31 December 2008 (čl. 446); no amendment touched čl. 23. -/
def withMark : Norm Situation Conduct where
  source := companyLaw "čl. 23 st. 2"
  enacted := 20090108
  scope s := s.company = true ∧ s.foreign = true
  deontic := .permission fun s c => c = .useName ∧ (SharedGround s ∨ s.memberMark = true)

/-- Registration law čl. 12 st. 2: 'Poslovno ime može biti i na stranom jeziku, odnosno može sadržati strane riječi ako su ispunjeni jedan ili više sljedećih uslova:
a) ako strane riječi čine ime ili poslovno ime ortaka, člana ili akcionara; b) ako su uobičajene …; v) ako su riječi sa takozvanog mrtvog jezika.'
Without one of them the name may not be foreign (st. 1). Read for every subject of the register: st. 2 says 'Poslovno ime' without 'privrednog
društva', and st. 3 speaks of 'poslovnih subjekata'. Written by 1/26 čl. 4, adopted on 24 December 2025: the day given is the earliest
possible one, the gazette's day is not in the corpus; only the order of the two dates matters. -/
def withoutMark : Norm Situation Conduct where
  source := registrationLaw "čl. 12 st. 2"
  enacted := 20260101
  scope s := s.foreign = true
  deontic := .duty fun s c => c = .useName → SharedGround s

/-- A company named after the foreign word mark of its member; the word is not the member's name, not usual and not of a dead language. -/
def witness : Situation :=
  { company := true, foreign := true, memberName := false, memberMark := true, usual := false, deadLanguage := false }

/-- **The conflict**, if čl. 12 st. 2 speaks of every subject. The company law allows the name, the registration law does not. The company law is the
special one (companies only), the registration law the later one: the two rules point in opposite directions. -/
theorem conflict : GenuineConflict withMark withoutMark := by
  refine ⟨witness, ⟨⟨by simp [withMark, witness], by simp [withMark]⟩,
    ⟨by simp [withoutMark, witness], by simp [withoutMark]⟩, .useName, ⟨rfl, Or.inr rfl⟩, ?_⟩, ?_⟩
  · intro h
    exact absurd (h rfl) (by simp [SharedGround, witness])
  · refine unsettled_specialis_posterior ⟨rfl, rfl, fun t h => h.2, { witness with company := false }, rfl, ?_⟩
      ⟨rfl, rfl, ?_, ?_, ?_⟩
    · simp [withMark]
    · simp [withMark, withoutMark, companyLaw, registrationLaw]
    · simp [withMark]
    · simp [withMark, withoutMark]

/-! ## Controls: the readings the result turns on -/

/-- Čl. 12 st. 2 read with st. 1 ('poslovnog imena privrednog društva') and its own list ('ortaka, člana ili akcionara'): companies only. -/
def withoutMarkCompanies : Norm Situation Conduct :=
  { withoutMark with scope := fun s => s.company = true ∧ s.foreign = true }

/-- **On that reading the later law prevails**: both rules have the same subject, and the registration law of 2026 has replaced the list of 2008. The
collision would then be no defect. -/
theorem settled_if_companies_only : Settled withoutMarkCompanies withMark := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, ?_, ?_, ?_⟩, ?_⟩
  · simp [withoutMarkCompanies, withoutMark, withMark, companyLaw, registrationLaw]
  · simp [withMark]
  · simp [withMark, withoutMarkCompanies, withoutMark]
  · intro β h
    cases β with
    | specialis => exact h.2.2.2.elim fun t ⟨h1, h2⟩ => h2 h1
    | posterior => exact absurd h.2.2.2.2 (by simp [withMark, withoutMarkCompanies, withoutMark])
    | superior =>
      rcases h.1 with h | h | h
      · exact absurd h.2 (by simp [withMark, withoutMarkCompanies, withoutMark, companyLaw, registrationLaw, Rank.Above])
      · exact absurd h.1 (by simp [withMark, companyLaw])
      · exact h
    | express =>
      rcases h with h | h
      · exact h
      · exact h.1

/-- The company law's permission taken alone: a member's mark as the condition. -/
def markOnly : Norm Situation Conduct :=
  { withMark with
    scope := fun s => s.company = true ∧ s.foreign = true ∧ s.memberMark = true
    deontic := .permission fun _ c => c = .useName }

/-- With the mark in the scope the older permission is narrower even if čl. 12 st. 2 speaks of companies only, and the conflict is genuine. -/
theorem conflict_if_mark_is_condition : GenuineConflict markOnly withoutMarkCompanies := by
  refine ⟨witness, ⟨⟨by simp [markOnly, witness], by simp [markOnly, withMark]⟩,
    ⟨by simp [withoutMarkCompanies, witness], by simp [withoutMarkCompanies, withoutMark]⟩, .useName, rfl, ?_⟩, ?_⟩
  · intro h
    exact absurd (h rfl) (by simp [SharedGround, witness])
  · refine unsettled_specialis_posterior ⟨rfl, rfl, fun t h => ⟨h.1, h.2.1⟩, { witness with memberMark := false }, ⟨rfl, rfl⟩, ?_⟩
      ⟨rfl, rfl, ?_, ?_, ?_⟩
    · simp [markOnly]
    · simp [markOnly, withMark, withoutMarkCompanies, withoutMark, companyLaw, registrationLaw]
    · simp [markOnly, withMark]
    · simp [markOnly, withMark, withoutMarkCompanies, withoutMark]

/-- The registration law with čl. 12b st. 1 (the court tests a reserved name against 'propisima kojima se reguliše poslovno ime') read as leaving the
grounds to the company law. -/
def withReference : Norm Situation Conduct :=
  { withoutMark with
    exceptions := [{ source := registrationLaw "čl. 12b st. 1", holds := fun s => s.company = true ∧ s.memberMark = true }] }

/-- Then nothing would collide. Not the reading taken: čl. 12b is older than the list (84/19), names no act, and the rules on business names include
čl. 12 itself. -/
theorem no_collision_if_referred (s : Situation) : ¬ Collide withMark withReference s := by
  intro ⟨h1, h2, c, ⟨hc, hg⟩, hn⟩
  apply hn
  intro _
  rcases hg with hg | hg
  · exact hg
  · exact absurd ⟨h1.1.1, hg⟩ (h2.2 _ (List.mem_singleton.mpr rfl))

end BihLaw.Findings.Bih3910CrossCheck
