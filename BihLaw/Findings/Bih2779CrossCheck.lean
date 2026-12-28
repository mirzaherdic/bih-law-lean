import BihLaw.Defeasible

/-!
# BIH-2779, blind cross-check (MH-2734)

Independent second formalization, from the claim and the corpus text only.
The Tuzla law starts prison for acquiring a category B weapon without a document at three months; the KZ names no least measure for the
same act, so its general minimum of 30 days (čl. 43 st. 1) holds. A court that measures 60 days keeps to the KZ and breaks the
cantonal floor.
-/

namespace BihLaw.Findings.Bih2779CrossCheck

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
  /-- a valid 'isprava o oružju' (an approval to acquire, a weapons licence) of the person acting -/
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
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o oružju i municiji"
    gazette := "Službene novine Tuzlanskog kantona 3/25, 10/26"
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

/-- KZ čl. 371 st. 1: 'kaznit će se kaznom zatvora do tri godine'; čl. 43 st. 1: 'Kazna zatvora ne može biti kraća od 30 dana';
čl. 49 st. 1: the court measures the sentence 'u granicama koje su zakonom propisane za to krivično djelo'. So it may choose any
sentence in the range. St. 2 takes the 'veća količina': since no figure is given, every lot of more than one piece is left out here,
which only narrows the norm. In force since 1. 8. 2003. -/
def federal (r : Reading) : Norm Situation Sentence where
  source := kz "čl. 371 st. 1, čl. 43 st. 1, čl. 49 st. 1"
  enacted := 20030801
  scope := Offence371
  exceptions := [{ source := kz "čl. 371 st. 2", holds := fun s => 1 < s.pieces }]
  deontic := .permission fun _ x => Bounds r .federal x ∧ ∃ d, x.main = .prison d ∧ 30 ≤ d ∧ d ≤ 3 * 365

/-- Tuzla čl. 73 st. 1 tač. c: 'Kaznom zatvora od tri mjeseca do tri godine kaznit će se za kazneno djelo: … ko bez važeće isprave o
oružju nabavi, posjeduje, drži ili nosi vatreno oružje, bitne dijelove ili municiju za oružje kategorije B', on the territory of the
canton (čl. 1). Čl. 4 st. 3 leaves out state bodies; čl. 81 st. 2 with čl. 80 st. 4 those who give up an old weapon. In force on the
thirtieth day after 17. 2. 2025 (čl. 91). -/
def cantonal (r : Reading) : Norm Situation Sentence where
  source := cantonLaw "čl. 73 st. 1 tač. c"
  enacted := 20250319
  scope s := s.adult = true ∧ s.place = .canton ∧ (s.act = .acquire ∨ s.act = .hold ∨ s.act = .carry) ∧
    s.item ≠ .explosive ∧ s.category = .B ∧ s.document = false
  exceptions :=
    [mitigation,
     { source := cantonLaw "čl. 4 st. 3", holds := fun s => s.stateBody = true },
     { source := cantonLaw "čl. 81 st. 2, čl. 80 st. 4", holds := fun s => s.amnesty = true }]
  deontic := .duty fun _ x => Bounds r .cantonal x → ∃ d, x.main = .prison d ∧ 3 * 30 ≤ d ∧ d ≤ 3 * 365

/-- An adult in Tuzla buys one repeating pistol (category B) without an approval; nothing especially mitigating, not given up. -/
def witness : Situation :=
  { act := .acquire, item := .firearm, category := .B, pieces := 1, document := false, place := .canton, adult := true
    speciallyMitigating := false, surrendered := false, stateBody := false, amnesty := false }

/-- An adult in Tuzla buys one pistol of category B without an approval. The buyer 'neovlašćeno nabavi vatreno oružje' (KZ čl. 371 st. 1) and
'bez važeće isprave o oružju nabavi' a category B firearm (Tuzla čl. 73 st. 1 tač. c). The KZ allows 60 days of prison; the
cantonal law asks for at least three months. The act and the harm are the same, so it is read as one offence. -/
theorem conflict : GenuineConflict (federal .oneOffence) (cantonal .oneOffence) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨.federal, .prison 60⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [federal, cantonal, kz, cantonLaw]) (fun h => h) (fun h => h)⟩
  · simp [federal, Offence371, Unauthorised, witness]
  · simp [federal, witness]
  · simp [cantonal, witness]
  · simp [cantonal, mitigation, witness]
  · simp [Bounds]
  · simp [Bounds]

/-- Control: if the act were two offences, each range would bound its own sentence and nothing would collide. -/
theorem no_conflict_if_two : ¬ GenuineConflict (federal .twoOffences) (cantonal .twoOffences) := by
  rintro ⟨s, ⟨_, _, x, hx, hn⟩, _⟩
  apply hn
  intro h
  simp only [Bounds] at hx h
  rcases hx.1 with h1 | h1 <;> rcases h with h2 | h2 <;> simp_all

/-- Control: with especially mitigating circumstances, or after voluntary surrender, the cantonal floor does not hold either. -/
theorem no_collision_if_mitigated (r q : Reading) (s : Situation) (h : s.speciallyMitigating = true ∨ s.surrendered = true) :
    ¬ Collide (federal r) (cantonal q) s :=
  not_collide_of_defeated_right ⟨mitigation, by simp [cantonal], h⟩

/-- The cantonal norm as if it were federal law. -/
def cantonalAsFederal (r : Reading) : Norm Situation Sentence :=
  { cantonal r with source := { (cantonal r).source with jurisdiction := .fbih } }

/-- Control: within one legal order the conditions cross (the cantonal item reaches parts, čl. 371 the rest of the Federation), and
the later cantonal law would prevail. What keeps the conflict genuine is that the two are laws of two legal orders, between which
no clause read says that one gives way. -/
theorem settled_if_one_order (r : Reading) : Settled (cantonalAsFederal r) (federal r) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [cantonalAsFederal, cantonal, federal, kz, cantonLaw], by cases r <;> decide, by cases r <;> decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    exact not_moreSpecific_of (t := { witness with place := .restOfFederation })
      (by simp [federal, Offence371, Unauthorised, witness]) (by simp [cantonalAsFederal, cantonal, witness]) h.2.2
  | posterior => exact absurd h.2.2.2.2 (by cases r <;> decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by cases r <;> decide)
    · exact absurd h (by cases r <;> decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2779CrossCheck
