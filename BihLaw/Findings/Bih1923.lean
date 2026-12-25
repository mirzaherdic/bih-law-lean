import BihLaw.Defeasible

/-!
# BIH-1923 (rejected): the register of facsimiles kept by the ministry of justice of Zapadnohercegovački kanton: horizontal A-3 book (FBiH Pravilnik o kancelarijskom poslovanju čl. 61 st. 4) vs form 14 in vertical A-4 (ŽZH Pravilnik o uredskom poslovanju čl. 98 st. 1 tač. d)

Formalized in MH-1398. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

**Why it is rejected: the canton's own form 14 is an A-3 form.** Cantonal čl. 68 st. 4 has the register kept 'na obrascu broj 14'. That form is in the annex, which
is a part of the rulebook (čl. 100). It was read in the source PDF of the act (PDF page 47, gazette page 55; the annex is not yet in the corpus, MH-1739):
the title page 'KNJIGA EVIDENCIJE IZRAĐENIH FAKSIMILA' is marked 'Format A - 3' and is drawn lying down. The federal form 14 has the same title, the same five
columns and the same mark 'Format A - 3' (source PDF, pages 59 and 60). A ministry that keeps the register on the canton's form as printed keeps it as the federal rulebook asks.

**What remains is a defect inside the cantonal rulebook**: čl. 98 st. 1 tač. d puts form 14 among the vertical A-4 forms against the form itself
(`form_against_98`). Tač. d and e also give form 15 two formats (BIH-1914), so the list is unreliable where it departs from the annex. Read alone, tač. d would
collide with the federal rule (`conflict_if_98_alone`), but it cannot be said to be the canton's rule for this register while its own form says the opposite.
The comparison of all forms with čl. 98, and the candidate for the internal contradiction, belong to MH-1739.
-/

namespace BihLaw.Findings.Bih1923

open BihLaw

/-- The register the cantonal ministry competent for administration keeps of the facsimiles made in the canton (federal čl. 61 st. 3,
cantonal čl. 68 st. 2). One situation: the ministry opens the book. -/
abbrev Register := Unit

inductive Size where
  | a3
  | a4
  deriving Repr, DecidableEq

/-- The book's format. -/
structure Format where
  size : Size
  horizontal : Bool
  deriving Repr, DecidableEq

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 61 st. 4: "Evidencije iz st. (2) i (3) ovog člana vode se u obliku vodoravne knjige A-3 formata, uvezane u tvrde korice, čiji se izgled i
sadržaj nalaze na Obrascu broj 14." Also čl. 92 st. 1 tač. b. -/
def fbihBook : Norm Register Format :=
  { source := fbih "čl. 61 st. 4"
    enacted := 20191228
    scope := fun _ => True
    deontic := .duty fun _ c => c = ⟨.a3, true⟩ }

/-- Cantonal čl. 68 st. 4: "Knjiga evidencije o izrađenim faksimilima vodi se na obrascu broj 14.", with form 14 as printed: 'Format A - 3', lying down. -/
def cantonForm14 : Norm Register Format :=
  { source := canton "čl. 68 st. 4, čl. 100, obrazac broj 14"
    enacted := 20210214
    scope := fun _ => True
    deontic := .duty fun _ c => c = ⟨.a3, true⟩ }

/-- Cantonal čl. 98 st. 1 tač. d: "obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu A-4". -/
def canton98 : Norm Register Format :=
  { source := canton "čl. 98 st. 1 tač. d"
    enacted := 20210214
    scope := fun _ => True
    deontic := .duty fun _ c => c = ⟨.a4, false⟩ }

/-- **The rejection**: a book on the canton's form as printed meets the federal rule. -/
theorem not_genuine : ¬ GenuineConflict fbihBook cantonForm14 :=
  fun ⟨_, hc, _⟩ => hc.2.2 ⟨.a3, true⟩ ⟨rfl, rfl⟩

/-- The contradiction inside the cantonal rulebook, between its form and čl. 98. -/
theorem form_against_98 : GenuineConflict cantonForm14 canton98 := by
  refine ⟨(), ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c ⟨h1, h2⟩
  exact absurd (h1.symm.trans h2) (by decide)

/-- Čl. 98 st. 1 tač. d taken alone, as the candidate read it. -/
theorem conflict_if_98_alone : GenuineConflict fbihBook canton98 := by
  refine ⟨(), ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact absurd (h1.symm.trans h2) (by decide)

end BihLaw.Findings.Bih1923
