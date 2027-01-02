import BihLaw.Defeasible

/-!
# BIH-4348: the canton's flats sold to the veterans who use them, without a competition and at the building price or for nothing (HNK Zakon o dopunskim pravima branilaca čl. 25 st. 2, 3) vs only by public competition and at the market price (FBiH Zakon o stvarnim pravima čl. 363 st. 1)

Formalized in MH-3749.

**The cantonal law** ("the Law"; Službene novine HNK 6/18, 4/21, 7/22, 11/23, applied in `corpus/`), čl. 25.
* st. 2: 'Stanovi dodijeljeni na korištenje po ranijim propisima od strane organa uprave čiji je pravni sljednik Ministarstvo … su predmet prometa nekretnina,
  i vrijednost istih se utvrđuje u visini prosječne građevinske cijene 1m2, s tim da se od tako utvrđene cijene u cijelosti oslobađaju plaćanja slijedeće kategorije'.
* st. 3: 'Pravo na kupovinu stana ima korisnik na čije ime glasi rješenje o dodijeli stana na korištenje ili njegov nasljednik prvog nasljednog reda …, ukoliko
  Ministarstvu podnese zahtjev … u roku od četiri godine'. The buyer is fixed, so there is no room for a competition.
* st. 4: the Government consents to the contract.

**The federal law** ("ZSP"; Službene novine Federacije BiH 66/13, 100/13, 32/19), čl. 363.
* st. 1: 'Nekretninama u vlasništvu Federacije, kantona i jedinica lokalne samouprave mogu raspolagati nadležna tijela tih jedinica samo na osnovu javnog konkursa i uz
  naknadu utvrđenu po tržišnoj cijeni, ako posebnim zakonom nije drugačije određeno.'
* st. 3 to 5: direct agreement for stated buildings (none is housing), exchange, dealings between public bodies. St. 6: a contrary contract is void.

**The open question: can a cantonal law be the 'poseban zakon' of st. 1?**
* If it can, čl. 363 gives way and nothing collides (`no_collision_if_cantonal_law_counts`). For it: st. 1 does not say 'federalnim zakonom'; it speaks of the
  cantons' own property; the Ustav Federacije BiH čl. III.4 tač. d leaves the housing policy to the cantons; čl. 25 plainly determines otherwise.
* If it cannot, the conflict is genuine (`conflict`). For it: where the ZSP means cantonal rules it says so ('važećim kantonalnim propisima', čl. 353 st. 2);
  st. 1 is a limit on the cantons, which each of them could lift for its own property; and st. 2 leaves the procedure to the federal minister.
No words decide, so both are proved, as in BIH-4555.
-/

namespace BihLaw.Findings.Bih4348

/-- The two readings of 'posebnim zakonom' in ZSP čl. 363 st. 1. -/
inductive SpecialLaw where
  | federalOnly
  /-- also a law of a canton -/
  | cantonalToo
  deriving DecidableEq, Repr

/-- A flat and the person who asks for it. Prices in KM. -/
structure Flat where
  /-- owned by the canton (its Ministry) -/
  cantonOwns : Bool
  /-- given for use under earlier rules by the body whose successor the Ministry is -/
  givenForUse : Bool
  /-- the decision names the buyer, or the buyer is the first-line heir of the one it names -/
  buyerIsUser : Bool
  /-- asked in writing within four years -/
  askedInTime : Bool
  /-- the Government's consent (čl. 25 st. 4) -/
  consent : Bool
  /-- of a category freed from paying (st. 2 items a to c) -/
  freed : Bool
  buildingPrice : Nat
  marketPrice : Nat
  /-- a case of ZSP čl. 363 st. 3, 4 or 5 -/
  directCase : Bool
  deriving Repr

structure Sale where
  competition : Bool
  price : Nat
  deriving Repr, DecidableEq

/-- The cases of čl. 25 st. 2 to 4 of the Law. -/
def Flat.Case25 (f : Flat) : Prop :=
  f.cantonOwns = true ∧ f.givenForUse = true ∧ f.buyerIsUser = true ∧ f.askedInTime = true ∧ f.consent = true

