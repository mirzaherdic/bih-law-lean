import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3495: a person convicted of an economic offence may not be a board member, director or deputy director of the RS Banking Agency, without a limit of time (Zakon o Agenciji za bankarstvo Republike Srpske čl. 25 st. 5) vs bans from a conviction last at most five years after the punishment and never follow a fine or a suspended sentence (RS Krivični zakonik čl. 88 st. 2, 89 st. 4, 86 st. 2)

Formalized in MH-2472. This module also holds what BIH-3496 to BIH-3499 share: the convicted person who seeks a right, the rule of the Krivični zakonik and the shape of the bar.

**The Krivični zakonik** ("KZ"): Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17 (10. 7. 2017), in force on the eighth day after publication (čl. 416), 18. 7. 2017, with every
amending act applied in `corpus/` (no official consolidated text). The provisions used here are those of 64/17; 15/21 only reworded čl. 90 st. 2 tač. 3 and 5.
* čl. 86 st. 1: 'Osude za određena krivična djela ili na određene kazne mogu imati za pravnu posljedicu prestanak, odnosno gubitak određenih prava ili zabranu sticanja određenih prava.' St. 2: 'Pravne
  posljedice osude ne mogu nastupiti kad je za krivično djelo učiniocu izrečena novčana kazna, uslovna osuda ili kad je učinilac oslobođen od kazne.' St. 3: 'Pravne posljedice osude mogu se odrediti samo
  zakonom i nastupaju po sili zakona kojim su propisane.'
* čl. 87 st. 2: such bans are '1) zabrana vršenja određenih poslova ili funkcija u organima Republike Srpske, privrednim društvima i u drugim pravnim licima, … 3) zabrana sticanja određenog poziva ili
  unapređenja u službi, …'.
* čl. 88 st. 2: 'Pravne posljedice osude koje se sastoje u zabrani sticanja određenih prava traju najduže pet godina od dana izdržane, oproštene ili zastarjele kazne, ako za pojedine pravne posljedice nije
  zakonom propisano kraće trajanje.' St. 3: they end with the deletion of the conviction. Amnesty or pardon may end them earlier (čl. 100, 101 st. 1).
* čl. 89 st. 4: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili maloljetničkog zatvora, osuđena lica i prije rehabilitacije uživaju sva prava utvrđena ustavom, zakonima ili drugim propisima,
  osim onih koja su im ograničena usljed izrečene mjere bezbjednosti ili usljed nastupanja pravne posljedice osude. Ovo vrijedi i za osuđene na uslovnom otpustu.'
* čl. 89 st. 1, 5, čl. 90, 91: when a conviction is deleted (`Person.Deleted`); the person then 'se smatra neosuđivanim'.
* čl. 9 st. 1, 4: the law in force when the offence was committed also decides the effect of the legal consequences.

**The law on the Agency.** Zakon o Agenciji za bankarstvo Republike Srpske, Službeni glasnik Republike Srpske 59/13 (15. 7. 2013), in force on the eighth day after publication (čl. 44), 23. 7. 2013; 4/17 did
not touch čl. 25.
* čl. 25 st. 5: 'Za člana Upravnog odbora, direktora i zamjenika direktora Agencije ne mogu biti imenovana lica koja su osuđivana za krivično djelo protiv privrede i platnog prometa ili kršenje javnih ili
  profesionalnih dužnosti.'
* čl. 4 st. 1: the Agency is 'samostalno … i nezavisno pravno lice', so the bar closes a function in a legal person (KZ čl. 87 st. 2 tač. 1).

**Readings.**
* The bar is a legal consequence of the conviction: KZ defines the term by content, and čl. 25 st. 5, which stands apart from the requirements of st. 1, asks for nothing but the conviction. As a mere condition
  of the post it would still have no place after prison, since čl. 89 st. 4 knows two limits only (`conflict_on_either_reading`); after a fine the case rests on this reading
  (`no_collision_after_fine_if_not_consequence`).
* 'Osuđivana' ends with the deletion (čl. 89 st. 1), taken so in favour of no conflict.
* KZ has one rule on what a conviction may close, written in čl. 86, 88 and 89: it is encoded as one norm (`kz`). Cut in two, the half on prison would not cover every conviction of čl. 25 st. 5,
  *lex specialis* as `MoreSpecific` defines it would point nowhere and the later KZ would prevail (`settled_if_taken_apart`): an effect of the cut, not a reading of the law.

**Priority.** One legal order and rank, two acts, no clause of either on the other. *Lex specialis* points to čl. 25 st. 5 (three posts), *lex posterior* to KZ: neither is settled. If a later general law is
taken to leave an earlier special one untouched, the bar stands; against that, čl. 88 st. 2 speaks of exactly such bars laid down by other laws and leaves them only a shorter time.

