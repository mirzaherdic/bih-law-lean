import BihLaw.Defeasible

/-!
# BIH-3898: a joint-stock company that meets a criterion but never made a public offer: not open (FBiH Zakon o privrednim društvima čl. 105 st. 3) and open (čl. 105 st. 6)

Formalized in MH-84. Službene novine Federacije BiH 81/15, 75/21.

* čl. 105 st. 3: 'Otvorena dionička društva su društva čije su dionice emitovane putem javne ponude i koja ispunjavaju jedan od sljedećih kriterija: a) radi se o bankama ili društvima za osiguranje ili b) da imaju osnovni kapital najmanje u iznosu od 4.000.000,00 KM i najmanje 40 dioničara.'
* čl. 105 st. 6: 'Zatvoreno dioničko društvo postaje otvoreno kada ispuni jedan od kriterija iz stava (3) ovog člana.'
* čl. 105 st. 2: a joint-stock company is open or closed. St. 4: a public offer is one under the law on the securities market. St. 5: 'Otvoreno dioničko društvo ne može ograničiti prijenos dionica trećim licima': what follows from being open.

**What is compared.** St. 3 joins the public offer and a criterion with 'i'. So it says two things: with both a company is open, and without a public offer it is not. Only the second meets st. 6, and its cases are the companies that never made a public offer (`notOpenWithoutOffer`).
The conditions cross: st. 6 also covers a closed company that did make an offer and meets a criterion only later, where both paragraphs agree (`agree_after_offer`).

**Readings not taken** (controls): st. 3 taken as one rule for all joint-stock companies (`settled_if_definition_compared_whole`: st. 6, on closed companies that come to meet a criterion, is then narrower and prevails); 'kriterij' in st. 6 with the public offer in it (`no_collision_if_offer_is_criterion`).
-/

namespace BihLaw.Findings.Bih3898

open BihLaw

/-- A joint-stock company on the day its status is judged. -/
structure Company where
  /-- its shares were issued by a public offer (st. 3, 4) -/
  publicOffer : Bool
  /-- 'bankama ili društvima za osiguranje' -/
  bankOrInsurer : Bool
  /-- basic capital in KM -/
  capital : Nat
  shareholders : Nat
  /-- it was a closed company until this day -/
  closedBefore : Bool
  deriving Repr

/-- 'jedan od sljedećih kriterija': item a or item b of st. 3. -/
def Company.Criterion (s : Company) : Prop :=
  s.bankOrInsurer = true ∨ (4000000 ≤ s.capital ∧ 40 ≤ s.shareholders)

/-- The conduct of whoever applies the act (the company in its statute, the Commission, a court): whether the company is treated as open. -/
abbrev TreatedAsOpen := Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima", gazette := "Službene novine Federacije BiH 81/15, 75/21", article := article }

/-- Čl. 105 st. 3 (quoted above), for a company whose shares were not issued by a public offer: it is not an open company. -/
def notOpenWithoutOffer : Norm Company TreatedAsOpen :=
  { source := src "čl. 105 st. 3", enacted := 20151022, scope := fun s => s.publicOffer = false, deontic := .duty fun _ c => c = false }

/-- Čl. 105 st. 6 (quoted above): a closed company that meets a criterion is open from then on. -/
def becomesOpen : Norm Company TreatedAsOpen :=
  { source := src "čl. 105 st. 6", enacted := 20151022, scope := fun s => s.closedBefore = true ∧ s.Criterion, deontic := .duty fun _ c => c = true }

/-- The founders took all shares; the capital is 4.200.000 KM; an inheritance raises the number of shareholders from 39 to 40. -/
def witness : Company :=
  { publicOffer := false, bankOrInsurer := false, capital := 4200000, shareholders := 40, closedBefore := true }

theorem witness_criterion : witness.Criterion := Or.inr ⟨by decide, by decide⟩

theorem collision : Collide notOpenWithoutOffer becomesOpen witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, witness_criterion⟩, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2)⟩

/-- A closed company that made a public offer and now reaches 40 shareholders. -/
def offered : Company := { witness with publicOffer := true }

/-- The witness falls under both paragraphs: no public offer (st. 3), and a closed company that now meets item b (st. 6). Neither is narrower: `offered` falls only under st. 6, a small company without an offer only under st. 3. -/
theorem conflict : GenuineConflict notOpenWithoutOffer becomesOpen :=
  ⟨witness, collision,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with closedBefore := false }) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := offered) ⟨rfl, witness_criterion⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- St. 3 as one rule for every joint-stock company: open exactly with a public offer and a criterion. -/
def definition : Norm Company TreatedAsOpen :=
  { source := src "čl. 105 st. 3", enacted := 20151022, scope := fun _ => True, deontic := .duty fun s c => c = true ↔ (s.publicOffer = true ∧ s.Criterion) }

/-- After a public offer st. 3 and st. 6 say the same. -/
theorem agree_after_offer : ¬ Collide definition becomesOpen offered :=
  fun h => h.2.2 true ⟨⟨fun _ => ⟨rfl, witness_criterion⟩, fun _ => rfl⟩, rfl⟩

/-- Compared whole, st. 6 is strictly narrower and prevails; st. 3 keeps the companies that did not become open from closed. -/
theorem settled_if_definition_compared_whole : Settled becomesOpen definition :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, { witness with closedBefore := false }, trivial, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The reading not taken: to meet 'jedan od kriterija iz stava (3)' a company needs all that st. 3 asks for, the public offer included. -/
def becomesOpenWithOffer : Norm Company TreatedAsOpen :=
  { becomesOpen with scope := fun s => s.closedBefore = true ∧ s.publicOffer = true ∧ s.Criterion }

theorem no_collision_if_offer_is_criterion (s : Company) : ¬ Collide notOpenWithoutOffer becomesOpenWithOffer s :=
  fun h => Bool.noConfusion (h.1.1.symm.trans h.2.1.1.2.1)

end BihLaw.Findings.Bih3898
