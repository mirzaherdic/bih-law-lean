import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0587: Rule 5 of the state Pravilnik o medicinskim sredstvima puts an invasive device used in the oral cavity as far as the pharynx in Klasa I (čl. 13 tač. a 2) and in Klasa IIa (čl. 13 tač. b 2)

State Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22; 21/22 applied in `corpus/`, it replaces
čl. 8 and does not touch čl. 13; no official consolidated text), čl. 13 ('PRAVILO 5 - Invazivna medicinska sredstva
koja se koriste u tjelesnim otvorima'):

* lead-in: "Sva invazivna medicinska sredstva koja se koriste u prirodnim tjelesnim otvorima i na otvorima nastalim
  kirurškom intervencijom na tjelesnoj površini, osim kirurških invazivnih medicinskih sredstava koja nisu namijenjena
  za povezivanje s aktivnim medicinskim sredstvom, razvrstavaju se u:"
* tač. a: "Klasu I: … 2) ako se koriste u usnoj šupljini do ždrijela, u ušnom kanalu do bubnjića, ili u nosnim
  otvorima."
* tač. b: "Klasu IIa: … 2) ako se upotrebljavaju u usnoj šupljini do ždrijela, u uhu do bubnjića ili u nosnoj
  šupljini, kao što su: ortodontski žica, fiksne protetički zubne proteze i nadomjesci, sredstva za plombe;"

Definitions and scope relied on: čl. 2 st. 1 tač. a ('invazivna medicinska sredstva su ona sredstva koja prodiru u
tijelo kroz kožu, prirodne ili vještačke otvore'), tač. b ('tjelesni otvor je svaki prirodni otvor na tijelu …'),
tač. c ('hirurško invazivno medicinsko sredstvo je medicinsko sredstvo koje prodire u unutrašnjost tijela kroz
tjelesnu površinu uz pomoć kirurškog zahvata'), čl. 3 st. 1 (what a medical device is) and čl. 3 st. 7 ('Odredbe
ovoga Pravilnika ne odnose se na: a) … medicinska sredstva koja sadrže krvne pripravke; b) transplant, tkiva ili
stanice ljudskog ili životinjskog podrijetla (izuzev neživih životinjskih tkiva); c) osobnu zaštitnu opremu u
skladu sa propisima'), an exception of both items written in another article.

**One class per device.** Čl. 4 st. 1 classifies devices 'prema stupnju rizika za korisnika … na: a) Klasu I …
d) Klasu III': each device is in one class, which the manufacturer establishes (čl. 8 st. 8, 'Proizvođač uzima u
obzir sva pravila razvrstavanja i provođenja radi uspostavljanja pravilnog razvrstavanja za sredstvo'). The conduct is
that class; tač. a 2 is honoured only by Klasa I, tač. b 2 only by Klasa IIa, so no class honours both.

**The places.** The oral cavity is word for word the same in both items ('u usnoj šupljini do ždrijela'); the ear
('ušni kanal do bubnjića' / 'uho do bubnjića') and the nose ('nosni otvori' / 'nosna šupljina') are worded
differently. This module keeps the four differently worded places as separate facts, so it does not assume they mean
the same; the items' conditions then cross (`not_a2_narrower`, `not_b2_narrower`), and the witness uses the oral
cavity, which both items name alike. Read as the same places, the conditions are equal; the collision is genuine on
either reading. Neither item adds a duration (čl. 4 st. 3) or any other condition.

**Čl. 8 st. 7 (21/22).** 'U slučaju da za isto medicinsko sredstva vrijedi više pravila s obzirom na namjenu i način
djelovanja koje navodi proizvođač primjenjuju se najstroža pravila koja imaju za posljedicu razvrstavanje u višu
klasu medicinskih sredstava.' Read here (`Reading.numberedRules`, the reading the finding rests on) as ordering the
act's numbered rules, not the items of one rule:

