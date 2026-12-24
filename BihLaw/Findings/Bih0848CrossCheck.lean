import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0848, cross-check (MH-1151)

Second formalization, written without reading `BihLaw.Findings.Bih0848` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in
`corpus/canton-sarajevo/zakon-o-prostornom-uredjenju-kantona-sarajevo/`.

**The law.** Zakon o prostornom uređenju Kantona Sarajevo, čl. 48:

* st. 1: "Zahtjev za izdavanje lokacijske informacije i donošenje urbanističke saglasnosti podnosi se općinskom načelniku
  za: a) izgradnju građevina i vršenje drugih zahvata na području općine; b) izgradnju saobraćajne, komunalne i energetske
  infrastrukture na području općine ili za dio infrastrukture koji se odnosi na područje općine."
* st. 2: "Zahtjev za donošenje lokacijske informacije i urbanističke saglasnosti podnosi se gradonačelniku za: a)
  izgradnju građevina na području dvije ili više općina u sastavu Grada; …"
* st. 4: "Zahtjev za izdavanje urbanističke saglasnosti podnosi se Ministarstvu za: a) izgradnju građevina i
  infrastrukture od značaja za Kanton; …"
* st. 5: "Posebnim aktom Skupština Kantona … utvrđuje građevine i radove na izgradnji infrastrukture od značaja za Kanton."
* st. 6: "Organi iz st. (1), (2) i (4) su nadležni organi u smislu ovog zakona."

Čl. 141 st. 2 transfers to the Gradonačelnik "donošenje urbanističke saglasnosti … iz člana 48. stav 2."; st. 1 tač. c gives
the municipal mayor, "izuzetno d odredbi člana 48. stav (4)", buildings with a useful area over 10 000 m2.

**Added after the comparison.** The blind version left čl. 141 st. 1 tač. c out as a rule on the municipal mayor only. It
departs from the whole of st. 4, so above 10 000 m2 it takes the building from the Ministry, as the first module has it. The
field `korisnaPovrsina`, the exception and `apart_if_large` were added; the theorems were otherwise unchanged.

**Readings.**

* 'Od značaja za Kanton' is no open term: the Assembly's special act (st. 5) lists the buildings and works.
* The conduct is which body the request is submitted to as the competent one (st. 6). One consent is given for one change
  in space, and the body that gave it gives the building permit (čl. 72), so submitting to both is not a way of honouring
  both paragraphs.
* The situations are requests submitted under this law (čl. 178 st. 3), outside the Federal Ministry's list (FBiH law on
  spatial planning čl. 40).
* The conditions cross: a building of cantonal significance can lie in one municipality, and one on two municipalities of
  the Grad need not be of cantonal significance. This holds for the buildings limb of st. 4 tač. a alone
  (`conflict_buildings_only`), so it does not rest on that item also naming infrastructure.
* St. 4 tač. b gives the Ministry buildings on several municipalities only when they are not all in the Grad, which leaves
  those inside the Grad to st. 2; it says nothing of significance for the Canton.
-/

namespace BihLaw.Findings.Bih0848CrossCheck

open BihLaw

/-- The act requested: st. 1 and 2 cover both, st. 4 the urban planning consent only. -/
inductive Akt where
  | lokacijskaInformacija
  | urbanistickaSaglasnost
  deriving Repr, DecidableEq

/-- The bodies of čl. 48 st. 1, 2 and 4. -/
inductive Organ where
  | opcinskiNacelnik
  | gradonacelnik
  | ministarstvo
  deriving Repr, DecidableEq

structure Situation where
  akt : Akt
  /-- a building ('građevina'); false: infrastructure works -/
  gradjevina : Bool
  /-- municipalities of the Grad Sarajevo on whose area it lies -/
  opcineUGradu : Nat
  /-- municipalities outside the Grad on whose area it lies -/
  opcineVanGrada : Nat
  /-- listed as 'od značaja za Kanton' in the Assembly's special act (st. 5) -/
  odZnacajaZaKanton : Bool
  /-- 'korisna površina' in m2 -/
  korisnaPovrsina : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

