import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1863: language and script of kindergartens in Hercegovačko-neretvanski kanton: Croatian or Bosnian, in the Latin script (Zakon o predškolskom odgoju čl. 5 st. 1) vs Serbian and Cyrillic are official in the canton too (Ustav HNK čl. 8 st. 1, 2)

Formalized in MH-1366. BIH-1140 compares the same čl. 5 st. 1 with the federal Constitution.

Zakon o predškolskom odgoju (Narodne novine Hercegovačko-neretvanske županije 5/00):
* čl. 5 st. 1: 'U dječjim vrtićima predškolski odgoj se obavlja na hrvatskom jeziku ili bošnjačkom jeziku i latiničnom pismu.'
* čl. 5 st. 2: 'Predškolski odgoj djece pripadnika etničkih i nacionalnih zajednica ili manjina ostvarivat će se sukladno ovom
  Zakonu i drugom propisu.'
* čl. 2 st. 1: 'U dječjim vrtićima, kao javnim ustanovama, programi predškolskog odgoja ostvaruju se kao djelatnost javne službe.'
* čl. 17 st. 1 item 2 c) names a 'program ranog učenja stranih jezika'.

Ustav Hercegovačko-neretvanskog kantona čl. 8 (as amended in 2021):
* st. 1: 'Službeni jezici Kantona su bosanski, hrvatski i srpski jezik.' St. 2: 'Službeno pismo je latinica i ćirilica.'
* st. 3: 'Ostali jezici se mogu koristiti kao sredstva komunikacije i nastave, u skladu sa zakonom.'

Modelling choices.
* 'bošnjački jezik' of the law of 2000 is the 'bosanski jezik' of the Constitution.
* **Reading of čl. 8 st. 1, 2.** An official language and an official script are ones in which the canton's public service may be carried
  out; preschool education in a kindergarten is one (čl. 2 st. 1). So the two paragraphs are read as a permission. They do not
  say that every kindergarten must work in each language.
* St. 3 is not used for the conflict: it covers other languages only and gives way to the law, so there the pair is settled
  (`settled_other_languages`). St. 1 and 2 have no such words.
* **Priority.** One legal order, different ranks. The Constitution prevails (`constitution_prevails`), but *lex superior* does not
  settle a pair: the law is unlawful where it collides. *Lex specialis* does not reach across ranks (`unsettled_of_rank_ne`).
* čl. 5 st. 2 and čl. 17 st. 1 item 2 c) are `Exception`s; st. 2 takes a programme out of st. 1 only where another regulation
  gives it another language.
-/

namespace BihLaw.Findings.Bih1863

inductive Language where
  | croatian
  | bosnian
  | serbian
  | other
  deriving Repr, DecidableEq

inductive Script where
  | latin
  | cyrillic
  deriving Repr, DecidableEq

/-- A programme of preschool education in a kindergarten of the canton, a public institution. -/
structure Programme where
  /-- 'program ranog učenja stranih jezika' (čl. 17 st. 1 item 2 c). -/
  foreignLanguageLearning : Bool
  /-- For children of members of 'etničkih i nacionalnih zajednica ili manjina' (čl. 5 st. 2). -/
  forCommunity : Bool
  /-- Another regulation gives the education of those children another language or script. -/
  otherRegulation : Bool
  deriving Repr

/-- The language and script the programme is carried out in. -/
structure Use where
  language : Language
  script : Script
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o predškolskom odgoju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00",
    article := article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04; Službene novine Federacije BiH 56/18 (presuda Ustavnog suda FBiH U-48/17)",
    article := article }

/-- čl. 5 st. 2 (quoted above). -/
def communityException : Exception Programme :=
  { source := lawSource "čl. 5 st. 2"
    holds := fun p => p.forCommunity = true ∧ p.otherRegulation = true }

/-- čl. 17 st. 1 item 2 c) (quoted above). -/
def foreignLanguageException : Exception Programme :=
  { source := lawSource "čl. 17 st. 1 tač. 2"
    holds := fun p => p.foreignLanguageLearning = true }

