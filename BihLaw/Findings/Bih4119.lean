import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4119: a convicted person may not provide social care independently in Brčko District, without a limit of time and after any sentence (Zakon o socijalnoj zaštiti čl. 84 st. 2) vs no legal consequence after a fine or a suspended sentence, and none beyond ten years after the punishment (Krivični zakon čl. 117 st. 2, 119 st. 2, 121 st. 1)

Formalized in MH-3657. This module also holds what BIH-4120 shares: the convicted person who seeks a right, the rule of the Krivični zakon and the shape of a bar.

**The Krivični zakon** ("KZ"): Krivični zakon Brčko distrikta Bosne i Hercegovine (10/03), in force 1. 7. 2003 (čl. 395); text 19/20 with 3/24 and 14/24.
* čl. 117 st. 1: 'Osude za određena krivična djela mogu imati za pravnu posljedicu prestanak ili gubitak određenih prava ili zabranu sticanja određenih prava.' St. 2: 'Pravne posljedice osude ne mogu
  nastupiti kad je za krivično djelo učiniocu izrečena novčana kazna, uslovna osuda ili kad je učinilac oslobođen od kazne.' St. 3: 'Pravne posljedice osude mogu se propisati samo zakonom i nastupaju po
  sili zakona kojim su propisane.'
* čl. 118 st. 2, such bans: 'a) zabrana obavljanja određenih poslova ili funkcija u organima vlasti, privrednim društvima ili u drugim pravnim licima; b) zabrana sticanja određenih zvanja, poziva ili
  zanimanja …; c) zabrana sticanja dozvola ili odobrenja koja se izdaju odlukom organa vlasti …'.
* čl. 119 st. 2: 'Pravne posljedice osude koje se sastoje u zabrani sticanja određenih prava traju najduže deset godina od dana izdržane, oproštene ili zastarjele kazne, ako za pojedine pravne posljedice
  nije zakonom propisano kraće trajanje.' St. 3: they end with the deletion of the conviction. Čl. 120 st. 2: a court may end them after three years; čl. 122, 123: so may amnesty and pardon.
* čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora, … osuđena lica uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih koja su im
  ograničena mjerom sigurnosti ili nastupanjem pravne posljedice osude.' St. 2: so too on conditional release.
* čl. 125: when a conviction is deleted (`Person.Deleted`); the person then 'smatra se neosuđivanim' (st. 7).
* čl. 14 st. 1: the general part applies 'prema učiniocima svih krivičnih djela propisanih zakonima u Brčko distriktu'.

**The law on social care.** Zakon o socijalnoj zaštiti Brčko distrikta (1/03), in force 29. 1. 2003 (čl. 114); text 20/20 with 27/25.
* čl. 84 st. 2: 'Poslove iz člana 83 ovog zakona ne može obavljati osoba protiv koje se vodi istražni ili kazneni postupak ili je pravosnažno osuđena za kazneno djelo protiv života i tijela, protiv slobode i
  prava čovjeka i građanina, protiv dostojanstva osobe i morala, protiv braka, porodice i omladine.' Čl. 83: advice centres and help and care. Čl. 85 st. 1: the Department gives the permit.

**Readings.**
* *Consequence or requirement.* Čl. 84 st. 2 stands apart from the requirements of st. 1 and asks for nothing but the conviction: it is read as a legal consequence (KZ čl. 118 st. 2 tač. b, c). If it is none, but čl. 121
  st. 1 still opens every right after prison, the case after prison stands (`conflict_on_either_reading`) and the one after a suspended sentence falls (`no_collision_if_not_consequence`). If KZ does not reach
  requirements of a post at all, nothing collides (`no_conflict_if_requirement_of_post`).
* *What is compared.* `conflict` takes of čl. 84 st. 2 what KZ speaks of: convictions for offences under the laws in the District (KZ čl. 14 st. 1). As written it also covers convictions under other codes; then the
  conditions cross and the later KZ prevails (`settled_if_compared_whole`). No words decide.
