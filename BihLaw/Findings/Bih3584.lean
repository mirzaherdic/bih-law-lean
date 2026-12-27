import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3584: a convicted person may not be a member of the Concession Commission of BiH, without a limit of time (state Zakon o koncesijama čl. 8 st. 2) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (state Krivični zakon čl. 115 st. 2, 117 st. 1, 113 st. 2)

Formalized in MH-2454. This module also holds what BIH-3585 and BIH-3586 share: the convicted person who seeks a right, the rule of the Krivični zakon and the shape of the bar.

**The Krivični zakon** ("KZ"): Krivični zakon Bosne i Hercegovine, Službeni glasnik BiH 3/03 with its amendments to 47/23 (37/03 with every amending act applied in `corpus/`, no official
consolidated text), in force 1. 3. 2003 (čl. 252).
* čl. 113 st. 1: 'Osude za određena krivična djela mogu imati za pravnu posljedicu prestanak, odnosno gubitak određenih prava ili zabranu sticanja određenih prava.' St. 2: 'Pravne posljedice osude
  ne mogu nastupiti kad je za krivično djelo učiniocu izrečena novčana kazna, uvjetna osuda ili kad je učinilac oslobođen od kazne.' St. 3: 'Pravne posljedice osude mogu se propisati samo
  zakonom i nastupaju po sili zakona kojim su propisane.'
* čl. 114 st. 2: such bans are 'a) zabrana obavljanja određenih poslova ili funkcija u organima vlasti, privrednim društvima, ili u drugim pravnim osobama; b) zabrana sticanja određenih zvanja, poziva
  ili zanimanja, ili unapređenja u službi; c) zabrana sticanja dozvola ili odobrenja koja se izdaju odlukom organa vlasti ili statusa koji se priznaje odlukom organa vlasti.'
* čl. 115 st. 2: 'Pravne posljedice osude koje se sastoje u zabrani sticanja određenih prava traju najduže deset godina od dana izdržane, oproštene ili zastarjele kazne, ako za pojedine pravne
  posljedice nije zakonom propisano kraće trajanje.' St. 3: they end with the deletion of the conviction. Čl. 116 st. 2: a court may end one after three years.
* čl. 117 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora, kazne dugotrajnog zatvora ili kazne maloljetničkog zatvora, osuđene osobe uživaju sva prava utvrđena ustavom, zakonom i
  drugim propisima i mogu sticati sva prava, osim onih koja su im ograničena mjerom sigurnosti ili nastupanjem pravne posljedice osude.'
* čl. 121: when a conviction is deleted (`Person.Deleted`); st. 7: the person then 'smatra se neosuđivanim'.

**The concessions law.** Zakon o koncesijama Bosne i Hercegovine, Službeni glasnik BiH 32/02 (7. 11. 2002), in force on the eighth day after publication (čl. 36), 15. 11. 2002; 56/04 changed only čl. 31.
* čl. 8 st. 2: 'Lice koje je osuđivano zbog krivičnog djela ili se protiv njega vodi krivični postupak ne može biti imenovano za člana Komisije.'
* čl. 5 st. 1, čl. 8 st. 1: the Commission is an independent regulatory body; the Parliamentary Assembly appoints its members. Membership is a function in a body of authority (KZ čl. 114 st. 2 tač. a).
The bar while proceedings are pending is not claimed.

**Readings.**
* The bar is a legal consequence of the conviction: KZ defines the term by content, and čl. 8 st. 2 asks for nothing but the conviction. As a mere condition of the post it would still have no place after
  prison, since čl. 117 st. 1 knows two limits only (`conflict_on_either_reading`); after a fine the case rests on this reading (`no_collision_after_fine_if_not_consequence`).
* 'Osuđivano' ends with the deletion (čl. 121 st. 7), taken so in favour of no conflict.
* KZ has one rule on what a conviction may close, written in čl. 113, 115 and 117: it is encoded as one norm (`kz`). Cut in two, the half on prison would not cover every conviction of čl. 8 st. 2,
  *lex specialis* as `MoreSpecific` defines it would point nowhere and the later KZ would prevail (`settled_if_taken_apart`): an effect of the cut, not a reading of the law.

**Priority.** One legal order and rank, two acts, no clause of either on the other. *Lex specialis* points to čl. 8 st. 2 (one post), *lex posterior* to KZ: neither is settled. If a later general law is taken
to leave an earlier special one untouched, the bar stands; against that, čl. 115 st. 2 speaks of exactly such bars laid down by other laws and leaves them only a shorter time.

