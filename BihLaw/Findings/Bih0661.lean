import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0661: Teaching in a foreign language: a part of the subjects of a vocational school may be taught in a world language, with the approval of the competent ministry (Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 8 st. 5) vs Tuzlanski kanton lets international and private schools teach in a foreign language, the official languages being studied as subjects, without approval (Zakon o srednjem obrazovanju i odgoju čl. 7 st. 7)

Formalized in MH-733.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 8 st. 5:
'Dio nastavnih predmeta i sadržaja, utvrđenih nastavnim planom i programom, može se, osim na jezicima konstitutivnih
naroda u BiH, izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog ministarstva.' čl. 2 tač. b: 'Institucija
srednjeg stručnog obrazovanja i obuke je srednja škola organizirana kao srednja tehnička i stručna škola, umjetnička
škola, škole posebne namjene i druge vrste škola …'. čl. 24: the cantonal laws 'bit će usaglašeni sa odredbama ovog
zakona'. Background: 18/03 čl. 7 st. 1: 'Jezici konstitutivnih naroda Bosne i Hercegovine upotrebljavat će se u svim
školama, u skladu sa Ustavom Bosne i Hercegovine.'

Закон о средњем образовању и одгоју (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, with its amendments to
18/25), čl. 7 st. 1: 'Настава у школи се изводи на службеним језицима Босне и Херцеговине …'. st. 7: 'Изузетно,
међународне и приватне школе могу наставу изводити на страном језику уз обавезно изучавање језика из става (1) овог
члана.' čl. 1 st. 1: the act governs general and vocational secondary education. čl. 14 st. 2: the founder of a
non-public school needs the Ministry's consent before the founding act; čl. 18 st. 1 tač. a: a school needs an approved
curriculum.

Modelling choices.
* Situation: a secondary school in Tuzlanski kanton: whether it is a vocational institution (63/08 čl. 2 tač. b),
  private or international, how many subjects its curriculum has, and whether the competent ministry approved teaching
  in a world language.
* Conduct: how many subjects are taught in a world language, and whether the official languages are studied.
* **The reading decides** (`Reading`). The text of čl. 8 st. 5 is a permission. On the `exhaustive` reading teaching in
  a world language is allowed only so far as st. 5 allows it: for a part of the subjects and with the approval. Reasons:
  'uz odobrenje' and 'Dio' would have no effect if a school could do the same, or more, without asking; and st. 5 is
  worded as an addition to teaching in the constituent peoples' languages, the rule of 18/03 čl. 7 st. 1. On the
  `permissive` reading st. 5 only allows, and two permissions never clash (`no_conflict_permissive`).
* The collision rests on the missing approval alone. 'Dio' is encoded as fewer than all subjects; a school that teaches
  the official languages in those languages may stay below that, so the witness does not use it.
* The Ministry's consent to founding (čl. 14 st. 2) and its approval of the curriculum (čl. 18 st. 1) are not read as the
  approval of st. 5: neither article mentions the language of teaching, and TK čl. 7 st. 7 names one condition only.
* Teaching in the language of a national minority (63/08 čl. 8 st. 6) is another matter; the conduct is a world language.
* Binding force: 63/08 čl. 24 and čl. 2 tač. d with 18/03 čl. 1. Whether the State could bind the cantons in education is
  a constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0661

/-- A secondary school in Tuzlanski kanton. -/
structure School where
  /-- An institution of secondary vocational education (63/08 čl. 2 tač. b). -/
  vocational : Bool
  /-- 'међународне и приватне школе' (TK čl. 7 st. 7). -/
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

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25",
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

/-- TK čl. 7 st. 7: 'Изузетно, међународне и приватне школе могу наставу изводити на страном језику уз обавезно изучавање
језика из става (1) овог члана.'

Conditions encoded: a private or international school. Allowed: teaching in a foreign language, any number of the
subjects, with the official languages studied. -/
def tkLanguage : Norm School Teaching :=
  ({ source := tkSource "čl. 7 st. 7"
     applies := fun s => s.privateOrInternational = true
     allows := fun s t => t.inWorldLanguage ≤ s.subjects ∧ t.officialStudied = true } :
    Permission School Teaching).toNorm

/-- Witness: a private four-year technical school in Tuzla with fifteen subjects. The Ministry consented to its founding
and approved its curriculum, but has given no approval for teaching in a world language. -/
def witness : School :=
  { vocational := true, privateOrInternational := true, subjects := 15, approved := false }

/-- On the exhaustive reading both norms govern the witness: TK allows it to teach fourteen subjects in English, with the
official languages studied; 63/08 allows none without the approval. Different legal orders, no deferring clause:
genuine. -/
theorem conflict : GenuineConflict (frameworkLanguage .exhaustive) tkLanguage :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨14, true⟩, ⟨by decide, rfl⟩, by
      intro h
      cases h with
      | inl h => cases h
      | inr h => exact Bool.noConfusion h.1⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the permissive reading there is no conflict: two permissions never clash. -/
theorem no_conflict_permissive : ¬ GenuineConflict (frameworkLanguage .permissive) tkLanguage :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h

/-- Control: a general secondary school (a gymnasium) is outside 63/08. -/
theorem no_collision_general :
    ¬ Collide (frameworkLanguage .exhaustive) tkLanguage { witness with vocational := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- Control: with the approval, teaching fourteen of fifteen subjects in English honours the framework too. -/
theorem compliant_with_approval :
    (14 : Nat) = 0 ∨ ({ witness with approved := true } : School).approved = true ∧ 14 < witness.subjects :=
  Or.inr ⟨rfl, by decide⟩

end BihLaw.Findings.Bih0661
