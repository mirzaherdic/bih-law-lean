import BihLaw.Defeasible

/-!
# BIH-4415, cross-check (MH-3972)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o socijalnoj skrbi of Kanton 10 (5/98, 6/23), čl. 1–105, 231–243;
Zakon o osnovama socijalne zaštite … of the Federation (36/99 with its amendments), čl. 1–53, 97–109.

**Claim.** Training for life and work of an adult of 42 disabled at 41, or of a child who would need more than four
years: no right (cantonal čl. 69) against a right (federal čl. 29 st. 1).

## Readings

* *One right.* Both laws name 'osposobljavanje za (samostalan) život i rad', both as a right of social protection
  (cantonal čl. 16, federal čl. 19 st. 1 tač. 2), and cantonal čl. 74 st. 1 speaks of persons trained 'u skladu s ovim i
  federalnim zakonom'.
* *No right outside the conditions.* Čl. 69 gives the right 'ako su ispunjeni slijedeći uvjeti' and 'a najkasnije do
  navršenih 40 godina života'. Whoever does not meet them is refused.
* *'Najkasnije do navršenih 40 godina'* may mean when the right is exercised or when the disability arose. The adult of
  the claim is past the limit on either reading.
* *Age in the federal law.* Čl. 29 st. 1 asks whether the person can be trained 'prema psihofizičkim sposobnostima i
  godinama života'. This is a question about the person. If it let a canton draw a fixed line at 40, nothing would
  collide for the adult (`no_collision_if_age_line`). Čl. 19 st. 2 leaves to the canton only conditions the law does not
  itself lay down. `conflict_child` does not depend on this: čl. 29 says nothing of how long the training takes.
* *Cantonal čl. 69 st. 2* lets a child use the right until 26 or 29. It says until when, not that the four years of
  st. 1 do not count.
-/

namespace BihLaw.Findings.Bih4415CrossCheck

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi",
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article }

def fed (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom",
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article }

inductive Odluka where
  | priznato
  | odbijeno
  deriving DecidableEq, Repr

/-- A person who asks for training for life and work. -/
structure Osoba where
  /-- Citizen of BiH (cantonal čl. 15 st. 1; federal čl. 7 st. 4). -/
  drzavljanin : Bool
  /-- Residence in the canton before the request (cantonal čl. 15 st. 1). -/
  prebivaliste : Bool
  /-- Convicted of a crime named in federal čl. 7 st. 1. -/
  osudjen : Bool
  /-- Uses or can use the same right under other rules (federal čl. 7 st. 2). -/
  istoPravoDrugdje : Bool
  godine : Nat
  /-- A child hindered in development, or an adult with reduced abilities (federal čl. 29 st. 1). -/
  ometenost : Bool
  /-- Age at which the disability arose. -/
  godineNastanka : Nat
  /-- Can be trained for work, given abilities and age, as the expert body finds (federal čl. 24, 29 st. 1; cantonal
  čl. 69 st. 1 second item, čl. 70). -/
  mozeSeOsposobiti : Bool
  /-- Can have the right on another ground (federal čl. 29 st. 1; cantonal čl. 69 st. 3). -/
  drugiOsnov : Bool
  /-- Has finished primary school (cantonal čl. 69 st. 1 first item). -/
  zavrsioOsnovnu : Bool
  /-- Years the training is likely to take (cantonal čl. 69 st. 1 third item). -/
  trajanje : Nat

/-- Federal čl. 7 st. 1, 2 and 4: persons convicted of the named crimes, persons who use or can use the same right
under other rules, and persons who are not citizens cannot exercise the rights of the law. -/
def iskljuceni : Exception Osoba :=
  { source := fed "čl. 7 st. 1, 2, 4",
    holds := fun s => s.osudjen = true ∨ s.istoPravoDrugdje = true ∨ s.drzavljanin = false }

/-- Cantonal čl. 69 st. 3: "Pravo na osposobljavanje za život i rad imaju i odrasle osobe koje to pravo nisu mogle
ostvariti u skladu sa stavkom 2.ovog članka ili kod kojih je onesposobljenost nastupila poslije 26 godina života, ako to
pravo ne mogu ostvariti po nekom drugom osnovu a najkasnije do navršenih 40 godina života." An adult past 40 whose
disability arose past 40 has no right, whichever age the limit speaks of. -/
def odbijanjeOdraslom : Norm Osoba Odluka :=
  { source := k10 "čl. 69 st. 3",
    scope := fun s => s.drzavljanin = true ∧ s.prebivaliste = true ∧ s.ometenost = true ∧ 40 < s.godine ∧
      40 < s.godineNastanka,
    deontic := .duty fun _ o => o = .odbijeno }