* KZ has one rule on what a conviction may close, written in čl. 117, 119 and 121: one norm (`kz`). If only the half on prison is taken, the later KZ prevails (`settled_if_taken_apart`).
* *The date of čl. 84 st. 2.* The text of 1/03 was not found. `cl84` takes the day 1/03 entered into force. That is an inference: the article has a plain number, where articles known to be added have a letter; its
  'protiv dostojanstva osobe i morala' is the name of a group of offences of the former Krivični zakon RBiH (čl. 88 to 92, as the amnesty law 10/01 čl. 1 cites them), not of KZ; and the law on social care of Kanton 10
  of 1998 (5/98, čl. 143 st. 2) has the same sentence. If an amendment after 1. 7. 2003 wrote it, the bar is later and special and prevails (`settled_if_written_later`).

**Priority.** One legal order and rank, two acts, no clause of either on the other. *Lex specialis* points to čl. 84 st. 2, *lex posterior* to KZ.

**Outside the situation type** (so in neither norm): the bar while proceedings are pending (not claimed; whoever is only being tried is a further case KZ does not cover, as in `settled_if_compared_whole`), offences
committed before 1. 7. 2003 (KZ čl. 5), minors, legal persons.
-/

namespace BihLaw.Findings.Bih4119

open BihLaw

/-! ## Shared: a convicted person who seeks a right -/

/-- What the criminal court imposed. -/
inductive Sanction where
  /-- 'kazna zatvora', not suspended, in months. -/
  | prison (months : Nat)
  /-- 'kazna dugotrajnog zatvora'. -/
  | longTermPrison
  /-- 'novčana kazna'. -/
  | fine
  /-- 'uslovna osuda'. -/
  | suspended
  /-- 'oslobođen od kazne'. -/
  | remitted
  deriving Repr, DecidableEq

/-- The offence, by the groups the two bars name. -/
inductive Offence where
  /-- 'protiv života i tijela'. -/
  | lifeAndBody
  /-- 'protiv slobode i prava čovjeka i građanina'. -/
  | freedomAndRights
  /-- 'protiv dostojanstva osobe i morala'. -/
  | dignityAndMorals
  /-- 'protiv braka, porodice i omladine'. -/
  | marriageFamilyYouth
  /-- 'iz oblasti privrede'. -/
  | economy
  /-- 'radnih odnosa'. -/
  | labour
  /-- 'socijalne zaštite'. -/
  | socialProtection
  /-- 'upravljanja prirodnim bogatstvima'. -/
  | naturalResources
  /-- 'javnom ili privatnom imovinom'. -/
  | property
  | other
  deriving Repr, DecidableEq

/-- The right sought. -/
inductive Right where
  /-- The independent provision of social care (BIH-4119). -/
  | socialCare
  /-- Membership of a company's management (BIH-4120). -/
  | management
  /-- Membership of a company's supervisory board (BIH-4120). -/
  | supervisoryBoard
  /-- Any other right. -/
  | other
  deriving Repr, DecidableEq

/-- An adult once convicted, by a final judgment, of an offence committed after 1. 7. 2003. -/
structure Person where
  right : Right
  offence : Offence
  /-- The offence is laid down by a law in the District (KZ čl. 14 st. 1); otherwise by a code of BiH, an entity or another state. -/
  districtLaw : Bool
  sanction : Sanction
  /-- Full months since the final judgment. -/
  sinceJudgment : Nat
  /-- Full months since the day the periods run from: the punishment served, remitted or time-barred (čl. 119 st. 2, 125 st. 1 tač. c–f), the end of the probation (tač. b), the final judgment (tač. a).
  `none`: that day has not come. -/
  monthsSince : Option Nat
  /-- On conditional release (čl. 121 st. 2). -/
  onParole : Bool
  /-- Something stops the deletion: a new offence (čl. 125 st. 1), sexual abuse of a child (st. 4), pending proceedings (st. 5), a measure not carried out (st. 6). -/
  deletionBlocked : Bool
  /-- The court ordered the deletion of a sentence over ten years (čl. 125 st. 2). -/
  deletedByCourt : Bool
  /-- Amnesty or pardon deleted the conviction (čl. 122, 123). -/
  deletedByPardon : Bool
  /-- A court, amnesty or pardon ended the legal consequence (čl. 120 st. 2, 122, 123). -/
  consequenceEnded : Bool
  /-- A security measure closes the right (čl. 121 st. 1). -/
  securityMeasure : Bool
  /-- Every condition of the right other than the conviction is met. -/
  eligible : Bool
  deriving Repr