/-- Čl. 48 st. 2 tač. a: 'izgradnju građevina na području dvije ili više općina u sastavu Grada': the Gradonačelnik. -/
def stav2a : Norm Situation Organ :=
  { source := src "čl. 48 st. 2 tač. a", enacted := 20170630,
    scope := fun s => s.gradjevina = true ∧ 2 ≤ s.opcineUGradu ∧ s.opcineVanGrada = 0,
    deontic := .duty fun _ o => o = .gradonacelnik }

/-- Čl. 48 st. 4 tač. a: urban planning consent for buildings and infrastructure 'od značaja za Kanton': the Ministry.
Exception: čl. 141 st. 1 tač. c, a useful area over 10 000 m2. -/
def stav4a : Norm Situation Organ :=
  { source := src "čl. 48 st. 4 tač. a", enacted := 20170630,
    scope := fun s => s.akt = .urbanistickaSaglasnost ∧ s.odZnacajaZaKanton = true,
    exceptions := [{ source := src "čl. 141 st. 1 tač. c", holds := fun s => 10000 < s.korisnaPovrsina }],
    deontic := .duty fun _ o => o = .ministarstvo }

/-- The same item for buildings only. -/
def stav4aGradjevine : Norm Situation Organ :=
  { stav4a with scope := fun s => stav4a.scope s ∧ s.gradjevina = true }

/-- A building of 8 000 m2, of significance for the Canton, on two municipalities of the Grad. -/
def zgrada : Situation := ⟨.urbanistickaSaglasnost, true, 2, 0, true, 8000⟩

theorem not_large : ∀ e ∈ stav4a.exceptions, ¬ e.holds zgrada := by
  intro e he
  rw [List.mem_singleton.mp he]
  exact (by decide : ¬ 10000 < 8000)

theorem clash (s : Situation) : Deontic.Clash stav2a.deontic stav4a.deontic s := by
  intro o h
  have e₁ : o = .gradonacelnik := h.1
  have e₂ : o = .ministarstvo := h.2
  rw [e₁] at e₂
  cases e₂

/-- Urban planning consent for a building listed as of significance for the Canton that lies on two municipalities of the
Grad: st. 2 tač. a sends the request to the Gradonačelnik, st. 4 tač. a to the Ministry; the conditions cross and no clause
orders the two. -/
theorem conflict : GenuineConflict stav2a stav4a :=
  ⟨zgrada, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 2, rfl⟩,
    ⟨⟨rfl, rfl⟩, not_large⟩, clash _⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { zgrada with odZnacajaZaKanton := false }) ⟨rfl, Nat.le_refl 2, rfl⟩
        (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := { zgrada with opcineUGradu := 1 }) ⟨rfl, rfl⟩
        (fun h => absurd h.2.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The conflict does not depend on st. 4 tač. a also naming infrastructure. -/
theorem conflict_buildings_only : GenuineConflict stav2a stav4aGradjevine :=
  ⟨zgrada, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 2, rfl⟩,
    ⟨⟨⟨rfl, rfl⟩, rfl⟩, not_large⟩, clash _⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { zgrada with odZnacajaZaKanton := false }) ⟨rfl, Nat.le_refl 2, rfl⟩
        (fun h => Bool.noConfusion h.1.2))
      (not_moreSpecific_of (t := { zgrada with opcineUGradu := 1 }) ⟨⟨rfl, rfl⟩, rfl⟩
        (fun h => absurd h.2.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: over 10 000 m2 čl. 141 st. 1 tač. c takes the building from the Ministry. -/
theorem apart_if_large (s : Situation) (h : 10000 < s.korisnaPovrsina) : ¬ Collide stav2a stav4a s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0848CrossCheck
