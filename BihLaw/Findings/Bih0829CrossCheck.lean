import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0829, cross-check (MH-1146)

Second formalization, written without reading `BihLaw.Findings.Bih0829` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1146 and the texts in
`corpus/state/okvirni-zakon-o-srednjem-strucnom-obrazovanju-i-obuci-u-bosni-i-hercegovini/` and
`corpus/canton-sarajevo/zakon-o-odgoju-i-obrazovanju-u-osnovnoj-i-srednjoj-skoli-u-kantonu-sarajevo/`.

**The texts.**

* State framework law on secondary vocational education, čl. 8 st. 5: "Dio nastavnih predmeta i sadržaja,
  utvrđenih nastavnim planom i programom, može se, osim na jezicima konstitutivnih naroda u BiH, izvoditi i na
  nekom od svjetskih jezika uz odobrenje nadležnog ministarstva." St. 6: a national minority's child is taught
  "na jeziku i pismu nacionalnih manjina".
* Kanton Sarajevo, čl. 7 st. 1: teaching "u školi" is "na jednom od tri službena jezika Federacije BiH"; st. 4:
  "Nastava ili dio nastave može se realizirati i na stranom jeziku, uz saglasnost Ministarstva."

**Čl. 8 st. 5 as a limit (a reading).** Its words permit. Read *a contrario* they also limit: 'dio' of the subjects
and contents, 'nekom od svjetskih jezika' and the approval would say nothing if all subjects could be taught in
any foreign language anyway. The general framework law points the same way: "Jezici konstitutivnih naroda Bosne i
Hercegovine upotrebljavat će se u svim školama" (Okvirni zakon o osnovnom i srednjem obrazovanju, čl. 7).

**Same situation.** The state law governs the secondary technical and vocational schools, art schools and schools of
special purpose (čl. 2 tač. b); the cantonal law governs primary and secondary schools (čl. 1 st. 1 tač. a), among
them "srednja škola za stručno obrazovanje i obuku" (čl. 22 st. 2 tač. c). The state law binds the canton: "Svi
zakoni u … kantonima u Federaciji BiH … bit će usaglašeni sa odredbama ovog zakona" (čl. 24). The competent ministry
of the one is the 'Ministarstvo' of the other (čl. 8 st. 5; čl. 4 st. 2), so one approval meets both conditions.

**Priority.** Two legal orders, and neither text yields to the other: no reconciling rule applies.
-/

namespace BihLaw.Findings.Bih0829CrossCheck

open BihLaw

inductive School where
  | primary
  /-- gymnasium, or another secondary school outside čl. 2 tač. b of the state law -/
  | otherSecondary
  /-- a "srednja tehnička i stručna škola, umjetnička škola, škol[a] posebne namjene" or other school of
  čl. 2 tač. b of the state law -/
  | vocational
  deriving DecidableEq

inductive ForeignLanguage where
  /-- "nek[i] od svjetskih jezika", such as English -/
  | world
  | other
  deriving DecidableEq

structure Situation where
  school : School
  /-- teaching of a national minority's pupils in its language (state čl. 8 st. 6; cantonal čl. 10) -/
  minorityEducation : Bool
  /-- the subjects and contents the curriculum sets, counted in lessons -/
  lessons : Nat
  /-- the ministry has given its approval ("odobrenje", "saglasnost") for the teaching in question -/
  ministryApproved : Bool

/-- How the curriculum is taught: the lessons in a foreign language, and which. The rest are in the languages of
the constituent peoples. -/
structure Conduct where
  foreignLessons : Nat
  language : ForeignLanguage

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08", article }

def cantonalLaw (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- State čl. 8 st. 5, read as a limit. Conditions: a school of secondary vocational education (čl. 2 tač. b).
Content: teaching in a foreign language covers only "Dio nastavnih predmeta i sadržaja, utvrđenih nastavnim planom
i programom", is in "nekom od svjetskih jezika" and has the "odobrenje nadležnog ministarstva"; otherwise there is
none. Exception: st. 6, minority education. In force 13 August 2008 (63/08 of 5 August 2008, čl. 25). -/
def onlyPart : Norm Situation Conduct :=
  { source := stateLaw "čl. 8 st. 5"
    enacted := 20080813
    scope := fun s => s.school = .vocational
    exceptions := [{ source := stateLaw "čl. 8 st. 6", holds := fun s => s.minorityEducation = true }]
    deontic := .duty fun s c => c.foreignLessons = 0 ∨
      (c.foreignLessons < s.lessons ∧ c.language = .world ∧ s.ministryApproved = true) }

/-- Cantonal čl. 7 st. 4 with st. 1. Conditions: teaching "u školi", primary or secondary (čl. 1 st. 1 tač. a), so
any `School`; "uz saglasnost Ministarstva". Content: "Nastava ili dio nastave", all of it or a part, may be "i na
stranom jeziku", whichever. In force 19 July 2024 (27/24 of 11 July 2024, čl. 141). -/
def allOrPart : Norm Situation Conduct :=
  { source := cantonalLaw "čl. 7 st. 4"
    enacted := 20240719
    scope := fun s => s.ministryApproved = true
    deontic := .permission fun s c => c.foreignLessons ≤ s.lessons }

/-- A secondary technical school, no minority education, with a curriculum of 1000 lessons and the ministry's
approval. -/
def witness : Situation :=
  { school := .vocational, minorityEducation := false, lessons := 1000, ministryApproved := true }

theorem unsettled : ¬ Settled allOrPart onlyPart ∧ ¬ Settled onlyPart allOrPart :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever both govern and there is something to teach, the canton allows all of it in a world language and the
state law does not. -/
theorem collide_of_both (s : Situation) (ha : allOrPart.applies s) (hb : onlyPart.applies s)
    (hl : 0 < s.lessons) : Collide allOrPart onlyPart s := by
  refine ⟨ha, hb, ⟨s.lessons, .world⟩, Nat.le_refl _, ?_⟩
  intro h
  cases h with
  | inl h => exact absurd h (Nat.pos_iff_ne_zero.mp hl)
  | inr h => exact Nat.lt_irrefl _ h.1

/-- The control: a part in a world language, with approval, is lawful under the state law too. -/
theorem part_is_lawful (s : Situation) (n : Nat) (hn : n < s.lessons) (hm : s.ministryApproved = true) :
    ∀ f, onlyPart.deontic = .duty f → f s ⟨n, .world⟩ := by
  intro f hf
  cases hf
  exact Or.inr ⟨hn, rfl, hm⟩

/-- In `witness` all teaching is to be in English. The school is one of secondary vocational education, so the
state law allows only a part of the subjects in a world language; as a school of the canton with the ministry's
consent it may, by čl. 7 st. 4, hold 'nastava', not only 'dio nastave', in it. -/
theorem conflict : GenuineConflict allOrPart onlyPart :=
  ⟨witness,
    collide_of_both witness (Norm.applies_of_no_exceptions rfl rfl)
      ⟨rfl, by intro e he; simp [onlyPart] at he; subst he; simp [witness]⟩ (by decide),
    unsettled⟩

end BihLaw.Findings.Bih0829CrossCheck
