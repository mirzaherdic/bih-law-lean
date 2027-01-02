import BihLaw.Defeasible

/-!
# BIH-0865, cross-check (MH-3693)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Okvirni zakon o srednjem stručnom obrazovanju i obuci u BiH (63/08), čl.
1–3, 6–8, 10, 11, 24, 25; of Kanton 10: Zakon o srednjem školstvu (12/04, 12/08), čl. 1–3, 21–24, 86–91; Pravilnik o
polaganju mature i završnog ispita (7/05, 5/11, 10/17, 12/17), čl. 1–3, 12–15.

**Claim.** A pupil of a vocational or art school with excellent success throughout is exempt from the final exam
(cantonal čl. 90 st. 4) against education that ends by taking it (state čl. 11 st. 2).

## Readings

* *State čl. 11 st. 2* has no exception: 'završavaju se polaganjem završnog ispita/mature'. It covers technical,
  vocational and art schools (čl. 2 tač. b), so the cantonal 'strukovna i umjetnička škola' (čl. 22 st. 3, 90 st. 3). The
  gymnasium pupil of cantonal čl. 90 st. 2 is outside it (`no_collision_gymnasium`).
* *St. 3* leaves 'pravila i procedure ocjenjivanja i ispitivanja' to the educational authorities. These are rules on
  how pupils are graded and examined, in line with the Agency's standards; that there is an exam is fixed by st. 2.
  If such a rule could also drop the exam, nothing would collide (`no_collision_if_rules_may_exempt`). An inference.
* *The rulebook* (čl. 14) asks in addition for an excellent final paper. It cannot take away from the law's exemption,
  and the witness meets it too, so the result does not depend on it. The final paper is no exam: čl. 3 makes it a
  condition for taking the exam in four-year schools.
* *Čl. 24* ordered the cantons to align their laws; it does not repeal them.
-/

namespace BihLaw.Findings.Bih0865CrossCheck

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08", article }

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o srednjem školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article }

inductive Skola where
  | gimnazija
  /-- 'tehničke, industrijske, obrtničke i druge' (cantonal čl. 22 st. 3) -/
  | strukovna
  | umjetnicka
  deriving DecidableEq, Repr

/-- A pupil of a secondary school in Kanton 10 at the end of the last grade. -/
structure Ucenik where
  skola : Skola
  /-- 'tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh' (cantonal čl. 90 st. 4) -/
  odlicanCijelo : Bool
  /-- The final paper, and in craft schools practical teaching, graded excellent (rulebook čl. 14). -/
  odlicanRad : Bool

/-- How the education ends. -/
inductive Zavrsetak where
  | polozenIspit
  | bezIspita
  deriving DecidableEq, Repr

/-- State čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature."; čl. 2 tač.
b: "… srednja škola organizirana kao srednja tehnička i stručna škola, umjetnička škola, …". -/
def ispitObavezan : Norm Ucenik Zavrsetak :=
  { source := okvirni "čl. 11 st. 2; čl. 2 tač. b",
    scope := fun s => s.skola = .strukovna ∨ s.skola = .umjetnicka,
    deontic := .duty fun _ z => z = .polozenIspit }

/-- Cantonal čl. 90 st. 4: "Učenik koji je tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh oslobađa se
polaganja mature, odnosno završnog ispita."; st. 2 and 3: the matura is the gymnasium's, the final exam that of the
vocational and art school. -/
def oslobodjen : Norm Ucenik Zavrsetak :=
  { source := k10 "čl. 90 st. 3, 4",
    scope := fun s => s.odlicanCijelo = true,
    deontic := .permission fun _ z => z = .bezIspita }

def witness : Ucenik := { skola := .strukovna, odlicanCijelo := true, odlicanRad := true }

/-- A pupil of a four-year technical school had excellent success in every grade and an excellent final paper. The canton
lets the pupil finish without the final exam; the state law has vocational education end by taking it. -/
theorem conflict : GenuineConflict oslobodjen ispitObavezan :=
  ⟨witness, ⟨⟨rfl, by simp [oslobodjen]⟩, ⟨Or.inl rfl, by simp [ispitObavezan]⟩, .bezIspita, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [oslobodjen, ispitObavezan, k10, okvirni]) (fun h => h) (fun h => h)⟩

/-- With the rulebook's further condition the exemption still collides. -/
def oslobodjenPravilnik : Norm Ucenik Zavrsetak :=
  { oslobodjen with scope := fun s => s.odlicanCijelo = true ∧ s.odlicanRad = true }

theorem conflict_with_rulebook : GenuineConflict oslobodjenPravilnik ispitObavezan :=
  ⟨witness, ⟨⟨⟨rfl, rfl⟩, by simp [oslobodjenPravilnik, oslobodjen]⟩, ⟨Or.inl rfl, by simp [ispitObavezan]⟩,
    .bezIspita, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [oslobodjenPravilnik, oslobodjen, ispitObavezan, k10, okvirni]) (fun h => h)
      (fun h => h)⟩

theorem no_collision_gymnasium (s : Ucenik) (h : s.skola = .gimnazija) : ¬ Collide oslobodjen ispitObavezan s := by
  intro ⟨_, hb, _⟩
  have := hb.1
  simp [ispitObavezan, h] at this

/-- The reading not taken: st. 3 lets the canton's rules on examination drop the exam for some pupils. -/
def ispitUzPravila : Norm Ucenik Zavrsetak :=
  { ispitObavezan with exceptions := [{ source := okvirni "čl. 11 st. 3", holds := oslobodjen.scope }] }

theorem no_collision_if_rules_may_exempt (s : Ucenik) : ¬ Collide oslobodjen ispitUzPravila s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_singleton_self _) ha.1

end BihLaw.Findings.Bih0865CrossCheck
