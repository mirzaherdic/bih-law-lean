import BihLaw.Defeasible

/-!
# BIH-3577, blind cross-check (MH-2535)

Independent second formalization, from the claim and the corpus text only. Drugs or weapons brought over the customs line past customs
control: čl. 214 st. 3 (one to ten years) and čl. 195 st. 1 or čl. 193 st. 1 (at least three years). The witness sentence breaks the
ceiling of čl. 214 st. 3, so mitigation (čl. 49, 50) is not needed.
-/

namespace BihLaw.Findings.Bih3577CrossCheck

/-- The state Krivični zakon, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

inductive Goods where
  /-- 'supstance ili preparati koji su propisom proglašeni opojnim drogama' (čl. 195) -/
  | drugs
  /-- 'oružje i vojna oprema' (čl. 1 st. 34, čl. 193) -/
  | weapons
  /-- other things dangerous to life, health or public safety: poisons, explosives, infected meat -/
  | otherDangerous
  | harmless
  deriving DecidableEq

/-- Čl. 214 st. 3: 'opasni po život ili zdravlje ljudi ili predstavljaju opasnost za javnu sigurnost'. -/
def Goods.IsDangerous (g : Goods) : Prop := g ≠ .harmless

/-- One person's dealing with one consignment. -/
structure Situation where
  goods : Goods
  /-- carried over the customs line, in or out: an import or export -/
  crossesLine : Bool
  /-- 'izbjegavajući mjere carinske kontrole' -/
  evadesControl : Bool
  /-- 'roba veće vrijednosti' (čl. 214 st. 1) -/
  greaterValue : Bool
  /-- import or export is banned, limited or needs a permit (čl. 214 st. 2) -/
  restricted : Bool
  /-- holds the approval or permit the law asks for -/
  permitted : Bool
  /-- done with a weapon, force or threat (čl. 214 st. 3, second ground) -/
  force : Bool
  /-- put into trade, not for the carrier's own use -/
  forTrade : Bool
  /-- another act of international trade in the goods, without carrying them over the line -/
  otherTrade : Bool

/-- Conduct: the prison sentence, in months. -/
abbrev Months := Nat

/-- Čl. 214 st. 3: 'od jedne do deset godina'. -/
def SmugglingBand (m : Months) : Prop := 12 ≤ m ∧ m ≤ 120

/-- 'najmanje tri godine' (čl. 193 st. 1, 195 st. 1); at most twenty (čl. 42 st. 1). -/
def TradeBand (m : Months) : Prop := 36 ≤ m ∧ m ≤ 240

/-- Čl. 214 st. 3: 'Ako su krivičnim djelom iz st. 1. i 2. ovog člana preko carinske linije preneseni predmeti, roba ili supstance koji
su opasni po život ili zdravlje ljudi ili predstavljaju opasnost za javnu sigurnost, ili je to krivično djelo učinjeno upotrebom
oružja, sile ili prijetnje'. St. 1: goods of greater value; st. 2: 'bez odgovarajućeg odobrenja … robu čiji je uvoz ili izvoz zabranjen,
ograničen ili zahtijeva posebno odobrenje'. No clause leaves the case to a graver offence, unlike čl. 212 st. 1. -/
def smuggling : Norm Situation Months where
  source := kz "čl. 214 st. 3, čl. 214 st. 2, čl. 48 st. 1"
  scope s := s.crossesLine = true ∧ s.evadesControl = true ∧
    (s.greaterValue = true ∨ (s.restricted = true ∧ s.permitted = false)) ∧ (s.goods.IsDangerous ∨ s.force = true)
  deontic := .duty fun _ m => SmugglingBand m

/-- Čl. 195 st. 1: 'Ko neovlašteno … uvozi, izvozi ili na drugi način neovlašteno stavlja u međunarodni promet supstance ili preparate
koji su propisom proglašeni opojnim drogama'. 'Ili na drugi način' may ask that the import serve trade, so trade is a condition. -/
def drugTrade : Norm Situation Months where
  source := kz "čl. 195 st. 1, čl. 48 st. 1"
  scope s := s.goods = .drugs ∧ s.permitted = false ∧ ((s.crossesLine = true ∧ s.forTrade = true) ∨ s.otherTrade = true)
  deontic := .permission fun _ m => TradeBand m

/-- Čl. 193 st. 1: 'Ko uvozi, izvozi, prevozi ili posreduje u prometu oružja ili vojne opreme bez dozvole propisane zakonom Bosne i
Hercegovine ili u suprotnosti s međunarodnim pravom'. The forms about false data and unregistered contracts are other facts. -/
def armsTrade : Norm Situation Months where
  source := kz "čl. 193 st. 1, čl. 48 st. 1"
  scope s := s.goods = .weapons ∧ s.permitted = false ∧ (s.crossesLine = true ∨ s.otherTrade = true)
  deontic := .permission fun _ m => TradeBand m

