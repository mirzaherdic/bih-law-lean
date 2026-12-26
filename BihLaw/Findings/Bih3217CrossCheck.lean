import BihLaw.Defeasible

/-!
# BIH-3217, cross-check (MH-2404)

Independent second formalization, written from the claim and the articles only.
Refund of the excise on alcohol used to make medicines: the law gives it to every entrepreneur or
legal person who uses the alcohol so and on whose alcohol the excise was paid; the rulebook refunds
only on proof that the alcohol was bought from an excise payer.
-/

namespace BihLaw.Findings.Bih3217CrossCheck

/-- What the alcohol is used for (law čl. 31 st. 2). -/
inductive Use where
  | medicines
  | medicalPurposes
  /-- ethyl alcohol as material for cleaning agents, cosmetics and other products free of excise -/
  | exciseFreeProducts
  | other
  deriving DecidableEq, Repr

/-- A claim for refund of the excise on purchased alcohol. -/
structure Claim where
  /-- 'Preduzetnik i pravna lica' -/
  entrepreneurOrLegalPerson : Bool
  use : Use
  /-- for `exciseFreeProducts` the law speaks of 'etil alkohol' only -/
  ethylAlcohol : Bool
  /-- the excise on this alcohol was paid ('uplaćenog iznosa akcize'), by whoever owed it -/
  excisePaid : Bool
  /-- the claim was filed with the UIO (čl. 31 st. 4) -/
  filed : Bool
  /-- the claimant has other indirect tax debts to be set off first (procedure law čl. 14 st. 1) -/
  otherTaxDebts : Bool
  /-- the seller is a registered excise payer (law čl. 12 and 13: producer or importer, or who buys
  spirits directly from a citizen producer) -/
  sellerIsExcisePayer : Bool
  /-- rulebook čl. 50 st. 3 a: decision on registration for the activity -/
  registrationProof : Bool
  /-- rulebook čl. 50 st. 3 c: invoice with the clause on the excise contained in the price -/
  invoiceWithExciseClause : Bool
  /-- rulebook čl. 50 st. 3 d: proof that the buyer paid -/
  paymentProof : Bool
  deriving DecidableEq, Repr

/-- The uses for which čl. 31 st. 2 of the law, and čl. 50 st. 1 and 2 of the rulebook, give the refund. -/
def coveredUse (s : Claim) : Prop :=
  s.use = .medicines ∨ s.use = .medicalPurposes ∨
    (s.use = .exciseFreeProducts ∧ s.ethylAlcohol = true)

/-- The conduct judged: is the excise refunded on the claim? -/
abbrev Refunded := Bool

def lawSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o akcizama u Bosni i Hercegovini"
  gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22"
  article := "čl. 31 st. 2"

def rulebookSource : Source where
  jurisdiction := .state
  rank := .bylaw
  act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini"
  gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22"
  article := "čl. 50 st. 3 tač. b"

/-- Law čl. 31 st. 2: "Preduzetnik i pravna lica koja koriste alkohol za proizvodnju lijekova i/ili u
medicinske svrhe, kao i etil alkohol koji koriste kao repromaterijal u proizvodnji sredstava za
čišćenje i pranje, kozmetičkih proizvoda i ostalih proizvoda na koje se ne plaća akciza imaju pravo na
povrat uplaćenog iznosa akcize." St. 4: "Zahtjev za povrat uplaćene akcize podnosi se UIO."
Procedure law čl. 14 st. 1: the refund follows "Nakon poravnanja drugih obaveza … u skladu s
odredbama propisanim zakonom za svaki indirektni porez". Nothing is said of the seller. St. 6 lets the
Governing Board set conditions only for the refund "na bazi normativa potrošnje po metru kvadratnom
površine koja se zagrijava" (heating oil). -/
def refundRight : Norm Claim Refunded where
  source := lawSource
  scope s := s.entrepreneurOrLegalPerson = true ∧ coveredUse s ∧ s.excisePaid = true ∧
    s.filed = true ∧ s.otherTaxDebts = false
  deontic := .permission fun _ c => c = true

/-- Rulebook čl. 50 st. 3: "Povrat plaćene akcize iz stava (1) i (2) ovog člana vrši se na osnovu
pismenog zahtjeva preduzetnika i/ili pravnog lica, i uz isti se prilažu sljedeći dokazi: a) kopiju
rješenja … b) da je nabavka izvršena od poreznog obveznika iz člana 13. Zakona; c) kopiju fakture koja
će sadržavati i klauzulu … d) dokaz kupca o izvršenom plaćanju." A refund is lawful only with every
proof, and proof b can exist only when the seller is an excise payer. -/
def proofOfSeller : Norm Claim Refunded where
  source := rulebookSource
  scope s := s.entrepreneurOrLegalPerson = true ∧ coveredUse s ∧ s.excisePaid = true ∧ s.filed = true
  deontic := .duty fun s c => c = true →
    s.registrationProof = true ∧ s.sellerIsExcisePayer = true ∧
      s.invoiceWithExciseClause = true ∧ s.paymentProof = true

/-- A registered maker of medicines bought alcohol from a wholesaler who neither makes nor imports it. -/
def witness : Claim where
  entrepreneurOrLegalPerson := true
  use := .medicines
  ethylAlcohol := true
  excisePaid := true
  filed := true
  otherTaxDebts := false
  sellerIsExcisePayer := false
  registrationProof := true
  invoiceWithExciseClause := true
  paymentProof := true

/-- Witness: a registered maker of medicines buys alcohol from a wholesaler. The producer paid the
excise at its first sale, the wholesaler's invoice states the excise in the price, and the maker has
paid. The wholesaler is no excise payer (law čl. 12: producers and importers). All conditions of
čl. 31 st. 2 are met, so the refund is due; the rulebook does not let it be made, for the proof of
čl. 50 st. 3 b cannot exist. A bylaw against its law: *superior* does not cure it. -/
theorem conflict : GenuineConflict refundRight proofOfSeller := by
  refine ⟨witness, ⟨⟨by simp [refundRight, coveredUse, witness], by simp [refundRight]⟩,
    ⟨by simp [proofOfSeller, coveredUse, witness], by simp [proofOfSeller]⟩, ?_⟩, ?_⟩
  · exact ⟨true, rfl, fun h => by simp [witness] at h⟩
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law's norm is the one to apply. -/
theorem law_prevails : Prevails refundRight proofOfSeller witness := by
  refine ⟨⟨by simp [refundRight, coveredUse, witness], by simp [refundRight]⟩,
    ⟨by simp [proofOfSeller, coveredUse, witness], by simp [proofOfSeller]⟩,
    ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.2.1 (by simp [SameRank, refundRight, proofOfSeller, lawSource, rulebookSource])
  | posterior => exact absurd h.2.1 (by simp [SameRank, refundRight, proofOfSeller, lawSource, rulebookSource])
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Control: with an excise payer as seller and the other proofs, nothing collides. -/
theorem no_collision_if_seller_pays (s : Claim) (hs : s.sellerIsExcisePayer = true)
    (ha : s.registrationProof = true) (hc : s.invoiceWithExciseClause = true)
    (hd : s.paymentProof = true) : ¬ Collide refundRight proofOfSeller s := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => ⟨ha, hs, hc, hd⟩

end BihLaw.Findings.Bih3217CrossCheck
