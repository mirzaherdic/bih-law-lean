import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0830, cross-check (MH-1147)

Second formalization, written without reading `BihLaw.Findings.Bih0830` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/`.

**The state law.** Okvirni zakon o visokom obrazovanju, čl. 18 st. 5: "Rektor, odnosno direktor bira se na mandat od
četiri godine i može biti ponovo izabran." Čl. 65: the act does not apply to 'teološke fakultete, visoke teološke škole
i akademije'. Čl. 63 st. 1: 'kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona';
st. 2 leaves to the cantons only the questions 'koja nisu regulirana ovim zakonom'.

**The canton's law.** Zakon o visokom obrazovanju (Kanton Sarajevo), čl. 63 st. 5: "Rektor univerziteta, odnosno
direktor visoke škole ustanove se bira na mandatni period od četiri godine sa mogućnošću još jednog izbora." Čl. 175
st. 14: "Rektor/direktor visokoškolske ustanove … zatečen na dužnosti u svom drugom uzastopnom mandatnom periodu danom
stupanja na snagu ovoga zakona … ne može biti biran na istu funkciju rukovodioca u treći uzastopni mandatni period."

**Readings.**

* 'Može biti ponovo izabran' is a permission to elect an earlier rector again. It carries no number. Where the framework
  law limits a further election it writes the limit: 'bez mogućnosti reizbora', 'isključivo ako' (čl. 33 st. 1). On the
  other reading, that 'ponovo' means one more time only, nothing collides (`no_collision_if_once`). It is not taken: it
  adds the words 'još jednom' to the text.
* 'Sa mogućnošću još jednog izbora' allows one election after the first, so a person elected twice may not be elected
  to that office again. Whether elections that were not consecutive count is not said; the witness has two consecutive
  ones, so the conflict does not depend on it.
* Both provisions name rectors and directors without 'javni'; the witness is a public university.
-/

namespace BihLaw.Findings.Bih0830CrossCheck

open BihLaw

inductive Funkcija where
  | rektorUniverziteta
  | direktorVisokeSkole
  deriving Repr, DecidableEq

/-- A person who stands for election as rector or director at an institution in Kanton Sarajevo. -/
structure Situation where
  funkcija : Funkcija
  /-- a public institution -/
  javna : Bool
  /-- a theological faculty, school or academy (čl. 65 of the framework law) -/
  teoloska : Bool
  /-- the person meets the conditions of the office (framework law čl. 18 st. 2, 4; canton čl. 63 st. 2–4) -/
  ispunjavaUslove : Bool
  /-- how many times the person was already elected to this office there -/
  ranijihIzbora : Nat
  /-- how many of those mandates, the last ones, were consecutive -/
  uzastopnihMandata : Nat
  /-- the person was in office, in the second consecutive mandate, when the canton's law entered into force -/
  zatecenUDrugomUzastopnom : Bool
  deriving Repr, DecidableEq

/-- What the senate does with the candidacy. -/
inductive Odluka where
  | izabran (godina : Nat)
  | nijeIzabran
  deriving Repr, DecidableEq

def srcOkvirni : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 18 st. 5" }

def srcKS (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Framework law čl. 18 st. 5: a rector or director already elected ('ponovo') who meets the conditions of the office
may be elected again for four years. Not at a theological institution (čl. 65, an exception). -/
def ponovniIzbor : Norm Situation Odluka :=
  { source := srcOkvirni, enacted := 20070815,
    scope := fun s => 1 ≤ s.ranijihIzbora ∧ s.ispunjavaUslove = true,
    exceptions := [{ source := { srcOkvirni with article := "čl. 65" }, holds := fun s => s.teoloska = true }],
    deontic := .permission fun _ c => c = .izabran 4 }

/-- Canton čl. 63 st. 5: every election is for four years, and there is one more after the first: a person elected
twice is not elected again. -/
def josJedanIzbor : Norm Situation Odluka :=
  { source := srcKS "čl. 63 st. 5", enacted := 20220916,
    scope := fun _ => True,
    deontic := .duty fun s c => ∀ g, c = .izabran g → g = 4 ∧ s.ranijihIzbora ≤ 1 }

/-- Canton čl. 175 st. 14: whoever the law found in the second consecutive mandate is not elected to a third
consecutive one. -/
def treciUzastopni : Norm Situation Odluka :=
  { source := srcKS "čl. 175 st. 14", enacted := 20220916,
    scope := fun s => s.zatecenUDrugomUzastopnom = true ∧ s.uzastopnihMandata = 2,
    deontic := .duty fun _ c => c = .nijeIzabran }

/-- A person at a public university in the canton elected rector twice in a row. -/
def svjedok : Situation := ⟨.rektorUniverziteta, true, false, true, 2, 2, false⟩

theorem ponovni_applies {s : Situation} (h₁ : 1 ≤ s.ranijihIzbora) (h₂ : s.ispunjavaUslove = true)
    (h₃ : s.teoloska = false) : ponovniIzbor.applies s := by
  refine ⟨⟨h₁, h₂⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  show ¬ s.teoloska = true
  rw [h₃]
  exact Bool.false_ne_true

/-- For either office, public or private, the norms collide for everyone already elected at least twice. -/
theorem collide_after_two {s : Situation} (h : 2 ≤ s.ranijihIzbora) (hu : s.ispunjavaUslove = true)
    (ht : s.teoloska = false) : Collide ponovniIzbor josJedanIzbor s := by
  refine ⟨ponovni_applies (by omega) hu ht, Norm.applies_of_no_exceptions rfl trivial, .izabran 4, rfl, ?_⟩
  intro hc
  have := (hc 4 rfl).2
  omega

theorem unsettled {b : Norm Situation Odluka} (hj : b.source.jurisdiction = .canton "Sarajevo")
    (hy : ¬ b.yields ponovniIzbor.source) : ¬ Settled ponovniIzbor b ∧ ¬ Settled b ponovniIzbor :=
  unsettled_of_order_ne (by rw [hj]; intro h; cases h) (fun h => h) hy

/-- A full professor who was elected rector of a public university in Kanton Sarajevo twice in a row stands again. The
framework law says the rector 'može biti ponovo izabran'; the canton's law gives 'još jedan izbor' after the first, which
is used up. -/
theorem conflict : GenuineConflict ponovniIzbor josJedanIzbor :=
  ⟨svjedok, collide_after_two (by decide) rfl rfl, unsettled rfl (fun h => h)⟩

/-- The same for a rector the canton's law found in the second consecutive mandate (čl. 175 st. 14). -/
theorem conflict_zatecen : GenuineConflict ponovniIzbor treciUzastopni := by
  refine ⟨{ svjedok with zatecenUDrugomUzastopnom := true }, ⟨ponovni_applies (by decide) rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .izabran 4, rfl, ?_⟩, unsettled rfl (fun h => h)⟩
  intro h
  cases h

/-! ## Controls -/

/-- After one election the canton allows what the framework law allows. -/
theorem no_collision_after_one {s : Situation} (h : s.ranijihIzbora ≤ 1) :
    ¬ Collide ponovniIzbor josJedanIzbor s := by
  intro ⟨_, _, c, hp, hn⟩
  apply hn
  intro g hg
  have hp' : c = .izabran 4 := hp
  rw [hp'] at hg
  injection hg with hg
  exact ⟨hg.symm, h⟩

/-- The reading not taken: if 'ponovo' allowed one further election only, nothing would collide. -/
theorem no_collision_if_once (s : Situation) :
    ¬ Collide { ponovniIzbor with scope := fun s => s.ranijihIzbora = 1 ∧ s.ispunjavaUslove = true }
      josJedanIzbor s := by
  intro h
  have h₁ : s.ranijihIzbora = 1 := h.1.1.1
  obtain ⟨_, _, c, hp, hn⟩ := h
  apply hn
  intro g hg
  have hp' : c = .izabran 4 := hp
  rw [hp'] at hg
  injection hg with hg
  exact ⟨hg.symm, by omega⟩

end BihLaw.Findings.Bih0830CrossCheck
