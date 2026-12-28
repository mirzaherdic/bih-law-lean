import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2938: acquiring a firearm without an approval in Srednjobosanski kanton: a fine or prison up to one year (SBK weapons law čl. 69 st. 1) vs prison up to three years (FBiH Krivični zakon čl. 371 st. 1)

Formalized in MH-2049. This module also holds what BIH-2939 and BIH-2940 (Hercegovačko-neretvanski kanton) share: the punishments, the situation
type and the federal norms.

**The cantonal law** ("SBK"): Zakon o nabavci, držanju i nošenju oružja i municije, Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22 (the
amendments are applied in `corpus/`; they leave čl. 69 alone).
* čl. 69 st. 1: 'Novčanom kaznom u iznosu od 500,00 KM do 5.000,00 KM ili zatvorskom kaznom u trajanju do jedne godine kaznit će se za krivično
  djelo lice koje bez odobrenja nabavi ili nosi vatreno oružje ako je za nabavu i nošenje tog oružja potrebna važeća isprava o oružju [stav (3)
  člana 7. i tačka b) stava (1) člana 8. ovoga zakona].'
* čl. 8 st. 1 tač. b: 'dopušteno oružje za koje je potrebno prethodno odobrenje – oružje B kategorije'; st. 3: 'Zabranjeno je nabavljati, držati i
  nositi oružja B kategorije bez odgovarajuće isprave o oružju.'

**The federal code** ("KZ"): Krivični zakon Federacije Bosne i Hercegovine, 36/03 with every amending act applied, in force 1. 8. 2003 (čl. 421); no
amending act names čl. 371.
* čl. 371 st. 1: 'Ko neovlašćeno izradi, prepravi, proda, nabavi ili razmijeni vatreno oružje, municiju ili eksplozivne materije, ili ko neovlašćeno
  drži vatreno oružje, municiju ili eksplozivne materije čija nabavka građanima uopće nije dozvoljena, kaznit će se kaznom zatvora do tri godine'.
* čl. 2 st. 1: 'Krivično zakonodavstvo u Federaciji sačinjavaju krivičnopravne odredbe sadržane u ovom zakonu, drugim zakonima Federacije i zakonima
  kantona.' čl. 49 st. 1: the court determines the punishment 'u granicama koje su zakonom propisane za to krivično djelo'.

Modelling choices.
* Conduct: the punishment the court determines, as in BIH-2237: one band is the permission to choose within it, the other the duty to stay within it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month.
* Situation: one act with a weapon, ammunition or explosives. Whether a quantity is 'veća' (KZ čl. 371 st. 2) is left out: the witness is one pistol.
* 'Neovlašćeno' and 'bez odobrenja' are two fields. Whoever buys a category B weapon without the approval does what SBK čl. 8 st. 3 forbids, so the
  buyer is unauthorised too. People who hold weapons under the rules of their service are outside the cantonal law (čl. 2 st. 3).
* Mitigation (KZ čl. 50, 51) lowers a floor or replaces prison by a fine; it never lifts a ceiling. The witness sentence of `conflict` is above a
  ceiling. `conflict_fine` is for a case where the court finds no particularly mitigating circumstances.
* A fine beside prison for an offence for gain (KZ čl. 41 st. 2) is an accessory punishment; `Punishment` is the main one.

