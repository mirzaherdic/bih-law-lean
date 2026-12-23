import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1140: language and script of kindergartens in Hercegovačko-neretvanski kanton: Croatian or Bosnian, in the Latin script (Zakon o predškolskom odgoju čl. 5 st. 1) vs Serbian and Cyrillic are official too and other languages may be used as a means of instruction (Ustav Federacije BiH čl. I.6)

Formalized in MH-929.

Zakon o predškolskom odgoju (Narodne novine Hercegovačko-neretvanske županije 5/00), čl. 5:
* st. 1: 'U dječjim vrtićima predškolski odgoj se obavlja na hrvatskom jeziku ili bošnjačkom jeziku i latiničnom pismu.'
* st. 2: 'Predškolski odgoj djece pripadnika etničkih i nacionalnih zajednica ili manjina ostvarivat će se sukladno ovom
  Zakonu i drugom propisu.'
čl. 1 st. 1: preschool education is 'skrb, odgoj i naobrazba djece predškolske dobi', 'dio sveukupog odgojno-obrazovnog
sustava'. čl. 17 st. 1 item 2 names among the specialised programmes c) 'program ranog učenja stranih jezika' and
d) 'program za djecu pripadnika etničkih i nacionalnih manjina ili zajednica'.

Ustav Federacije Bosne i Hercegovine, čl. I.6 (consolidated text in corpus/):
* st. 1: 'Službeni jezici Federacije Bosne i Hercegovine su: bosanski jezik, hrvatski jezik i srpski jezik. Službena
  pisma su latinica i ćirilica.'
* st. 2: 'Ostali jezici mogu se koristiti kao sredstvo komunikacije i nastave.'

**The framework law is not the other side.** The candidate set čl. 5 st. 1 against Okvirni zakon o predškolskom odgoju i
obrazovanju u BiH (88/07) čl. 10: 'Jezik i kultura svih konstitutivnih naroda i svake nacionalne manjine … poštivat će se
i uključivati u predškolsku ustanovu …'. That duty does not say that the work is carried out in each language. A
kindergarten that works in Croatian and has Serbian songs, books and customs in its programme meets both
(`framework_no_collision`). The finding therefore rests on the Constitution alone.

Modelling choices.
* Situation: a kindergarten of the canton and one of its programmes.
* Conduct: the language and script the programme is carried out in, and whether the language and culture of the other
  constituent peoples are included beside it (used only by the framework norm).
* 'bošnjački jezik' of the law of 2000 is the 'bosanski jezik' of the Constitution.
* **Reading of čl. I.6.** St. 2 permits the languages that are not official as a means of communication and instruction. The
  official ones of st. 1 may be so used all the more: a text that lets Italian be a language of instruction and not Serbian
  would give an official language less than any other. So the article is read as a permission to carry out education in any
  language and in either official script. `conflict_other_language` needs only the words of st. 2.
* 'nastava' is read as covering the 'odgoj i naobrazba' of a kindergarten, a part of the education system (čl. 1 st. 1).
* čl. 5 st. 2 and čl. 17 st. 1 item 2 c are `Exception`s. St. 2 names no language and refers to 'this Law and another
  regulation', so it takes a programme out of st. 1 only where another regulation gives it another language. Whether the
  canton has one is not known (its bylaws 2/04, 4/04 and 6/05 are not in corpus); the main witness is outside st. 2.
* Two legal orders, no clause of either text yields to the other (`unsettled_of_order_ne`). That the Constitution stands
  above cantonal law names the norm to apply; it does not remove the defect.
-/

namespace BihLaw.Findings.Bih1140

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

/-- A programme of a kindergarten of the canton. -/
structure Programme where
  /-- 'program ranog učenja stranih jezika' (čl. 17 st. 1 item 2 c). -/
  foreignLanguageLearning : Bool
  /-- For children of members of 'etničkih i nacionalnih zajednica ili manjina' (čl. 5 st. 2). -/
  forCommunity : Bool
  /-- Another regulation gives the education of those children another language or script. -/
  otherRegulation : Bool
  deriving Repr

/-- How the programme is carried out. -/
structure Use where
  language : Language
  script : Script
  /-- The languages and cultures of the other constituent peoples have a place in the institution beside it. -/
  othersIncluded : Bool
  deriving Repr

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o predškolskom odgoju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00",
    article := article }

/-- čl. 5 st. 2: 'Predškolski odgoj djece pripadnika etničkih i nacionalnih zajednica ili manjina ostvarivat će se sukladno
ovom Zakonu i drugom propisu.' -/
def communityException : Exception Programme :=
  { source := cantonSource "čl. 5 st. 2"
    holds := fun p => p.forCommunity = true ∧ p.otherRegulation = true }

/-- čl. 17 st. 1 item 2 c: 'program ranog učenja stranih jezika'. -/
def foreignLanguageException : Exception Programme :=
  { source := cantonSource "čl. 17 st. 1 tač. 2"
    holds := fun p => p.foreignLanguageLearning = true }