**Outside the situation type**: convictions under the codes of the entities and Brčko (KZ čl. 13 st. 1 speaks of offences under the laws of BiH), juveniles and legal persons.
-/

namespace BihLaw.Findings.Bih3584

open BihLaw

/-! ## Shared: a convicted person who seeks a right -/

/-- What the criminal court imposed. -/
inductive Sanction where
  /-- 'kazna zatvora', in months. -/
  | prison (months : Nat)
  /-- 'kazna dugotrajnog zatvora'. -/
  | longTermPrison
  /-- 'novčana kazna'. -/
  | fine
  /-- 'uvjetna osuda'. -/
  | suspended
  /-- 'oslobođen od kazne'. -/
  | remitted
  deriving Repr, DecidableEq

/-- The right sought. -/
inductive Right where
  | concessionCommission
  /-- Membership of the Governing Board of the Central Bank (BIH-3585). -/
  | centralBankBoard
  /-- The diplomatic passport of a former member of the Presidency, chair of the Council of Ministers or foreign minister (BIH-3586). -/
  | formerOfficialsPassport
  /-- Any other right. -/
  | other
  deriving Repr, DecidableEq

/-- An adult once convicted, by a final judgment, of an offence under the laws of BiH. -/
structure Person where
  right : Right
  sanction : Sanction
  /-- Full months since the day the periods run from: the punishment served, remitted or time-barred (čl. 115 st. 2, 121 st. 1 tač. c–f), the end of the probation (tač. b), the final judgment (tač. a).
  `none`: that day has not come. -/
  monthsSince : Option Nat
  /-- Something stops the deletion: a new offence (čl. 121 st. 1), pending proceedings (st. 5), a security measure or confiscation not carried out (st. 6). -/
  deletionBlocked : Bool
  /-- The court ordered the deletion of a sentence over ten years (čl. 121 st. 2). -/
  deletedByCourt : Bool
  /-- The court ended the legal consequence (čl. 116 st. 2). -/
  consequenceEndedByCourt : Bool
  /-- A security measure closes the right (čl. 73). -/
  securityMeasure : Bool
  /-- Every condition of the right other than the conviction is met. -/
  eligible : Bool
  deriving Repr

/-- What the deciding body does. -/
inductive Decision where
  | accept
  | shutOut
  deriving Repr, DecidableEq

/-- Months after which the law itself deletes the conviction (čl. 121 st. 1); `none`: not by the law itself (st. 2, 4). -/
def deletionPeriod : Sanction → Option Nat
  | .prison m =>
    if m ≤ 12 then some 36 else if m ≤ 36 then some 60 else if m ≤ 60 then some 120 else if m ≤ 120 then some 180 else none
  | .longTermPrison => none
  | .fine => some 36
  | .suspended => some 12
  | .remitted => some 12

/-- The conviction is deleted (čl. 121 st. 1, 2, 4–6). -/
def Person.Deleted (p : Person) : Prop :=
  p.deletionBlocked = false ∧ ∃ t, p.monthsSince = some t ∧
    ((∃ q, deletionPeriod p.sanction = some q ∧ q ≤ t) ∨
      (∃ m, p.sanction = .prison m ∧ 120 < m ∧ 240 ≤ t ∧ p.deletedByCourt = true))

/-- The sanctions a legal consequence can follow (čl. 113 st. 2, by what it leaves). -/
def Sanction.IsPrison : Sanction → Prop
  | .prison _ | .longTermPrison => True
  | _ => False

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- 'Poslije izdržane, oproštene ili zastarjele kazne' (čl. 117 st. 1): before that a sentence of prison still stands in the way. -/
def notYetServed : Exception Person :=
  { source := kzSource "čl. 117 st. 1", holds := fun p => p.sanction.IsPrison ∧ p.monthsSince = none }

/-- 'osim onih koja su im ograničena mjerom sigurnosti' (čl. 117 st. 1). -/
def bySecurityMeasure : Exception Person :=
  { source := kzSource "čl. 117 st. 1", holds := fun p => p.securityMeasure = true }

/-- '… ili nastupanjem pravne posljedice osude' (čl. 117 st. 1), while one may run: only after prison (čl. 113 st. 2), only if a law lays it down (st. 3, `byLaw`), at most ten years (čl. 115 st. 2),
not after deletion (st. 3), not once a court ended it (čl. 116 st. 2). A bar that is no legal consequence does not come under it. -/
def byConsequence (isConsequence byLaw : Bool) : Exception Person :=
  { source := kzSource "čl. 113 st. 2, 3, čl. 115 st. 2, 3, čl. 116 st. 2"
    holds := fun p => isConsequence = true ∧ byLaw = true ∧ p.sanction.IsPrison ∧ (∀ t, p.monthsSince = some t → t ≤ 120) ∧ ¬ p.Deleted ∧
      p.consequenceEndedByCourt = false }

