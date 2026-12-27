import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3541: goods sold in quantity under another's name to deceive consumers: one to five years (čl. 260 st. 2) vs up to three years and a fine (čl. 272 st. 1)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2469.

The law: 'Ko se u namjeri da obmane kupce ili korisnike usluga posluži tuđim poslovnim imenom, tuđom geografskom oznakom porijekla, tuđim žigom ili tuđom drugom posebnom oznakom robe ili usluga …,
kazniće se kaznom zatvora od šest mjeseci do tri godine.' (čl. 260 st. 1). 'Ko u svrhu prodaje u većoj količini ili vrijednosti nabavlja, proizvodi, prerađuje, stavlja u promet, daje u zakup ili
skladišti robu iz stava 1. ovog člana ili se bavi pružanjem usluga neovlašteno koristeći tuđe oznake, kazniće se kaznom zatvora od jedne do pet godina.' (čl. 260 st. 2). 'Ko u namjeri
obmanjivanja potrošača stavi u promet proizvode u većem obimu sa oznakom u koju su uneseni podaci koji ne odgovaraju sadržini, porijeklu ili kvalitetu proizvoda, stavlja u promet proizvode koji po
svojoj težini ili kvalitetu ne odgovaraju onome što se redovno pretpostavlja kod takvih proizvoda, ili na proizvode stavlja oznaku zaštite za proizvode koji nisu zaštićeni, ili stavi u promet
proizvode bez oznake … kad je ovakva oznaka propisana, kazniće se kaznom zatvora do tri godine i novčanom kaznom.' (čl. 272 st. 1).

Modelling choices.
* Which paragraph of čl. 260? The candidate named st. 1. But čl. 272 asks for a false label on products put on the market 'u većem obimu', and st. 2 of čl. 260 takes the sale 'u većoj količini ili
  vrijednosti' of goods with another's sign: st. 1 gives way (`st1_gives_way`), and the pair is st. 2 against čl. 272 st. 1.
* Does st. 2 also need the aim to deceive? It says 'robu iz stava 1' and does not repeat the aim. It is written here with the aim, the narrower reading; without it the conflict is the same:
  `conflict_without_aim`.
* Does 'porijeklo' (čl. 272) cover the maker, or only the place? The code does not say, and no RS law on trade marks or consumers is in corpus/. The label of the witness names another's firm with its
  seat, so it is false as to both. The wide reading: `conflict_if_maker_is_origin`.
* The conditions cross. Čl. 272: any false label, also under one's own brand. Čl. 260 st. 2: also services, production and storage, and buyers who are not consumers ('kupce' against 'potrošača').
  They cross also where only the sale of goods is compared, on the wide reading of 'porijeklo': `conflict_sale_only`. If in that comparison every buyer were a consumer, čl. 260 st. 2 would be the
  special rule: `settled_if_buyers_are_consumers`. Not taken: čl. 260 and 272 st. 1 use two words, though čl. 272 st. 2 has 'kupaca' under the heading 'Obmanjivanje potrošača'.
* One offence: the same trader, the same goods, the same label, the same deceived buyers. Only čl. 260 adds something, the owner of the sign ('tuđim'); čl. 272 names no harm in this act that čl. 260
  leaves out. Whoever takes čl. 260 to protect the owner alone has two offences. As for BIH-2248, this is the main doubt.
* Mitigation (čl. 53, 54) lowers a minimum and never lifts a maximum: the witness sentence is above a maximum.
* Conduct: the term of prison the court determines for the act, in months. A fine beside it is left out: it does not change whether the term is within a band. A statutory band bounds the
  court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide.