**Outside the situation type** (so in neither norm): offences committed before KZ was in force (čl. 9 st. 1, 4: the former code, which is not in `corpus/`, may decide), convictions under other codes, juveniles
and younger adults (čl. 15 st. 2), life imprisonment.
-/

namespace BihLaw.Findings.Bih3495

open BihLaw

/-! ## Shared: a convicted person who seeks a right -/

/-- What the criminal court imposed (the main punishment, čl. 44, or what stands in its place). -/
inductive Sanction where
  /-- 'kazna zatvora', not suspended, in months. -/
  | prison (months : Nat)
  /-- 'novčana kazna'. -/
  | fine
  /-- 'uslovna osuda'. -/
  | suspended
  /-- 'oslobođen od kazne'. -/
  | remitted
  deriving Repr, DecidableEq

/-- The offence, sorted by the chapters and names the bars use. -/
inductive Offence where
  /-- GLAVA XXI 'Krivična djela protiv privrede i platnog prometa'. -/
  | economy
  /-- GLAVA XXV 'Krivična djela protiv službene dužnosti'. -/
  | officialDuty
  /-- GLAVA XIV 'Krivična djela protiv polnog integriteta'. -/
  | sexualIntegrity
  /-- GLAVA XV 'Krivična djela seksualnog zlostavljanja i iskorištavanja djeteta'. -/
  | sexualAbuseOfChild
  /-- čl. 187 st. 2, non-sexual abuse of a child (GLAVA XVI). -/
  | childAbuse
  /-- čl. 145 'Trgovina ljudima', the victim an adult (GLAVA XIII). -/
  | traffickingAdult
  /-- Forgery of a public document. -/
  | forgeryOfPublicDocument
  /-- Unlawful production of and trade in drugs, or enabling their use. -/
  | drugs
  /-- Any other. -/
  | other
  deriving Repr, DecidableEq

/-- The right sought. -/
inductive Right where
  /-- Board member, director or deputy director of the Banking Agency (BIH-3495). -/
  | bankingAgency
  /-- Membership of the Commission for Concessions (BIH-3496). -/
  | concessionCommission
  /-- Membership of a bank's supervisory board (BIH-3497). -/
  | bankSupervisoryBoard
  /-- Membership of a bank's management (BIH-3497). -/
  | bankManagement
  /-- Arbitrator or conciliator in labour disputes (BIH-3498). -/
  | arbitrator
  /-- A teacher's post in a public secondary school (BIH-3499). -/
  | secondarySchoolPost
  /-- Any other right. -/
  | other
  deriving Repr, DecidableEq

/-- An adult over twenty-one once convicted, by a final judgment, of an offence under KZ committed after 18. 7. 2017. -/
structure Person where
  right : Right
  offence : Offence
  sanction : Sanction
  /-- Full months since the day the periods run from: the punishment served, remitted or time-barred (čl. 88 st. 2, 90 st. 2 tač. 3–6, 91), the end of the probation (tač. 2), the final judgment (tač. 1).
  `none`: that day has not come. -/
  monthsSince : Option Nat
  /-- On conditional release (čl. 89 st. 4). -/
  onParole : Bool
  /-- Something stops the deletion: an earlier conviction, a new offence (čl. 90 st. 1, 2), one of the reasons of čl. 90 st. 3 and 91 st. 3, a sexual offence against a child (čl. 89 st. 5). -/
  deletionBlocked : Bool
  /-- The court ordered the deletion of a sentence over ten years (čl. 91 st. 1). -/
  deletedByCourt : Bool
  /-- Amnesty or pardon deleted the conviction (čl. 100, 101 st. 1). -/
  deletedByPardon : Bool
  /-- Amnesty or pardon ended the legal consequence (čl. 100, 101 st. 1). -/
  consequenceEnded : Bool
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

/-- Months after which the law itself deletes the conviction (čl. 90 st. 2); `none`: not by the law itself (čl. 91). -/
def deletionPeriod : Sanction → Option Nat
  | .prison m =>
    if m ≤ 12 then some 36 else if m ≤ 36 then some 60 else if m ≤ 60 then some 120 else if m ≤ 120 then some 180 else none
  | .fine => some 36
  | .suspended => some 12
  | .remitted => some 12

