import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0834, cross-check (MH-1148)

Second formalization, written without reading `BihLaw.Findings.Bih0834` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/`.

**The law.**

* Okvirni zakon čl. 33 st. 1: "docent na period od pet godina s mogućnošću ponovnog izbora; vanredni profesor na period od
  šest godina s mogućnošću ponovnog izbora"; st. 3: "predavač visoke škole na period od pet godina s mogućnošću ponovnog
  izbora".
* KS čl. 117 st. 1 tač. e), f), st. 2 tač. b): the same periods "s mogućnošću jednog ponovnog izbora u isto zvanje".

**Readings.**

* The framework law's 'mogućnost ponovnog izbora' has no number, and the same article states its limits where it wants
  them: 'bez mogućnosti reizbora' (asistent, lektor), 'isključivo ako postigne stepen trećeg ciklusa' (viši asistent).
  The number of re-elections is therefore regulated (no limit), not left to the cantons by čl. 63 st. 2.
* It is a possibility, not a right to the post: the candidate still has to meet the conditions (čl. 28–32) in a public
  competition (čl. 34). Both are conditions of the permission.
* 'Jednog ponovnog izbora' forbids the second re-election to the same title. Election to a higher title is not touched.
* KS čl. 176 st. 1–2: staff elected under the earlier cantonal law may be elected once more, to the same or a higher
  title, 'prema uslovima propisanim ranijim zakonom': an exception to the limit.

**Why both bind.** The framework law sets 'osnovne principe i standarde za sticanje visokog obrazovanja u Bosni i
Hercegovini' (čl. 2 st. 1), and 'kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona'
(čl. 63 st. 1); cantons regulate only 'pitanja … koja nisu regulirana ovim zakonom' (st. 2). It does not apply to
'teološke fakultete, visoke teološke škole i akademije' (čl. 65). Neither act has a clause giving way to the other here.
-/

namespace BihLaw.Findings.Bih0834CrossCheck

open BihLaw

/-- The titles whose re-election both laws regulate and the claim names. -/
inductive Zvanje where
  | docent
  | vanredniProfesor
  /-- a college lecturer, 'predavač visoke škole' -/
  | predavacVisokeSkole
  deriving Repr, DecidableEq

/-- A member of academic staff in Kanton Sarajevo whose election period runs out and who stands again for the same
title. -/
structure Situation where
  zvanje : Zvanje
  /-- a theological faculty, college or academy (Okvirni zakon čl. 65) -/
  teoloska : Bool
  /-- he meets the conditions for the title (čl. 28–32) -/
  ispunjavaUslove : Bool
  /-- the election is by public competition (čl. 34) -/
  javniKonkurs : Bool
  /-- how many times he has already been re-elected to this title -/
  ranijihPonovnihIzbora : Nat
  /-- he was elected under the earlier cantonal law and has not yet used the one election of KS čl. 176 st. 2 -/
  pravoPoRanijemZakonu : Bool
  deriving Repr, DecidableEq

inductive Odluka where
  | ponovoIzabran
  | odbijen
  deriving Repr, DecidableEq

def srcOkvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def srcKs (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Okvirni zakon čl. 33 st. 1 and 3: a docent, an associate professor and a college lecturer are elected 's mogućnošću
ponovnog izbora'; outside theological institutions (čl. 65), when the conditions are met (čl. 28–32) in a public
competition (čl. 34). -/
def okvirni33 : Norm Situation Odluka :=
  { source := srcOkvirni "čl. 33 st. 1, 3", enacted := 20070815,
    scope := fun s => s.teoloska = false ∧ s.ispunjavaUslove = true ∧ s.javniKonkurs = true,
    deontic := .permission fun _ c => c = .ponovoIzabran }

/-- KS čl. 117 st. 1 tač. e), f), st. 2 tač. b): 's mogućnošću jednog ponovnog izbora u isto zvanje': who has been
re-elected once may not be re-elected to the title. Exception: čl. 176 st. 1–2. -/
def ks117 : Norm Situation Odluka :=
  { source := srcKs "čl. 117 st. 1 tač. e, f, st. 2 tač. b", enacted := 20220916,
    scope := fun _ => True,
    exceptions := [{ source := srcKs "čl. 176 st. 1-2", holds := fun s => s.pravoPoRanijemZakonu = true }],
    deontic := .duty fun s c => c = .ponovoIzabran → s.ranijihPonovnihIzbora < 1 }

/-- The witness for each title: re-elected once already, elected under the law in force, meets every condition. -/
def svjedok (z : Zvanje) : Situation := ⟨z, false, true, true, 1, false⟩

/-- For each of the three titles the two laws collide on the second re-election. -/
theorem collide_svako_zvanje (z : Zvanje) : Collide okvirni33 ks117 (svjedok z) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨trivial, ?_⟩, .ponovoIzabran, rfl, ?_⟩
  · intro e he
    rw [List.mem_singleton.mp he]
    exact Bool.false_ne_true
  · intro h
    exact absurd (h rfl) (Nat.lt_irrefl 1)

/-- A docent at the University of Sarajevo, re-elected once, meets the conditions of the title again and stands in the
public competition. The framework law gives him the possibility of re-election; the cantonal law forbids a second one. The
two legal orders differ and neither law yields. -/
theorem conflict : GenuineConflict okvirni33 ks117 :=
  ⟨svjedok .docent, collide_svako_zvanje .docent, unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- On the first re-election the laws agree. -/
theorem no_collision_prvi_ponovni {s : Situation} (h : s.ranijihPonovnihIzbora = 0) : ¬ Collide okvirni33 ks117 s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => by rw [h]; exact Nat.zero_lt_one

/-- Nor do they collide on the one election čl. 176 keeps under the earlier law. -/
theorem no_collision_prelazni {s : Situation} (h : s.pravoPoRanijemZakonu = true) : ¬ Collide okvirni33 ks117 s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0834CrossCheck
