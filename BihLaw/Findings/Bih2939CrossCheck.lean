import BihLaw.Defeasible

/-!
# BIH-2939, blind cross-check (MH-2746)

Independent second formalization, from the claim and the corpus text only.
The law of Hercegovačko-neretvanski kanton punishes whoever acquires or sells a category B weapon without a document with 500 to 5.000 KM
or up to one year of prison; KZ čl. 371 st. 1 has prison up to three years and no fine. Two years keep to the KZ and break the
cantonal ceiling (`conflict`, without anything on mitigation); a fine does the opposite (`conflict_fine`).
-/

namespace BihLaw.Findings.Bih2939CrossCheck

/-- The main punishment. Fines in KM. Prison in days, a month counted as 30 and a year as 365 (KZ čl. 43 st. 2: whole years and months,
up to six months also whole days). The taking of the weapon and a fine added 'kao sporedna kazna' (KZ čl. 41 st. 2) change no range;
nor does KZ čl. 43a, by which a prison sentence of up to a year, once imposed, is exchanged for money at the convict's request. -/
inductive Main where
  | fine (km : Nat)
  | prison (days : Nat)
  deriving DecidableEq

/-- The description under which a sentence is measured. -/
inductive Basis where
  | federal
  | cantonal
  deriving DecidableEq

/-- A sentence the court measures ('odmjeri', KZ čl. 49 st. 1). -/
structure Sentence where
  basis : Basis
  main : Main

/-- How many offences the one act is. KZ čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela', and does not
say when one act is several. KZ čl. 2 st. 1 makes the KZ and 'zakoni kantona' one 'krivično zakonodavstvo u Federaciji'. -/
inductive Reading where
  /-- one offence described twice: both ranges bound the one sentence -/
  | oneOffence
  /-- two offences: each range bounds the sentence for its own -/
  | twoOffences
  deriving DecidableEq

/-- The range written for description `b` bounds sentence `x`. -/
def Bounds (r : Reading) (b : Basis) (x : Sentence) : Prop := r = .oneOffence ∨ x.basis = b

inductive Act where
  | make | alter | sell | acquire | exchange | hold | carry
  deriving DecidableEq

inductive Item where
  /-- 'vatreno oružje' -/
  | firearm
  /-- 'bitni dijelovi' -/
  | part
  | ammunition
  /-- 'eksplozivne materije' -/
  | explosive
  /-- a weapon that is no firearm -/
  | other
  deriving DecidableEq

/-- The categories of the cantonal law: A forbidden, B needs a document, C to be reported, D free. -/
inductive Category where
  | A | B | C | D
  deriving DecidableEq

inductive Place where
  | canton
  | restOfFederation
  | outside
  deriving DecidableEq

/-- One person, one act, one lot of things. -/
structure Situation where
  act : Act
  item : Item
  category : Category
  /-- number of pieces in the lot -/
  pieces : Nat
  /-- the person acting has a valid 'isprava o oružju' for it (for a purchase, the approval to acquire) -/
  document : Bool
  /-- for a sale: the buyer has the approval to acquire -/
  buyerApproval : Bool
  place : Place
  /-- a natural person of 18 or more: children (KZ čl. 43 st. 3) and legal persons have rules of their own -/
  adult : Bool
  /-- a citizen, or a foreigner with permanent residence (cantonal law čl. 2 st. 2) -/
  resident : Bool
  /-- 'naročito olakšavajuće okolnosti' (KZ čl. 50 tač. b) -/
  speciallyMitigating : Bool
  /-- the things were given up 'dobrovoljno' (KZ čl. 371 st. 3) -/
  surrendered : Bool
  /-- a member of the armed forces, police or another state body under its own rules -/
  stateBody : Bool
  /-- a weapon reported or given up under the transitional provisions of the cantonal law, for which no proceedings are brought -/
  amnesty : Bool

/-- Krivični zakon FBiH at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The cantonal weapons law at the article given. -/
def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20"
    article }

/-- KZ 'neovlašćeno': the KZ does not say who is authorised; the weapons law does. Category A or B without the document it asks for,
or a sale to a buyer without the approval (čl. 29 st. 1), is unauthorised. Categories C and D are left out, which only narrows
the federal norm. -/
def Unauthorised (s : Situation) : Prop :=
  (s.category = .A ∨ s.category = .B) ∧ (s.document = false ∨ (s.act = .sell ∧ s.buyerApproval = false))

