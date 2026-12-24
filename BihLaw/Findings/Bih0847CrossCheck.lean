import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0847, cross-check (MH-1151)

Second formalization, written without reading `BihLaw.Findings.Bih0847` or the finding's explanation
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

**Readings.**

* 'Od značaja za Kanton' is no open term: the Assembly's special act (st. 5) lists the buildings and works.
* The conduct is which body the request is submitted to as the competent one (st. 6). One consent is given for one change
  in space, and the body that gave it gives the building permit (čl. 72), so submitting to both is not a way of honouring
  both paragraphs.
* The situations are requests submitted under this law (čl. 178 st. 3), outside the Federal Ministry's list (FBiH law on
  spatial planning čl. 40).
* Item 1 b covers infrastructure crossing a municipal border too, for the part in the municipality.
* *Lex specialis* is the doubtful point. As written, st. 4 tač. a is one item for buildings and infrastructure, so its
  conditions cross those of st. 1 tač. b (`conflict`). But taken alone, its infrastructure limb, if 'infrastruktura' there
  means the three kinds st. 1 tač. b lists, is strictly narrower than st. 1 tač. b, and the pair is settled for the Ministry
  (`settled_by_limb`): giving way to st. 1 would leave that limb without any case, while st. 1 keeps all other
  infrastructure.
-/

namespace BihLaw.Findings.Bih0847CrossCheck

open BihLaw

/-- What is to be built. -/
inductive Predmet where
  | saobracajna
  | komunalna
  | energetska
  /-- other infrastructure, e.g. telecommunications (čl. 2 tač. g names it apart from the three) -/
  | drugaInfrastruktura
  /-- a building that is not infrastructure -/
  | zgrada
  deriving Repr, DecidableEq

/-- 'saobraćajne, komunalne i energetske infrastrukture' -/
def Predmet.IzTackeB : Predmet → Prop
  | .saobracajna | .komunalna | .energetska => True
  | .drugaInfrastruktura | .zgrada => False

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
  predmet : Predmet
  /-- on how many municipalities' area it lies -/
  brojOpcina : Nat
  /-- listed as 'od značaja za Kanton' in the Assembly's special act (st. 5) -/
  odZnacajaZaKanton : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

/-- Čl. 48 st. 1 tač. b: transport, communal and energy infrastructure on the area of a municipality, or the part of it
there: the request goes to the municipal mayor. -/
def stav1b : Norm Situation Organ :=
  { source := src "čl. 48 st. 1 tač. b", enacted := 20170630,
    scope := fun s => s.predmet.IzTackeB ∧ 1 ≤ s.brojOpcina,
    deontic := .duty fun _ o => o = .opcinskiNacelnik }

/-- Čl. 48 st. 4 tač. a: urban planning consent for 'izgradnju građevina i infrastrukture od značaja za Kanton': the
request goes to the Ministry. -/
def stav4a : Norm Situation Organ :=
  { source := src "čl. 48 st. 4 tač. a", enacted := 20170630,
    scope := fun s => s.akt = .urbanistickaSaglasnost ∧ s.odZnacajaZaKanton = true ∧ 1 ≤ s.brojOpcina,
    deontic := .duty fun _ o => o = .ministarstvo }

/-- A road of significance for the Canton inside one municipality. -/
def cesta : Situation := ⟨.urbanistickaSaglasnost, .saobracajna, 1, true⟩

theorem unsettled : ¬ Settled stav1b stav4a ∧ ¬ Settled stav4a stav1b :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { cesta with odZnacajaZaKanton := false }) ⟨trivial, Nat.le_refl 1⟩
      (fun h => Bool.noConfusion h.2.1))
    (not_moreSpecific_of (t := { cesta with predmet := .zgrada }) ⟨rfl, rfl, Nat.le_refl 1⟩ (fun h => h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Urban planning consent for a road of significance for the Canton inside one municipality: transport infrastructure on
the area of the municipality (st. 1 tač. b, the mayor) and infrastructure of significance for the Canton (st. 4 tač. a,
the Ministry). The items are taken whole, as written. -/
theorem conflict : GenuineConflict stav1b stav4a := by
  refine ⟨cesta, ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, Nat.le_refl 1⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Nat.le_refl 1⟩, ?_⟩, unsettled⟩
  intro o h
  have e₁ : o = .opcinskiNacelnik := h.1
  have e₂ : o = .ministarstvo := h.2
  rw [e₁] at e₂
  cases e₂

/-! ## The other reading: the infrastructure limb of st. 4 tač. a as a rule of its own -/

/-- 'izgradnju … infrastrukture od značaja za Kanton', with 'infrastruktura' as listed in st. 1 tač. b. -/
def stav4aInfrastruktura : Norm Situation Organ :=
  { stav4a with scope := fun s => stav4a.scope s ∧ s.predmet.IzTackeB }

/-- On that reading the Ministry's rule is the special one and nothing points back: no genuine conflict. -/
theorem settled_by_limb : Settled stav4aInfrastruktura stav1b :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2, h.1.2.2⟩,
      { cesta with odZnacajaZaKanton := false }, ⟨trivial, Nat.le_refl 1⟩, fun h => Bool.noConfusion h.1.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_by_limb : ¬ GenuineConflict stav1b stav4aInfrastruktura :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_by_limb) h

end BihLaw.Findings.Bih0847CrossCheck
