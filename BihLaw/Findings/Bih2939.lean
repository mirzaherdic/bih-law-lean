import BihLaw.Findings.Bih2938

/-!
# BIH-2939: acquiring or selling a category B firearm without a document in Hercegovačko-neretvanski kanton: a fine or prison up to one year (HNK weapons law čl. 65 st. 1 tač. a) vs prison up to three years (FBiH Krivični zakon čl. 371 st. 1)

Formalized in MH-2049. The federal norm, the situation type, the modelling choices and the reading as one offence are those of the module of BIH-2938.

**The cantonal law** ("HNK"): Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu, Službene novine Hercegovačko-neretvanskog kantona 5/17,
5/20; published 7. 6. 2017, in force on the eighth day after (čl. 83): 15. 6. 2017. 5/20 leaves čl. 65 alone.
* čl. 65 st. 1: 'Novčanom kaznom u iznosu od 500,00 do 5000,00 KM ili kaznom zatvora do jedne godine, kaznit će se fizička osoba ako: a) bez važeće
  isprave o oružju nabavlja, drži, nosi ili proda oružje ili bitne dijelove za oružje kategorije B, …'
* čl. 7 st. 3: 'Zabranjeno je nabavljanje, držanje ili nošenje oružja kategorije B bez odgovarajuće isprave o oružju.'

Čl. 65 st. 2 (a larger quantity) is BIH-2940. Essential parts, holding and carrying are under the cantonal article only, so they are no part of the
conflict. Selling is a second witness (`conflict_sale`): whoever sells a pistol they hold without a document has no authority to sell it.
-/

namespace BihLaw.Findings.Bih2939

open BihLaw Bih2938

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20", article }

/-- The description of HNK čl. 65 st. 1 tač. a: a natural person, no valid document, one of four acts, a category B weapon or an essential part. -/
def Described (s : Case) : Prop :=
  s.natural = true ∧ s.noDocument = true ∧ (s.act = .acquire ∨ s.act = .hold ∨ s.act = .carry ∨ s.act = .sell) ∧
    (s.object = .firearm .B ∨ s.object = .part .B)

/-- HNK čl. 65 st. 1 tač. a (quoted above). The court must stay within the band. -/
def cantonal : Norm Case Punishment :=
  { source := cantonalSource "čl. 65 st. 1 tač. a"
    enacted := 20170615
    scope := Described
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

theorem buyer_described : Described buyer := ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩

/-- The witness in words: a person in Mostar buys a pistol without a document. Two years of prison is within the band of KZ čl. 371 st. 1 and above
the cantonal one, which ends at one year. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨buyer,
    ⟨Norm.applies_of_no_exceptions rfl Bih2938.buyer_described, Norm.applies_of_no_exceptions rfl buyer_described,
      .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- A person sells a pistol they have no document for. -/
def seller : Case := { buyer with act := .sell }

/-- The same for a sale. -/
theorem conflict_sale : GenuineConflict federal cantonal :=
  ⟨seller,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨Or.inr (Or.inr (Or.inl rfl)), trivial⟩⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inr (Or.inr rfl)), Or.inl rfl⟩,
      .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The cantonal band as the choice it gives the court. -/
def cantonalChoice : Norm Case Punishment :=
  { cantonal with deontic := .permission fun _ p => fineOrPrisonTo 12 p }

/-- The other end: the canton allows a fine, the KZ prison only (a case without particularly mitigating circumstances). -/
theorem conflict_fine : GenuineConflict cantonalChoice federalLimit :=
  ⟨buyer,
    ⟨Norm.applies_of_no_exceptions rfl buyer_described, Norm.applies_of_no_exceptions rfl Bih2938.buyer_described, .fine, trivial, id⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- If the act were two offences, nothing would collide. -/
theorem no_collision_if_two (s : Case) :
    ¬ Collide (onlyFederal federal (prisonFromTo 1 36)) (onlyCantonal cantonal (fineOrPrisonTo 12)) s :=
  Bih2938.no_collision_if_two _ _ _ _ s

/-- If both provisions stood in one legal order, the later cantonal one would prevail. -/
theorem settled_if_one_order :
    Settled { cantonal with source := { cantonalSource "čl. 65 st. 1 tač. a" with jurisdiction := .fbih } } federal :=
  settled_of_later rfl rfl (by decide) (by decide) (by decide)
    (not_moreSpecific_of (t := explosivesSeller) explosivesSeller_described
      (fun h => h.2.2.2.elim (fun e => Object.noConfusion e) (fun e => Object.noConfusion e))) rfl id id id

end BihLaw.Findings.Bih2939