1. The act names its rules 'PRAVILO 1' to 'PRAVILO 18' (the headings of čl. 9–26) and refers to them by those
   numbers: čl. 20 'Dodatno pravilo 12 uključuje sva aktivna medicinska sredstva koja nisu obuhvaćena u ranijim
   pravilima', čl. 26 st. 1 'Bez obzira na odredbe ranijih pravila razvrstavanja', st. 2 'mogu se upotrebljavati
   druga pravila, naprimjer Pravilo 13.'. Tač. a and b are items of one rule (Pravilo 5).
2. Within a rule, the act orders its items by their own words: 'U svim drugim slučajevima' (čl. 10 st. 3, čl. 12
   tač. b), 'osim dalje nabrojanih izuzetaka' (čl. 15 tač. a), the narrower item (čl. 16 st. 2 tač. a, implants for
   the teeth, IIa, within tač. b, every long-term surgically invasive implant, IIb).
3. Read as ordering items, st. 7 would empty narrower items the act plainly means to apply: čl. 16 st. 2 tač. a would
   always lose to tač. b; čl. 10 st. 3 (Klasa I, 'U svim drugim slučajevima', e.g. gravity infusion sets) to st. 1
   (every device for channelling or storing … liquids for infusion, IIa); čl. 25 tač. a (Klasa I, devices of
   non-living animal tissue in contact only with intact skin) to tač. b (Klasa III), if tač. b is read as the rule's
   other devices; and in čl. 13 itself tač. a 2 would never apply (every device it names in the oral cavity is
   also in tač. b 2), and tač. a 1 would lose to tač. b 3 for every device but a surgically invasive one meant for
   connection to an active device of class IIa or higher.

The other reading (`Reading.itemsAreRules`): čl. 9 calls what follows it 'bilo koje od dolje navedenih pravila', and
st. 4 of čl. 8 speaks of 'najstrožih pravila razvrstavanja' without naming numbered rules, so 'pravila' may be taken
to include items. On that reading tač. a 2 yields to tač. b 2 by an express clause and the pair is settled for Klasa
IIa (`settled_on_items_reading`); this module proves that too, so the reader sees that the finding rests on the
reading of st. 7 and on nothing else.

