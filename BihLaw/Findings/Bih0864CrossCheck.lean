import BihLaw.Defeasible

/-!
# BIH-0864, cross-check (MH-3693)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Okvirni zakon o osnovnom i srednjem obrazovanju u BiH (18/03), čl. 1, 4, 5,
16, 18, 57–60; of Kanton 10: Zakon o osnovnom školstvu (12/04, 12/08), čl. 1–6, 41, 42; Odluka o dobnoj granici upisa
(5/25), čl. 1–4; Pravilnik o upisu djece u osnovnu školu (5/05), čl. 1–8.

**Claim.** An earlier or deferred start of compulsory education by more than one year.

## Readings

* *State čl. 16 st. 4* lets the authorities allow 'jednu godinu ranijeg ili odgođenog početka'. St. 2 fixes the start,
  so what st. 4 does not allow is not allowed.
* *Cantonal čl. 41 st. 4* repeats the sentence, with the same initiative, consultations and test, but without 'jednu
  godinu'. Čl. 2 of the 2025 decision repeats it so again. Two readings:
  1. a power with one limit, the child's best interests: a deferral of two years is allowed, and collides (`conflict`);
  2. the words say who may allow another start and when, not by how much: silence on the length leaves the one year of
     the state law, which binds the Ministry (state čl. 1 st. 16), and nothing collides
     (`no_collision_if_silent_on_length`). The Ministry's own rulebook of 2005, čl. 3 st. 3, has 'jednu godinu', and
     so does each other rule of the canton on exemption ('najduže za jednu školsku godinu', čl. 7, 8).
  No clause decides between them; the missing words speak for the first, the rulebook for the second.
* *'u najboljem interesu djece'* is an open term of the Ministry.
* The year: the state law counts by calendar years (st. 2), and the lengths here are whole years from that start.
-/

namespace BihLaw.Findings.Bih0864CrossCheck

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article }

/-- How many years before or after the year of state čl. 16 st. 2 the Ministry lets the child start. -/
inductive Pocetak where
  | ranije (godina : Nat)
  | kasnije (godina : Nat)
  deriving DecidableEq, Repr

def Pocetak.odstupanje : Pocetak → Nat
  | .ranije n => n
  | .kasnije n => n

/-- A child whose start of compulsory education the Ministry decides on. -/
structure Dijete where
  /-- On the parents' initiative or with their consent (state čl. 16 st. 4; cantonal čl. 41 st. 4). -/
  roditeljiSaglasni : Bool
  /-- The other expert and competent institutions were consulted (both articles). -/
  konsultacije : Bool

/-- "ukoliko je to u najboljem interesu djece" (cantonal čl. 41 st. 4). -/
def najboljiInteres : OpenTerm Dijete :=
  { term := "u najboljem interesu djece", source := k10 "čl. 41 st. 4", decidedBy := "Ministarstvo",
    why := "What is best for a child is judged case by case, with the parents and expert institutions." }

/-- State čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava šest
godina života …"; st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije …, mogu
dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u najboljem interesu
djeteta." The start of st. 2, or at most one year away from it where the conditions of st. 4 are met. -/
def jednaGodina : Norm Dijete Pocetak :=
  { source := okvirni "čl. 16 st. 2, 4; čl. 1 st. 16",
    scope := fun _ => True,
    deontic := .duty fun s p => p.odstupanje = 0 ∨
      (p.odstupanje = 1 ∧ s.roditeljiSaglasni = true ∧ s.konsultacije = true ∧ najboljiInteres.Holds s) }

/-- Cantonal čl. 41 st. 4: "Ministarstvo može, na inicijativu ili uz suglasnost roditelja, … i uz konzultacije s drugim
stručnim i nadležnim institucijama, dozvoliti raniji ili odgođeni početak obveznog obrazovanja, ukoliko je to u
najboljem interesu djece." First reading: any length. -/
def bezGranice : Norm Dijete Pocetak :=
  { source := k10 "čl. 41 st. 4",
    scope := fun s => s.roditeljiSaglasni = true ∧ s.konsultacije = true ∧ najboljiInteres.Holds s,
    deontic := .permission fun _ _ => True }

def witness : Dijete := { roditeljiSaglasni := true, konsultacije := true }

/-- A child turned six in March. With the parents' consent and after consultations the Ministry finds it best that the
child start two years later. On the first reading the canton allows it; the state law allows one year. -/
theorem conflict (h : Determined [najboljiInteres] witness) : GenuineConflict bezGranice jednaGodina :=
  ⟨witness, ⟨⟨⟨rfl, rfl, h _ (List.mem_singleton_self _)⟩, by simp [bezGranice]⟩,
    ⟨trivial, by simp [jednaGodina]⟩, .kasnije 2, trivial, by simp [Pocetak.odstupanje]⟩,
    unsettled_of_order_ne (by simp [bezGranice, jednaGodina, k10, okvirni]) (fun h => h) (fun h => h)⟩

/-- Second reading: the cantonal article names who may allow another start, and the length stays that of the state law. -/
def nadleznost : Norm Dijete Pocetak :=
  { bezGranice with deontic := .permission fun _ p => p.odstupanje ≤ 1 }

theorem no_collision_if_silent_on_length (s : Dijete) : ¬ Collide nadleznost jednaGodina s := by
  intro ⟨ha, _, p, hp, hn⟩
  apply hn
  have hp' : p.odstupanje ≤ 1 := hp
  have h01 : p.odstupanje = 0 ∨ p.odstupanje = 1 := by omega
  rcases h01 with h | h
  · exact Or.inl h
  · exact Or.inr ⟨h, ha.1⟩

end BihLaw.Findings.Bih0864CrossCheck