/-- The conviction is deleted (čl. 90, 91, 100, 101). -/
def Person.Deleted (p : Person) : Prop :=
  p.deletedByPardon = true ∨ (p.deletionBlocked = false ∧ ∃ t, p.monthsSince = some t ∧
    ((∃ q, deletionPeriod p.sanction = some q ∧ q ≤ t) ∨
      (∃ m, p.sanction = .prison m ∧ 120 < m ∧ 240 ≤ t ∧ p.deletedByCourt = true)))

/-- The sanctions a legal consequence can follow (čl. 86 st. 2, by what it leaves). -/
def Sanction.IsPrison : Sanction → Prop
  | .prison _ => True
  | _ => False

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- 'Poslije izdržane, oproštene ili zastarjele kazne' or on conditional release (čl. 89 st. 4): before that a sentence of prison still stands in the way. -/
def notYetServed : Exception Person :=
  { source := kzSource "čl. 89 st. 4", holds := fun p => p.sanction.IsPrison ∧ p.monthsSince = none ∧ p.onParole = false }

/-- 'osim onih koja su im ograničena usljed izrečene mjere bezbjednosti' (čl. 89 st. 4). -/
def bySecurityMeasure : Exception Person :=
  { source := kzSource "čl. 89 st. 4", holds := fun p => p.securityMeasure = true }

/-- '… ili usljed nastupanja pravne posljedice osude' (čl. 89 st. 4), while one may run: only after prison (čl. 86 st. 2), only if a law lays it down (st. 3, `byLaw`), at most five years (čl. 88 st. 2),
not after deletion (st. 3), not once amnesty or pardon ended it. A bar that is no legal consequence does not come under it. -/
def byConsequence (isConsequence : Bool) (byLaw : Person → Prop) : Exception Person :=
  { source := kzSource "čl. 86 st. 2, 3, čl. 88 st. 2, 3"
    holds := fun p => isConsequence = true ∧ byLaw p ∧ p.sanction.IsPrison ∧ (∀ t, p.monthsSince = some t → t ≤ 60) ∧ ¬ p.Deleted ∧
      p.consequenceEnded = false }

/-- KZ čl. 86, 88 and 89 (quoted above). Conditions: a convicted person who meets the other conditions of the right; after a sanction other than prison the rule reaches only bars that are legal
consequences (`isConsequence`). Exceptions: prison not yet served, a security measure, a legal consequence that may still run. Allowed: admitting the person. `byLaw`: a law lays down the bar for
this person. -/
def kz (isConsequence : Bool) (byLaw : Person → Prop) : Norm Person Decision :=
  { source := kzSource "čl. 89 st. 4, čl. 88 st. 2, čl. 86 st. 2, 3"
    enacted := 20170718
    scope := fun p => p.eligible = true ∧ (isConsequence = true ∨ p.sanction.IsPrison)
    exceptions := [notYetServed, bySecurityMeasure, byConsequence isConsequence byLaw]
    deontic := .permission fun _ d => d = .accept }

/-- The bars of BIH-3495 to 3498 are laid down by a law. -/
def laidDown : Person → Prop := fun _ => True

/-- A bar without a limit of time. Conditions: the right `r`, its other conditions met, a conviction the provision `covers`, not deleted. Compliant: not admitting the person. -/
def bar (src : Source) (inForce : Nat) (r : Right) (covers : Offence → Sanction → Prop) : Norm Person Decision :=
  { source := src
    enacted := inForce
    scope := fun p => p.eligible = true ∧ p.right = r ∧ covers p.offence p.sanction ∧ ¬ p.Deleted
    deontic := .duty fun _ d => d = .shutOut }

/-- Sentenced to three and a half years, served five and a half years ago; no other offence, no security measure. -/
def served (r : Right) (o : Offence) : Person :=
  { right := r, offence := o, sanction := .prison 42, monthsSince := some 66, onParole := false, deletionBlocked := false, deletedByCourt := false,
    deletedByPardon := false, consequenceEnded := false, securityMeasure := false, eligible := true }

/-- Fined, the fine paid a year ago. -/
def fined (r : Right) (o : Offence) : Person := { served r o with sanction := .fine, monthsSince := some 12 }

