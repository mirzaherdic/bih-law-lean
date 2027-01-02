import BihLaw.Defeasible

/-!
# BIH-0863, cross-check (MH-3693)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Okvirni zakon o osnovnom i srednjem obrazovanju u BiH (18/03), čl. 1, 6, 9,
22–25, 57–60; Zakon o osnovnom školstvu of Kanton 10 (12/04, 12/08), čl. 1–5, 21, 26.

**Claim.** Leaving religious education during the school year: only with one's convictions (state čl. 9 st. 2) against a
compulsory subject that can be given up only at the start of a school year (cantonal čl. 26 st. 4).

## Readings

* *State čl. 9 st. 2* has no time in it: pupils attend 'samo ako' the classes accord with their convictions 'ili' those
  of their parents. The witness is a pupil whose own and whose parents' convictions both no longer accord, so nothing
  turns on 'ili'. St. 4 protects whoever does not want to attend. Čl. 1 st. 16 binds the canton and its schools.
* *The norm as a right and as a limit.* The sentence lets the pupil stay away (`pravoIzostati`); read as an order not to
  attend, it collides too (`conflict_as_duty`).
* *Cantonal čl. 26 st. 2* repeats the principle ('u skladu sa svojim vjerskim uvjerenjem'). It could be read as letting
  the pupil leave at any time, and then nothing would collide (`no_collision_if_st2_prevails`). Not taken: st. 4 makes
  the chosen subject compulsory 'do kraja osnovnog obrazovanja' and allows one way out, a request 'na početku školske
  godine'; if st. 2 opened it all year, those words would do nothing. St. 2 ties its own exemption to a moment too,
  the enrolment. An inference from the words, no clause.
* *The canton's rule* binds the pupil for the rest of the year only; the witness is in that time.
-/

namespace BihLaw.Findings.Bih0863CrossCheck

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article }

inductive Cas where
  | pohadja
  | nePohadja
  deriving DecidableEq, Repr

/-- A pupil of a primary school in Kanton 10 on a day of the school year. -/
structure Ucenik where
  /-- The parents or guardians chose this religious education (cantonal čl. 26 st. 4). -/
  izabran : Bool
  /-- A parent or guardian asked at the start of this or an earlier school year to stop it (cantonal čl. 26 st. 4). -/
  zahtjevNaPocetku : Bool
  /-- The classes accord with the pupil's own convictions (state čl. 9 st. 2). -/
  uskladjenoUcenik : Bool
  /-- The classes accord with the parents' convictions (state čl. 9 st. 2). -/
  uskladjenoRoditelji : Bool

/-- State čl. 9 st. 2: "… učenici će pohađati časove vjeronauke samo ako su u skladu s njihovim ubjeđenjem ili ubjeđenjima
njihovih roditelja."; st. 4: "Učenici koji ne žele pohađati vjeronauku neće ni na koji način biti dovedeni u nepovoljan
položaj …". -/
def pravoIzostati : Norm Ucenik Cas :=
  { source := okvirni "čl. 9 st. 2; čl. 1 st. 16",
    scope := fun s => ¬ (s.uskladjenoUcenik = true ∨ s.uskladjenoRoditelji = true),
    deontic := .permission fun _ c => c = .nePohadja }

/-- Cantonal čl. 26 st. 4, last part: "osim ako roditelj ili staratelj na početku školske godine zatraži prestanak
pohađanja nastave vjeronauka." -/
def zahtjev : Exception Ucenik :=
  { source := k10 "čl. 26 st. 4", holds := fun s => s.zahtjevNaPocetku = true }

/-- Cantonal čl. 26 st. 4: "Za učenike čiji su roditelji, odnosno staratelji izabrali vjeronauk, nastava tog vjeronauka
postaje obvezan predmet do kraja osnovnog. obrazovanja, osim ako …" -/
def obvezanPredmet : Norm Ucenik Cas :=
  { source := k10 "čl. 26 st. 4",
    scope := fun s => s.izabran = true,
    exceptions := [zahtjev],
    deontic := .duty fun _ c => c = .pohadja }

def witness : Ucenik :=
  { izabran := true, zahtjevNaPocetku := false, uskladjenoUcenik := false, uskladjenoRoditelji := false }

theorem unsettled : ¬ Settled pravoIzostati obvezanPredmet ∧ ¬ Settled obvezanPredmet pravoIzostati :=
  unsettled_of_order_ne (by simp [pravoIzostati, obvezanPredmet, k10, okvirni]) (fun h => h) (fun h => h)

/-- The parents chose religious education at enrolment. In February they and the child leave that faith and ask that the
child stop attending. In the canton the subject stays compulsory until a request at the start of the next year; under
the state law the child attends only if the classes accord with the child's or the parents' convictions. -/
theorem conflict : GenuineConflict pravoIzostati obvezanPredmet :=
  ⟨witness, ⟨⟨by simp [pravoIzostati, witness], by simp [pravoIzostati]⟩,
    ⟨rfl, by simp [obvezanPredmet, zahtjev, witness]⟩, .nePohadja, rfl, by simp⟩, unsettled⟩

/-- The same sentence as a limit on attendance. -/
def samoAko : Norm Ucenik Cas :=
  { source := pravoIzostati.source, scope := fun _ => True,
    deontic := .duty fun s c => c = .pohadja → s.uskladjenoUcenik = true ∨ s.uskladjenoRoditelji = true }

theorem conflict_as_duty : GenuineConflict samoAko obvezanPredmet :=
  ⟨witness, ⟨⟨trivial, by simp [samoAko]⟩, ⟨rfl, by simp [obvezanPredmet, zahtjev, witness]⟩,
    fun c hc => by have := hc.1 hc.2; simp [witness] at this⟩,
    unsettled_of_order_ne (by simp [samoAko, pravoIzostati, obvezanPredmet, k10, okvirni]) (fun h => h) (fun h => h)⟩

/-- The reading not taken: cantonal čl. 26 st. 2 as an exception of st. 4 all year round. -/
def obvezanUzStav2 : Norm Ucenik Cas :=
  { obvezanPredmet with exceptions := [zahtjev, { source := k10 "čl. 26 st. 2", holds := pravoIzostati.scope }] }

theorem no_collision_if_st2_prevails (s : Ucenik) : ¬ Collide pravoIzostati obvezanUzStav2 s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) ha.1

end BihLaw.Findings.Bih0863CrossCheck