/-- What the body that gives the right does. -/
inductive Decision where
  | accept
  | shutOut
  deriving Repr, DecidableEq

/-- Months after which the law itself deletes the conviction (čl. 125 st. 1); `none`: not by the law itself (st. 2, 4). -/
def deletionPeriod : Sanction → Option Nat
  | .prison m =>
    if m ≤ 12 then some 36 else if m ≤ 36 then some 60 else if m ≤ 60 then some 120 else if m ≤ 120 then some 180 else none
  | .longTermPrison => none
  | .fine => some 36
  | .suspended => some 12
  | .remitted => some 12

/-- The conviction is deleted (čl. 122, 123, 125). -/
def Person.Deleted (p : Person) : Prop :=
  p.deletedByPardon = true ∨ (p.deletionBlocked = false ∧ ∃ t, p.monthsSince = some t ∧
    ((∃ q, deletionPeriod p.sanction = some q ∧ q ≤ t) ∨
      (∃ m, p.sanction = .prison m ∧ 120 < m ∧ 240 ≤ t ∧ p.deletedByCourt = true)))

/-- The sanctions a legal consequence can follow (čl. 117 st. 2, by what it leaves). -/
def Sanction.IsPrison : Sanction → Prop
  | .prison _ | .longTermPrison => True
  | _ => False

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- 'Poslije izdržane, oproštene ili zastarjele kazne' or on conditional release (čl. 121 st. 1, 2): before that a sentence of prison still stands in the way. -/
def notYetServed : Exception Person :=
  { source := kzSource "čl. 121 st. 1, 2", holds := fun p => p.sanction.IsPrison ∧ p.monthsSince = none ∧ p.onParole = false }

/-- 'osim onih koja su im ograničena mjerom sigurnosti' (čl. 121 st. 1). -/
def bySecurityMeasure : Exception Person :=
  { source := kzSource "čl. 121 st. 1", holds := fun p => p.securityMeasure = true }

/-- '… ili nastupanjem pravne posljedice osude' (čl. 121 st. 1), while one may run: only after prison (čl. 117 st. 2), at most ten years (čl. 119 st. 2), not after deletion (st. 3), not once it was ended. Both bars
are laid down by a law (čl. 117 st. 3). A bar that is no legal consequence does not come under it. -/
def byConsequence (isConsequence : Bool) : Exception Person :=
  { source := kzSource "čl. 117 st. 2, 3, čl. 119 st. 2, 3"
    holds := fun p => isConsequence = true ∧ p.sanction.IsPrison ∧ (∀ t, p.monthsSince = some t → t ≤ 120) ∧ ¬ p.Deleted ∧ p.consequenceEnded = false }

/-- KZ čl. 117, 119 and 121 (quoted above). Conditions: convicted of an offence under the laws in the District, the other conditions of the right met; after a sanction other than prison the rule reaches only bars that
are legal consequences (`isConsequence`). Exceptions: prison not yet served, a security measure, a legal consequence that may still run. Allowed: admitting the person. -/
def kz (isConsequence : Bool) : Norm Person Decision :=
  { source := kzSource "čl. 117 st. 2, čl. 119 st. 2, čl. 121 st. 1"
    enacted := 20030701
    scope := fun p => p.eligible = true ∧ p.districtLaw = true ∧ (isConsequence = true ∨ p.sanction.IsPrison)
    exceptions := [notYetServed, bySecurityMeasure, byConsequence isConsequence]
    deontic := .permission fun _ d => d = .accept }