/-- KZ čl. 371 st. 1: 'Ko neovlašćeno izradi, prepravi, proda, nabavi ili razmijeni vatreno oružje, municiju ili eksplozivne
materije, ili ko neovlašćeno drži vatreno oružje, municiju ili eksplozivne materije čija nabavka građanima uopće nije dozvoljena'.
Parts are not named; holding counts only for what citizens may not acquire at all (category A); carrying is not named. KZ čl. 12
st. 1: 'prema svakom ko učini krivično djelo na teritoriji Federacije'. -/
def Offence371 (s : Situation) : Prop :=
  s.adult = true ∧ s.place ≠ .outside ∧ (s.item = .firearm ∨ s.item = .ammunition ∨ s.item = .explosive) ∧ Unauthorised s ∧
    (s.act = .make ∨ s.act = .alter ∨ s.act = .sell ∨ s.act = .acquire ∨ s.act = .exchange ∨
      (s.act = .hold ∧ s.category = .A))

/-- KZ čl. 50 and 51: below the least measure, or to a fine where none is named (čl. 51 st. 1 tač. f), when the law lets the offender
be punished more mildly (here čl. 371 st. 3, voluntary surrender) or with especially mitigating circumstances. Ceilings stay. -/
def mitigation : Exception Situation :=
  { source := kz "čl. 50, čl. 51 st. 1, čl. 371 st. 3"
    holds := fun s => s.speciallyMitigating = true ∨ s.surrendered = true }

/-- KZ čl. 371 st. 1: 'kaznit će se kaznom zatvora do tri godine'; čl. 43 st. 1: 'Kazna zatvora ne može biti kraća od 30 dana'. -/
def federalRange (x : Sentence) : Prop := ∃ d, x.main = .prison d ∧ 30 ≤ d ∧ d ≤ 3 * 365

/-- KZ čl. 371 st. 1 as the power to choose any sentence of its range (čl. 49 st. 1: 'u granicama koje su zakonom propisane za to krivično
djelo'). St. 2 takes the 'veća količina': since no figure is given, every lot of more than one piece is left out here, which only
narrows the norm. In force since 1. 8. 2003. -/
def federal (r : Reading) : Norm Situation Sentence where
  source := kz "čl. 371 st. 1, čl. 43 st. 1, čl. 49 st. 1"
  enacted := 20030801
  scope := Offence371
  exceptions := [{ source := kz "čl. 371 st. 2", holds := fun s => 1 < s.pieces }]
  deontic := .permission fun _ x => Bounds r .federal x ∧ federalRange x

/-- The same provision as the limit it sets: prison, no fine. Mitigation (čl. 51 st. 1 tač. f) opens the way to a fine. -/
def federalLimit (r : Reading) : Norm Situation Sentence :=
  { federal r with
    exceptions := mitigation :: (federal r).exceptions
    deontic := .duty fun _ x => Bounds r .federal x → federalRange x }

/-- Hercegovačko-neretvanski čl. 65 st. 1: 'Novčanom kaznom u iznosu od 500,00 do 5000,00 KM ili kaznom zatvora do jedne godine'; the least
prison is the general 30 days (KZ čl. 43 st. 1). -/
def cantonalRange (x : Sentence) : Prop :=
  (∃ km, x.main = .fine km ∧ 500 ≤ km ∧ km ≤ 5000) ∨ ∃ d, x.main = .prison d ∧ 30 ≤ d ∧ d ≤ 365

/-- Hercegovačko-neretvanski čl. 65 st. 1 tač. a: 'kaznit će se fizička osoba ako: a) bez važeće isprave o oružju nabavlja, drži, nosi ili proda
oružje ili bitne dijelove za oružje kategorije B'. All of category B are firearms (čl. 6 st. 3). The law covers the canton (čl. 1) and foreigners with permanent residence (čl. 2 st. 2). Exceptions: state bodies (čl. 2 st. 3); things left
over from the war given up voluntarily, and weapons reported for registration (čl. 72 st. 6, 73). St. 2 takes the 'veća količina': as in
the federal norm, every lot of more than one piece is left out. In force on the eighth day after 7. 6. 2017 (čl. 83). -/
def cantonal (r : Reading) : Norm Situation Sentence where
  source := cantonLaw "čl. 65 st. 1 tač. a"
  enacted := 20170615
  scope s := s.adult = true ∧ s.resident = true ∧ s.place = .canton ∧
    (s.act = .acquire ∨ s.act = .hold ∨ s.act = .carry ∨ s.act = .sell) ∧ (s.item = .firearm ∨ s.item = .part) ∧ s.category = .B ∧
    s.document = false
  exceptions :=
    [{ source := cantonLaw "čl. 2 st. 3", holds := fun s => s.stateBody = true },
     { source := cantonLaw "čl. 72 st. 6, čl. 73", holds := fun s => s.amnesty = true },
     { source := cantonLaw "čl. 65 st. 2", holds := fun s => 1 < s.pieces }]
  deontic := .duty fun _ x => Bounds r .cantonal x → cantonalRange x

/-- The same provision as the power to choose any sentence of its range. -/
def cantonalPower (r : Reading) : Norm Situation Sentence :=
  { cantonal r with deontic := .permission fun _ x => Bounds r .cantonal x ∧ cantonalRange x }

/-- An adult citizen in Mostar buys, or sells to a buyer without an approval, one pistol of category B, without any document. -/
def deal (a : Act) : Situation :=
  { act := a, item := .firearm, category := .B, pieces := 1, document := false, buyerApproval := false, place := .canton
    adult := true, resident := true, speciallyMitigating := false, surrendered := false, stateBody := false, amnesty := false }

/-- The purchase. -/
def witness : Situation := deal .acquire

/-- Both acts of the claim, the purchase and the sale. -/
theorem conflict_for_each_act (a : Act) (ha : a = .acquire ∨ a = .sell) :
    GenuineConflict (federal .oneOffence) (cantonal .oneOffence) := by
  refine ⟨deal a, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨.federal, .prison (2 * 365)⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [federal, cantonal, kz, cantonLaw]) (fun h => h) (fun h => h)⟩
  · rcases ha with rfl | rfl <;> simp [federal, Offence371, Unauthorised, deal]
  · simp [federal, deal]
  · rcases ha with rfl | rfl <;> simp [cantonal, deal]
  · simp [cantonal, deal]
  · simp [Bounds, federalRange]
  · simp [Bounds, cantonalRange]

