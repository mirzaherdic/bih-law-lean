import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0829: Teaching in a foreign language in a vocational school: a part of the subjects and contents, with the approval of the competent ministry (Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 8 st. 5) vs all the teaching or a part of it, with the consent of the Ministry (Kanton Sarajevo Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 7 st. 4)

Formalized in MH-814.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 8 st. 5:
'Dio nastavnih predmeta i sadržaja, utvrđenih nastavnim planom i programom, može se, osim na jezicima konstitutivnih
naroda u BiH, izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog ministarstva.' čl. 2 tač. b: 'Institucija
srednjeg stručnog obrazovanja i obuke je srednja škola organizirana kao srednja tehnička i stručna škola, umjetnička
škola, škole posebne namjene i druge vrste škola …'. čl. 24: the cantonal laws 'bit će usaglašeni sa odredbama ovog
zakona'. Background: 18/03 čl. 7 st. 1: 'Jezici konstitutivnih naroda Bosne i Hercegovine upotrebljavat će se u svim
školama, u skladu sa Ustavom Bosne i Hercegovine.'

Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (Službene novine Kantona Sarajevo 27/24),
čl. 7 st. 1: 'Nastava i drugi oblici odgojno-obrazovnog rada u školi realiziraju se na jednom od tri službena jezika
Federacije BiH …'. st. 4: 'Nastava ili dio nastave može se realizirati i na stranom jeziku, uz saglasnost Ministarstva.'
čl. 1 st. 1 tač. a: 'škola' is a primary or a secondary school. čl. 22 st. 2 tač. c: a 'srednja škola za stručno
obrazovanje i obuku' is a 'srednja tehnička škola' or a 'srednja stručna škola'.

Modelling choices.
* Situation: a school of the canton: whether it is a vocational institution (63/08 čl. 2 tač. b), how many teaching hours
  its curriculum has, and whether the Ministry agreed to teaching in a world language. The Ministry of the canton is the
  'nadležno ministarstvo' of 63/08, so its 'saglasnost' and the 'odobrenje' are one fact (`approved`): unlike in BIH-0661,
  no approval is missing.
* Conduct: how many of those hours are taught in a world language. Hours measure both 'predmeta' and 'sadržaja'. A
  world language is a foreign language, so čl. 7 st. 4 covers it.
* 'Dio' is encoded as fewer than all hours; 'Nastava ili dio nastave' as any number up to all: the canton names the whole
  beside the part, so its 'Nastava' is the whole.
* **The reading decides** (`Reading`), as in BIH-0661. The text of čl. 8 st. 5 is a permission. On the `exhaustive`
  reading a vocational school may teach in a world language only so far as st. 5 allows: 'Dio' and 'uz odobrenje' would
  have no effect if more were allowed without them, and st. 5 is worded as an addition to teaching in the constituent
  peoples' languages. On the `permissive` reading st. 5 only allows, and two permissions never clash
  (`no_conflict_permissive`).
* The collision rests on the extent alone. A school that keeps a single hour, such as that of a constituent people's
  language, out of the world language stays within 'Dio' (`all_but_one_honours_both`).
* Teaching in the language of a national minority (63/08 čl. 8 st. 6) is another matter; the conduct is a world language.
* Binding force: 63/08 čl. 24. Whether the State could bind the cantons in education is a constitutional question this
  module does not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0829

/-- A school in Kanton Sarajevo. -/
structure School where
  /-- An institution of secondary vocational education (63/08 čl. 2 tač. b). -/
  vocational : Bool
  /-- Teaching hours of the year's curriculum, over all subjects and contents. -/
  hours : Nat
  /-- The Ministry agreed to the teaching in a world language (63/08 'odobrenje', KS 'saglasnost'). -/
  approved : Bool
  deriving Repr

/-- How the school teaches: the hours taught in a world language. -/
structure Teaching where
  inWorldLanguage : Nat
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

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24",
    article := article }

/-- 63/08 čl. 8 st. 5: 'Dio nastavnih predmeta i sadržaja … može se, osim na jezicima konstitutivnih naroda u BiH,
izvoditi i na nekom od svjetskih jezika uz odobrenje nadležnog ministarstva.'

Conditions encoded: a vocational institution. Exhaustive reading, compliant: no hour in a world language, or fewer than all
and with the approval. Permissive reading, allowed: the latter. -/
def frameworkLanguage : Reading → Norm School Teaching
  | .exhaustive =>
    { source := frameworkSource "čl. 8 st. 5"
      scope := fun s => s.vocational = true
      deontic := .duty fun s t =>
        t.inWorldLanguage = 0 ∨ (s.approved = true ∧ t.inWorldLanguage < s.hours) }
  | .permissive =>
    { source := frameworkSource "čl. 8 st. 5"
      scope := fun s => s.vocational = true
      deontic := .permission fun s t => s.approved = true ∧ t.inWorldLanguage < s.hours }

/-- KS čl. 7 st. 4: 'Nastava ili dio nastave može se realizirati i na stranom jeziku, uz saglasnost Ministarstva.'

Conditions encoded: a school with the Ministry's consent; the article makes no distinction by kind of school. Allowed: any
number of the hours, all included. -/
def ksLanguage : Norm School Teaching :=
  ({ source := ksSource "čl. 7 st. 4"
     applies := fun s => s.approved = true
     allows := fun s t => t.inWorldLanguage ≤ s.hours } :
    Permission School Teaching).toNorm

/-- Witness: a secondary technical school in Sarajevo with 1,000 teaching hours a year in one class, which has the
Ministry's consent to teach in English. -/
def witness : School := { vocational := true, hours := 1000, approved := true }

/-- On the exhaustive reading: the canton allows the school to teach all 1,000 hours in English, the framework law only a
part of them. Different legal orders, no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkLanguage .exhaustive) ksLanguage :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨1000⟩, Nat.le_refl 1000, by
      intro h
      cases h with
      | inl h => exact absurd h (by decide)
      | inr h => exact Nat.lt_irrefl 1000 h.2⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the permissive reading there is no conflict: two permissions never clash. -/
theorem no_conflict_permissive : ¬ GenuineConflict (frameworkLanguage .permissive) ksLanguage :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h

/-- Control: a gymnasium or a primary school is outside 63/08. -/
theorem no_collision_general :
    ¬ Collide (frameworkLanguage .exhaustive) ksLanguage { witness with vocational := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- Control: with one hour kept out of English, the framework law is honoured too. -/
theorem all_but_one_honours_both :
    (999 : Nat) ≤ witness.hours ∧ ((999 : Nat) = 0 ∨ (witness.approved = true ∧ 999 < witness.hours)) :=
  ⟨by decide, Or.inr ⟨rfl, by decide⟩⟩

end BihLaw.Findings.Bih0829