/-- A bar as written. Conditions: one of the `rights`, its other conditions met, a conviction the provision `covers`, not deleted. Compliant: not admitting the person. -/
def barWhole (src : Source) (inForce : Nat) (rights : Right → Prop) (covers : Person → Prop) : Norm Person Decision :=
  { source := src
    enacted := inForce
    scope := fun p => p.eligible = true ∧ rights p.right ∧ covers p ∧ ¬ p.Deleted
    deontic := .duty fun _ d => d = .shutOut }

/-- The same bar as to what KZ speaks of: a conviction for an offence under the laws in the District. -/
def bar (src : Source) (inForce : Nat) (rights : Right → Prop) (covers : Person → Prop) : Norm Person Decision :=
  barWhole src inForce rights fun p => p.districtLaw = true ∧ covers p

/-- KZ admits a person whom none of its three exceptions holds back. -/
theorem kz_applies {c : Bool} {p : Person} (hs : (kz c).scope p) (h1 : ¬ notYetServed.holds p) (h2 : ¬ bySecurityMeasure.holds p)
    (h3 : ¬ (byConsequence c).holds p) : (kz c).applies p := by
  refine ⟨hs, ?_⟩
  intro e he
  simp only [kz, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact h1
  · exact h2
  · exact h3

/-- A law's bar for some rights, compared within the laws in the District, is strictly narrower than the general rule. -/
theorem bar_specialis {src : Source} (hj : src.jurisdiction = .brcko) (hr : src.rank = .law) (d : Nat) {rights : Right → Prop} (covers : Person → Prop)
    {w : Person} (hw : w.eligible = true ∧ w.districtLaw = true) (hn : ¬ rights w.right) : PrevailsBy .specialis (bar src d rights covers) (kz true) :=
  ⟨hj, hr, fun _ h => ⟨h.1, h.2.2.1.1, Or.inl rfl⟩, w, ⟨hw.1, hw.2, Or.inl rfl⟩, fun h => hn h.2.1⟩

/-- KZ against the bar of an earlier law that is not the narrower one: the later KZ prevails. -/
theorem settled_of_later {a b : Norm Person Decision} (haj : a.source.jurisdiction = .brcko) (har : a.source.rank = .law) (hbj : b.source.jurisdiction = .brcko)
    (hbr : b.source.rank = .law) (hact : a.source.act ≠ b.source.act) (h0 : 0 < b.enacted) (hd : b.enacted < a.enacted) (hs : ¬ MoreSpecific b a)
    (hy : ¬ a.yields b.source) (ho : ¬ b.overrides a.source) (hu : ¬ b.outranks a.source) : Settled a b := by
  refine ⟨⟨.posterior, rfl, haj.trans hbj.symm, har.trans hbr.symm, hact, h0, hd⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact hs h.2.2
  | posterior => exact absurd h.2.2.2.2 (Nat.lt_asymm hd)
  | superior =>
    obtain ⟨⟨_, h⟩ | ⟨h, _⟩ | h, _⟩ := h
    · exact Rank.above_ne h (hbr.trans har.symm)
    · rw [hbj] at h; cases h
    · exact hu h
  | express => exact h.elim hy fun h => ho h.1

/-! ## The independent provision of social care -/

def socialSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o socijalnoj zaštiti Brčko distrikta",
    gazette := "Službeni glasnik Brčko distrikta BiH 20/20 (prečišćeni tekst: 1/03, 4/04, 19/07, 2/08, 21/18, 32/19), 27/25", article := "čl. 84 st. 2" }

def isSocialCare : Right → Prop := fun r => r = .socialCare