/-- Čl. 25 st. 2, 3, 4 (quoted above). Allows: the sale to the user without a competition, at the average building price, or for nothing to those freed. -/
def saleToUser : Norm Flat Sale :=
  { source := { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
                act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu",
                gazette := "Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23", article := "čl. 25 st. 2, 3, 4" }
    scope := Flat.Case25
    deontic := .permission fun f s => s.competition = false ∧ s.price = if f.freed then 0 else f.buildingPrice }

def zsp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o stvarnim pravima",
    gazette := "Službene novine Federacije BiH 66/13, 100/13, 32/19 (presuda Ustavnog suda FBiH)", article }

def directAgreement : Exception Flat := { source := zsp "čl. 363 st. 3, 4, 5", holds := fun f => f.directCase = true }

/-- 'ako posebnim zakonom nije drugačije određeno', for the Law: its čl. 25 determines otherwise, if a cantonal law counts. -/
def otherwiseByCanton (r : SpecialLaw) : Exception Flat :=
  { source := zsp "čl. 363 st. 1", holds := fun f => r = .cantonalToo ∧ f.Case25 }

/-- ZSP čl. 363 st. 1 (quoted above). Condition: property of a canton. Compliant: a competition, and at least the market price. Gives way to a special federal
law on every reading. -/
def competitionAndMarketPrice (r : SpecialLaw) : Norm Flat Sale :=
  { source := zsp "čl. 363 st. 1"
    scope := fun f => f.cantonOwns = true
    exceptions := [directAgreement, otherwiseByCanton r]
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o stvarnim pravima"
    deontic := .duty fun f s => s.competition = true ∧ f.marketPrice ≤ s.price }

/-- Every sale under čl. 25 collides with čl. 363 if a cantonal law is no 'poseban zakon', whatever the two prices are. -/
theorem always_collides (f : Flat) (h : f.Case25) (hd : f.directCase = false) :
    GenuineConflictAt saleToUser (competitionAndMarketPrice .federalOnly) f := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, ⟨h.1, ?_⟩, ⟨false, if f.freed then 0 else f.buildingPrice⟩, ⟨rfl, rfl⟩,
      fun hc => Bool.noConfusion hc.1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id (fun h => Jurisdiction.noConfusion h.1)⟩
  intro e he hh
  have he' : e = directAgreement ∨ e = otherwiseByCanton .federalOnly := by simpa [competitionAndMarketPrice] using he
  rcases he' with rfl | rfl
  · exact Bool.noConfusion (hd.symm.trans hh)
  · exact SpecialLaw.noConfusion hh.1

/-- The witness in words: a veteran asked in time to buy the canton's flat given to them for use, and the Government consents. The Ministry may sell it to
them without a competition for 60.000 KM; the market price is 100.000 KM. Čl. 363 allows a sale only by competition and at the market price, **if** a cantonal
law is no 'poseban zakon'. -/
theorem conflict : GenuineConflict saleToUser (competitionAndMarketPrice .federalOnly) :=
  ⟨⟨true, true, true, true, true, false, 60000, 100000, false⟩, always_collides _ ⟨rfl, rfl, rfl, rfl, rfl⟩ rfl⟩

/-- The price alone collides too: a competition would not cure a sale for nothing. -/
theorem price_alone (f : Flat) (hf : f.freed = true) (hm : 0 < f.marketPrice) (s : Sale) (hs : s.price = if f.freed then 0 else f.buildingPrice) :
    ¬ f.marketPrice ≤ s.price := by
  rw [hs, hf]
  exact Nat.not_le_of_gt hm

/-- On the other reading čl. 363 gives way in every case of čl. 25. -/
theorem no_collision_if_cantonal_law_counts (f : Flat) : ¬ Collide saleToUser (competitionAndMarketPrice .cantonalToo) f :=
  fun hc => not_collide_of_defeated_right
    ⟨otherwiseByCanton .cantonalToo, List.mem_cons_of_mem _ (List.mem_cons_self ..), rfl, hc.1.1⟩ hc

end BihLaw.Findings.Bih4348
