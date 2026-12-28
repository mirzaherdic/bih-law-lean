import BihLaw.Defeasible

/-!
# BIH-2780, blind cross-check (MH-2734)

Independent second formalization, from the claim and the corpus text only.
The Zenica-Doboj law punishes the sale of a firearm to a buyer without an approval by a fine or prison up to three years; the KZ
punishes the unauthorised sale by prison only. A fine as the main punishment keeps to the first and breaks the second.
-/

namespace BihLaw.Findings.Bih2780CrossCheck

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
  /-- for a sale: the buyer has the 'odobrenje za nabavljanje te vrste oružja'; for the other acts: the person acting has it -/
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

/-- Krivični zakon FBiH at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The cantonal weapons law at the article given. -/
def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
    gazette := "Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18"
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

/-- Zenica-Doboj čl. 53 st. 1 tač. a: 'Novčanom kaznom ili kaznom zatvora do tri godine, kaznit će se za krivično djelo: … ko proda
vatreno oružje, dijelove za vatreno oružje ili municiju pravnom licu ili pojedincu koji nemaju odobrenje za nabavljanje te vrste
oružja'. Any seller, on the territory of the canton (čl. 1 st. 1). Category B needs the approval (čl. 6b st. 1 tač. b, čl. 10);
category A is never for sale to citizens and is kept in; what needs no approval (C, D: tač. c, d) is out. Čl. 1 st. 2 leaves out
state bodies. 'Novčana kazna' is a choice of the court (čl. 51 st. 1 names it beside prison). The day in `enacted` is that of the
consolidated text 9/13: čl. 53 goes back to the law 19/09, whose day is not in the corpus. It matters only for a control. -/
def cantonal (r : Reading) : Norm Situation Sentence where
  source := cantonLaw "čl. 53 st. 1 tač. a"
  enacted := 20130815
  scope s := s.adult = true ∧ s.place = .canton ∧ s.act = .sell ∧ s.item ≠ .explosive ∧ s.category ≠ .C ∧ s.document = false
  exceptions := [{ source := cantonLaw "čl. 1 st. 2", holds := fun s => s.stateBody = true }]
  deontic := .permission fun _ x => Bounds r .cantonal x ∧ (x.main = .fine ∨ ∃ d, x.main = .prison d ∧ 30 ≤ d ∧ d ≤ 3 * 365)

/-- KZ čl. 371 st. 1: 'kaznit će se kaznom zatvora do tri godine': no fine as the main punishment. Čl. 51 st. 1 tač. f puts a fine in
its place only when čl. 50 is met: the exception `mitigation`. A 'veća količina' has the graver range of st. 2, also prison only;
every lot of more than one piece is left out here, which only narrows the norm. Čl. 44 (work for the common good) replaces prison
already imposed and is no fine. In force since 1. 8. 2003. -/
def federal (r : Reading) : Norm Situation Sentence where
  source := kz "čl. 371 st. 1, čl. 43 st. 1, čl. 49 st. 1"
  enacted := 20030801
  scope := Offence371
  exceptions := [{ source := kz "čl. 371 st. 2", holds := fun s => 1 < s.pieces }, mitigation]
  deontic := .duty fun _ x => Bounds r .federal x → ∃ d, x.main = .prison d ∧ 30 ≤ d ∧ d ≤ 3 * 365

/-- An adult in Zenica sells one pistol (category B) to a buyer who has no approval to acquire it. -/
def witness : Situation :=
  { act := .sell, item := .firearm, category := .B, pieces := 1, document := false, place := .canton, adult := true
    speciallyMitigating := false, surrendered := false, stateBody := false }

/-- The owner of a pistol sells it in Zenica to a buyer without an approval. That is the sale of čl. 53 st. 1 tač. a, and an
unauthorised sale under KZ čl. 371 st. 1, because the cantonal law lets weapons be transferred only under its conditions (čl. 3
st. 1, čl. 22). The cantonal law allows a fine as the punishment; the KZ, without mitigation, does not. The act and the harm are
the same, so it is read as one offence. -/
theorem conflict : GenuineConflict (cantonal .oneOffence) (federal .oneOffence) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨.cantonal, .fine⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [federal, cantonal, kz, cantonLaw]) (fun h => h) (fun h => h)⟩
  · simp [cantonal, witness]
  · simp [cantonal, witness]
  · simp [federal, Offence371, Unauthorised, witness]
  · simp [federal, mitigation, witness]
  · simp [Bounds]
  · simp [Bounds]

/-- Control: if the act were two offences, each range would bound its own sentence and nothing would collide. -/
theorem no_conflict_if_two : ¬ GenuineConflict (cantonal .twoOffences) (federal .twoOffences) := by
  rintro ⟨s, ⟨_, _, x, hx, hn⟩, _⟩
  apply hn
  intro h
  simp only [Bounds] at hx h
  rcases hx.1 with h1 | h1 <;> rcases h with h2 | h2 <;> simp_all

/-- Control: with especially mitigating circumstances, or after voluntary surrender, the KZ lets the court impose a fine too. -/
theorem no_collision_if_mitigated (r q : Reading) (s : Situation) (h : s.speciallyMitigating = true ∨ s.surrendered = true) :
    ¬ Collide (cantonal r) (federal q) s :=
  not_collide_of_defeated_right ⟨mitigation, by simp [federal], h⟩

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

end BihLaw.Findings.Bih2780CrossCheck