/-- KZ čl. 113, 115 and 117 (quoted above). Conditions: a convicted person who meets the other conditions of the right; after a sanction other than prison the rule reaches only bars that are legal
consequences (`isConsequence`). Exceptions: prison not yet served, a security measure, a legal consequence that may still run. Allowed: admitting the person. `byLaw`: the bar at issue is laid down by a law. -/
def kz (isConsequence byLaw : Bool) : Norm Person Decision :=
  { source := kzSource "čl. 117 st. 1, čl. 115 st. 2, čl. 113 st. 2, 3"
    enacted := 20030301
    scope := fun p => p.eligible = true ∧ (isConsequence = true ∨ p.sanction.IsPrison)
    exceptions := [notYetServed, bySecurityMeasure, byConsequence isConsequence byLaw]
    deontic := .permission fun _ d => d = .accept }

/-- A bar without a limit of time. Conditions: the right `r`, its other conditions met, a sanction the provision `covers`, the conviction not deleted. Compliant: not admitting the person. -/
def bar (src : Source) (inForce : Nat) (r : Right) (covers : Sanction → Prop) : Norm Person Decision :=
  { source := src
    enacted := inForce
    scope := fun p => p.eligible = true ∧ p.right = r ∧ covers p.sanction ∧ ¬ p.Deleted
    deontic := .duty fun _ d => d = .shutOut }

/-- Sentenced to `m` months, served `t` months ago; no later offence, no security measure. -/
def served (r : Right) (m t : Nat) : Person :=
  { right := r, sanction := .prison m, monthsSince := some t, deletionBlocked := false, deletedByCourt := false,
    consequenceEndedByCourt := false, securityMeasure := false, eligible := true }

/-- Fined, the fine paid a year ago. -/
def fined (r : Right) : Person := { served r 0 12 with sanction := .fine }

