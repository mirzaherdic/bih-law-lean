import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0729, cross-check (MH-1121)

Second formalization, written without reading `BihLaw.Findings.Bih0729` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1121 and the text in `corpus/`: OZS = Okvirni zakon o srednjem
stručnom obrazovanju i obuci u BiH (63/08), ZSO = Закон о средњем образовању и одгоју of Bosansko-podrinjski kanton
Goražde (10/11, 5/16, 9/20, 4/24, 6/25).

**The same schools.** OZS čl. 2 tač. b defines its schools by kind ("srednja tehnička i stručna škola, umjetnička škola,
…"), not by owner. ZSO čl. 4 st. 2 has the same kinds as "јавној или приватној установи", and čl. 13 st. 2 lets any person
found one. A private technical school is under both; a private gymnasium only under the cantonal law.

**Three limits of the state law, none in the cantonal one.** OZS čl. 8 st. 5: "Dio nastavnih predmeta i sadržaja … može
se, osim na jezicima konstitutivnih naroda u BiH, izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog
ministarstva": a part only, a world language, the ministry's approval. ZSO čl. 7 st. 8: "Изузетно, међународне и приватне
школе могу наставу изводити на страном језику уз обавезно изучавање језика из става (2) овог члана". The theorem rests on
the approval; `collides_not_world_language` shows the collision remains with an approval when the language is no world
language. The limit to a part is not used: the official languages must be studied, so at least that subject stays in them.

**Is the approval given elsewhere?** ZSO čl. 13 st. 9 lets a private school begin when the Ministry consents to "примјену
одговарајућег наставног плана и програма", and čl. 20 when it finds the conditions of čl. 19 met. Neither is about the
language: a curriculum (čl. 39 st. 1) sets aims, subjects, hours, and teachers' profiles, not the language, and a school
that has begun may later teach in a foreign language with no act of the Ministry at all. Where the Ministry did approve
the language, the approval of čl. 8 st. 5 is there and nothing collides (`no_clash_approved`).
-/

namespace BihLaw.Findings.Bih0729CrossCheck

open BihLaw

/-- One secondary school of the canton and its position towards the Ministry. -/
structure Situation where
  /-- in Bosansko-podrinjski kanton Goražde -/
  inCanton : Bool
  /-- a school of secondary vocational education and training (OZS čl. 2 tač. b; ZSO čl. 4 st. 2 tač. ц) -/
  vocational : Bool
  /-- private or international (ZSO čl. 7 st. 8) -/
  privateOrInternational : Bool
  /-- the Ministry approved teaching in the foreign language (OZS čl. 8 st. 5) -/
  languageApproved : Bool
  /-- teaching in the language of a national minority to its members (OZS čl. 8 st. 6) -/
  minorityLanguage : Bool
  /-- the foreign language in question -/
  language : String
  /-- the number of subjects the curriculum has -/
  subjects : Nat
  deriving DecidableEq, Repr

/-- How the school teaches. -/
structure Conduct where
  /-- the number of subjects taught in the foreign language -/
  inForeign : Nat
  /-- the official languages (ZSO čl. 7 st. 2) are studied -/
  officialStudied : Bool
  deriving DecidableEq, Repr

def ozs (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 63/08", article }

def zso (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25", article }

/-- "na nekom od svjetskih jezika": the law does not list them. -/
def worldLanguage : OpenTerm Situation :=
  { term := "na nekom od svjetskih jezika"
    source := ozs "čl. 8 st. 5"
    decidedBy := "the competent ministry of education that gives the approval"
    why := "no article says which languages are world languages" }

/-- OZS čl. 8 st. 5 (quoted above): besides the languages of the constituent peoples only a part of the subjects, in a
world language, with the approval. It speaks of the whole teaching of a vocational school (čl. 2 tač. b). Exception, st.
6: "Obrazovanje djeteta pripadnika nacionalne manjine ostvaruje se … na jeziku i pismu nacionalnih manjina". It binds the
canton: "Svi zakoni u … kantonima u Federaciji BiH … bit će usaglašeni sa odredbama ovog zakona" (čl. 24). Published on 5
August 2008, in force on the eighth day after (čl. 25). -/
def stateLanguage : Norm Situation Conduct :=
  { source := ozs "čl. 8 st. 5"
    enacted := 20080813
    scope := fun s => s.vocational = true
    exceptions := [{ source := ozs "čl. 8 st. 6", holds := fun s => s.minorityLanguage = true }]
    deontic := .duty fun s c =>
      c.inForeign = 0 ∨ (c.inForeign < s.subjects ∧ worldLanguage.Holds s ∧ s.languageApproved = true) }

/-- ZSO čl. 7 st. 8 (quoted above), the exception to st. 2 ("У школи се настава изводи на службеним језицима"). Its only
condition on the teaching is that the official languages are studied; that subject itself stays in them, so fewer than all
subjects are in the foreign language. 10/11 was published on 4 July 2011, in force on the eighth day after (čl. 183). -/
def cantonForeign : Norm Situation Conduct :=
  { source := zso "čl. 7 st. 8"
    enacted := 20110712
    scope := fun s => s.inCanton = true ∧ s.privateOrInternational = true
    deontic := .permission fun s c => c.officialStudied = true ∧ c.inForeign < s.subjects }

theorem stateLanguage_applies {s : Situation} (hv : s.vocational = true) (hm : s.minorityLanguage = false) :
    stateLanguage.applies s := by
  refine ⟨hv, ?_⟩
  intro e he
  simp only [stateLanguage, List.mem_singleton] at he
  subst he
  simp [hm]

/-- Every private or international vocational school of the canton with at least two subjects and no approval of the
language: it may teach one of them in a foreign language under the cantonal law, not under the state law. -/
theorem collides_no_approval (s : Situation) (hs : cantonForeign.scope s) (hv : s.vocational = true)
    (hm : s.minorityLanguage = false) (hn : 2 ≤ s.subjects) (ha : s.languageApproved = false) :
    Collide cantonForeign stateLanguage s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, stateLanguage_applies hv hm, ⟨1, true⟩, ⟨rfl, ?_⟩, ?_⟩
  · show 1 < s.subjects
    omega
  · intro h
    rcases h with h | ⟨_, _, h⟩
    · cases h
    · rw [ha] at h; cases h

/-- With the approval too, if the language is not a world language. -/
theorem collides_not_world_language (s : Situation) (hs : cantonForeign.scope s) (hv : s.vocational = true)
    (hm : s.minorityLanguage = false) (hn : 2 ≤ s.subjects) (hw : ¬ worldLanguage.Holds s) :
    Collide cantonForeign stateLanguage s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, stateLanguage_applies hv hm, ⟨1, true⟩, ⟨rfl, ?_⟩, ?_⟩
  · show 1 < s.subjects
    omega
  · intro h
    rcases h with h | ⟨_, h, _⟩
    · cases h
    · exact hw h

/-- A private technical school in Goražde that began to work with the Ministry's consent to its curriculum and now
teaches some of its 14 subjects in English, with no approval of the language. -/
def witness : Situation :=
  { inCanton := true, vocational := true, privateOrInternational := true, languageApproved := false
    minorityLanguage := false, language := "engleski", subjects := 14 }

/-- The witness studies the official languages, so the cantonal law allows its teaching in English; the state law allows
it only with the ministry's approval, which it does not have. Two legal orders, neither norm yields: genuine. -/
theorem conflict : GenuineConflict cantonForeign stateLanguage :=
  ⟨witness,
    collides_no_approval witness ⟨rfl, rfl⟩ rfl rfl (by decide) rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with the approval, in a world language, nothing collides. -/
theorem no_clash_approved (s : Situation) (ha : s.languageApproved = true) (hw : worldLanguage.Holds s) :
    ¬ Collide cantonForeign stateLanguage s := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn (Or.inr ⟨hc.2, hw, ha⟩)

/-- Control: a gymnasium is outside the state law on vocational education. -/
theorem no_collide_gymnasium (s : Situation) (h : s.vocational = false) :
    ¬ Collide cantonForeign stateLanguage s := by
  intro ⟨_, hb, _⟩
  have : s.vocational = true := hb.1
  rw [h] at this; cases this

end BihLaw.Findings.Bih0729CrossCheck