/-- čl. 5 st. 1 (quoted above). Conditions encoded: every programme of a kindergarten. Compliant: Croatian or Bosnian, in the Latin
script. -/
def lawLanguage : Norm Programme Use :=
  { source := lawSource "čl. 5 st. 1"
    scope := fun _ => True
    exceptions := [communityException, foreignLanguageException]
    deontic := .duty fun _ u => (u.language = .croatian ∨ u.language = .bosnian) ∧ u.script = .latin }

/-- Ustav HNK čl. 8 st. 1, 2 (quoted above). Conditions encoded: none beyond the situation type. Allowed: an official language, in
either official script. -/
def officialLanguages : Norm Programme Use :=
  { source := constitutionSource "čl. 8 st. 1, 2"
    scope := fun _ => True
    deontic := .permission fun _ u => u.language ≠ .other }

/-- Ustav HNK čl. 8 st. 3 (quoted above). `yields`: 'u skladu sa zakonom', to the canton's laws. -/
def otherLanguages : Norm Programme Use :=
  { source := constitutionSource "čl. 8 st. 3"
    scope := fun _ => True
    yields := fun src => src.jurisdiction = .canton "Hercegovačko-neretvanski" ∧ src.rank = .law
    deontic := .permission fun _ u => u.language = .other }

/-- A kindergarten in Mostar and its regular programme for a group open to all children. -/
def witness : Programme :=
  { foreignLanguageLearning := false, forCommunity := false, otherRegulation := false }

theorem law_applies {p : Programme} (hf : p.foreignLanguageLearning = false)
    (hc : ¬ (p.forCommunity = true ∧ p.otherRegulation = true)) : lawLanguage.applies p := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [lawLanguage, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact hc
  · simp [foreignLanguageException, hf]

theorem constitution_applies (p : Programme) : officialLanguages.applies p :=
  Norm.applies_of_no_exceptions rfl trivial

theorem unsettled : ¬ Settled lawLanguage officialLanguages ∧ ¬ Settled officialLanguages lawLanguage :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The kindergarten carries out its regular programme in Serbian, in Cyrillic: an official language and an official script of the
canton (čl. 8 st. 1, 2), neither of which čl. 5 st. 1 admits. -/
theorem conflict : GenuineConflict lawLanguage officialLanguages :=
  ⟨witness, ⟨law_applies rfl (by decide), constitution_applies _,
    ⟨{ language := .serbian, script := .cyrillic }, by decide, by decide⟩⟩, unsettled⟩

/-- The script alone (st. 2): work in Bosnian and in Cyrillic is enough. -/
theorem conflict_script :
    GenuineConflict lawLanguage
      { officialLanguages with deontic := .permission fun _ u => u.language = .bosnian } :=
  ⟨witness, ⟨law_applies rfl (by decide), Norm.applies_of_no_exceptions rfl trivial,
    ⟨{ language := .bosnian, script := .cyrillic }, rfl, by decide⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply, whatever the dates and however special the law. -/
theorem constitution_prevails : Prevails officialLanguages lawLanguage witness :=
  (superior_beats_posterior (a := officialLanguages) (b := lawLanguage) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (constitution_applies _) (law_applies rfl (by decide))).2

/-- Control: where another regulation gives a community's children their language, čl. 5 st. 2 takes the group out of st. 1. -/
theorem no_collision_regulated (p : Programme) (hc : p.forCommunity = true) (hr : p.otherRegulation = true) :
    ¬ Collide lawLanguage officialLanguages p :=
  not_collide_of_defeated_left ⟨communityException, by simp [lawLanguage], hc, hr⟩

/-- Control: for languages that are not official the Constitution gives way to the law (st. 3), so čl. 5 st. 1 stands. -/
theorem settled_other_languages : Settled lawLanguage otherLanguages := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by unfold SameRank; decide)
  | posterior => exact absurd hp.2.1 (by unfold SameRank; decide)
  | superior => exact hp.2 ⟨rfl, rfl⟩
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih1863
