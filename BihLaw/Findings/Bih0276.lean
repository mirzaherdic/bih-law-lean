import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0276: re-election of a lektor at a university in Unsko-sanski kanton: elected for five years 'with re-election without limit' (Zakon o visokom obrazovanju na području Unsko-sanskog kantona čl. 96 st. 1 tač. e) vs 'bez mogućnosti reizbora' (Okvirni zakon o visokom obrazovanju čl. 33 st. 1)

Formalized in MH-633, in the shape of the certified BIH-0324 (Republika Srpska).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 33 st. 1: 'Period na
koji se bira akademsko osoblje na univerzitetu je: … lektor na period od pet godina bez mogućnosti reizbora;'. čl. 28: the
minimum condition for a lektor is 'stepen drugog ciklusa (magisterij)'. čl. 63 st. 1: 'Zakoni Republike Srpske i
kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona …'; st. 2 leaves to them only
'Sva pitanja iz oblasti visokog obrazovanja koja nisu regulirana ovim zakonom'.

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24, published
18. 9. 2024, in force on the eighth day, čl. 145), čl. 96 st. 1: 'Period na koji se bira akademsko osoblje na
univerzitetu je: … e) lektor – na period od pet godina s mogućnošću ponovnog izbora bez ograničavanja broja izbora;'.
čl. 91 st. 1 tač. c: a lektor needs 'završen drugi ciklus studija, odnosno naučni stepen magistra nauka' (the same
minimum as the framework). čl. 79 st. 2 tač. h: the senate elects the academic staff. čl. 1 st. 2: the act sets its
principles and standards 'u skladu sa relevantnim odredbama i principima Okvirnog zakona'. Transitional čl. 139: st. 1
keeps titles held on entry into force until their terms end; st. 2 lets elections already begun finish under the
earlier rules (an `Exception` of the cantonal permission); st. 4–6 concern re-elections under an authentic
interpretation of the earlier law, not a lektor first elected under 26/24.

Modelling choices.
* Situation: a lektor of a university in the canton whose term ends and who stands for election to the same title: the
  number of earlier elections to it (`elections`) and whether the election was begun under the earlier law
  (`begunUnderEarlierLaw`).
* Conduct: whether the senate re-elects him to the title (`Bool`).
* The cantonal norm is a permission ('s mogućnošću ponovnog izbora bez ograničavanja broja izbora'); the framework's
  'bez mogućnosti reizbora' is a prohibition, as BIH-0324 reads it (certified twice).
* Reading: čl. 33 st. 1 fixes the terms and re-election itself; it is not left to cantonal law as a minimum (čl. 63 st. 2
  leaves to the cantons only what the framework does not regulate).
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a constitutional
  question this module does not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0276

/-- A lektor of a university in Unsko-sanski kanton whose term ends and who stands for election to the same title. -/
structure Candidate where
  /-- How many times he has been elected lektor so far. -/
  elections : Nat
  /-- The election procedure was begun under the rules in force before 26/24 (čl. 139 st. 2). -/
  begunUnderEarlierLaw : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- Framework čl. 33 st. 1, indent 3: 'lektor na period od pet godina bez mogućnosti reizbora'.

Conditions encoded: a lektor at a university who has been elected to the title before. Compliant: he is not
re-elected. -/
def frameworkLector : Norm Candidate Bool :=
  { source := frameworkSource "čl. 33 st. 1"
    scope := fun c => 1 ≤ c.elections
    deontic := .duty fun _ reelected => reelected = false }

/-- USK čl. 139 st. 2: 'Započeti izbor u zvanje nastavnika, saradnika i profesora emeritusa prema propisima koji su
važili do dana stupanja na snagu ovog Zakona okončat će se prema tim propisima …'. -/
def begunEarlier : Exception Candidate :=
  { source := uskSource "čl. 139 st. 2"
    holds := fun c => c.begunUnderEarlierLaw = true }

/-- USK čl. 96 st. 1 tač. e: 'lektor – na period od pet godina s mogućnošću ponovnog izbora bez ograničavanja broja
izbora'.

Conditions encoded: a lektor elected to the title before (any number of times). Exception: an election begun under
the earlier law (čl. 139 st. 2). Allowed: re-election. -/
def uskLector : Norm Candidate Bool :=
  { source := uskSource "čl. 96 st. 1 tač. e"
    scope := fun c => 1 ≤ c.elections
    exceptions := [begunEarlier]
    deontic := .permission fun _ reelected => reelected = true }

/-- Witness: a lektor for English at a faculty of the University of Bihać, first elected under 26/24 in 2025 for five
years; in 2030 his term ends and he applies in the competition for the same title. -/
def witness : Candidate := { elections := 1, begunUnderEarlierLaw := false }

theorem usk_applies : uskLector.applies witness := by
  refine ⟨show 1 ≤ 1 by decide, ?_⟩
  intro e he
  simp only [uskLector, List.mem_singleton] at he
  subst he
  simp [begunEarlier, witness]

/-- In the witness both norms govern: the cantonal law allows his re-election (without limit), the framework forbids
any re-election of a lektor. The re-election the cantonal law allows is conduct the framework makes unlawful.
Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkLector uskLector :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show 1 ≤ 1 by decide), usk_applies, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same at any later election: a lektor elected three times, whom the cantonal law lets the senate elect a
fourth time. -/
theorem conflict_third :
    GenuineConflictAt frameworkLector uskLector { witness with elections := 3 } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (show 1 ≤ 3 by decide),
    ⟨show 1 ≤ 3 by decide, by
      intro e he
      simp only [uskLector, List.mem_singleton] at he
      subst he
      simp [begunEarlier, witness]⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the first election of a lektor is under neither re-election rule. -/
theorem no_collision_first : ¬ Collide frameworkLector uskLector { witness with elections := 0 } := by
  intro ⟨⟨h, _⟩, _⟩
  exact absurd h (show ¬ 1 ≤ 0 by decide)

/-- Control: an election begun under the earlier law is outside the cantonal permission (čl. 139 st. 2). -/
theorem no_collision_begunEarlier :
    ¬ Collide frameworkLector uskLector { witness with begunUnderEarlierLaw := true } :=
  not_collide_of_defeated_right ⟨begunEarlier, by simp [uskLector], rfl⟩

end BihLaw.Findings.Bih0276