/-- The offences čl. 84 st. 2 names; any sentence. -/
def covers84 : Person → Prop := fun p =>
  p.offence = .lifeAndBody ∨ p.offence = .freedomAndRights ∨ p.offence = .dignityAndMorals ∨ p.offence = .marriageFamilyYouth

/-- Čl. 84 st. 2 (quoted above), compared within the laws in the District. -/
def cl84 : Norm Person Decision := bar socialSource 20030129 isSocialCare covers84

/-- Čl. 84 st. 2 as written, whatever code the conviction is under. -/
def cl84Whole : Norm Person Decision := barWhole socialSource 20030129 isSocialCare covers84

/-- Six years of prison for an offence against life and body, served twelve and a half years ago; no other offence, no security measure. -/
def served : Person :=
  { right := .socialCare, offence := .lifeAndBody, districtLaw := true, sanction := .prison 72, sinceJudgment := 222, monthsSince := some 150, onParole := false,
    deletionBlocked := false, deletedByCourt := false, deletedByPardon := false, consequenceEnded := false, securityMeasure := false, eligible := true }

/-- A suspended sentence for such an offence, the probation still running. -/
def onProbation : Person := { served with sanction := .suspended, sinceJudgment := 6, monthsSince := none }

/-- After twelve and a half years it is not deleted: čl. 125 st. 1 tač. f asks for fifteen. -/
theorem served_not_deleted : ¬ served.Deleted := by
  rintro (h | ⟨_, t, ht, h⟩)
  · exact Bool.noConfusion h
  simp only [served, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, hlt, hle, _⟩
  · simp [served, deletionPeriod] at hq
    omega
  · omega

theorem onProbation_not_deleted : ¬ onProbation.Deleted := by
  rintro (h | ⟨_, _, h, _⟩)
  · exact Bool.noConfusion h
  · exact Option.noConfusion h

theorem collide_after_prison (c : Bool) : Collide (kz c) cl84 served := by
  refine ⟨kz_applies ⟨rfl, rfl, Or.inr trivial⟩ (fun h => Option.noConfusion h.2.1) Bool.false_ne_true ?_,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ⟨rfl, Or.inl rfl⟩, served_not_deleted⟩, .accept, rfl, fun h => Decision.noConfusion h⟩
  intro h
  have := h.2.2.1 150 rfl
  omega

theorem acts_ne : (kzSource "").act ≠ socialSource.act := by
  show "Krivični zakon Brčko distrikta Bosne i Hercegovine" ≠ "Zakon o socijalnoj zaštiti Brčko distrikta"
  decide

theorem special (d : Nat) : PrevailsBy .specialis (bar socialSource d isSocialCare covers84) (kz true) :=
  bar_specialis rfl rfl d _ (w := { served with right := .other }) ⟨rfl, rfl⟩ fun h => Right.noConfusion h

theorem unsettled : ¬ Settled (kz true) cl84 ∧ ¬ Settled cl84 (kz true) :=
  (unsettled_specialis_posterior (special _) ⟨rfl, rfl, acts_ne, by decide, by decide⟩).symm

/-- The witness in words: a social worker caused a grave bodily injury (KZ čl. 169 st. 3, one to ten years) in 2006, was sentenced to six years of prison in 2008 and had served them by the middle of 2014. At the end of
2026 they ask the Department for the permit of čl. 85 and meet every condition of čl. 84 st. 1; there is no other conviction. The conviction is deleted only after fifteen years, so čl. 84 st. 2 bars them; under KZ
čl. 119 st. 2 every ban from the conviction ended in 2024 and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (kz true) cl84 :=
  ⟨served, collide_after_prison true, unsettled⟩

/-- A second case: a social worker with a suspended sentence for bodily injury, the probation running. Čl. 117 st. 2 lets no legal consequence follow it. -/
theorem conflict_after_suspended : GenuineConflictAt (kz true) cl84 onProbation :=
  ⟨⟨kz_applies ⟨rfl, rfl, Or.inl rfl⟩ (fun h => h.1) Bool.false_ne_true (fun h => h.2.1),
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ⟨rfl, Or.inl rfl⟩, onProbation_not_deleted⟩, .accept, rfl, fun h => Decision.noConfusion h⟩, unsettled⟩

/-- Within ten years after prison KZ allows the bar, unless it was ended. -/
theorem no_collision_within_ten_years {p : Person} (hp : p.sanction.IsPrison) (ht : ∀ t, p.monthsSince = some t → t ≤ 120) (hc : p.consequenceEnded = false) :
    ¬ Collide (kz true) cl84 p :=
  fun ⟨hf, hb, _⟩ => hf.2 (byConsequence true) (by simp [kz]) ⟨rfl, hp, ht, hb.1.2.2.2, hc⟩

/-! ## The other readings -/

/-- The case after prison collides also if the bar is no legal consequence, as long as čl. 121 st. 1 is read by its words. -/
theorem conflict_on_either_reading (c : Bool) : ∃ p, Collide (kz c) cl84 p := ⟨_, collide_after_prison c⟩

/-- If the bar is no legal consequence, KZ does not reach it after a suspended sentence. -/
theorem no_collision_if_not_consequence (n : Norm Person Decision) : ¬ Collide (kz false) n onProbation :=
  fun h => h.1.1.2.2.elim (fun h => Bool.noConfusion h) id

/-- KZ read as leaving alone what a law requires of those who hold a given post. -/
def kzWithoutRequirements (rights : Right → Prop) : Norm Person Decision :=
  { kz true with exceptions := { source := kzSource "čl. 117 st. 1", holds := fun p => rights p.right } :: (kz true).exceptions }

/-- Then nothing collides, after prison either. -/
theorem no_conflict_if_requirement_of_post : ¬ GenuineConflict (kzWithoutRequirements isSocialCare) cl84 := by
  rintro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self .., hg.1.2.1.1.2.1⟩) hg

