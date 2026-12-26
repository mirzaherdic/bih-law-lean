import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2396: fine for the responsible person of a legal person up to 43.000 KM (state Zakon o veterinarstvu čl. 93 st. 2) vs at most 20.000 KM (state Zakon o prekršajima čl. 19 st. 3)

Formalized in MH-1810. This module also holds what BIH-2397 to BIH-2400 share: the situation type, the limits of čl. 19 and the general theorems.

**The state law on misdemeanours** ("ZP"): Zakon o prekršajima, Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20.
* čl. 19 st. 2: 'Fizičkom licu može se propisati novčana kazna u najmanjem iznosu od 30,00 KM, odgovornom licu u pravnom licu u najmanjem iznosu od
  50,00 KM, a pravnom licu u najmanjem iznosu od 500,00 KM.' In this wording since 36/14, in force 20. 5. 2014 (before: 200 KM for a legal person).
* čl. 19 st. 3: 'Zakonom se može propisati fizičkom licu novčana kazna u najvećem iznosu od 10.000,00 KM, odgovornom licu u pravnom licu novčana
  kazna u najvećem iznosu od 20.000,00 KM, a pravnom licu novčana kazna u najvećem iznosu od 200.000,00 KM.' St. 3, 5 and 6 are as in 41/07
  (published 4. 6. 2007, in force on the eighth day, čl. 49).
* čl. 19 st. 5: 'Za prekršaj, koji počini pojedinac obavljajući samostalnu poslovnu djelatnost, zakonom se može propisati novčana kazna u najvećem
  iznosu od 20.000,00 KM, …'
* čl. 19 st. 6: 'Za prekršaj iz oblasti poreza i carina, novčane kazne mogu se propisati u višestrukom iznosu poreske ili carinske obaveze …'

**Does čl. 19, worded for whoever lays a fine down ('može se propisati'), reach the power to fine under an older law? Read here: yes.**
* The ZP speaks to those who decide on misdemeanours: čl. 1 'propisuje se postupanje ovlaštenih organa … kada odlučuju o prekršajima propisanim
  zakonima i drugim propisima institucija Bosne i Hercegovine'.
* Čl. 19 stands in Poglavlje II, and čl. 8 st. 2 treats that chapter as the general substantive law of the court: 'Na sva opća materijalnopravna
  pitanja prekršajnog zakonodavstva, koja nisu propisana Poglavljem II ovog Zakona, primjenjuje se zakon o prekršajima' of the entity or the
  District. What the chapter does lay down, the court takes from it.
* A law cannot bind the later laws of the same Parliament. If čl. 19 st. 3 did not touch the laws it found either, it would limit no law at all.
This is an inference, not a clause: the ZP has nothing like čl. 113 st. 2 of the FBiH misdemeanour law and no order to align older fines, and
čl. 8 st. 1 sends the court to the 'krivične odredbe zakona ili propisa Bosne i Hercegovine koji propisuju prekršaj' (said there to mark them off
from the entity law on procedure). If čl. 19 speaks to the legislator only, nothing collides (`no_conflict_if_legislator_only`).

**The veterinary law**: Zakon o veterinarstvu u Bosni i Hercegovini, Službeni glasnik BiH 34/02 (published 22. 11. 2002, in force on the eighth
day, čl. 103), never amended. Čl. 93 st. 2: 'Novčanom kaznom od 1.740 KM do 43.000 KM, za prekršaj iz stava 1.ovog člana, kaznit će se odgovorno
lice pravnog lica.'

Modelling choices.
* Conduct: the amount of the fine, where a fine is imposed (a reprimand or a suspended sentence, ZP čl. 18, is outside the question).
* A range is a permission: whoever fines may choose any amount in it. The amounts both laws allow raise no question.
* A paragraph of čl. 19 that sets a figure for each class of offender is one norm with a figure for each class. Taken class by class
  the result is the same (`conflict_by_class`).
* Situations have no mitigating circumstances: the ZP has no rule on them, and čl. 8 st. 2 leaves them to the law of the court.

**Priority.** One legal order, one rank, no clause on either side. The veterinary law is narrower (the offences of its čl. 93 st. 1 only) and
earlier; the ZP is general and later. *Lex specialis* and *lex posterior* point opposite ways, so nothing settles the pair. If the
special law were not the narrower one, the later ZP would prevail (`settled_if_not_narrower`).
-/

namespace BihLaw.Findings.Bih2396

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- The classes of offender of ZP čl. 19 st. 2, 3 and 5. -/
inductive Offender where
  /-- 'fizičko lice', outside an independent business. -/
  | natural
  /-- 'pojedinac obavljajući samostalnu poslovnu djelatnost' (also a natural person). -/
  | trader
  /-- 'odgovorno lice u pravnom licu'. -/
  | responsible
  /-- 'pravno lice'. -/
  | legal
  deriving Repr, DecidableEq

