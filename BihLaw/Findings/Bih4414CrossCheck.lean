import BihLaw.Defeasible

/-!
# BIH-4414, cross-check (MH-3972)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o socijalnoj skrbi of Kanton 10 (5/98, 6/23), čl. 1–105, 231–243;
Zakon o osnovama socijalne zaštite … of the Federation (36/99 with its amendments), čl. 1–53, 97–109.

**Claim.** The care allowance of an elderly person, when the household's income for the maintenance aid is worked out:
counted (cantonal čl. 24) against not counted (federal čl. 27 st. 3).

## Readings

* *Whose allowance cantonal čl. 24 st. 2 leaves out.* '… te osobna invalidnina, dodatak za njegu i pomoć druge osobe i
  ortopedski dodatak osobe s invaliditetom i osobe ometene u tjelesnom i duševnom razvoju sukladno važećem federalnom
  zakonu …'. `conflict` takes 'osobe s invaliditetom …' with all three benefits: these are the three benefits a
  federal law gives persons with disabilities. Then the allowance for old age (federal čl. 26 st. 1; cantonal čl. 50) is
  not in the list and falls under st. 1.
* *The other reading.* The genitive may belong to the last benefit alone; then every 'dodatak za njegu i pomoć druge
  osobe' is left out and nothing collides (`no_collision_if_all_allowances`). The names do not decide: the canton calls
  its own benefit 'doplatak za pomoć i njegu' in čl. 16 and 50, but 'dodatak za pomoć i njegu' in čl. 52. Nor do the
  words 'sukladno važećem federalnom zakonu iz oblasti socijalne skrbi': the allowance for old age is in such a law too.
  The text leaves this open.
* *To whom federal čl. 27 st. 3 speaks.* St. 1 has the canton lay down which income counts; st. 3 says what is not
  counted 'kod utvrđivanja prihoda domaćinstva', so it binds whoever works the income out.
-/

namespace BihLaw.Findings.Bih4414CrossCheck

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi",
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article }

def fed (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom",
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article }

/-- One benefit received in a household whose income is being worked out. -/
structure Primanje where
  /-- The income is worked out for the maintenance aid (federal čl. 25, 27 st. 1; cantonal čl. 19, 20 st. 3). -/
  zaPomocZaUzdrzavanje : Bool
  /-- It is a money benefit for care by another person (federal čl. 21 tač. 2, čl. 26, 27 st. 3). -/
  naknadaZaNjegu : Bool
  /-- It is given to a person with a disability, or hindered in development, as such, under the federal law. -/
  osobeSInvaliditetom : Bool
  /-- It is another receipt listed in cantonal čl. 24 st. 2. -/
  drugoIzStava2 : Bool

/-- Cantonal čl. 24 st. 2, with 'osobe s invaliditetom …' taken with all three benefits. -/
def izuzeto : Exception Primanje :=
  { source := k10 "čl. 24 st. 2",
    holds := fun s => s.drugoIzStava2 = true ∨ (s.naknadaZaNjegu = true ∧ s.osobeSInvaliditetom = true) }

/-- Cantonal čl. 24 st. 1: "Prihodima u smislu odredaba ovog Zakona smatraju se sva financijska i materijalna sredstva
koja samac ili obitelj ostvari po osnovu rada, mirovine, …, prihoda od imovine ili na drugi način." The conduct is
whether the benefit is counted. -/
def uracunaj : Norm Primanje Bool :=
  { source := k10 "čl. 24 st. 1", scope := fun s => s.zaPomocZaUzdrzavanje = true, exceptions := [izuzeto],
    deontic := .duty fun _ c => c = true }

/-- Federal čl. 27 st. 3: "Kod utvrđivanja prihoda domaćinstva, u smislu stava 1. ovog člana, ne uzimaju se u obzir
prihodi ostvareni na ime novčane naknade, odnosno invalidnine za oštećenje organizma, novčane naknade za pomoć i njegu od
strane drugog lica, dodatka na djecu i stipendije učenika i studenata." -/
def neUzimaj : Norm Primanje Bool :=
  { source := fed "čl. 27 st. 3",
    scope := fun s => s.zaPomocZaUzdrzavanje = true ∧ s.naknadaZaNjegu = true,
    deontic := .duty fun _ c => c = false }

def witness : Primanje :=
  { zaPomocZaUzdrzavanje := true, naknadaZaNjegu := true, osobeSInvaliditetom := false, drugoIzStava2 := false }

/-- A frail person of 72 receives the care allowance for old age; the spouse asks for the maintenance aid. The cantonal
rule counts the allowance, the federal rule leaves it out. Rests on the first reading of čl. 24 st. 2. -/
theorem conflict : GenuineConflict uracunaj neUzimaj := by
  refine ⟨witness, ⟨⟨by simp [uracunaj, witness], by simp [uracunaj, izuzeto, witness]⟩,
    ⟨by simp [neUzimaj, witness], by simp [neUzimaj]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [uracunaj, neUzimaj, k10, fed]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  rw [h1] at h2
  cases h2

/-- Cantonal čl. 24 st. 2 if it leaves out every allowance for care by another person. -/
def izuzetoSvako : Exception Primanje :=
  { source := k10 "čl. 24 st. 2", holds := fun s => s.drugoIzStava2 = true ∨ s.naknadaZaNjegu = true }

def uracunajOsimNjege : Norm Primanje Bool :=
  { uracunaj with exceptions := [izuzetoSvako] }

theorem no_collision_if_all_allowances (s : Primanje) : ¬ Collide uracunajOsimNjege neUzimaj s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 izuzetoSvako (List.mem_cons_self ..) (Or.inr hb.1.2)

end BihLaw.Findings.Bih4414CrossCheck
