import BihLaw.Defeasible

/-!
# BIH-3898, blind cross-check (MH-2611)

Independent second formalization, from the claim and the corpus text only. Čl. 105 st. 3 makes a joint-stock company open when its shares
were issued by public offer **and** it meets one of two criteria. St. 6 makes a closed company open when it meets one of the criteria.
A closed company that reaches 4.000.000 KM and 40 shareholders without ever making a public offer is not open by st. 3 and open by st. 6.
-/

namespace BihLaw.Findings.Bih3898CrossCheck

/-- Zakon o privrednim društvima, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o privrednim društvima"
    gazette := "Službene novine Federacije BiH 81/15, 75/21"
    article }

/-- A joint-stock company that was closed until now, whose status is to be decided. St. 2 knows only open and closed companies. -/
structure Situation where
  /-- its shares were issued by public offer, in accordance with the Zakon o tržištu vrijednosnih papira (st. 4) -/
  publicOffer : Bool
  /-- a bank or an insurance company (st. 3 a) -/
  bankOrInsurer : Bool
  /-- share capital in KM -/
  capital : Nat
  shareholders : Nat

/-- 'jedan od sljedećih kriterija: a) radi se o bankama ili društvima za osiguranje ili b) da imaju osnovni kapital najmanje u iznosu od
4.000.000,00 KM i najmanje 40 dioničara'. The public offer stands before the list and is none of the criteria. -/
def Criterion (s : Situation) : Prop :=
  s.bankOrInsurer = true ∨ (4000000 ≤ s.capital ∧ 40 ≤ s.shareholders)

/-- The status by which the company is treated, by itself and by others. An open one may not restrict the transfer of its shares to third
persons (st. 5). -/
inductive Status where
  | openCompany
  | closedCompany
  deriving DecidableEq

/-- čl. 105 st. 3: 'Otvorena dionička društva su društva čije su dionice emitovane putem javne ponude i koja ispunjavaju jedan od
sljedećih kriterija'. A definition: a company is open exactly when both hold. -/
def definition : Norm Situation Status where
  source := law "čl. 105 st. 3"
  scope _ := True
  deontic := .duty fun s c => c = .openCompany ↔ (s.publicOffer = true ∧ Criterion s)

/-- čl. 105 st. 6: 'Zatvoreno dioničko društvo postaje otvoreno kada ispuni jedan od kriterija iz stava (3) ovog člana.' The rule on when a
closed company changes its status: its condition for the change is written, like that of st. 3, in what it says of the status. The other
way to write it is `whenMet` below. -/
def becomesOpen : Norm Situation Status where
  source := law "čl. 105 st. 6"
  scope _ := True
  deontic := .duty fun s c => Criterion s → c = .openCompany

/-- A closed company, no bank or insurer, reaches exactly 4.000.000 KM and 40 shareholders. It never made a public offer. -/
def witness : Situation := { publicOffer := false, bankOrInsurer := false, capital := 4000000, shareholders := 40 }

theorem criterion_witness : Criterion witness := Or.inr ⟨Nat.le_refl _, Nat.le_refl _⟩

theorem clash : ∀ c : Status, ¬ ((c = .openCompany ↔ (witness.publicOffer = true ∧ Criterion witness)) ∧
    (Criterion witness → c = .openCompany)) := by
  intro c ⟨h1, h2⟩
  have h := (h1.1 (h2 criterion_witness)).1
  cases h

theorem collide : Collide definition becomesOpen witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, clash⟩

theorem unsettled : ¬ Settled definition becomesOpen ∧ ¬ Settled becomesOpen definition :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness is a joint-stock company, so st. 3 says whether it is open: no, for want of a public offer. It was closed and now meets the
criterion of st. 3 b, so st. 6 makes it open. -/
theorem conflict : GenuineConflict definition becomesOpen := ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- St. 6 with 'kada ispuni jedan od kriterija' as a condition of the rule. -/
def whenMet : Norm Situation Status :=
  { becomesOpen with scope := Criterion, deontic := .duty fun _ c => c = .openCompany }

/-- Written so, st. 6 is strictly narrower than st. 3 and *lex specialis* would settle the pair for it. -/
theorem settled_if_special : Settled whenMet definition := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  refine ⟨{ witness with capital := 50000 }, trivial, ?_⟩
  simp [whenMet, Criterion, witness]

/-- Why that is not the end of it: if st. 6 prevails wherever its words reach, a company is open exactly when it meets a criterion, whether
or not it made a public offer. The words 'čije su dionice emitovane putem javne ponude i' of st. 3 would then decide no case of a closed
company. A special rule leaves the general one other cases. -/
theorem offer_idle_if_st6_prevails (s : Situation) (c : Status)
    (h6 : Criterion s → c = .openCompany)
    (h3 : ¬ Criterion s → (c = .openCompany ↔ (s.publicOffer = true ∧ Criterion s))) :
    c = .openCompany ↔ Criterion s := by
  refine ⟨fun hc => ?_, h6⟩
  exact Classical.byContradiction fun hn => hn ((h3 hn).1 hc).2

/-- The requirement of a public offer where alone it matters, for companies that meet a criterion: the same cases as st. 6. -/
def offerNeeded : Norm Situation Status :=
  { definition with scope := Criterion }

/-- Compared there, neither rule is narrower, also with the condition of st. 6 in its scope. -/
theorem conflict_on_equal_cases : GenuineConflict offerNeeded whenMet := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl criterion_witness, Norm.applies_of_no_exceptions rfl criterion_witness, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  exact fun c ⟨h1, h2⟩ => clash c ⟨h1, fun _ => h2⟩

/-- Reading not taken: st. 6 tacitly keeps the public offer. -/
def becomesOpenIfOffered : Norm Situation Status :=
  { becomesOpen with deontic := .duty fun s c => (s.publicOffer = true ∧ Criterion s) → c = .openCompany }

/-- Then nothing collides, but st. 6 names only 'jedan od kriterija', and st. 3 numbers the criteria a) and b). -/
theorem no_collision_if_offer_kept (s : Situation) : ¬ Collide definition becomesOpenIfOffered s := by
  intro hc
  by_cases h : s.publicOffer = true ∧ Criterion s
  · exact hc.2.2 .openCompany ⟨⟨fun _ => h, fun _ => rfl⟩, fun _ => rfl⟩
  · exact hc.2.2 .closedCompany ⟨⟨fun e => (by cases e), fun e => absurd e h⟩, fun e => absurd e h⟩

/-- A company that did make a public offer: st. 3 and st. 6 agree. -/
theorem no_collision_with_offer (s : Situation) (ho : s.publicOffer = true) : ¬ Collide definition becomesOpen s := by
  intro hc
  by_cases h : Criterion s
  · exact hc.2.2 .openCompany ⟨⟨fun _ => ⟨ho, h⟩, fun _ => rfl⟩, fun _ => rfl⟩
  · exact hc.2.2 .closedCompany ⟨⟨fun e => (by cases e), fun e => absurd e.2 h⟩, fun e => absurd e h⟩

end BihLaw.Findings.Bih3898CrossCheck