/-- Cantonal čl. 69 st. 1: "Djeca ometena u psihičkom ili fizičkom razvoju sa navršenih 15 godina, odnosno 18 godina
života ostvaruju pravo na školovanje i osposobljavanje za samostalni život i rad kroz redovne srednje škole ili srednje
škole specijalnog tipa …, ako su ispunjeni slijedeći uvjeti: - daje dijete završilo osnovno obrazovanje; - da postoji
vjerojatnost da se dijete … može primjenom ovog prava osposobiti za samostalan život i rad; - da postoji vjerojatnost
da se osposobljavanje djeteta može postići u trajanju od četiri godine." -/
def odbijanjeDjetetu : Norm Osoba Odluka :=
  { source := k10 "čl. 69 st. 1",
    scope := fun s => s.drzavljanin = true ∧ s.prebivaliste = true ∧ s.ometenost = true ∧ 15 ≤ s.godine ∧
      s.godine < 18 ∧ (s.zavrsioOsnovnu = false ∨ s.mozeSeOsposobiti = false ∨ 4 < s.trajanje),
    deontic := .duty fun _ o => o = .odbijeno }

/-- Federal čl. 29 st. 1: "Osposobljavanje za život i rad ostvaruju djeca ometena u psihofizičkom razvoju i odrasla lica
sa umanjenim psihofizičkim sposobnostima bez obzira na uzrok nastanka invalidnosti odnosno radne sposobnosti, ako to
pravo ne mogu ostvariti po nekom drugom osnovu, a koja se prema psihofizičkim sposobnostima i godinama života, mogu
osposobiti za rad." -/
def pravo : Norm Osoba Odluka :=
  { source := fed "čl. 29 st. 1",
    scope := fun s => s.ometenost = true ∧ s.drugiOsnov = false ∧ s.mozeSeOsposobiti = true,
    exceptions := [iskljuceni],
    deontic := .permission fun _ o => o = .priznato }

def odrasli : Osoba :=
  { drzavljanin := true, prebivaliste := true, osudjen := false, istoPravoDrugdje := false, godine := 42,
    ometenost := true, godineNastanka := 41, mozeSeOsposobiti := true, drugiOsnov := false, zavrsioOsnovnu := true,
    trajanje := 2 }

def dijete : Osoba :=
  { odrasli with godine := 16, godineNastanka := 0, trajanje := 5 }

/-- A person of 42, never insured, lost part of their abilities at 41 and can be trained for other work in two years.
The cantonal limit of 40 has passed; the federal law gives the right. -/
theorem conflict : GenuineConflict pravo odbijanjeOdraslom := by
  refine ⟨odrasli, ⟨⟨by simp [pravo, odrasli], by simp [pravo, iskljuceni, odrasli]⟩,
    ⟨by simp [odbijanjeOdraslom, odrasli], by simp [odbijanjeOdraslom]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [pravo, odbijanjeOdraslom, k10, fed]) (fun h => h) (fun h => h)⟩
  exact ⟨.priznato, rfl, by simp⟩

/-- A child of 16 who finished primary school can be trained for work, but in five years. The canton asks for a likely
four; the federal law does not limit the time. -/
theorem conflict_child : GenuineConflict pravo odbijanjeDjetetu := by
  refine ⟨dijete, ⟨⟨by simp [pravo, dijete, odrasli], by simp [pravo, iskljuceni, dijete, odrasli]⟩,
    ⟨by simp [odbijanjeDjetetu, dijete, odrasli], by simp [odbijanjeDjetetu]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [pravo, odbijanjeDjetetu, k10, fed]) (fun h => h) (fun h => h)⟩
  exact ⟨.priznato, rfl, by simp⟩

/-- The federal right if 'godinama života' takes in a cantonal line at 40. -/
def pravoUzGranicu : Norm Osoba Odluka :=
  { pravo with scope := fun s => pravo.scope s ∧ s.godine ≤ 40 }

theorem no_collision_if_age_line (s : Osoba) : ¬ Collide pravoUzGranicu odbijanjeOdraslom s := by
  intro ⟨ha, hb, _⟩
  exact absurd ha.1.2 (Nat.not_le_of_lt hb.1.2.2.2.1)

end BihLaw.Findings.Bih4415CrossCheck