**The conflict.** A dental mirror (tač. a 1's own example): a non-surgical invasive medical device used for a
moment in the oral cavity as far as the pharynx. It falls under the lead-in (invasive, used in a natural body
orifice, not surgically invasive), under tač. a 2 (oral cavity: Klasa I) and under tač. b 2 (oral cavity: Klasa
IIa). One act of one date (no *posterior*), crossing conditions (no *specialis*), and on the numbered-rules reading
no express clause: the collision is genuine (`conflict`).

Modelling choices. The device's duration and its other features (tač. a 1, b 1, b 3, c) are left out: neither item
uses them, so they cannot tell the two apart; the other pairs of Rule 5 are not this finding. The lead-in's own
'osim kirurških …' is in the same sentence as both items' conditions, so it is in `scope`, alike in both norms.
-/

namespace BihLaw.Findings.Bih0587

/-- The class of risk (čl. 4 st. 1). -/
inductive RiskClass where
  | klasaI
  | klasaIIa
  | klasaIIb
  | klasaIII
  deriving DecidableEq, Repr

/-- A product the manufacturer classifies. -/
structure Device where
  /-- a medical device in the sense of čl. 3 st. 1 -/
  medicalDevice : Bool
  /-- invasive: it penetrates the body through the skin or natural or artificial openings (čl. 2 st. 1 tač. a) -/
  invasive : Bool
  /-- used in natural body orifices or in openings made by surgery on the body surface (čl. 13 lead-in; čl. 2 st. 1
  tač. b) -/
  inBodyOrifice : Bool
  /-- surgically invasive: penetrates the inside of the body through its surface by a surgical procedure (čl. 2 st. 1
  tač. c) -/
  surgicallyInvasive : Bool
  /-- intended for connection to an active medical device (čl. 13 lead-in) -/
  forActiveConnection : Bool
  /-- used in the oral cavity as far as the pharynx ('u usnoj šupljini do ždrijela', both items) -/
  oralCavity : Bool
  /-- used in the ear canal up to the eardrum ('u ušnom kanalu do bubnjića', tač. a 2) -/
  earCanal : Bool
  /-- used in the ear up to the eardrum ('u uhu do bubnjića', tač. b 2) -/
  earToDrum : Bool
  /-- used in the nostrils ('u nosnim otvorima', tač. a 2) -/
  nasalOpenings : Bool
  /-- used in the nasal cavity ('u nosnoj šupljini', tač. b 2) -/
  nasalCavity : Bool
  /-- contains blood preparations (čl. 3 st. 7 tač. a) -/
  bloodPreparation : Bool
  /-- is a transplant, tissue or cells of human or animal origin other than non-living animal tissue (čl. 3 st. 7
  tač. b) -/
  livingTissue : Bool
  /-- personal protective equipment (čl. 3 st. 7 tač. c) -/
  protectiveEquipment : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- In force on the eighth day after its publication on 19. 1. 2010 (čl. 92); čl. 13 is original text. -/
def enacted : Nat := 20100127

/-- The lead-in of čl. 13 with the definitions it uses: an invasive medical device used in natural body orifices or
in openings made by surgery, other than a surgically invasive device not intended for connection to an active
device. -/
def leadIn (d : Device) : Prop :=
  d.medicalDevice = true ∧ d.invasive = true ∧ d.inBodyOrifice = true ∧
    ¬ (d.surgicallyInvasive = true ∧ d.forActiveConnection = false)

/-- Čl. 3 st. 7: the rulebook does not apply to devices containing blood preparations, to transplants, tissues or
cells of human or animal origin (non-living animal tissue aside), or to personal protective equipment. -/
def outOfAct : Exception Device :=
  { source := src "čl. 3 st. 7",
    holds := fun d => d.bloodPreparation = true ∨ d.livingTissue = true ∨ d.protectiveEquipment = true }

/-- How čl. 8 st. 7 is read. -/
inductive Reading where
  /-- st. 7 orders the act's numbered rules ('PRAVILO 1' … 'PRAVILO 18'); the items of one rule are not ordered by
  it (the reading the finding rests on) -/
  | numberedRules
  /-- st. 7 also orders the items of one rule: the stricter item, giving the higher class, prevails -/
  | itemsAreRules
  deriving DecidableEq

/-- Čl. 13 tač. b 2 (Klasa IIa), quoted above.

Conditions encoded: the lead-in (`leadIn`), and use 'u usnoj šupljini do ždrijela, u uhu do bubnjića ili u nosnoj
šupljini' (three alternatives; the examples after 'kao što su' are not conditions). Exception: čl. 3 st. 7.
Compliant: the device is classified in Klasa IIa. -/
def itemB2 : Norm Device RiskClass :=
  { source := src "čl. 13 tač. b 2",
    enacted := enacted,
    scope := fun d => leadIn d ∧ (d.oralCavity = true ∨ d.earToDrum = true ∨ d.nasalCavity = true),
    exceptions := [outOfAct],
    deontic := .duty fun _ k => k = .klasaIIa }

/-- Čl. 13 tač. a 2 (Klasa I), quoted above, on a reading of čl. 8 st. 7.

Conditions encoded: the lead-in (`leadIn`), and use 'u usnoj šupljini do ždrijela, u ušnom kanalu do bubnjića, ili u
nosnim otvorima' (three alternatives). Exception: čl. 3 st. 7. Compliant: the device is classified in Klasa I.
On `Reading.itemsAreRules` it yields to tač. b 2, the stricter item giving the higher class (čl. 8 st. 7, quoted in
the module doc); on `Reading.numberedRules` it yields to nothing. -/
def itemA2At (r : Reading) : Norm Device RiskClass :=
  { source := src "čl. 13 tač. a 2",
    enacted := enacted,
    scope := fun d => leadIn d ∧ (d.oralCavity = true ∨ d.earCanal = true ∨ d.nasalOpenings = true),
    exceptions := [outOfAct],
    yields := fun s => r = .itemsAreRules ∧ s = itemB2.source,
    deontic := .duty fun _ k => k = .klasaI }

/-- Tač. a 2 on the reading the finding rests on. -/
def itemA2 : Norm Device RiskClass := itemA2At .numberedRules

/-- The witness: a dental mirror, a non-surgical invasive medical device used in the oral cavity as far as the
pharynx, outside čl. 3 st. 7. -/
def witness : Device :=
  { medicalDevice := true, invasive := true, inBodyOrifice := true, surgicallyInvasive := false,
    forActiveConnection := false, oralCavity := true, earCanal := false, earToDrum := false,
    nasalOpenings := false, nasalCavity := false, bloodPreparation := false, livingTissue := false,
    protectiveEquipment := false }

theorem leadIn_witness : leadIn witness := by
  refine ⟨rfl, rfl, rfl, ?_⟩
  intro h; cases h.1

theorem outOfAct_not_witness : ¬ outOfAct.holds witness := by
  intro h; rcases h with h | h | h <;> cases h

theorem applies_witness (r : Reading) : (itemA2At r).applies witness ∧ itemB2.applies witness := by
  have hx : ∀ e ∈ [outOfAct], ¬ Exception.holds e witness := by
    intro e he
    cases he with
    | head => exact outOfAct_not_witness
    | tail _ h => cases h
  exact ⟨⟨⟨leadIn_witness, Or.inl rfl⟩, hx⟩, ⟨⟨leadIn_witness, Or.inl rfl⟩, hx⟩⟩

/-- The dental mirror falls under both items, and no class is both Klasa I and Klasa IIa. -/
theorem collide (r : Reading) : Collide (itemA2At r) itemB2 witness := by
  refine ⟨(applies_witness r).1, (applies_witness r).2, ?_⟩
  intro k ⟨h1, h2⟩
  rw [h1] at h2
  cases h2

/-- A device in the nostrils but not the nasal cavity is in tač. a 2 and not tač. b 2 (the places kept as separate
facts). -/
def nostrilsOnly : Device := { witness with oralCavity := false, nasalOpenings := true }

/-- A device in the nasal cavity but not the nostrils is in tač. b 2 and not tač. a 2. -/
def nasalCavityOnly : Device := { witness with oralCavity := false, nasalCavity := true }

theorem not_a2_narrower (r : Reading) : ¬ MoreSpecific (itemA2At r) itemB2 :=
  not_moreSpecific_of (t := nostrilsOnly) ⟨leadIn_witness, Or.inr (Or.inr rfl)⟩
    (fun ⟨_, h⟩ => by rcases h with h | h | h <;> cases h)

theorem not_b2_narrower (r : Reading) : ¬ MoreSpecific itemB2 (itemA2At r) :=
  not_moreSpecific_of (t := nasalCavityOnly) ⟨leadIn_witness, Or.inr (Or.inr rfl)⟩
    (fun ⟨_, h⟩ => by rcases h with h | h | h <;> cases h)

/-- On the numbered-rules reading no reconciling rule decides: one act (no *posterior*), crossing conditions (no
*specialis*), no clause on priority between the items. -/
theorem unsettled : ¬ Settled itemA2 itemB2 ∧ ¬ Settled itemB2 itemA2 :=
  unsettled_within_act_of_incomparable rfl (not_a2_narrower _) (not_b2_narrower _)
    (fun _ h => Reading.noConfusion h.1) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The dental mirror is classified in Klasa I by čl. 13 tač. a 2 and in Klasa IIa by tač. b 2, and on the
numbered-rules reading of čl. 8 st. 7 nothing in the act decides between them. -/
theorem conflict : GenuineConflict itemA2 itemB2 :=
  ⟨witness, collide .numberedRules, unsettled⟩

/-- Control: if čl. 8 st. 7 orders the items of one rule too, tač. b 2 (Klasa IIa, the higher class) prevails by
that express clause, and the pair is settled, so nothing would be left of the finding. -/
theorem settled_on_items_reading : Settled itemB2 (itemA2At .itemsAreRules) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_a2_narrower _ hp.2.2
  | posterior => exact hp.2.2.1 rfl
  | superior => exact hp.2 ⟨rfl, rfl⟩
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih0587
