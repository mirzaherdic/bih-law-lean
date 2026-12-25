import BihLaw.Defeasible

/-!
# BIH-1863, cross-check (MH-1705)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

In Hercegovačko-neretvanski kanton the law of 2000 has preschool education carried out in Croatian or Bosnian and in the
Latin script. The canton's Constitution, as amended in 2021, makes Serbian an official language and Cyrillic an
official script too.
-/

namespace BihLaw.Findings.Bih1863CrossCheck

inductive Language where
  | bosnian
  | croatian
  | serbian
  /-- any other language ('ostali jezici', Ustav čl. 8 st. 3) -/
  | other
  deriving DecidableEq

/-- Both are official (Ustav čl. 8 st. 2). -/
inductive Script where
  | latin
  | cyrillic
  deriving DecidableEq

/-- A group of children in a kindergarten in the canton ('dječji vrtić', čl. 1 st. 3). -/
structure Group where
  /-- the kindergarten is a public institution doing a public service (čl. 2 st. 1), not one in private ownership
  (čl. 7 st. 4) -/
  isPublic : Bool
  /-- the education is that of 'djece pripadnika etničkih i nacionalnih zajednica ili manjina' (čl. 5 st. 2; čl. 17
  st. 1 t. 2 d) -/
  minorityOrCommunity : Bool
  /-- the programme is one 'ranog učenja stranih jezika' (čl. 17 st. 1 t. 2 c) -/
  foreignLanguageProgramme : Bool

/-- The language and script in which the education is carried out. -/
structure Conduct where
  language : Language
  script : Script

def preschoolLaw (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o predškolskom odgoju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00", article }

def constitution (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04", article }

/-- čl. 5 st. 2: 'Predškolski odgoj djece pripadnika etničkih i nacionalnih zajednica ili manjina ostvarivat će se
sukladno ovom Zakonu i drugom propisu.' Taken here as leaving the language of these children to the other
regulation, the reading that favours the law. -/
def communities : Exception Group :=
  { source := preschoolLaw "čl. 5 st. 2", holds := fun s => s.minorityOrCommunity = true }

/-- čl. 17 st. 1 t. 2 c: 'program ranog učenja stranih jezika', which cannot be carried out in the two languages only. -/
def foreignLanguages : Exception Group :=
  { source := preschoolLaw "čl. 17 st. 1 t. 2 c", holds := fun s => s.foreignLanguageProgramme = true }

/-- čl. 5 st. 1: 'U dječjim vrtićima predškolski odgoj se obavlja na hrvatskom jeziku ili bošnjačkom jeziku i
latiničnom pismu.'

It binds every kindergarten, public or private (čl. 1 st. 3). 'Se obavlja' is read as a rule, not a description. In
force from 15. 8. 2000 (čl. 92). -/
def languageOfKindergartens : Norm Group Conduct :=
  { source := preschoolLaw "čl. 5 st. 1"
    enacted := 20000815
    scope := fun _ => True
    exceptions := [communities, foreignLanguages]
    deontic := .duty fun _ c => (c.language = .croatian ∨ c.language = .bosnian) ∧ c.script = .latin }

/-- Ustav čl. 8 st. 1: 'Službeni jezici Kantona su bosanski, hrvatski i srpski jezik.' St. 2: 'Službeno pismo je
latinica i ćirilica.'

Reading: a public institution of the canton or its municipalities may do its public service in any official language
and script. The words state a status; that it reaches teaching follows from st. 3 ('Ostali jezici se mogu koristiti kao
sredstva komunikacije i nastave, u skladu sa zakonom'): only the *other* languages need a law to be used in
teaching. Kindergartens in private ownership are left out, as an official language binds public bodies first.

The words are those of Amendment XV, adopted on 2. 8. 2021. The date decides nothing here, since the ranks differ. -/
def officialLanguages : Norm Group Conduct :=
  { source := constitution "čl. 8 st. 1, 2"
    enacted := 20210802
    scope := fun s => s.isPublic = true
    deontic := .permission fun _ c =>
      c.language = .bosnian ∨ c.language = .croatian ∨ c.language = .serbian }

/-- A constitution and a law, neither yielding to the other: no reconciling rule decides. -/
theorem unsettled :
    ¬ Settled officialLanguages languageOfKindergartens ∧ ¬ Settled languageOfKindergartens officialLanguages :=
  unsettled_of_rank_ne (by decide) id id

/-- The regular programme of a public kindergarten, for children outside čl. 5 st. 2. -/
def regular : Group := { isPublic := true, minorityOrCommunity := false, foreignLanguageProgramme := false }

theorem law_applies : languageOfKindergartens.applies regular := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [languageOfKindergartens, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [communities, foreignLanguages, regular]

theorem constitution_applies : officialLanguages.applies regular :=
  Norm.applies_of_no_exceptions rfl rfl

/-- St. 2 alone is enough: education in Bosnian written in Cyrillic is in an official language and script, and the law
forbids it for the script. This does not depend on whether Serbs are a 'community' of čl. 5 st. 2. -/
theorem script_clash : GenuineConflictAt officialLanguages languageOfKindergartens regular :=
  ⟨⟨constitution_applies, law_applies, ⟨.bosnian, .cyrillic⟩, Or.inl rfl, by simp⟩, unsettled⟩

/-- St. 1 alone is enough: education in Serbian in the Latin script. -/
theorem language_clash : GenuineConflictAt officialLanguages languageOfKindergartens regular :=
  ⟨⟨constitution_applies, law_applies, ⟨.serbian, .latin⟩, Or.inr (Or.inr rfl), by simp⟩, unsettled⟩

/-- The regular programme of a public kindergarten, carried out in Bosnian and in Cyrillic: the Constitution makes both
official, the law allows only the Latin script. The group is in a kindergarten (čl. 5 st. 1), outside čl. 5 st. 2
and čl. 17 st. 1 t. 2 c, and the kindergarten is a public institution (Ustav čl. 8). -/
theorem conflict : GenuineConflict officialLanguages languageOfKindergartens :=
  ⟨regular, script_clash⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails officialLanguages languageOfKindergartens regular :=
  (superior_beats_posterior (a := officialLanguages) (b := languageOfKindergartens) rfl (by decide) id id constitution_applies law_applies).2

/-! ## Control -/

/-- If čl. 5 st. 2 takes a group out of st. 1, nothing collides for it. -/
theorem no_collision_for_communities (s : Group) (h : s.minorityOrCommunity = true) :
    ¬ Collide officialLanguages languageOfKindergartens s :=
  not_collide_of_defeated_right ⟨communities, by simp [languageOfKindergartens], h⟩

end BihLaw.Findings.Bih1863CrossCheck