/-- Eleven years after a sentence of six years the conviction is not deleted: čl. 121 st. 1 tač. f asks for 15. -/
theorem served_not_deleted (r : Right) : ¬ (served r 72 132).Deleted := by
  rintro ⟨_, t, ht, h⟩
  simp only [served, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, hlt, hle, _⟩
  · simp [served, deletionPeriod] at hq
    omega
  · omega

/-- One year after a fine it is not deleted: tač. c asks for three. -/
theorem fined_not_deleted (r : Right) : ¬ (fined r).Deleted := by
  rintro ⟨_, t, ht, h⟩
  simp only [fined, served, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, _⟩
  · simp [fined, deletionPeriod] at hq
    omega
  · simp [fined] at hm

/-- Eleven years after a sentence of six years any such bar collides with KZ, whether or not it is a legal consequence and whatever act lays it down. -/
theorem collide_after_prison (c l : Bool) (src : Source) (d : Nat) (r : Right) (covers : Sanction → Prop) (hc : covers (.prison 72)) :
    Collide (kz c l) (bar src d r covers) (served r 72 132) := by
  refine ⟨⟨⟨rfl, Or.inr trivial⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hc, served_not_deleted r⟩, .accept, rfl, fun h => Decision.noConfusion h⟩
  intro e he
  simp only [kz, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact fun h => Option.noConfusion h.2
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.2.1 132 rfl
    omega

/-- A year after a fine any such bar that is a legal consequence collides with KZ. -/
theorem collide_after_fine (l : Bool) (src : Source) (d : Nat) (r : Right) (covers : Sanction → Prop) (hc : covers .fine) :
    Collide (kz true l) (bar src d r covers) (fined r) := by
  refine ⟨⟨⟨rfl, Or.inl rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hc, fined_not_deleted r⟩, .accept, rfl, fun h => Decision.noConfusion h⟩
  intro e he
  simp only [kz, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact fun h => h.1
  · exact Bool.false_ne_true
  · exact fun h => h.2.2.1

/-- A bar for one right is strictly narrower than the general rule. -/
theorem bar_specialis (l : Bool) {src : Source} (hj : src.jurisdiction = .state) (hr : src.rank = .law) (d : Nat) (r : Right) (h : r ≠ .other)
    (covers : Sanction → Prop) : PrevailsBy .specialis (bar src d r covers) (kz true l) :=
  ⟨hj, hr, fun _ hp => ⟨hp.1, Or.inl rfl⟩, fined .other, ⟨rfl, Or.inl rfl⟩, fun hp => h hp.2.1.symm⟩

/-- If the bar were a mere condition of the right and no legal consequence, KZ would not reach it after a fine. -/
theorem no_collision_after_fine_if_not_consequence (l : Bool) (n : Norm Person Decision) (r : Right) : ¬ Collide (kz false l) n (fined r) :=
  fun h => h.1.1.2.elim (fun h => Bool.noConfusion h) id

/-- Within ten years after prison KZ allows a bar laid down by a law, unless a court ended it. -/
theorem no_collision_within_ten_years {src : Source} {d : Nat} {r : Right} {covers : Sanction → Prop} {p : Person} (hp : p.sanction.IsPrison)
    (ht : ∀ t, p.monthsSince = some t → t ≤ 120) (hcourt : p.consequenceEndedByCourt = false) : ¬ Collide (kz true true) (bar src d r covers) p :=
  fun ⟨hf, hb, _⟩ => hf.2 (byConsequence true true) (by simp [kz]) ⟨rfl, rfl, hp, ht, hb.1.2.2.2, hcourt⟩

/-- After the deletion nobody is barred. -/
theorem no_bar_after_deletion {src : Source} {d : Nat} {r : Right} {covers : Sanction → Prop} {p : Person} (h : p.Deleted) :
    ¬ (bar src d r covers).applies p :=
  fun ha => ha.1.2.2.2 h

/-! ## The Concession Commission -/

/-- Čl. 8 st. 2 (quoted above): every conviction for a criminal offence. In force 15. 11. 2002. -/
def cl8 : Norm Person Decision :=
  bar { jurisdiction := .state, rank := .law, act := "Zakon o koncesijama Bosne i Hercegovine", gazette := "Službeni glasnik BiH 32/02, 56/04", article := "čl. 8 st. 2" }
    20021115 .concessionCommission fun _ => True

theorem acts_ne : (kzSource "").act ≠ cl8.source.act := by
  show "Krivični zakon Bosne i Hercegovine" ≠ "Zakon o koncesijama Bosne i Hercegovine"
  decide

theorem kz_later : PrevailsBy .posterior (kz true true) cl8 :=
  ⟨rfl, rfl, acts_ne, by decide, by decide⟩

theorem unsettled : ¬ Settled (kz true true) cl8 ∧ ¬ Settled cl8 (kz true true) :=
  (unsettled_specialis_posterior (bar_specialis true rfl rfl _ _ (by decide) _) kz_later).symm

/-- The witness in words: an economist sentenced to six years of prison for laundering the proceeds of their own offence (KZ čl. 209 st. 2, one to ten years) served the sentence eleven years ago, has no
later conviction and is proposed as a member of the Commission. The conviction is deleted only after 15 years, so čl. 8 st. 2 bars them; under KZ čl. 115 st. 2 every ban from the conviction ended a year
ago and čl. 117 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (kz true true) cl8 :=
  ⟨served .concessionCommission 72 132, collide_after_prison true true _ _ _ _ trivial, unsettled⟩

/-- A second case: an economist fined for negligent laundering (KZ čl. 209 st. 4, a fine or prison up to three years) paid the fine a year ago. Čl. 113 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflictAt (kz true true) cl8 (fined .concessionCommission) :=
  ⟨collide_after_fine true _ _ _ _ trivial, unsettled⟩

/-! ## Readings not taken -/

/-- The case after prison collides also if the bar were no legal consequence of the conviction. -/
theorem conflict_on_either_reading (c : Bool) : ∃ p, Collide (kz c true) cl8 p :=
  ⟨served .concessionCommission 72 132, collide_after_prison c true _ _ _ _ trivial⟩

/-- If only the half of KZ on prison (čl. 117 st. 1) were set against čl. 8 st. 2, neither would be the narrower one and the later KZ would prevail. That norm is `kz false`: it reaches only persons
sentenced to prison. -/
theorem settled_if_taken_apart : Settled (kz false true) cl8 := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, acts_ne, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    exact (h.2.2.1 (fined .concessionCommission) ⟨rfl, rfl, trivial, fined_not_deleted _⟩).2.elim (fun h => Bool.noConfusion h) id
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨⟨_, h⟩ | ⟨_, h, _⟩ | h, _⟩ := h
    · exact Rank.above_ne h rfl
    · exact Rank.noConfusion h
    · exact h
  | express => exact h.elim id fun h => h.1

end BihLaw.Findings.Bih3584