* Were the act two offences, čl. 56 st. 1 would have a sentence determined for each and nothing would collide: `no_collision_if_two`. The test is in
  `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act".
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence (as čl. 249 st. 1 does).
-/

namespace BihLaw.Findings.Bih3541

/-- 'Kaznom zatvora od … do …', in months; 'do …' starts at the general minimum of three months (čl. 46 st. 1). -/
def prisonFromTo (lo hi : Nat) (months : Nat) : Prop := lo ≤ months ∧ months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- One act of a trader. -/
structure Case where
  /-- Another's business name, mark, geographical indication or other special sign is used without authorisation (čl. 260). -/
  anothersSign : Bool
  /-- The aim is to deceive consumers ('potrošača', čl. 272); they are buyers too (čl. 260). -/
  aimConsumers : Bool
  /-- The aim is to deceive buyers who are not consumers, or users of services ('kupce ili korisnike usluga', čl. 260). -/
  aimOtherBuyers : Bool
  /-- Products are put on the market (čl. 260 st. 2, 272). -/
  marketsProducts : Bool
  /-- For such a sale goods are procured, made, processed, leased or stored, or services are provided (čl. 260 st. 2). -/
  otherHandling : Bool
  /-- A larger extent or quantity ('u većem obimu', čl. 272; 'u većoj količini', čl. 260 st. 2). -/
  largeQuantity : Bool
  /-- A larger value (čl. 260 st. 2). -/
  largeValue : Bool
  /-- The label's data are false as to the place the product comes from. -/
  falsePlace : Bool
  /-- The label's data are false as to who made the product. -/
  falseMaker : Bool
  /-- The label's data are false as to content or quality. -/
  falseContentQuality : Bool
  /-- Another form of čl. 272 st. 1: weight or quality below the usual, a false sign of protection, a prescribed label missing. -/
  otherForm272 : Bool
  /-- A network of resellers, or a gain over 50,000 KM (čl. 260 st. 3). -/
  networkOrGain : Bool
  deriving Repr

/-- The aim of čl. 260 st. 1. -/
def AimBuyers (s : Case) : Prop := s.aimConsumers = true ∨ s.aimOtherBuyers = true

/-- What čl. 260 st. 2 adds to the use of the sign. -/
def Trade (s : Case) : Prop :=
  (s.marketsProducts = true ∨ s.otherHandling = true) ∧ (s.largeQuantity = true ∨ s.largeValue = true)

/-- Čl. 272 st. 1, with 'porijeklo' read as `origin`. -/
def Deceives (origin : Case → Prop) (s : Case) : Prop :=
  s.aimConsumers = true ∧
    ((s.marketsProducts = true ∧ s.largeQuantity = true ∧ (origin s ∨ s.falseContentQuality = true)) ∨ s.otherForm272 = true)

/-- Čl. 260 st. 3: 'Ako je učinilac iz stava 2. ovog člana organizovao mrežu preprodavaca ili posrednika ili je pribavio imovinsku korist koja prelazi iznos od 50.000 KM …'. -/
def graver260 : List (Exception Case) := [{ source := kzSource "čl. 260 st. 3", holds := fun s => s.networkOrGain = true }]

/-- Čl. 260 st. 2, quoted above, with the aim of st. 1. The court may impose any term of the band. -/
def brandTrade : Norm Case Nat :=
  { source := kzSource "čl. 260 st. 2"
    scope := fun s => s.anothersSign = true ∧ AimBuyers s ∧ Trade s
    exceptions := graver260
    deontic := .permission fun _ m => prisonFromTo 12 60 m }

/-- Čl. 272 st. 1, quoted above; 'porijeklo' is the place only. The court must stay within the band. -/
def mislabelled : Norm Case Nat :=
  { source := kzSource "čl. 272 st. 1"
    scope := Deceives fun s => s.falsePlace = true
    exceptions := []
    deontic := .duty fun _ m => prisonFromTo 3 36 m }

/-- Witness: a large lot of jam made elsewhere, sold in shops with a label that names a known firm and its seat as the maker. -/
def witness : Case :=
  { anothersSign := true, aimConsumers := true, aimOtherBuyers := false, marketsProducts := true, otherHandling := false, largeQuantity := true, largeValue := false,
    falsePlace := true, falseMaker := true, falseContentQuality := false, otherForm272 := false, networkOrGain := false }

/-- The trader's own brand with a false place of production: čl. 272 only. -/
def ownBrand : Case := { witness with anothersSign := false, falseMaker := false }

/-- The same goods sold to a firm for its canteen, no consumer being deceived: čl. 260 only. -/
def firmBuyer : Case := { witness with aimConsumers := false, aimOtherBuyers := true }

theorem no_graver : ∀ e ∈ graver260, ¬ e.holds witness := by simp [graver260, witness]

theorem brand_scope : witness.anothersSign = true ∧ AimBuyers witness ∧ Trade witness := ⟨rfl, Or.inl rfl, Or.inl rfl, Or.inl rfl⟩

/-- The witness in words: to deceive consumers a trader sells a large lot of jam with a label that names a known firm and its seat as the maker; another made it, elsewhere. The trader puts on the
market, in a larger quantity, goods that bear another's name (čl. 260 st. 2), and in a larger extent products whose label has false data on their origin (čl. 272 st. 1). Four years of prison are
within the first band and above the second, which ends at three years. Each article has cases the other lacks. -/
theorem conflict : GenuineConflict brandTrade mislabelled :=
  ⟨witness,
    ⟨⟨brand_scope, no_graver⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl, Or.inl rfl⟩⟩,
      48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := firmBuyer) ⟨rfl, Or.inr rfl, Or.inl rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ownBrand) ⟨rfl, Or.inl ⟨rfl, rfl, Or.inl rfl⟩⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 260 st. 1, the use of another's sign; the trade of st. 2 has a band of its own. -/
def brandUse : Norm Case Nat :=
  { source := kzSource "čl. 260 st. 1"
    scope := fun s => s.anothersSign = true ∧ AimBuyers s
    exceptions := [{ source := kzSource "čl. 260 st. 2", holds := Trade }]
    deontic := .duty fun _ m => prisonFromTo 6 36 m }

/-- St. 1 of čl. 260 does not govern the sale of a larger quantity. -/
theorem st1_gives_way : ¬ brandUse.applies witness :=
  fun h => h.2 _ (List.mem_singleton.2 rfl) brand_scope.2.2

/-- Čl. 260 st. 2 without the aim to deceive. -/
def brandTradeAnyAim : Norm Case Nat := { brandTrade with scope := fun s => s.anothersSign = true ∧ Trade s }

theorem conflict_without_aim : GenuineConflict brandTradeAnyAim mislabelled :=
  ⟨witness,
    ⟨⟨⟨rfl, brand_scope.2.2⟩, no_graver⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl, Or.inl rfl⟩⟩,
      48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := firmBuyer) ⟨rfl, Or.inl rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ownBrand) ⟨rfl, Or.inl ⟨rfl, rfl, Or.inl rfl⟩⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 272 st. 1 with 'porijeklo' read as the place or the maker. -/
def mislabelledWide : Norm Case Nat :=
  { mislabelled with scope := Deceives fun s => s.falsePlace = true ∨ s.falseMaker = true }

/-- Another's mark on the goods, nothing said of the place. -/
def markOnly : Case := { witness with falsePlace := false }

/-- Čl. 260 st. 2, only the sale of a larger quantity of goods falsely marked as another's. -/
def brandSale : Norm Case Nat :=
  { brandTrade with scope := fun s => s.anothersSign = true ∧ s.falseMaker = true ∧ AimBuyers s ∧ s.marketsProducts = true ∧ s.largeQuantity = true }

theorem markOnly_no_graver : ∀ e ∈ graver260, ¬ e.holds markOnly := by simp [graver260, markOnly, witness]

/-- On the wide reading another's mark on the goods is enough. -/
theorem conflict_if_maker_is_origin : GenuineConflict brandTrade mislabelledWide :=
  ⟨markOnly,
    ⟨⟨⟨rfl, Or.inl rfl, Or.inl rfl, Or.inl rfl⟩, markOnly_no_graver⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl, Or.inl (Or.inr rfl)⟩⟩,
      48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := firmBuyer) ⟨rfl, Or.inr rfl, Or.inl rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ownBrand) ⟨rfl, Or.inl ⟨rfl, rfl, Or.inl (Or.inl rfl)⟩⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The conflict stands on that reading also where only the sale of goods is compared. -/
theorem conflict_sale_only : GenuineConflict brandSale mislabelledWide :=
  ⟨markOnly,
    ⟨⟨⟨rfl, rfl, Or.inl rfl, rfl, rfl⟩, markOnly_no_graver⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl, Or.inl (Or.inr rfl)⟩⟩,
      48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := firmBuyer) ⟨rfl, rfl, Or.inr rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ownBrand) ⟨rfl, Or.inl ⟨rfl, rfl, Or.inl (Or.inl rfl)⟩⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same sale, if every buyer were a consumer. -/
def brandSaleToConsumers : Norm Case Nat :=
  { brandTrade with scope := fun s => s.anothersSign = true ∧ s.falseMaker = true ∧ s.aimConsumers = true ∧ s.marketsProducts = true ∧ s.largeQuantity = true }

/-- Not taken: on that reading čl. 260 st. 2 is the special rule and prevails. -/
theorem settled_if_buyers_are_consumers : Settled brandSaleToConsumers mislabelledWide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.1, Or.inl ⟨h.2.2.2.1, h.2.2.2.2, Or.inl (Or.inr h.2.1)⟩⟩, ownBrand, ⟨rfl, Or.inl ⟨rfl, rfl, Or.inl (Or.inl rfl)⟩⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the offence of `brandTrade`. -/
structure Fixing where
  first : Bool
  months : Nat

/-- The band of `brandTrade`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := brandTrade.source, scope := brandTrade.scope, exceptions := brandTrade.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 60 f.months }

/-- The band of `mislabelled`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := mislabelled.source, scope := mislabelled.scope, exceptions := mislabelled.exceptions
    deontic := .duty fun _ f => f.first = false → prisonFromTo 3 36 f.months }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3541
