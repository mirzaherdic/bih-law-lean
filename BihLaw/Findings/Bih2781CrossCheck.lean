import BihLaw.Defeasible

/-!
# BIH-2781, blind cross-check (MH-2734)

Independent second formalization, from the claim and the corpus text only.
The Una-Sana law stops at three years of prison for acquiring or selling category B weapons, whatever the quantity; KZ čl. 371 st. 2
has one to ten years for a 'veća količina'. Five years keep to the KZ and break the cantonal ceiling. Mitigation (KZ čl. 50, 51)
lifts no ceiling, so `conflict` needs nothing about it; `conflict_at_floor` shows the other end.
-/

namespace BihLaw.Findings.Bih2781CrossCheck

/-- The main punishment. Prison in days, a month counted as 30 and a year as 365 (KZ čl. 43 st. 2: whole years and months, up to
six months also whole days). The security measure of taking the weapons and a fine added 'kao sporedna kazna' (KZ čl. 41 st. 2)
change no range. -/
inductive Main where
  | fine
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
  /-- 'bitni dijelovi', 'dijelovi za vatreno oružje' -/
  | part
  | ammunition
  /-- 'eksplozivne materije' -/
  | explosive
  deriving DecidableEq

/-- The categories of the cantonal law. -/
inductive Category where
  /-- forbidden -/
  | A
  /-- needs an approval -/
  | B
  /-- free to acquire, to be reported -/
  | C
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
  /-- for a sale: the buyer has the 'odobrenje za nabavljanje i posjedovanje tog oružja'; for the other acts: the person acting has
  a valid 'isprava o oružju' -/
  document : Bool
  place : Place
  /-- the offender is a natural person of 18 or more: children (KZ čl. 10, 43 st. 3) and legal persons have rules of their own -/
  adult : Bool
  /-- 'naročito olakšavajuće okolnosti' (KZ čl. 50 tač. b) -/
  speciallyMitigating : Bool
  /-- the things were given up 'dobrovoljno' (KZ čl. 371 st. 3) -/
  surrendered : Bool
  /-- weapons for the armed forces, police and other state bodies under 'posebni propisi' -/
  stateBody : Bool
  /-- an unregistered weapon already held when the cantonal law came into force and given up under its amnesty -/
  amnesty : Bool

/-- Krivični zakon FBiH at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The cantonal weapons law at the article given. -/
def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o oružju i municiji Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21, 16/22"
    article }

/-- KZ 'neovlašćeno': the KZ does not say who is authorised; the weapons law does. Without the document it asks for, dealing with
category A or B is unauthorised; category C needs no approval. -/
def Unauthorised (s : Situation) : Prop := s.category ≠ .C ∧ s.document = false

/-- KZ čl. 371 st. 1: 'Ko neovlašćeno izradi, prepravi, proda, nabavi ili razmijeni vatreno oružje, municiju ili eksplozivne
materije, ili ko neovlašćeno drži vatreno oružje, municiju ili eksplozivne materije čija nabavka građanima uopće nije dozvoljena'.
Parts are not named; holding counts only for what citizens may not acquire at all (category A); carrying is not named. KZ čl. 12
st. 1: 'prema svakom ko učini krivično djelo na teritoriji Federacije'. -/
def Offence371 (s : Situation) : Prop :=
  s.adult = true ∧ s.place ≠ .outside ∧ s.item ≠ .part ∧ Unauthorised s ∧
    (s.act = .make ∨ s.act = .alter ∨ s.act = .sell ∨ s.act = .acquire ∨ s.act = .exchange ∨
      (s.act = .hold ∧ s.category = .A))

/-- KZ čl. 50 and 51, applied to every offence laid down by laws in the Federation (KZ čl. 14 st. 1): the court may go below the
least measure, or to a fine where none is named, when the law lets the offender be punished more mildly (here čl. 371 st. 3, voluntary surrender) or
with especially mitigating circumstances. Taken as reaching both descriptions, which only removes cases. -/
def mitigation : Exception Situation :=
  { source := kz "čl. 50, čl. 51 st. 1, čl. 371 st. 3"
    holds := fun s => s.speciallyMitigating = true ∨ s.surrendered = true }