/-- Someone carries heroin for sale into BiH over the customs line, past the customs control and without any approval. -/
def witness : Situation :=
  { goods := .drugs, crossesLine := true, evadesControl := true, greaterValue := false, restricted := true, permitted := false
    force := false, forTrade := true, otherTrade := false }

/-- The same with rifles. -/
def armsWitness : Situation := { witness with goods := .weapons }

/-- Only čl. 195 or 193: the goods are brought to the customs control. -/
def openly (s : Situation) : Situation := { s with evadesControl := false }

/-- Only čl. 214 st. 3: another dangerous thing. -/
def poison : Situation := { witness with goods := .otherDangerous }

theorem smuggling_applies (g : Goods) (h : g.IsDangerous) : smuggling.applies { witness with goods := g } := by
  constructor
  · exact ⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩, Or.inl h⟩
  · simp [smuggling]

theorem unsettled_drugs : ¬ Settled smuggling drugTrade ∧ ¬ Settled drugTrade smuggling :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := poison) (smuggling_applies .otherDangerous (by simp [Goods.IsDangerous])).1
      (by simp [drugTrade, poison]))
    (not_moreSpecific_of (t := openly witness) (by simp [drugTrade, openly, witness]) (by simp [smuggling, openly]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_arms : ¬ Settled smuggling armsTrade ∧ ¬ Settled armsTrade smuggling :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := poison) (smuggling_applies .otherDangerous (by simp [Goods.IsDangerous])).1
      (by simp [armsTrade, poison]))
    (not_moreSpecific_of (t := openly armsWitness) (by simp [armsTrade, openly, armsWitness, witness])
      (by simp [smuggling, openly]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The heroin carried past customs falls under both articles. Fifteen years are allowed by čl. 195 st. 1 and are above the ten of
čl. 214 st. 3. The conditions cross: čl. 195 asks for no evasion of customs control, čl. 214 st. 3 covers every dangerous thing. -/
theorem conflict : GenuineConflict smuggling drugTrade := by
  refine ⟨witness, ⟨smuggling_applies .drugs (by simp [Goods.IsDangerous]), ⟨?_, ?_⟩, 180, ?_, ?_⟩, unsettled_drugs⟩
  · simp [drugTrade, witness]
  · simp [drugTrade]
  · simp [TradeBand]
  · simp [SmugglingBand]

/-- The same for weapons (čl. 193 st. 1). -/
theorem conflict_arms : GenuineConflict smuggling armsTrade := by
  refine ⟨armsWitness, ⟨smuggling_applies .weapons (by simp [Goods.IsDangerous]), ⟨?_, ?_⟩, 180, ?_, ?_⟩, unsettled_arms⟩
  · simp [armsTrade, armsWitness, witness]
  · simp [armsTrade]
  · simp [TradeBand]
  · simp [SmugglingBand]

/-- At the lower end too: two years are within čl. 214 st. 3 and below the three of the other articles. -/
theorem lower_end : SmugglingBand 24 ∧ ¬ TradeBand 24 := by simp [SmugglingBand, TradeBand]

/-- Čl. 214 st. 3 cut down to drugs for trade. -/
def smugglingDrugsOnly : Norm Situation Months :=
  { smuggling with scope := fun s => smuggling.scope s ∧ s.goods = .drugs ∧ s.permitted = false ∧ s.forTrade = true }

/-- Control: were the dangerous things compared one by one, čl. 214 st. 3 would be the special rule, and carrying drugs past customs would
be punished less than declaring them. The paragraph names a class, compared whole. -/
theorem settled_if_one_by_one : Settled smugglingDrugsOnly drugTrade :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.1, h.2.2.1, Or.inl ⟨h.1.1, h.2.2.2⟩⟩, openly witness, by simp [drugTrade, openly, witness],
     by simp [smugglingDrugsOnly, smuggling, openly]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one carriage two offences (čl. 53 st. 1), one against customs control and one against health or safety, each range
would bound its own sentence. It is read as one: čl. 214 st. 3 already takes in the danger to health and safety that čl. 193 and 195
punish, so only one description adds something, the evasion of customs control. -/
theorem no_collision_if_two : ∃ a b, SmugglingBand a ∧ TradeBand b :=
  ⟨24, 60, by simp [SmugglingBand], by simp [TradeBand]⟩

end BihLaw.Findings.Bih3577CrossCheck