**One offence or two?** The test of `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act": the same person, act, weapon and
harm (weapons outside control), so one offence described twice. KZ čl. 54 st. 1 does not say when one act is several offences. Were they two,
nothing would collide: `no_collision_if_two`.

**Priority.** Two legal orders, neither article yields. If both stood in one order, the later cantonal law would prevail (`settled_if_one_order`):
the main objection, with the reading as two offences.
-/

namespace BihLaw.Findings.Bih2938

/-! ## Shared with BIH-2939 and BIH-2940 -/

/-- The main punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months; no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom … ili kaznom zatvora do …'. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

/-- What the person does with the object. -/
inductive Act where
  | make | alter | sell | acquire | exchange | hold | carry
  deriving DecidableEq, Repr

/-- The categories of the cantonal weapons laws. -/
inductive Category where
  | A | B | C | D
  deriving DecidableEq, Repr

/-- The object of the act. -/
inductive Object where
  | firearm (c : Category)
  /-- An essential part ('bitni dio'); KZ čl. 371 does not name parts. -/
  | part (c : Category)
  /-- Ammunition; `barred`: citizens may not acquire it at all. -/
  | ammunition (barred : Bool)
  | explosive
  deriving DecidableEq, Repr

/-- One act of one person. -/
structure Case where
  act : Act
  object : Object
  /-- The person is a natural person ('fizička osoba'). -/
  natural : Bool
  /-- No approval or other valid weapons document covers the act. -/
  noDocument : Bool
  /-- 'neovlašćeno' (KZ): nothing authorises the act. -/
  unauthorised : Bool
  deriving Repr

/-- 'vatreno oružje, municiju ili eksplozivne materije'. -/
def Named : Object → Prop
  | .firearm _ => True
  | .part _ => False
  | .ammunition _ => True
  | .explosive => True

/-- '… čija nabavka građanima uopće nije dozvoljena': category A firearms, such ammunition, explosives. -/
def Barred : Object → Prop
  | .firearm c => c = .A
  | .part _ => False
  | .ammunition b => b = true
  | .explosive => True

/-- The description of KZ čl. 371 st. 1. -/
def Described (s : Case) : Prop :=
  s.unauthorised = true ∧
    (((s.act = .make ∨ s.act = .alter ∨ s.act = .sell ∨ s.act = .acquire ∨ s.act = .exchange) ∧ Named s.object) ∨
      (s.act = .hold ∧ Barred s.object))

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- KZ čl. 371 st. 1 (quoted above): the court may impose any punishment of the band. -/
def federal : Norm Case Punishment :=
  { source := kzSource "čl. 371 st. 1"
    enacted := 20030801
    scope := Described
    deontic := .permission fun _ p => prisonFromTo 1 36 p }

/-- The same band as the limit it sets the court. -/
def federalLimit : Norm Case Punishment :=
  { federal with deontic := .duty fun _ p => prisonFromTo 1 36 p }

/-- A person buys one pistol without any approval. -/
def buyer : Case := { act := .acquire, object := .firearm .B, natural := true, noDocument := true, unauthorised := true }

theorem buyer_described : Described buyer := ⟨rfl, Or.inl ⟨Or.inr (Or.inr (Or.inr (Or.inl rfl))), trivial⟩⟩

/-- A dealer in explosives without authority: under KZ čl. 371 only. -/
def explosivesSeller : Case := { buyer with act := .sell, object := .explosive }

theorem explosivesSeller_described : Described explosivesSeller := ⟨rfl, Or.inl ⟨Or.inr (Or.inr (Or.inl rfl)), trivial⟩⟩

/-- A cantonal norm of the same order and rank as KZ čl. 371, later, without clauses of priority and not covering every case of it, prevails. -/
theorem settled_of_later {S C : Type} {a b : Norm S C} (hord : SameOrder a b) (hrank : SameRank a b)
    (hact : a.source.act ≠ b.source.act) (h0 : 0 < b.enacted) (hdate : b.enacted < a.enacted) (hspec : ¬ MoreSpecific b a)
    (hj : b.source.jurisdiction = .fbih) (hya : ¬ a.yields b.source) (hob : ¬ b.overrides a.source) (hout : ¬ b.outranks a.source) :
    Settled a b := by
  refine ⟨⟨.posterior, rfl, hord, hrank, hact, h0, hdate⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hspec hp.2.2
  | posterior => exact Nat.lt_asymm hdate hp.2.2.2.2
  | express => exact hp.elim hya fun h => hob h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Rank.above_ne h.2 hrank.symm
    · exact Jurisdiction.noConfusion (hj.symm.trans h.1)
    · exact hout h

/-! ## Srednjobosanski kanton, čl. 69 st. 1 -/

def cantonalSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije",
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article := "čl. 69 st. 1" }

/-- SBK čl. 69 st. 1 (quoted above). Conditions: acquiring or carrying, a category B firearm (the only kind the cited čl. 8 st. 1 tač. b names), no
approval. The court must stay within the band. The day of publication of 12/14 is not recorded in `corpus/`, so `enacted` is left 0; between two
legal orders it has no effect. -/
def cantonal : Norm Case Punishment :=
  { source := cantonalSource
    scope := fun s => (s.act = .acquire ∨ s.act = .carry) ∧ s.object = .firearm .B ∧ s.noDocument = true
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

theorem cantonal_applies : cantonal.applies buyer := Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩

/-- The witness in words: a person in Travnik buys a pistol without an approval. That is acquiring a category B firearm without an approval (SBK
čl. 69 st. 1) and acquiring a firearm without authority (KZ čl. 371 st. 1). Two years of prison is within the federal band and above the cantonal
one, which ends at one year. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨buyer,
    ⟨Norm.applies_of_no_exceptions rfl buyer_described, cantonal_applies,
      .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The cantonal band as the choice it gives the court. -/
def cantonalChoice : Norm Case Punishment :=
  { cantonal with deontic := .permission fun _ p => fineOrPrisonTo 12 p }

/-- The other end: the canton allows a fine; the KZ lays down prison only (a case without particularly mitigating circumstances, KZ čl. 50, 51 st. 1
tač. f). -/
theorem conflict_fine : GenuineConflict cantonalChoice federalLimit :=
  ⟨buyer,
    ⟨cantonal_applies, Norm.applies_of_no_exceptions rfl buyer_described, .fine, trivial, id⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- Prison of up to one year honours both. -/
theorem shared_sentence : prisonFromTo 1 36 (.prison 6) ∧ fineOrPrisonTo 12 (.prison 6) := by
  constructor <;> exact ⟨by decide, by decide⟩

/-- A sentence determined for one of two offences: `forFederal` tells whether it is the one for KZ čl. 371. -/
structure Fixing where
  forFederal : Bool
  punishment : Punishment

/-- A permission that reaches only the sentence for its own, federal offence. -/
def onlyFederal (n : Norm Case Punishment) (band : Punishment → Prop) : Norm Case Fixing :=
  { source := n.source, scope := n.scope, deontic := .permission fun _ f => f.forFederal = true ∧ band f.punishment }

/-- A limit that reaches only the sentence for its own, cantonal offence. -/
def onlyCantonal (n : Norm Case Punishment) (band : Punishment → Prop) : Norm Case Fixing :=
  { source := n.source, scope := n.scope, deontic := .duty fun _ f => f.forFederal = false → band f.punishment }

/-- If the act were two offences (KZ čl. 54 st. 1), each band would bound its own sentence and nothing would collide. -/
theorem no_collision_if_two (a b : Norm Case Punishment) (p q : Punishment → Prop) (s : Case) :
    ¬ Collide (onlyFederal a p) (onlyCantonal b q) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

/-- If both provisions stood in one legal order, the cantonal one would prevail for every date after the KZ. -/
theorem settled_if_one_order (day : Nat) (h : 20030801 < day) :
    Settled { cantonal with source := { cantonalSource with jurisdiction := .fbih }, enacted := day } federal :=
  settled_of_later rfl rfl (by show cantonalSource.act ≠ (kzSource "čl. 371 st. 1").act; decide) (by decide) h
    (not_moreSpecific_of (t := explosivesSeller) explosivesSeller_described (fun h => Object.noConfusion h.2.1)) rfl id id id

end BihLaw.Findings.Bih2938
