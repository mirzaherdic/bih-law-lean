import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0661, cross-check (MH-1103)

Second formalization, written without reading `BihLaw.Findings.Bih0661` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-srednjem-strucnom-obrazovanju-i-obuci-u-bosni-i-hercegovini/` (Službeni glasnik BiH
63/08) and `corpus/canton-tuzlanski/zakon-o-srednjem-obrazovanju-i-odgoju/` (consolidated text 10/20 with the later
amendments applied, up to 18/25).

**State law.** čl. 8 st. 5: "Dio nastavnih predmeta i sadržaja, utvrđenih nastavnim planom i programom, može se, osim
na jezicima konstitutivnih naroda u BiH, izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog ministarstva."
St. 6: education of children of national minorities in their language follows its own rules. čl. 2 tač. b: the schools
are the secondary technical, vocational, art and special-purpose schools "i druge vrste škola koje ispunjavaju uslove
za obavljanje djelatnosti obrazovanja"; no private or international school is left out. čl. 24: the cantons' laws had
to be brought into line.

**Cantonal law.** čl. 7 st. 1: teaching is in the official languages. St. 7: "Изузетно, међународне и приватне школе
могу наставу изводити на страном језику уз обавезно изучавање језика из става (1) овог члана." The law covers general
and vocational secondary schools (čl. 1 st. 1, čl. 5 st. 1).

**The collision.** A private vocational school teaches subjects in a foreign language and studies the official
languages; the Ministry has not approved the teaching in that language. The canton allows it, the state law does not.

**Readings.**

* "može se … uz odobrenje" is read as a limit: teaching in a world language without the approval is not allowed.
  A sentence that grants a possibility on a condition would otherwise say nothing.
* čl. 41 st. 2 of the cantonal law: the curriculum of a school founded by another person is adopted by the founder
  "уз претходну сагласност Министарства" (also čl. 31 st. 1 of Okvirni zakon 18/03). That consent is to the
  curriculum, whose contents (cantonal čl. 5 st. 13, state čl. 8 st. 4) do not include the language of teaching. So
  the situation keeps the two apart, and the witness **has** the consent to its curriculum. Where the Ministry
  approved the language together with the curriculum, the approval is given and nothing collides on this point
  (`lawful_when_approved`).
* The claim's other point, "dio": the canton lets all teaching be in the foreign language, the official languages
  being studied. Whether everything but the language subjects is still "a part" of the subjects can be disputed, so
  `conflict` does not use it: in the witness only a part is taught in the foreign language. `conflict_whole` shows the
  collision on the stricter reading.
* "svjetski jezik" is not defined. The witness's language is a world one, the case best for compliance;
  `conflict_other_language` covers a foreign language that is not one.

**Priority.** Two legal orders and no clause giving way, so no reconciling rule applies.
-/

namespace BihLaw.Findings.Bih0661CrossCheck

open BihLaw

/-- A secondary school and the decisions of the competent ministry on it. -/
structure School where
  /-- in Tuzlanski kanton -/
  inCanton : Bool
  /-- a school of secondary vocational education and training (state law čl. 2 tač. a, b) -/
  vocational : Bool
  international : Bool
  privateSchool : Bool
  /-- its teaching is education of members of a national minority in their language (state čl. 8 st. 6) -/
  minorityTeaching : Bool
  /-- the Ministry consented to its curriculum (cantonal čl. 41 st. 2) -/
  curriculumConsent : Bool
  /-- the Ministry approved teaching in the foreign language (state čl. 8 st. 5) -/
  languageApproval : Bool
  deriving Repr, DecidableEq

/-- The language subjects are taught in, besides the language subjects themselves. -/
inductive Language where
  | constituent
  | world
  | otherForeign
  deriving Repr, DecidableEq

def Language.foreign : Language → Bool
  | .constituent => false
  | _ => true

/-- How the school teaches. -/
structure Teaching where
  /-- the language used for the subjects in question -/
  language : Language
  /-- only a part of the subjects and contents is taught in it -/
  onlyPart : Bool
  /-- the official languages of čl. 7 st. 1 are studied -/
  officialStudied : Bool
  deriving Repr, DecidableEq

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25",
    article }

/-- čl. 8 st. 5: in a vocational school, teaching in a language other than those of the constituent peoples is in a
world language, for a part of the subjects, with the competent ministry's approval. Exception: st. 6 (national
minorities). -/
def stateLimit : Norm School Teaching :=
  { source := stateSrc "čl. 8 st. 5",
    scope := fun s => s.vocational = true,
    exceptions := [{ source := stateSrc "čl. 8 st. 6", holds := fun s => s.minorityTeaching = true }],
    deontic := .duty fun s t => t.language.foreign = true →
      t.language = .world ∧ t.onlyPart = true ∧ s.languageApproval = true }

/-- čl. 7 st. 7: international and private schools (general or vocational) may teach in a foreign language, the
official languages being studied. The curriculum must have the Ministry's consent (čl. 41 st. 2). -/
def cantonForeign : Norm School Teaching :=
  { source := cantonSrc "čl. 7 st. 7",
    scope := fun s => s.inCanton = true ∧ (s.international = true ∨ s.privateSchool = true) ∧
      s.curriculumConsent = true,
    deontic := .permission fun _ t => t.language.foreign = true ∧ t.officialStudied = true }

theorem unsettled : ¬ Settled cantonForeign stateLimit ∧ ¬ Settled stateLimit cantonForeign :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Conduct the canton allows and the state law does not makes the two collide in a vocational school without
minority teaching. -/
theorem collide_of (s : School) (t : Teaching) (hs : cantonForeign.scope s) (hv : s.vocational = true)
    (hm : s.minorityTeaching = false) (hf : t.language.foreign = true) (ho : t.officialStudied = true)
    (hn : ¬ (t.language = .world ∧ t.onlyPart = true ∧ s.languageApproval = true)) :
    Collide cantonForeign stateLimit s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ⟨hv, ?_⟩, t, ⟨hf, ho⟩, fun h => hn (h hf)⟩
  intro e he
  cases List.mem_singleton.1 he
  show ¬ s.minorityTeaching = true
  simp [hm]

/-- A private vocational school in the canton whose curriculum has the Ministry's consent; `approved` says whether
the Ministry approved teaching in the foreign language. -/
def school (approved : Bool) : School :=
  { inCanton := true, vocational := true, international := false, privateSchool := true,
    minorityTeaching := false, curriculumConsent := true, languageApproval := approved }

def witness : School := school false

/-- The school of `witness` teaches a part of its subjects in English and studies the official languages, without the
Ministry's approval of that teaching: čl. 7 st. 7 of the cantonal law allows it, čl. 8 st. 5 of the state law
requires the approval. -/
theorem conflict : GenuineConflict cantonForeign stateLimit :=
  ⟨witness, collide_of witness ⟨.world, true, true⟩ ⟨rfl, Or.inr rfl, rfl⟩ rfl rfl rfl rfl (by decide), unsettled⟩

/-- On the reading that all subjects but the official languages are more than "a part", the two collide even with the
approval. -/
theorem conflict_whole : GenuineConflictAt cantonForeign stateLimit (school true) :=
  ⟨collide_of (school true) ⟨.world, false, true⟩ ⟨rfl, Or.inr rfl, rfl⟩ rfl rfl rfl rfl (by decide), unsettled⟩

/-- A foreign language that is not a world language: allowed by the canton, not by the state law, even with the
approval. -/
theorem conflict_other_language : GenuineConflictAt cantonForeign stateLimit (school true) :=
  ⟨collide_of (school true) ⟨.otherForeign, true, true⟩ ⟨rfl, Or.inr rfl, rfl⟩ rfl rfl rfl rfl (by decide), unsettled⟩

/-- Control: a part of the subjects in a world language, with the approval, honours the state law. -/
theorem lawful_when_approved (s : School) (h : s.languageApproval = true) (t : Teaching)
    (hw : t.language = .world) (hp : t.onlyPart = true) :
    t.language.foreign = true → t.language = .world ∧ t.onlyPart = true ∧ s.languageApproval = true :=
  fun _ => ⟨hw, hp, h⟩

end BihLaw.Findings.Bih0661CrossCheck
