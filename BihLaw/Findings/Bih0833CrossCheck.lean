import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0833, cross-check (MH-1147)

Second formalization, written without reading `BihLaw.Findings.Bih0833` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/`.

**The state law.** Okvirni zakon o visokom obrazovanju, čl. 33 st. 1: "Period na koji se bira akademsko osoblje na
univerzitetu je: - asistent na period od četiri godine bez mogućnosti reizbora; - viši asistent na period od pet godina s
mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa; - lektor na period od pet godina bez mogućnosti
reizbora; - docent na period od pet godina s mogućnošću ponovnog izbora; …" The third cycle ends with the title 'doktor
nauka' (čl. 6 st. 3). Čl. 65 excepts theological institutions. Čl. 63: cantonal laws are to be brought into line.

**The canton's law.** Zakon o visokom obrazovanju (Kanton Sarajevo), čl. 117 st. 1: "Akademsko osoblje na visokoškolskoj
ustanovi bira se na određeni izborni period, i to: …

* b) viši asistent na period od pet godina s mogućnošću jednog ponovnog izbora u isto zvanje;
* c) viši asistent u umjetničko-nastavnom zvanju na period od pet godina sa mogućnošću jednog ponovnog izbora u isto
  zvanje isključivo ukoliko nakon izbora ostvari javno predstavljene oblike umjetničkog stvaralaštva, …;
* d) lektor na period od pet godina s mogućnošću ponovnog izbora i mogućnosti napredovanja u višeg lektora uz uslov da
  objavi tri rada u relevantnim naučnim časopisima; …"

**Readings.**

* 'Reizbor' and 'ponovni izbor' are the same thing: election to the same title for another period.
* In tač. d the condition of three papers can go with the advancement alone or with the re-election too. The permission
  here asks for the papers in both cases, the narrower one, so the conflict holds on both readings.
* Tač. b sets no doctorate; tač. c names its own exclusive condition. The titles 'umjetničko-nastavna' are academic
  staff of a university under the framework law too (čl. 27 st. 2, 29), and čl. 33 st. 1 makes no difference among them.
  One could read tač. b as silent and take the doctorate from the framework law; the lector's case, on which `conflict`
  stands, does not depend on it.
* Čl. 176 st. 1–3 of the canton's law: staff elected under the earlier law keep, for one election, the right to be elected
  under its conditions, and only then comes a competition under this law. Written as an exception of the canton's norms.
  Added after the comparison with the first module, which had it; the blind version (commit 062ed8a0f) left it out. The
  witnesses were elected under this law, so it removes nothing.
* The five-year period is the same in both laws and is not modelled. Colleges (čl. 33 st. 3) award neither title.
-/

namespace BihLaw.Findings.Bih0833CrossCheck

open BihLaw

inductive Zvanje where
  | asistent
  | visiAsistent
  | lektor
  | docent
  | vanredniProfesor
  deriving Repr, DecidableEq

/-- A member of the academic staff of a university in Kanton Sarajevo whose period of election ends and who applies for
the same title; the general conditions of the title are met. -/
structure Situation where
  zvanje : Zvanje
  /-- an art-teaching title ('umjetničko-nastavno zvanje') -/
  umjetnicko : Bool
  /-- a theological institution (framework law čl. 65) -/
  teoloska : Bool
  /-- how many times the person was elected to this title -/
  ranijihIzbora : Nat
  /-- finished the third cycle -/
  treciCiklus : Bool
  /-- public artistic work presented after the election (canton tač. c) -/
  javnoStvaralastvo : Bool
  /-- papers in relevant scientific journals (canton tač. d) -/
  radova : Nat
  /-- the title is held by an election under the law before 36/22 (canton čl. 176 st. 1) -/
  poRanijemZakonu : Bool
  deriving Repr, DecidableEq

inductive Odluka where
  | ponovoIzabran
  | nijeIzabran
  deriving Repr, DecidableEq

def srcOkvirni : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 33 st. 1" }

def srcKS (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- When čl. 33 st. 1 of the framework law lets a person be elected to the same title again. -/
def ReizborDopusten (s : Situation) : Prop :=
  match s.zvanje with
  | .asistent => False
  | .visiAsistent => s.treciCiklus = true
  | .lektor => False
  | .docent => True
  | .vanredniProfesor => True

/-- Framework law čl. 33 st. 1: at a university an assistant and a lector are not re-elected, a senior assistant only
with the third cycle. Not at a theological institution (čl. 65). -/
def okvirni : Norm Situation Odluka :=
  { source := srcOkvirni, enacted := 20070815,
    scope := fun s => 1 ≤ s.ranijihIzbora,
    exceptions := [{ source := { srcOkvirni with article := "čl. 65" }, holds := fun s => s.teoloska = true }],
    deontic := .duty fun s c => c = .ponovoIzabran → ReizborDopusten s }

/-- Canton čl. 176 st. 1–3: the first election after 36/22 of staff elected before follows the earlier law. -/
def prelazni : Exception Situation :=
  { source := srcKS "čl. 176 st. 1–3", holds := fun s => s.poRanijemZakonu = true }

/-- Canton čl. 117 st. 1 tač. b: a senior assistant (not in an art-teaching title, which tač. c governs) may be elected
to the title once more. -/
def tacB : Norm Situation Odluka :=
  { source := srcKS "čl. 117 st. 1 tač. b", enacted := 20220916,
    scope := fun s => s.zvanje = .visiAsistent ∧ s.umjetnicko = false ∧ s.ranijihIzbora = 1,
    exceptions := [prelazni],
    deontic := .permission fun _ c => c = .ponovoIzabran }

/-- Canton čl. 117 st. 1 tač. c: a senior assistant in an art-teaching title may be elected once more, only with public
artistic work after the election. -/
def tacC : Norm Situation Odluka :=
  { source := srcKS "čl. 117 st. 1 tač. c", enacted := 20220916,
    scope := fun s => s.zvanje = .visiAsistent ∧ s.umjetnicko = true ∧ s.ranijihIzbora = 1 ∧
      s.javnoStvaralastvo = true,
    exceptions := [prelazni],
    deontic := .permission fun _ c => c = .ponovoIzabran }

/-- Canton čl. 117 st. 1 tač. d: a lector may be elected again (read narrowly: with three published papers). -/
def tacD : Norm Situation Odluka :=
  { source := srcKS "čl. 117 st. 1 tač. d", enacted := 20220916,
    scope := fun s => s.zvanje = .lektor ∧ 1 ≤ s.ranijihIzbora ∧ 3 ≤ s.radova,
    exceptions := [prelazni],
    deontic := .permission fun _ c => c = .ponovoIzabran }

theorem okvirni_applies {s : Situation} (h : 1 ≤ s.ranijihIzbora) (ht : s.teoloska = false) : okvirni.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  show ¬ s.teoloska = true
  rw [ht]
  exact Bool.false_ne_true

theorem kanton_applies {a : Norm Situation Odluka} {s : Situation} (he : a.exceptions = [prelazni]) (h : a.scope s)
    (hp : s.poRanijemZakonu = false) : a.applies s := by
  refine ⟨h, ?_⟩
  intro e hm
  rw [he] at hm
  rw [List.mem_singleton.mp hm]
  show ¬ s.poRanijemZakonu = true
  rw [hp]
  exact Bool.false_ne_true

/-- Wherever the canton allows a re-election the framework law does not, the conflict is genuine. -/
theorem genuine_of {a : Norm Situation Odluka} {s : Situation} (ha : a.applies s)
    (hd : a.deontic = .permission fun _ c => c = .ponovoIzabran)
    (hj : a.source.jurisdiction = .canton "Sarajevo") (hy : ¬ a.yields okvirni.source)
    (hi : 1 ≤ s.ranijihIzbora) (ht : s.teoloska = false) (hr : ¬ ReizborDopusten s) :
    GenuineConflict a okvirni := by
  refine ⟨s, ⟨ha, okvirni_applies hi ht, ?_⟩,
    unsettled_of_order_ne (by rw [hj]; intro h; cases h) hy (fun h => h)⟩
  rw [hd]
  exact ⟨.ponovoIzabran, rfl, fun h => hr (h rfl)⟩

/-- A lector at a university in Kanton Sarajevo whose first five years end, with three papers in relevant journals,
applies for the title again. The canton allows the re-election ('s mogućnošću ponovnog izbora'); the framework law elects
a lector 'bez mogućnosti reizbora'. -/
theorem conflict : GenuineConflict tacD okvirni :=
  genuine_of (s := ⟨.lektor, false, false, 1, false, false, 3, false⟩)
    (kanton_applies rfl ⟨rfl, by decide, by decide⟩ rfl) rfl rfl (fun h => h) (by decide) rfl (fun h => h)

/-- A senior assistant without a doctorate, elected once: allowed by tač. b, barred by the framework law. -/
theorem conflict_visi_asistent : GenuineConflict tacB okvirni :=
  genuine_of (s := ⟨.visiAsistent, false, false, 1, false, false, 0, false⟩)
    (kanton_applies rfl ⟨rfl, rfl, rfl⟩ rfl) rfl rfl (fun h => h) (by decide) rfl
    (fun h => Bool.false_ne_true h)

/-- A senior assistant in an art-teaching title, with public artistic work and no doctorate. -/
theorem conflict_umjetnicki : GenuineConflict tacC okvirni :=
  genuine_of (s := ⟨.visiAsistent, true, false, 1, false, true, 0, false⟩)
    (kanton_applies rfl ⟨rfl, rfl, rfl, rfl⟩ rfl) rfl rfl (fun h => h) (by decide) rfl
    (fun h => Bool.false_ne_true h)

/-! ## Control -/

/-- A senior assistant with a doctorate may be re-elected under both laws. -/
theorem no_collision_doktor {s : Situation} (h : s.zvanje = .visiAsistent) (hd : s.treciCiklus = true) :
    ¬ Collide tacB okvirni s := by
  intro ⟨_, _, _, _, hn⟩
  apply hn
  intro _
  show ReizborDopusten s
  unfold ReizborDopusten
  rw [h]
  exact hd

end BihLaw.Findings.Bih0833CrossCheck