/-- An adult in Mostar buys one pistol of category B without a document: 'neovlašćeno nabavi vatreno oružje' (KZ čl. 371 st. 1) and 'bez važeće
isprave o oružju nabavlja' (čl. 65 st. 1 tač. a). The KZ allows two years of prison; the cantonal law stops at one. The act and the
harm are the same, so it is read as one offence. -/
theorem conflict : GenuineConflict (federal .oneOffence) (cantonal .oneOffence) :=
  conflict_for_each_act .acquire (Or.inl rfl)

/-- The other half of the claim: the cantonal law allows a fine of 1.000 KM; the KZ, without mitigation, asks for prison. -/
theorem conflict_fine : GenuineConflict (cantonalPower .oneOffence) (federalLimit .oneOffence) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨.cantonal, .fine 1000⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [federalLimit, cantonalPower, federal, cantonal, kz, cantonLaw]) (fun h => h) (fun h => h)⟩
  · simp [cantonalPower, cantonal, witness, deal]
  · simp [cantonalPower, cantonal, witness, deal]
  · simp [federalLimit, federal, Offence371, Unauthorised, witness, deal]
  · simp [federalLimit, federal, mitigation, witness, deal]
  · simp [Bounds, cantonalRange]
  · simp [Bounds, federalRange]

/-- Control: if the act were two offences, each range would bound its own sentence and nothing would collide. -/
theorem no_conflict_if_two : ¬ GenuineConflict (federal .twoOffences) (cantonal .twoOffences) := by
  rintro ⟨s, ⟨_, _, x, hx, hn⟩, _⟩
  apply hn
  intro h
  simp only [Bounds] at hx h
  rcases hx.1 with h1 | h1 <;> rcases h with h2 | h2 <;> simp_all

/-- The cantonal norm as if it were federal law. -/
def cantonalAsFederal (r : Reading) : Norm Situation Sentence :=
  { cantonal r with source := { (cantonal r).source with jurisdiction := .fbih } }

/-- Control: within one legal order the conditions cross (the cantonal item reaches parts and carrying, čl. 371 the rest of the Federation), and
the later cantonal law would prevail. What keeps the conflict genuine is that these are laws of two legal orders, between which no
clause read says that one gives way. -/
theorem settled_if_one_order (r : Reading) : Settled (cantonalAsFederal r) (federal r) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [cantonalAsFederal, cantonal, federal, kz, cantonLaw], by cases r <;> decide, by cases r <;> decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact not_moreSpecific_of (t := { witness with place := .restOfFederation })
      (by simp [federal, Offence371, Unauthorised, witness, deal]) (by simp [cantonalAsFederal, cantonal, witness, deal]) hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by cases r <;> decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by cases r <;> decide)
    · exact absurd h (by cases r <;> decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2939CrossCheck