/-- Čl. 84 st. 2 as written also bars a person convicted under an entity code, whom KZ čl. 14 st. 1 leaves out: the conditions cross and the later KZ prevails. -/
theorem settled_if_compared_whole : Settled (kz true) cl84Whole :=
  settled_of_later rfl rfl rfl rfl acts_ne (by decide) (by decide)
    (not_moreSpecific_of (t := { served with districtLaw := false }) ⟨rfl, rfl, Or.inl rfl, served_not_deleted⟩ (fun h => Bool.noConfusion h.2.1)) id id id

/-- If only the half of KZ on prison (čl. 121 st. 1) is set against the bar, which also covers a suspended sentence, the later KZ prevails too. -/
theorem settled_if_taken_apart : Settled (kz false) cl84 :=
  settled_of_later rfl rfl rfl rfl acts_ne (by decide) (by decide)
    (not_moreSpecific_of (t := onProbation) ⟨rfl, rfl, ⟨rfl, Or.inl rfl⟩, onProbation_not_deleted⟩ (fun h => h.2.2.elim (fun h => Bool.noConfusion h) id)) id id id

/-- If an amendment in force after 1. 7. 2003 wrote the bar, it is later and special, and it prevails. -/
theorem settled_if_written_later {d : Nat} (hd : 20030701 < d) : Settled (bar socialSource d isSocialCare covers84) (kz true) := by
  refine ⟨⟨.specialis, rfl, special d⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact h.2.2.2.elim fun t ht => ht.2 ((special d).2.2.1 t ht.1)
  | posterior => exact absurd h.2.2.2.2 (Nat.lt_asymm hd)
  | superior =>
    obtain ⟨⟨_, h⟩ | ⟨h, _⟩ | h, _⟩ := h
    · exact Rank.above_ne h rfl
    · cases h
    · exact h
  | express => exact h.elim id fun h => h.1

end BihLaw.Findings.Bih4119
