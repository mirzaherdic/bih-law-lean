import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0729: Teaching in a foreign language: a part of the subjects of a vocational school may be taught in a world language, with the approval of the competent ministry (Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 8 st. 5) vs Bosansko-podrinjski kanton Goražde lets international and private schools teach in a foreign language, the official languages being studied, without approval (Закон о средњем образовању и одгоју čl. 7 st. 8)

Formalized in MH-760.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 8 st. 5:
'Dio nastavnih predmeta i sadržaja, utvrđenih nastavnim planom i programom, može se, osim na jezicima konstitutivnih
naroda u BiH, izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog ministarstva.' čl. 2 tač. b: 'Institucija
srednjeg stručnog obrazovanja i obuke je srednja škola organizirana kao srednja tehnička i stručna škola, umjetnička
škola, škole posebne namjene i druge vrste škola …'. čl. 24: the cantonal laws 'bit će usaglašeni sa odredbama ovog
zakona'.

Закон о средњем образовању и одгоју (Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24,
6/25), čl. 7 st. 2: 'У школи се настава изводи на службеним језицима Босне и Херцеговине: босанском, хрватском и српском
језику …'. st. 8: 'Изузетно, међународне и приватне школе могу наставу изводити на страном језику уз обавезно изучавање
језика из става (2) овог члана.' čl. 4 st. 2: a secondary school, 'јавној или приватној установи', may be registered as a
'средња школа за стручно образовање и обуку', among them the 'средња техничка школа'. čl. 13 st. 9: 'Приватна школа може
почети са радом када Министарство да сагласност за примјену одговарајућег наставног плана и програма …'. st. 10:
'Међународна приватна школа може имати наставне планове и програме који у потпуности не покривају заједничко језгро … и
изводити их на страном језику.'

Modelling choices.
* Situation: a secondary school in Bosansko-podrinjski kanton Goražde: whether it is a vocational institution (63/08
  čl. 2 tač. b), private or international, how many subjects its curriculum has, and whether the competent ministry
  approved teaching in a world language.
* Conduct: how many subjects are taught in a world language, and whether the official languages are studied.
* **The reading decides** (`Reading`), as in BIH-0661. The text of čl. 8 st. 5 is a permission. On the `exhaustive`
  reading teaching in a world language is allowed only so far as st. 5 allows it: for a part of the subjects and with
  the approval. Reasons: 'uz odobrenje' and 'Dio' would have no effect if a school could do the same, or more, without
  asking; and st. 5 is worded as an addition to teaching in the constituent peoples' languages. On the `permissive`
  reading st. 5 only allows, and two permissions never clash (`no_conflict_permissive`).
* The collision rests on the missing approval alone. 'Dio' is encoded as fewer than all subjects; a school that teaches
  the official languages in those languages may stay below that, so the witness does not use it.
* The Ministry's consent to the curriculum (čl. 13 st. 9) is not read as the approval of st. 5: it does not mention the
  language of teaching, and BPK čl. 7 st. 8 names one condition only.
* Teaching in the language of a national minority (63/08 čl. 8 st. 6) is another matter; the conduct is a world language.
* Binding force: 63/08 čl. 24 and čl. 2 tač. d with 18/03 čl. 1. Whether the State could bind the cantons in education is
  a constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0729

/-- A secondary school in Bosansko-podrinjski kanton Goražde. -/
structure School where
  /-- An institution of secondary vocational education (63/08 čl. 2 tač. b). -/
  vocational : Bool
  /-- 'међународне и приватне школе' (BPK čl. 7 st. 8). -/
  privateOrInternational : Bool
  /-- Number of subjects in its curriculum. -/
  subjects : Nat
  /-- The competent ministry approved teaching in a world language (63/08 čl. 8 st. 5). -/
  approved : Bool
  deriving Repr

/-- How the school teaches. -/
structure Teaching where
  /-- Number of subjects taught in a world language. -/
  inWorldLanguage : Nat
  /-- The official languages are studied as subjects. -/
  officialStudied : Bool
  deriving Repr

/-- The two readings of 63/08 čl. 8 st. 5. -/
inductive Reading where
  /-- Teaching in a world language is allowed only as st. 5 allows it. -/
  | exhaustive
  /-- st. 5 allows, and says nothing of what it does not allow. -/
  | permissive
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08",
    article := article }

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25",
    article := article }

/-- 63/08 čl. 8 st. 5: 'Dio nastavnih predmeta i sadržaja … može se, osim na jezicima konstitutivnih naroda u BiH,
izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog ministarstva.'

Conditions encoded: a vocational institution. Exhaustive reading, compliant: no subject in a world language, or fewer
than all and with the approval. Permissive reading, allowed: the latter. -/
def frameworkLanguage : Reading → Norm School Teaching
  | .exhaustive =>
    { source := frameworkSource "čl. 8 st. 5"
      scope := fun s => s.vocational = true
      deontic := .duty fun s t =>
        t.inWorldLanguage = 0 ∨ (s.approved = true ∧ t.inWorldLanguage < s.subjects) }
  | .permissive =>
    { source := frameworkSource "čl. 8 st. 5"
      scope := fun s => s.vocational = true
      deontic := .permission fun s t => s.approved = true ∧ t.inWorldLanguage < s.subjects }

/-- BPK čl. 7 st. 8: 'Изузетно, међународне и приватне школе могу наставу изводити на страном језику уз обавезно изучавање
језика из става (2) овог члана.'

Conditions encoded: a private or international school. Allowed: teaching in a foreign language, any number of the
subjects, with the official languages studied. -/
def bpkLanguage : Norm School Teaching :=
  ({ source := bpkSource "čl. 7 st. 8"
     applies := fun s => s.privateOrInternational = true
     allows := fun s t => t.inWorldLanguage ≤ s.subjects ∧ t.officialStudied = true } :
    Permission School Teaching).toNorm

/-- Witness: a private four-year technical school in Goražde with fifteen subjects. The Ministry consented to its
curriculum (čl. 13 st. 9), but has given no approval for teaching in a world language. -/
def witness : School :=
  { vocational := true, privateOrInternational := true, subjects := 15, approved := false }

/-- On the exhaustive reading both norms govern the witness: BPK allows it to teach fourteen subjects in English, with the
official languages studied; 63/08 allows none without the approval. Different legal orders, no deferring clause:
genuine. -/
theorem conflict : GenuineConflict (frameworkLanguage .exhaustive) bpkLanguage :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨14, true⟩, ⟨by decide, rfl⟩, by
      intro h
      cases h with
      | inl h => cases h
      | inr h => exact Bool.noConfusion h.1⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the permissive reading there is no conflict: two permissions never clash. -/
theorem no_conflict_permissive : ¬ GenuineConflict (frameworkLanguage .permissive) bpkLanguage :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h

/-- Control: a general secondary school (a gymnasium) is outside 63/08. -/
theorem no_collision_general :
    ¬ Collide (frameworkLanguage .exhaustive) bpkLanguage { witness with vocational := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- Control: with the approval, teaching fourteen of fifteen subjects in English honours the framework too. -/
theorem compliant_with_approval :
    (14 : Nat) = 0 ∨ ({ witness with approved := true } : School).approved = true ∧ 14 < witness.subjects :=
  Or.inr ⟨rfl, by decide⟩

end BihLaw.Findings.Bih0729