/-- The provision that lays the misdemeanour down. -/
inductive Provision where
  /-- Zakon o veterinarstvu u Bosni i Hercegovini čl. 93 st. 1. -/
  | veterinary93
  /-- Zakon o zaštiti zdravlja bilja čl. 84 st. 1. -/
  | plantHealth84
  /-- Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine čl. 60 st. 1. -/
  | plantProtection60
  /-- Zakon o zaštiti i dobrobiti životinja čl. 41 (the offences of an 'imalac životinje'). -/
  | animal41
  /-- Zakon o zaštiti i dobrobiti životinja čl. 42 st. 1. -/
  | animal42
  /-- Zakon o koncesijama Bosne i Hercegovine čl. 33 st. 3. -/
  | concession33_3
  /-- Zakon o koncesijama Bosne i Hercegovine čl. 33 st. 4. -/
  | concession33_4
  /-- Another law of BiH. -/
  | otherLaw
  /-- A decision of the Council of Ministers ('drugi propis', ZP čl. 4). -/
  | otherRegulation
  deriving Repr, DecidableEq

/-- An offender on whom a fine is imposed for a misdemeanour of a regulation of BiH, without mitigating circumstances. -/
structure Case where
  offender : Offender
  provision : Provision
  /-- 'prekršaj iz oblasti poreza i carina' (ZP čl. 19 st. 6). -/
  taxOrCustoms : Bool
  deriving Repr

/-! ## The limits of ZP čl. 19 -/

def zpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := article }

/-- St. 6: tax and customs fines have a measure of their own. -/
def taxException : Exception Case :=
  { source := zpSource "čl. 19 st. 6", holds := fun c => c.taxOrCustoms = true }

/-- St. 5: an individual carrying on an independent business has a limit of their own. -/
def traderException : Exception Case :=
  { source := zpSource "čl. 19 st. 5", holds := fun c => c.offender = .trader }

/-- The least fine of st. 2 for each class, in KM. The trader is a natural person. -/
def least : Offender → Nat
  | .natural => 30
  | .trader => 30
  | .responsible => 50
  | .legal => 500