/-- Five and a half years after a sentence of three and a half years the conviction is not deleted: čl. 90 st. 2 tač. 5 asks for ten. -/
theorem served_not_deleted (r : Right) (o : Offence) : ¬ (served r o).Deleted := by
  rintro (h | ⟨_, t, ht, h⟩)
  · exact Bool.noConfusion h
  simp only [served, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, hlt, hle, _⟩
  · simp [served, deletionPeriod] at hq
    omega
  · omega

/-- One year after a fine it is not deleted: tač. 3 asks for three. -/
theorem fined_not_deleted (r : Right) (o : Offence) : ¬ (fined r o).Deleted := by
  rintro (h | ⟨_, t, ht, h⟩)
  · exact Bool.noConfusion h
  simp only [fined, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, _⟩
  · simp [fined, deletionPeriod] at hq
    omega
  · simp [fined] at hm

/-- KZ admits a person whom none of its three exceptions holds back. -/
theorem kz_applies {c : Bool} {L : Person → Prop} {p : Person} (hs : (kz c L).scope p) (h1 : ¬ notYetServed.holds p) (h2 : ¬ bySecurityMeasure.holds p)
    (h3 : ¬ (byConsequence c L).holds p) : (kz c L).applies p := by
  refine ⟨hs, ?_⟩
  intro e he
  simp only [kz, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact h1
  · exact h2
  · exact h3

/-- More than five years after prison any such bar collides with KZ, whether or not it is a legal consequence and whatever act lays it down. -/
theorem collide_after_prison (c : Bool) (L : Person → Prop) (src : Source) (d : Nat) (r : Right) (o : Offence) (covers : Offence → Sanction → Prop)
    (hc : covers o (.prison 42)) : Collide (kz c L) (bar src d r covers) (served r o) := by
  refine ⟨kz_applies ⟨rfl, Or.inr trivial⟩ (fun h => Option.noConfusion h.2.1) Bool.false_ne_true ?_,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hc, served_not_deleted r o⟩, .accept, rfl, fun h => Decision.noConfusion h⟩
  intro h
  have := h.2.2.2.1 66 rfl
  omega

/-- A year after a fine any such bar that is a legal consequence collides with KZ. -/
theorem collide_after_fine (L : Person → Prop) (src : Source) (d : Nat) (r : Right) (o : Offence) (covers : Offence → Sanction → Prop) (hc : covers o .fine) :
    Collide (kz true L) (bar src d r covers) (fined r o) :=
  ⟨kz_applies ⟨rfl, Or.inl rfl⟩ (fun h => h.1) Bool.false_ne_true (fun h => h.2.2.1),
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hc, fined_not_deleted r o⟩, .accept, rfl, fun h => Decision.noConfusion h⟩

/-- A law's bar for one right is strictly narrower than the general rule. -/
theorem bar_specialis (L : Person → Prop) {src : Source} (hj : src.jurisdiction = .rs) (hr : src.rank = .law) (d : Nat) (r : Right) (h : r ≠ .other)
    (covers : Offence → Sanction → Prop) : PrevailsBy .specialis (bar src d r covers) (kz true L) :=
  ⟨hj, hr, fun _ hp => ⟨hp.1, Or.inl rfl⟩, fined .other .other, ⟨rfl, Or.inl rfl⟩, fun hp => h hp.2.1.symm⟩

/-- If the bar were a mere condition of the right and no legal consequence, KZ would not reach it after a fine. -/
theorem no_collision_after_fine_if_not_consequence (L : Person → Prop) (n : Norm Person Decision) (r : Right) (o : Offence) : ¬ Collide (kz false L) n (fined r o) :=
  fun h => h.1.1.2.elim (fun h => Bool.noConfusion h) id

/-- Within five years after prison KZ allows a bar laid down by a law, unless amnesty or pardon ended it. -/
theorem no_collision_within_five_years {src : Source} {d : Nat} {r : Right} {covers : Offence → Sanction → Prop} {p : Person} (hp : p.sanction.IsPrison)
    (ht : ∀ t, p.monthsSince = some t → t ≤ 60) (hc : p.consequenceEnded = false) : ¬ Collide (kz true laidDown) (bar src d r covers) p :=
  fun ⟨hf, hb, _⟩ => hf.2 (byConsequence true laidDown) (by simp [kz]) ⟨rfl, trivial, hp, ht, hb.1.2.2.2, hc⟩

/-- After the deletion nobody is barred. A sentence of up to three years is deleted within the same five years unless something blocks the deletion, so after prison mostly longer sentences matter. -/
theorem no_bar_after_deletion {src : Source} {d : Nat} {r : Right} {covers : Offence → Sanction → Prop} {p : Person} (h : p.Deleted) :
    ¬ (bar src d r covers).applies p :=
  fun ha => ha.1.2.2.2 h

/-- If only the half of KZ on prison (čl. 89 st. 4) were set against a bar that also covers a fine, neither would be the narrower one and the later KZ would prevail. That norm is `kz false`: it reaches only
persons sentenced to prison. -/
theorem settled_taken_apart {src : Source} {d : Nat} {r : Right} {o : Offence} {covers : Offence → Sanction → Prop} (hj : src.jurisdiction = .rs) (hr : src.rank = .law)
    (ha : (kzSource "").act ≠ src.act) (h0 : 0 < d) (hd : d < 20170718) (hc : covers o .fine) : Settled (kz false laidDown) (bar src d r covers) := by
  refine ⟨⟨.posterior, rfl, hj.symm, hr.symm, ha, h0, hd⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    exact (h.2.2.1 (fined r o) ⟨rfl, rfl, hc, fined_not_deleted _ _⟩).2.elim (fun h => Bool.noConfusion h) id
  | posterior => exact absurd h.2.2.2.2 (Nat.lt_asymm hd)
  | superior =>
    obtain ⟨⟨_, h⟩ | ⟨_, h, _⟩ | h, _⟩ := h
    · exact Rank.above_ne h hr
    · exact Rank.noConfusion (hr.symm.trans h)
    · exact h
  | express => exact h.elim id fun h => h.1

/-- An earlier law's bar for one right against the later general KZ: the two rules point opposite ways. -/
theorem unsettled_earlier_bar {src : Source} {d : Nat} {r : Right} {covers : Offence → Sanction → Prop} (hj : src.jurisdiction = .rs) (hr : src.rank = .law)
    (ha : (kzSource "").act ≠ src.act) (h0 : 0 < d) (hd : d < 20170718) (h : r ≠ .other) :
    ¬ Settled (kz true laidDown) (bar src d r covers) ∧ ¬ Settled (bar src d r covers) (kz true laidDown) :=
  (unsettled_specialis_posterior (bar_specialis laidDown hj hr d r h covers) ⟨hj.symm, hr.symm, ha, h0, hd⟩).symm

/-! ## The Banking Agency -/

/-- Čl. 25 st. 5 (quoted above): offences against the economy and payments, or 'kršenje javnih ili profesionalnih dužnosti', read as the chapter on official duty; other breaches of professional duty are left
out, which can only remove collisions. In force 23. 7. 2013. -/
def cl25 : Norm Person Decision :=
  bar { jurisdiction := .rs, rank := .law, act := "Zakon o Agenciji za bankarstvo Republike Srpske", gazette := "Službeni glasnik Republike Srpske 59/13, 4/17", article := "čl. 25 st. 5" }
    20130723 .bankingAgency fun o _ => o = .economy ∨ o = .officialDuty

theorem acts_ne : (kzSource "").act ≠ cl25.source.act := by
  show "Krivični zakonik Republike Srpske" ≠ "Zakon o Agenciji za bankarstvo Republike Srpske"
  decide

theorem unsettled : ¬ Settled (kz true laidDown) cl25 ∧ ¬ Settled cl25 (kz true laidDown) :=
  unsettled_earlier_bar rfl rfl acts_ne (by decide) (by decide) (by decide)

/-- The witness in words: an economist, manager of a company, abused that position in the autumn of 2017 for a gain of over 50.000 KM (KZ čl. 249 st. 2, two to ten years, GLAVA XXI), was sentenced to three
and a half years of prison and served them, custody included, by June 2021. In December 2026 they apply for the post of director; there is no other conviction. The conviction is deleted only ten years after
the punishment, so čl. 25 st. 5 bars them; under KZ čl. 88 st. 2 every ban from the conviction ended half a year ago and čl. 89 st. 4 gives them every right. -/
theorem conflict : GenuineConflict (kz true laidDown) cl25 :=
  ⟨served .bankingAgency .economy, collide_after_prison _ _ _ _ _ _ _ (Or.inl rfl), unsettled⟩

/-- A second case: an economist fined for disclosing a business secret (KZ čl. 259 st. 1, a fine or prison up to three years, GLAVA XXI) paid the fine a year ago. Čl. 86 st. 2 lets no legal consequence
follow a fine. -/
theorem conflict_after_fine : GenuineConflictAt (kz true laidDown) cl25 (fined .bankingAgency .economy) :=
  ⟨collide_after_fine _ _ _ _ _ _ (Or.inl rfl), unsettled⟩

/-! ## Readings not taken -/

/-- The case after prison collides also if the bar were no legal consequence of the conviction. -/
theorem conflict_on_either_reading (c : Bool) : ∃ p, Collide (kz c laidDown) cl25 p :=
  ⟨_, collide_after_prison c _ _ _ _ .economy _ (Or.inl rfl)⟩

/-- KZ cut in two (see "Readings"). -/
theorem settled_if_taken_apart : Settled (kz false laidDown) cl25 :=
  settled_taken_apart (o := .economy) rfl rfl acts_ne (by decide) (by decide) (Or.inl rfl)

end BihLaw.Findings.Bih3495