/-- KZ čl. 371 st. 2: 'u odnosu na veću količinu'. -/
def largerQuantity : OpenTerm Situation :=
  { term := "veću količinu vatrenog oružja, municije ili eksplozivnih materija"
    source := kz "čl. 371 st. 2"
    decidedBy := "sud koji sudi za krivično djelo"
    why := "The KZ gives no number of pieces and no other measure of a larger quantity." }

/-- KZ čl. 371 st. 2: 'Ko učini krivično djelo iz stava 1. ovog člana u odnosu na veću količinu … kaznit će se kaznom zatvora od
jedne do deset godina.' -/
def federalRange (x : Sentence) : Prop := ∃ d, x.main = .prison d ∧ 365 ≤ d ∧ d ≤ 10 * 365

/-- KZ čl. 371 st. 2 as the power to choose any sentence of its range (čl. 49 st. 1). In force since 1. 8. 2003. -/
def federal (r : Reading) : Norm Situation Sentence where
  source := kz "čl. 371 st. 1 i 2, čl. 49 st. 1"
  enacted := 20030801
  scope s := Offence371 s ∧ largerQuantity.Holds s
  deontic := .permission fun _ x => Bounds r .federal x ∧ federalRange x

/-- The same provision as the limit it sets; its floor gives way to mitigation. -/
def federalLimit (r : Reading) : Norm Situation Sentence :=
  { federal r with
    exceptions := [mitigation]
    deontic := .duty fun _ x => Bounds r .federal x → federalRange x }

/-- Una-Sana čl. 73 st. 1: 'Kaznom zatvora do tri godine'; the least is the general 30 days (KZ čl. 43 st. 1). -/
def cantonalRange (x : Sentence) : Prop := ∃ d, x.main = .prison d ∧ 30 ≤ d ∧ d ≤ 3 * 365

/-- Una-Sana čl. 73 st. 1 tač. a and b: 'ko bez važeće isprave o oružju nabavi, posjeduje, drži ili nosi vatreno oružje, bitne dijelove
ili municiju za oružje kategorije B'; 'ko proda vatreno oružje … kategorije B fizičkom ili pravnom licu koje nema odobrenje za nabavljanje i
posjedovanje tog oružja' ('proda' is written with 'vatreno oružje' only). No quantity is named, and no graver form follows. Čl. 4 st. 1
leaves out state bodies, čl. 81 st. 2 those who give up an old weapon. In force the day after 7. 6. 2021 (čl. 93). -/
def cantonal (r : Reading) : Norm Situation Sentence where
  source := cantonLaw "čl. 73 st. 1 tač. a i b"
  enacted := 20210608
  scope s := s.adult = true ∧ s.place = .canton ∧ s.category = .B ∧ s.document = false ∧
    (((s.act = .acquire ∨ s.act = .hold ∨ s.act = .carry) ∧ s.item ≠ .explosive) ∨ (s.act = .sell ∧ s.item = .firearm))
  exceptions :=
    [{ source := cantonLaw "čl. 4 st. 1", holds := fun s => s.stateBody = true },
     { source := cantonLaw "čl. 81 st. 2", holds := fun s => s.amnesty = true }]
  deontic := .duty fun _ x => Bounds r .cantonal x → cantonalRange x

/-- The same provision as the power to choose any sentence of its range. -/
def cantonalPower (r : Reading) : Norm Situation Sentence :=
  { cantonal r with deontic := .permission fun _ x => Bounds r .cantonal x ∧ cantonalRange x }

/-- An adult in Bihać buys, or sells to a buyer without an approval, fifty pistols of category B in one deal. -/
def deal (a : Act) : Situation :=
  { act := a, item := .firearm, category := .B, pieces := 50, document := false, place := .canton, adult := true
    speciallyMitigating := false, surrendered := false, stateBody := false, amnesty := false }

