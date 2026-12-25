import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1788, cross-check (MH-1588)

Second formalization, written without reading `BihLaw.Findings.Bih1788` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text in
`corpus/fbih/zakon-o-udruzenjima-i-fondacijama/` and
`corpus/canton-sarajevo/zakon-o-studentskom-organizovanju-na-podrucju-kantona-sarajevo/`.

**The federal law** (45/02):

* čl. 11 st. 3: "Udruženje stiče svojstvo pravnog lica upisom u registar."
* čl. 26 st. 4: "Danom upisa u registar udruženje ili fondacija stiče svojstvo pravnog lica."
* čl. 26 st. 1 and 2: the register is the register of associations, kept by the Federal Ministry of Justice or, for an
  association that by its statute works in one canton, by the cantonal body.

**The cantonal law** (11/10):

* čl. 8 st. 4: "Studentska organizacija stiče svojstvo pravnog lica upisom u registar kod Ministarstva pravde i uprave
  Kantona Sarajevo i u registar kod Ministarstva obrazovanja i nauke …, nakon ispunjavanja svih uslova u skladu sa
  zakonom."
* čl. 7 st. 1 and 2, čl. 13 st. 2: student organisations are founded as the federal law and this law say, at accredited and
  licensed higher education institutions; students may found others than the representative bodies, for the
  protection of students' rights and interests.
* čl. 12 st. 2 and 5: the second register is a separate one, kept by the education ministry, with its own application and
  up to 30 days for the certificate. So there are days on which only the first entry exists.

**Readings.**

* The 'i' of čl. 8 st. 4 is cumulative: both entries are needed. Čl. 12 st. 1 says the same of starting to work.
* Čl. 2 st. 1 tač. d defines 'udruženje studenata' as an association entered in the prescribed records ('upisano u
  propisane evidencije'). Čl. 8 st. 4 speaks of the 'studentska organizacija' that is still to be entered, so
  the missing second entry cannot take the organisation out of čl. 8 st. 4: the paragraph would then never apply.
* Student parliaments and councils (čl. 13 st. 1 tač. b, c) need not be associations; `udruzenje` keeps them out.

**Priority.** The canton and the Federation are two legal orders. Čl. 6 of the cantonal law applies the federal law
"ukoliko ovim zakonom nije drugačije određeno": the cantonal law puts itself first. It is encoded as `overrides`, which
has no effect across legal orders; the federal law contains no clause by which it yields to a cantonal law.
-/

namespace BihLaw.Findings.Bih1788CrossCheck

open BihLaw

/-- One organisation on one day. -/
structure Situation where
  /-- an association founded under the federal law (čl. 2 st. 1, čl. 11) -/
  udruzenje : Bool
  /-- a student organisation: founded by students at an accredited and licensed institution of Kanton Sarajevo, for the
  purposes of čl. 13 st. 2 (cantonal čl. 7 st. 2, čl. 13) -/
  studentskaOrganizacija : Bool
  /-- entered in the register of associations at the canton's Ministry of Justice and Administration -/
  upisPravda : Bool
  /-- entered in the register of associations at the Federal Ministry of Justice -/
  upisFederalno : Bool
  /-- entered in the Register of student organisations at the canton's education ministry -/
  upisObrazovanje : Bool
  /-- the other conditions of the law are met (čl. 8 st. 4 'nakon ispunjavanja svih uslova u skladu sa zakonom') -/
  ostaliUslovi : Bool

/-- How the organisation is treated in legal dealings. -/
inductive Status where
  | pravnoLice
  | nijePravnoLice
  deriving Repr, DecidableEq

def federalSource : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o udruženjima i fondacijama"
    gazette := "Službene novine Federacije BiH 45/02"
    article := "čl. 26 st. 4, čl. 11 st. 3" }

def cantonalSource : Source :=
  { jurisdiction := .canton "Sarajevo"
    rank := .law
    act := "Zakon o studentskom organizovanju na području Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 11/10"
    article := "čl. 8 st. 4" }

/-- Federal čl. 26 st. 4 with čl. 11 st. 3: an association entered in the register of associations (whichever body keeps
it, čl. 26 st. 2) is a legal person from the day of entry. -/
def federal : Norm Situation Status :=
  { source := federalSource
    enacted := 20020928
    scope := fun s => s.udruzenje = true ∧ (s.upisPravda = true ∨ s.upisFederalno = true)
    deontic := .duty fun _ c => c = .pravnoLice }

/-- Cantonal čl. 8 st. 4: a student organisation is a legal person when, and only when, it is entered in both registers
and the other conditions are met. -/
def cantonal : Norm Situation Status :=
  { source := cantonalSource
    enacted := 20100515
    scope := fun s => s.studentskaOrganizacija = true
    overrides := fun src => src.act = federalSource.act
    deontic := .duty fun s c =>
      c = .pravnoLice ↔ s.upisPravda = true ∧ s.upisObrazovanje = true ∧ s.ostaliUslovi = true }

/-- A students' association at a faculty in Sarajevo, entered at the Ministry of Justice and Administration; its
application to the education ministry is still pending. -/
def witness : Situation :=
  { udruzenje := true
    studentskaOrganizacija := true
    upisPravda := true
    upisFederalno := false
    upisObrazovanje := false
    ostaliUslovi := true }

/-- **The conflict.** In `witness` the association is in the register of associations, so federal čl. 26 st. 4 makes it a
legal person. It is a student organisation without the second entry, so cantonal čl. 8 st. 4 does not. It cannot be
treated as both. -/
theorem conflict : GenuineConflict federal cantonal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [federal, cantonal, federalSource, cantonalSource]) (fun h => h) (fun h => h)⟩
  intro c ⟨hf, hk⟩
  have h := hk.1 hf
  simp [witness] at h

/-- Control: once both entries are made and the conditions are met, nothing collides. -/
theorem no_collision_once_in_both (s : Situation) (h1 : s.upisPravda = true) (h2 : s.upisObrazovanje = true)
    (h3 : s.ostaliUslovi = true) : ¬ Collide federal cantonal s := by
  intro ⟨_, _, h⟩
  exact h .pravnoLice ⟨rfl, ⟨fun _ => ⟨h1, h2, h3⟩, fun _ => rfl⟩⟩

end BihLaw.Findings.Bih1788CrossCheck
