import BihLaw.Defeasible

/-!
# BIH-3541, blind cross-check (MH-2552)

Independent second formalization, from the claim and the corpus text only. Čl. 260 st. 2 (dealing in goods with another's business name or mark) and čl. 272
st. 1 (deceiving consumers by a false label) both punish the seller of goods labelled as another firm's. Čl. 52 st. 1 binds the court to 'granicama
koje su zakonom propisane za to krivično djelo'. The witness sentence breaks a ceiling, so mitigation (čl. 53, 54) does not matter.
-/

namespace BihLaw.Findings.Bih3541CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for one offence: 'kazna zatvora' in full months, and whether a 'novčana kazna' is imposed beside it. A fine
as the only punishment is lawful under neither article. -/
structure Sentence where
  months : Nat
  fine : Bool
  deriving DecidableEq

/-- Prison between two limits. A band that lays down no fine leaves `fine` open, because čl. 44 st. 5 allows one for offences 'iz
koristoljublja'. A missing lower limit is three months (čl. 46 st. 1). -/
def Prison (lo hi : Nat) (p : Sentence) : Prop := lo ≤ p.months ∧ p.months ≤ hi

/-- '… i novčanom kaznom': both punishments. -/
def PrisonAndFine (lo hi : Nat) (p : Sentence) : Prop := Prison lo hi p ∧ p.fine = true

/-- What is done with the goods (čl. 260 st. 2). -/
inductive Dealing where
  | acquires | produces | processes | placesOnMarket | leases | stores
  deriving DecidableEq

/-- One person's dealing with one kind of goods. The services of čl. 260 st. 2 are left out: čl. 272 st. 1 speaks of products only. -/
structure Situation where
  dealing : Dealing
  /-- 'u svrhu prodaje u većoj količini ili vrijednosti': the purpose, in quantity or in value -/
  forSaleInQuantityOrValue : Bool
  /-- the goods bear another's business name, geographical mark of origin, trade mark or other special mark (čl. 260 st. 1) -/
  bearsAnothersMark : Bool
  /-- the aim to deceive those who buy ('u namjeri da obmane kupce'; 'u namjeri obmanjivanja potrošača') -/
  aimsToDeceive : Bool
  /-- so much has been put on the market: 'u većem obimu' (čl. 272 st. 1) -/
  soldInLargeVolume : Bool
  /-- the label holds data that do not match 'sadržini, porijeklu ili kvalitetu proizvoda' -/
  falseLabel : Bool
  /-- weight or quality below 'onome što se redovno pretpostavlja' -/
  belowUsualQuality : Bool
  /-- 'oznaka zaštite za proizvode koji nisu zaštićeni' -/
  falseProtectionMark : Bool
  /-- no label although one is prescribed -/
  missingLabel : Bool
  /-- 'organizovao mrežu preprodavaca ili posrednika' (čl. 260 st. 3) -/
  organisedNetwork : Bool
  /-- the property gain, in whole KM (čl. 260 st. 3) -/
  gain : Nat

/-- Two readings of 'robu iz stava 1. ovog člana' (čl. 260 st. 2). -/
inductive Reading where
  /-- goods on which another's mark was used with the aim to deceive, as st. 1 describes -/
  | withAim
  /-- all goods that bear another's mark -/
  | markOnly
  deriving DecidableEq

/-- Čl. 260 st. 2: 'Ko u svrhu prodaje u većoj količini ili vrijednosti nabavlja, proizvodi, prerađuje, stavlja u promet, daje u
zakup ili skladišti robu iz stava 1. ovog člana …, kazniće se kaznom zatvora od jedne do pet godina.' Every `Dealing` is one of these acts.
The graver form of st. 3 has its own band. -/
def othersMark (r : Reading) : Norm Situation Sentence where
  source := kz "čl. 260 st. 1, 2, čl. 52 st. 1"
  scope s := s.forSaleInQuantityOrValue = true ∧ s.bearsAnothersMark = true ∧ (r = .withAim → s.aimsToDeceive = true)
  exceptions := [{ source := kz "čl. 260 st. 3", holds := fun s => s.organisedNetwork = true ∨ 50000 < s.gain }]
  deontic := .permission fun _ => Prison 12 60

/-- Čl. 272 st. 1: 'Ko u namjeri obmanjivanja potrošača stavi u promet proizvode u većem obimu sa oznakom u koju su uneseni podaci
koji ne odgovaraju sadržini, porijeklu ili kvalitetu proizvoda, stavlja u promet proizvode koji po svojoj težini ili kvalitetu ne odgovaraju …,
ili na proizvode stavlja oznaku zaštite za proizvode koji nisu zaštićeni, ili stavi u promet proizvode bez oznake …, kazniće se kaznom zatvora do
tri godine i novčanom kaznom.' -/
def deceivedConsumers : Norm Situation Sentence where
  source := kz "čl. 272 st. 1, čl. 52 st. 1"
  scope s := s.aimsToDeceive = true ∧
    ((s.dealing = .placesOnMarket ∧
        ((s.soldInLargeVolume = true ∧ s.falseLabel = true) ∨ s.belowUsualQuality = true ∨ s.missingLabel = true)) ∨
      s.falseProtectionMark = true)
  deontic := .duty fun _ => PrisonAndFine 3 36

/-- A trader sells a large quantity of shoes whose label names a known factory and its town as their maker, to make consumers believe it;
an unknown workshop made them. No network, a gain of 5.000 KM. -/
def witness : Situation :=
  { dealing := .placesOnMarket, forSaleInQuantityOrValue := true, bearsAnothersMark := true, aimsToDeceive := true
    soldInLargeVolume := true, falseLabel := true, belowUsualQuality := false, falseProtectionMark := false
    missingLabel := false, organisedNetwork := false, gain := 5000 }

/-- Only čl. 260 st. 2: goods meant for sale in quantity, of which only a few pieces have been sold so far. -/
def fewSold : Situation := { witness with soldInLargeVolume := false }

/-- Only čl. 272: a false statement of origin that is nobody's mark. -/
def inventedOrigin : Situation := { witness with bearsAnothersMark := false }

/-- The conditions cross on both readings, and no clause on priority orders the two articles. -/
theorem unsettled (r : Reading) :
    ¬ Settled (othersMark r) deceivedConsumers ∧ ¬ Settled deceivedConsumers (othersMark r) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := fewSold)
      (by simp [othersMark, fewSold, witness]) (by simp [deceivedConsumers, fewSold, witness]))
    (not_moreSpecific_of (t := inventedOrigin)
      (by simp [deceivedConsumers, inventedOrigin, witness]) (by simp [othersMark, inventedOrigin]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem conflict_on_each_reading (r : Reading) : GenuineConflict (othersMark r) deceivedConsumers := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨48, true⟩, ?_, ?_⟩, unsettled r⟩
  · simp [othersMark, witness]
  · simp [othersMark, witness]
  · simp [deceivedConsumers, witness]
  · simp [deceivedConsumers]
  · simp [Prison]
  · simp [PrisonAndFine, Prison]

/-- The trader of `witness` puts on the market goods with another's business name, for sale in quantity (čl. 260 st. 2), and with the
aim to deceive consumers sells in large volume products whose label states a false origin (čl. 272 st. 1). Four years of prison is within one to
five years and above the three years of čl. 272, with or without a fine. -/
theorem conflict : GenuineConflict (othersMark .withAim) deceivedConsumers := conflict_on_each_reading .withAim

/-- Čl. 260 st. 2 narrowed to goods already sold in large volume under a mark that states a false origin. -/
def soldWithFalseOrigin : Norm Situation Sentence :=
  { othersMark .withAim with scope := fun s => (othersMark .withAim).scope s ∧
      s.dealing = .placesOnMarket ∧ s.soldInLargeVolume = true ∧ s.falseLabel = true }

/-- Control: if čl. 260 st. 2 reached only goods sold in large volume whose mark is a false statement of origin, it would be the special rule
and prevail. Its words also reach goods acquired, made or stored for such a sale. -/
theorem settled_if_only_sales_with_false_origin : Settled soldWithFalseOrigin deceivedConsumers :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t ⟨⟨_, _, ha⟩, hd, hv, hf⟩
      exact ⟨ha rfl, .inl ⟨hd, .inl ⟨hv, hf⟩⟩⟩,
     inventedOrigin, by simp [deceivedConsumers, inventedOrigin, witness],
     by simp [soldWithFalseOrigin, othersMark, inventedOrigin]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences ('više krivičnih djela', čl. 56 st. 1), one against the holder of the mark and one against the
consumers, each would have its own sentence. On `Reading.withAim` čl. 260 takes in the deceived buyers too. -/
theorem no_collision_if_two : ∃ a b : Sentence, Prison 12 60 a ∧ PrisonAndFine 3 36 b :=
  ⟨⟨48, false⟩, ⟨24, true⟩, by simp [Prison], by simp [PrisonAndFine, Prison]⟩

end BihLaw.Findings.Bih3541CrossCheck
