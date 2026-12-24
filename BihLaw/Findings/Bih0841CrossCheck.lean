import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0841, cross-check (MH-1149)

Second formalization, written without reading `BihLaw.Findings.Bih0841` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1149 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/` (Službene novine Kantona Sarajevo 36/22, 28/25).

**The texts.**

* Framework law čl. 16 st. 1: "Odgovornost za akademska pitanja u visokoškolskoj ustanovi ima senat kao najviše akademsko tijelo
  koje čine predstavnici akademskog osoblja i studenata."; st. 5: "Broj članova, sastav i način rada senata utvrđuju se
  statutom visokoškolske ustanove."
* Cantonal law čl. 60 st. 4: "U sastav senata univerziteta mogu ući i rukovodioci nastavnih baza u skladu sa odlukom senata i
  ugovorom iz člana 86. stav (6) ovog zakona."
* Cantonal law čl. 3 tač. c: academic staff are "lica koja su izabrana u akademska zvanja i učestvuju ili su angažovana u
  nastavnom, umjetničkom, naučnoistraživačkom ili umjetničkoistraživačkom radu na akreditovanoj visokoškolskoj ustanovi".
* Cantonal law čl. 86 st. 3: teaching bases are "obrazovne i druge ustanove" that have been given that status.
* Framework law čl. 63 st. 1: "… kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona
  …"; st. 2 leaves to the cantons only "pitanja … koja nisu regulirana ovim zakonom". So the framework law binds the
  canton's, and as the two are laws of different legal orders with no clause yielding, nothing reconciles them.
* Framework law čl. 65: it does not apply to "teološke fakultete, visoke teološke škole i akademije" (an exception to
  each of its norms below). The cantonal law has no such clause (čl. 170 only keeps the faculties' legal personality).

**Readings.**

* 'Koje čine' names all who make up the senate: representatives of the academic staff and of the students. St. 5 leaves the
  composition to the statute, within st. 1; it does not let another law add a third group.
* The framework law does not define academic staff; it speaks of them as those elected to a title (čl. 28, 29, 33, 34), as
  does cantonal čl. 3 tač. c.
* The head of a teaching base enters the senate by that office. The head may also hold an academic title and be engaged
  at the university (cantonal čl. 132 st. 3), and may then be chosen to represent its staff: no clash there. Čl. 60 st. 4
  does not ask for it, and the clash is over a head who represents neither group.
* The cantonal conditions (a university, the senate's decision, the contract of čl. 86 st. 6) are all in the scope.

**The witness.** The director of a company that is a teaching base of a university of the canton, with no academic title,
whom the senate's decision and the contract admit to the senate.
-/

namespace BihLaw.Findings.Bih0841CrossCheck

open BihLaw

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

inductive Institution where
  | university
  /-- 'visoka škola' -/
  | college
  deriving DecidableEq, Repr

/-- A person considered for a seat in the senate of a higher education institution. -/
structure Situation where
  institution : Institution
  /-- chosen as a representative of the institution's academic staff -/
  representsStaff : Bool
  /-- chosen as a representative of its students -/
  representsStudents : Bool
  /-- 'rukovodilac nastavne baze' -/
  headsTeachingBase : Bool
  /-- the senate decided to admit the heads of teaching bases -/
  senateDecision : Bool
  /-- the contract of cantonal čl. 86 st. 6 with the base provides for it -/
  contract : Bool
  /-- the institution is one the canton's law governs (čl. 1) -/
  inCanton : Bool
  /-- a theological faculty, school or academy -/
  theological : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | seat
  | noSeat
  deriving DecidableEq, Repr

/-- Framework law čl. 16 st. 1: the senate is made up of representatives of the academic staff and of the students, so whoever
is neither has no seat. Exception: čl. 65 (theological institutions). -/
def stateSenate : Norm Situation Conduct where
  source := stateSrc "čl. 16 st. 1"
  enacted := 20070815
  scope _ := True
  exceptions := [{ source := stateSrc "čl. 65", holds := fun s => s.theological = true }]
  deontic := .duty fun s c => c = .seat → s.representsStaff = true ∨ s.representsStudents = true

/-- Cantonal law čl. 60 st. 4: the heads of teaching bases may enter the senate of a university, in line with the senate's
decision and the contract of čl. 86 st. 6. -/
def cantonBaseHeads : Norm Situation Conduct where
  source := cantonSrc "čl. 60 st. 4"
  enacted := 20220916
  scope s := s.inCanton = true ∧ s.institution = .university ∧ s.headsTeachingBase = true ∧
    s.senateDecision = true ∧ s.contract = true
  deontic := .permission fun _ c => c = .seat

def baseHead : Situation :=
  { institution := .university, representsStaff := false, representsStudents := false, headsTeachingBase := true
    senateDecision := true, contract := true, inCanton := true, theological := false }

/-- The director of a company that is a teaching base, no member of the academic staff, admitted by the senate's decision and
the contract: the canton allows the seat, the framework law keeps it for representatives of staff and students. -/
theorem conflict : GenuineConflict cantonBaseHeads stateSenate := by
  refine ⟨baseHead, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, ⟨trivial, ?_⟩, .seat, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [cantonBaseHeads, stateSenate, stateSrc, cantonSrc]) (fun h => h) (fun h => h)⟩
  · simp [stateSenate, baseHead]
  · intro h
    cases h rfl with
    | inl h => cases h
    | inr h => cases h

/-- No clash over a head who also represents the academic staff or the students. -/
theorem no_clash_of_representative (s : Situation) (h : s.representsStaff = true ∨ s.representsStudents = true) :
    ¬ Collide cantonBaseHeads stateSenate s := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih0841CrossCheck