/-- The purchase. -/
def witness : Situation := deal .acquire

/-- Both acts of the claim, the purchase and the sale. -/
theorem conflict_for_each_act (a : Act) (ha : a = .acquire ∨ a = .sell) (h : Determined [largerQuantity] (deal a)) :
    GenuineConflict (federal .oneOffence) (cantonal .oneOffence) := by
  have hq : largerQuantity.Holds (deal a) := h _ (by simp)
  refine ⟨deal a, ⟨⟨⟨?_, hq⟩, ?_⟩, ⟨?_, ?_⟩, ⟨.federal, .prison (5 * 365)⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [federal, cantonal, kz, cantonLaw]) (fun h => h) (fun h => h)⟩
  · rcases ha with rfl | rfl <;> simp [Offence371, Unauthorised, deal]
  · simp [federal]
  · rcases ha with rfl | rfl <;> simp [cantonal, deal]
  · simp [cantonal, deal]
  · simp [Bounds, federalRange]
  · simp [Bounds, cantonalRange]

/-- An adult in Bihać buys fifty pistols of category B in one deal without an approval, and the court finds that a 'veća količina'. That
is čl. 73 st. 1 tač. a of the cantonal law, which has no other range for many pieces, and KZ čl. 371 st. 2. The KZ allows five years
of prison; the cantonal law stops at three. The act and the harm are the same, so it is read as one offence. -/
theorem conflict (h : Determined [largerQuantity] witness) : GenuineConflict (federal .oneOffence) (cantonal .oneOffence) :=
  conflict_for_each_act .acquire (Or.inl rfl) h

/-- The other end of the ranges: the cantonal law allows six months, the KZ, without mitigation, asks for a year. -/
theorem conflict_at_floor (h : Determined [largerQuantity] witness) :
    GenuineConflict (cantonalPower .oneOffence) (federalLimit .oneOffence) := by
  have hq : largerQuantity.Holds witness := h _ (by simp)
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨⟨?_, hq⟩, ?_⟩, ⟨.cantonal, .prison 180⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [federalLimit, cantonalPower, federal, cantonal, kz, cantonLaw]) (fun h => h) (fun h => h)⟩
  · simp [cantonalPower, cantonal, witness, deal]
  · simp [cantonalPower, cantonal, witness, deal]
  · simp [Offence371, Unauthorised, witness, deal]
  · simp [federalLimit, mitigation, witness, deal]
  · simp [Bounds, cantonalRange]
  · simp [Bounds, federalRange]

/-- Control: where the court finds no larger quantity, čl. 371 st. 2 does not apply and nothing collides. -/
theorem no_collision_if_not_larger (r q : Reading) (s : Situation) (h : ¬ largerQuantity.Holds s) :
    ¬ Collide (federal r) (cantonal q) s :=
  fun hc => h hc.1.1.2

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

/-- Control: within one legal order the conditions cross (the cantonal item reaches parts, čl. 371 the rest of the Federation), and
the later cantonal law would prevail. What keeps the conflict genuine is that the two are laws of two legal orders, between which
no clause read says that one gives way. The hypothesis: the same deal elsewhere in the Federation is a larger quantity too. -/
theorem settled_if_one_order (r : Reading)
    (h : largerQuantity.Holds { witness with place := .restOfFederation }) : Settled (cantonalAsFederal r) (federal r) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [cantonalAsFederal, cantonal, federal, kz, cantonLaw], by cases r <;> decide, by cases r <;> decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact not_moreSpecific_of (t := { witness with place := .restOfFederation })
      (by refine ⟨?_, h⟩; simp [Offence371, Unauthorised, witness, deal]) (by simp [cantonalAsFederal, cantonal, witness]) hp.2.2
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

end BihLaw.Findings.Bih2781CrossCheck