/-- The greatest fine of st. 3 for each class, in KM (the trader's case is taken out by `traderException`). -/
def greatest : Offender → Nat
  | .natural => 10000
  | .trader => 10000
  | .responsible => 20000
  | .legal => 200000

/-- ZP čl. 19 st. 2 (quoted above). No condition besides the class of offender: it covers fines of laws and of other regulations. Dated by 36/14,
which wrote its present figures. -/
def floor : Norm Case Fine :=
  { source := zpSource "čl. 19 st. 2"
    enacted := 20140520
    scope := fun _ => True
    deontic := .duty fun c f => km (least c.offender) ≤ f }

/-- ZP čl. 19 st. 3 (quoted above). Condition: the fine is laid down by a law ('zakonom'). Exceptions: st. 5 and st. 6. -/
def ceiling : Norm Case Fine :=
  { source := zpSource "čl. 19 st. 3"
    enacted := 20070612
    scope := fun c => c.provision ≠ .otherRegulation
    exceptions := [traderException, taxException]
    deontic := .duty fun c f => f ≤ km (greatest c.offender) }

/-- ZP čl. 19 st. 5, first half (quoted above). Conditions: an individual carrying on an independent business; a fine laid down by a law.
Exception: st. 6. -/
def traderCeiling : Norm Case Fine :=
  { source := zpSource "čl. 19 st. 5"
    enacted := 20070612
    scope := fun c => c.offender = .trader ∧ c.provision ≠ .otherRegulation
    exceptions := [taxException]
    deontic := .duty fun _ f => f ≤ km 20000 }

/-! ## The shape of the special law's range -/

/-- 'Novčanom kaznom od `lo` KM do `hi` KM kaznit će se …'. Conditions: an offender of the class `who`, the offences of the provision `p`.
Allowed: any amount of the range. -/
def fineRange (src : Source) (inForce : Nat) (who : Offender → Prop) (p : Provision) (lo hi : Nat) : Norm Case Fine :=
  { source := src
    enacted := inForce
    scope := fun c => who c.offender ∧ c.provision = p
    deontic := .permission fun _ f => km lo ≤ f ∧ f ≤ km hi }

/-! ## General theorems -/

/-- An earlier special law that collides with a later general law of the same order and rank is in genuine conflict with it. -/
theorem genuine_of_earlier_special {a b : Norm Case Fine} {c : Case} (hc : Collide a b c)
    (hord : SameOrder a b) (hrank : SameRank a b) (hact : a.source.act ≠ b.source.act)
    (hpos : 0 < a.enacted) (hlt : a.enacted < b.enacted) (hspec : MoreSpecific a b) : GenuineConflict a b :=
  have h := unsettled_specialis_posterior (a := a) (b := b) ⟨hord, hrank, hspec⟩
    ⟨hord.symm, hrank.symm, hact.symm, hpos, hlt⟩
  ⟨c, hc, h.1, h.2⟩

/-- Without the narrower scope of the special law, the later law would prevail and the pair would be settled. `a` is the special law's range, `b` a
limit of čl. 19; none of them has a clause on priority. -/
theorem settled_if_not_narrower {a b : Norm Case Fine} (hord : SameOrder a b) (hrank : SameRank a b)
    (hact : a.source.act ≠ b.source.act) (hpos : 0 < a.enacted) (hlt : a.enacted < b.enacted) (hnot : ¬ MoreSpecific a b)
    (hyb : ¬ b.yields a.source) (hoa : ¬ a.overrides b.source) (hota : ¬ a.outranks b.source)
    (hlaw : a.source.rank = .law) : Settled b a := by
  refine ⟨⟨.posterior, rfl, hord.symm, hrank.symm, hact.symm, hpos, hlt⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hnot hp.2.2
  | posterior => exact Nat.lt_asymm hlt hp.2.2.2.2
  | express => exact hp.elim hyb (fun h => hoa h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact Rank.above_ne h.2 hrank
    · have h2 := h.2.1
      rw [hlaw] at h2
      exact Rank.noConfusion h2
    · exact hota h

/-- The other reading of the addressee: a limit that speaks to the legislator only asks nothing of the body that fines. -/
def legislatorOnly (n : Norm Case Fine) : Norm Case Fine :=
  { n with deontic := .duty fun _ _ => True }

/-- On that reading no range collides with any limit of čl. 19. -/
theorem no_conflict_if_legislator_only (src : Source) (d : Nat) (who : Offender → Prop) (p : Provision) (lo hi : Nat)
    (limit : Norm Case Fine) : ¬ GenuineConflict (fineRange src d who p lo hi) (legislatorOnly limit) :=
  fun ⟨_, ⟨_, _, _, _, hn⟩, _⟩ => hn trivial

/-! ## The veterinary law -/

def veterinarySource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 34/02", article := "čl. 93 st. 2" }

/-- Čl. 93 st. 2 (quoted above). Conditions: the responsible person of a legal person, an offence of st. 1. -/
def cl93 : Norm Case Fine :=
  fineRange veterinarySource 20021130 (fun o => o = .responsible) .veterinary93 1740 43000

/-- The responsible person of a legal person that committed an offence of čl. 93 st. 1. -/
def witness : Case := { offender := .responsible, provision := .veterinary93, taxOrCustoms := false }

theorem collide_at_witness : Collide cl93 ceiling witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨fun h => Provision.noConfusion h, by simp [ceiling, traderException, taxException, witness]⟩,
    km 30000, by decide, by decide⟩

theorem narrower : MoreSpecific cl93 ceiling :=
  ⟨fun _ h he => Provision.noConfusion (h.2.symm.trans he),
    { witness with provision := .otherLaw }, fun h => Provision.noConfusion h, fun h => Provision.noConfusion h.2⟩

/-- The witness in words: the director of a firm that acts against a restriction or ban on trade of čl. 21 (čl. 93 st. 1 tač. 15) is fined 30.000 KM. Čl. 93 st. 2
allows that amount (1.740 to 43.000 KM); under ZP čl. 19 st. 3 the fine of a responsible person laid down by a law is at most 20.000 KM. -/
theorem conflict : GenuineConflict cl93 ceiling :=
  genuine_of_earlier_special collide_at_witness rfl rfl (by decide) (by decide) (by decide) narrower

/-- ZP čl. 19 st. 3 for responsible persons alone. -/
def ceilingResponsible : Norm Case Fine :=
  { ceiling with scope := fun c => c.offender = .responsible ∧ c.provision ≠ .otherRegulation }

/-- The result does not depend on taking st. 3 as one norm for all classes. -/
theorem conflict_by_class : GenuineConflict cl93 ceilingResponsible :=
  genuine_of_earlier_special (c := witness)
    ⟨collide_at_witness.1, ⟨⟨rfl, collide_at_witness.2.1.1⟩, collide_at_witness.2.1.2⟩, collide_at_witness.2.2⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun t h => ⟨h.1, narrower.1 t h⟩, { witness with provision := .otherLaw }, ⟨rfl, fun h => Provision.noConfusion h⟩,
      fun h => Provision.noConfusion h.2⟩

end BihLaw.Findings.Bih2396