/-- čl. 5 st. 1: 'U dječjim vrtićima predškolski odgoj se obavlja na hrvatskom jeziku ili bošnjačkom jeziku i latiničnom
pismu.' Conditions encoded: every programme of a kindergarten. Compliant: Croatian or Bosnian, in the Latin script. -/
def cantonLanguage : Norm Programme Use :=
  { source := cantonSource "čl. 5 st. 1"
    scope := fun _ => True
    exceptions := [communityException, foreignLanguageException]
    deontic := .duty fun _ u => (u.language = .croatian ∨ u.language = .bosnian) ∧ u.script = .latin }

/-- Ustav FBiH čl. I.6: 'Službeni jezici … su: bosanski jezik, hrvatski jezik i srpski jezik. Službena pisma su latinica i
ćirilica.' 'Ostali jezici mogu se koristiti kao sredstvo komunikacije i nastave.'

Conditions encoded: none beyond the situation type. Allowed: any language, in either script. -/
def constitutionLanguage : Norm Programme Use :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution,
        act := "Ustav Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
        article := "čl. I.6 st. 1–2" }
    scope := fun _ => True
    deontic := .permission fun _ _ => True }

/-- Witness: in 2026 a kindergarten in Mostar carries out its regular programme for a group open to all children, not one
for the members of a community or minority. -/
def witness : Programme :=
  { foreignLanguageLearning := false, forCommunity := false, otherRegulation := false }

theorem canton_applies {p : Programme} (hf : p.foreignLanguageLearning = false)
    (hc : ¬ (p.forCommunity = true ∧ p.otherRegulation = true)) : cantonLanguage.applies p := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [cantonLanguage, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact hc
  · simp [foreignLanguageException, hf]

theorem constitution_applies (p : Programme) : constitutionLanguage.applies p :=
  Norm.applies_of_no_exceptions rfl trivial

theorem unsettled : ¬ Settled cantonLanguage constitutionLanguage ∧ ¬ Settled constitutionLanguage cantonLanguage :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The kindergarten carries the programme out in Serbian, in Cyrillic: an official language and an official script of the
Federation, in which the canton's law does not let it work. -/
theorem conflict : GenuineConflict cantonLanguage constitutionLanguage :=
  ⟨witness, ⟨canton_applies rfl (by decide), constitution_applies _,
    ⟨{ language := .serbian, script := .cyrillic, othersIncluded := true }, trivial, by decide⟩⟩, unsettled⟩

/-- The script alone (čl. I.6 st. 1 sentence 2): even for work in Bosnian, Cyrillic is an official script the canton's law
does not let the kindergarten use. -/
theorem conflict_script :
    GenuineConflict cantonLanguage
      { constitutionLanguage with deontic := .permission fun _ u => u.language = .bosnian } :=
  ⟨witness, ⟨canton_applies rfl (by decide), Norm.applies_of_no_exceptions rfl trivial,
    ⟨{ language := .bosnian, script := .cyrillic, othersIncluded := true }, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. I.6 read by the words of st. 2 only: the languages that are not official may be used. -/
def constitutionOtherLanguages : Norm Programme Use :=
  { constitutionLanguage with deontic := .permission fun _ u => u.language = .other }

/-- On those words alone the two still collide: a private kindergarten that carries out its regular programme in
English. -/
theorem conflict_other_language : GenuineConflict cantonLanguage constitutionOtherLanguages :=
  ⟨witness, ⟨canton_applies rfl (by decide), Norm.applies_of_no_exceptions rfl trivial,
    ⟨{ language := .other, script := .latin, othersIncluded := true }, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A group for the children of a community: the collision stays while no other regulation gives it its language. -/
theorem conflict_community :
    GenuineConflictAt cantonLanguage constitutionLanguage { witness with forCommunity := true } :=
  ⟨⟨canton_applies rfl (by decide), constitution_applies _,
    ⟨{ language := .serbian, script := .cyrillic, othersIncluded := true }, trivial, by decide⟩⟩, unsettled⟩

/-- Control: where another regulation does, čl. 5 st. 2 takes the group out of st. 1 and nothing collides. -/
theorem no_collision_regulated (p : Programme) (hc : p.forCommunity = true) (hr : p.otherRegulation = true) :
    ¬ Collide cantonLanguage constitutionLanguage p :=
  not_collide_of_defeated_left ⟨communityException, by simp [cantonLanguage], hc, hr⟩

/-- Framework law čl. 10: 'Jezik i kultura svih konstitutivnih naroda i svake nacionalne manjine … poštivat će se i
uključivati u predškolsku ustanovu …' -/
def frameworkInclusion : Norm Programme Use :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07", article := "čl. 10" }
    scope := fun _ => True
    deontic := .duty fun _ u => u.othersIncluded = true }

/-- The framework law's duty can always be met together with čl. 5 st. 1: the work is done in Croatian and the languages
and cultures of the others have their place in the institution. -/
theorem framework_no_collision (p : Programme) : ¬ Collide cantonLanguage frameworkInclusion p := by
  intro ⟨_, _, h⟩
  exact h { language := .croatian, script := .latin, othersIncluded := true } ⟨⟨Or.inl rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih1140
