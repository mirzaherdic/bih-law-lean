import BihLaw.Findings.Bih1792

/-!
# BIH-3999: a weapon owner in Kanton 10 convicted of an offence, also with a fine or a suspended sentence, loses the weapon papers and the approval and is refused a new one (Zakon o oružju i streljivu čl. 9 st. 2 tač. d, čl. 21 st. 3, čl. 22 st. 1, čl. 48 st. 1) vs no legal consequence can follow a fine or a suspended sentence, and a ban on acquiring a permit lasts at most ten years (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c, čl. 119 st. 2)

Formalized in MH-3529. This module also holds what the findings of the same shape (BIH-4000 to BIH-4003) share: the situation type, the federal norms on it,
the three cantonal norms and the readings not taken. The sanctions, the deletion of a conviction and the two federal permissions are those of BIH-1792
(`BihLaw/Findings/Bih1792.lean`, where Krivični zakon, "KZ", čl. 117 to 121 and 125 are quoted).

**The federal law on the loss of a permit.**
* KZ čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska opomena ili uvjetna osuda
  ili kad je učinitelj oslobođen kazne.'
* KZ čl. 118 st. 1 tač. c: 'oduzimanje dozvola ili odobrenja koja se izdaju odlukom organa vlasti …'; st. 2 tač. c: 'zabrana sticanja dozvola ili odobrenja
  koja se izdaju odlukom organa vlasti …'.
* KZ čl. 14 st. 2: the general part applies to children over 14 and younger adults 'osim ako posebnim zakonom nije drukčije propisano'.

**The cantonal law.** Zakon o oružju i streljivu Hercegbosanske županije, Narodne novine Hercegbosanske županije 7/26, in force on 19. 5. 2026.
* čl. 9 st. 1: 'Nadležna policijska postaja izdat će fizičkoj osobi odobrenje … ukoliko ispunjava opće i posebne uvjete.' St. 2 tač. d: 'da nije osuđivana
  za kazneno djelo ili da se protiv osobe ne vodi kazneni postupak, osim za kaznena djela protiv sigurnosti javnog prometa učinjena iz nehaja, koja za
  posljedicu imaju tjelesnu povredu ili materijalnu štetu'.
* čl. 9 st. 6: who applies for a weapon of the same kind with valid papers 'ne dokazuje ispunjenost općih i posebnih uvjeta'.
* čl. 21 st. 3: 'Odobrenje iz stavka (1) ovog članka, rješenjem će se ukinuti ako fizička osoba prestane ispunjavati uvjete iz članka 9. ovog zakona'.
* čl. 22 st. 1: 'Zahtjev … odbiti će se rješenjem ako podnositelj zahtjeva ne ispunjava uvjete iz članka 9.'
* čl. 48 st. 1: 'Vatreno oružje, bitni dijelovi, streljivo i isprave o oružju oduzimaju se od vlasnika oružja ako prestane ispunjavati uvjete iz članka 9.'
* čl. 5: the law does not cover members of the named services 'kada drže i nose oružje i streljivo prema posebnim propisima'.

**The common questions, decided once for BIH-3999 to BIH-4003.**
1. *Is a loss or bar the police must carry out because of a conviction a legal consequence of it? Yes*, as for BIH-1792, 2216, 2657 to 2659, 4009 and 4010.
   KZ defines the term by content, and čl. 118 st. 1 tač. c and st. 2 tač. c name this very measure. A permit 'issued by a decision of a body of authority' is
   also taken by one, so čl. 117 st. 3 ('nastupaju po sili zakona') cannot mean only losses without a decision. The five laws attach the measure to the
   conviction alone, order it ('ukinuti će se', 'oduzimaju se', 'odbiti će se') and leave the police nothing to weigh. BIH-2217 is open for another reason (two
   laws of the Federation), BIH-2656 because the law does not say that the council is bound, BIH-2664 because a disciplinary penalty ends proceedings on a breach of duty;
   none of this is present here. *A measure of public safety?* Each act has a separate ground for persons who may misuse a weapon, weighed on the
   circumstances; the police may use it against a convicted person too, and that honours both laws (`Measure.onOtherGround`). This is an inference, no express
   clause. Without it nothing collides after a fine (`no_conflict_if_not_consequence`, `no_refusal_conflict_after_fine_if_not_consequence`), but the refusal after prison
   still does (`refusal_after_prison`, for both values).
2. *Does 'osuđivan' end with deletion? Taken so*, in favour of no conflict (KZ čl. 125 st. 7).
3. *Does KZ speak to cantonal laws? Yes*, as in BIH-1792; on the other reading nothing collides (`no_conflict_if_not_addressed`).
4. *'Ili'* ('nije osuđivana … ili da se … ne vodi'): both conditions are asked for, decided in module Bih3429. As true alternatives, a convicted person against
   whom nothing runs would meet the point, and nothing would collide for them (`literal_or_does_not_reach`).

Modelling choices.
* *The papers, not the weapon*: the weapon is property, no 'dozvola', so the federal duty is about the approval and the weapon papers.
* *'Prestane ispunjavati'*: the conviction came after the approval or papers were issued (`convictedSinceIssue`).
* *Conviction*: every judgment but a court admonition, which is given by a ruling; in favour of no conflict.
* Convictions under the codes of BiH, RS and Brčko are outside the situation type.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields. The day the cantonal acts entered into force
plays no part and is left out.
-/

namespace BihLaw.Findings.Bih3999

open BihLaw Bih1792

/-! ## Shared with BIH-4000 to BIH-4003 -/

/-- Whether the offence is one 'protiv sigurnosti javnog prometa'. -/
inductive Traffic where
  | none
  /-- By negligence, with bodily injury or material damage. -/
  | negligentInjuryOrDamage
  | other
  deriving Repr, DecidableEq

/-- What the person has from the police. -/
inductive Paper where
  /-- An approval to acquire a weapon, not yet used. -/
  | approval
  /-- The papers of a weapon they own ('isprave o oružju': 'oružni list', 'odobrenje za držanje'). -/
  | weaponPapers
  deriving Repr, DecidableEq

/-- A person once convicted by a final judgment under the criminal law of the Federation. -/
structure Person where
  /-- The sanction and what decides on deletion. `eligible`: every condition of the weapons law but the one on convictions is met. `post` plays no part. -/
  conviction : Case
  traffic : Traffic
  /-- What they hold; `none`: nothing. -/
  holds : Option Paper
  /-- The conviction came after the approval or the papers were issued. -/
  convictedSinceIssue : Bool
  /-- They have applied for a new approval. -/
  applies : Bool
  /-- Criminal proceedings for another offence are running. -/
  proceedings : Bool
  /-- A case the act leaves out: weapons of the named services under their own rules. -/
  service : Bool
  /-- A case in which the act does not have the general conditions checked anew. -/
  notChecked : Bool
  /-- A child over 14 or a younger adult for whom a special law provides otherwise (KZ čl. 14 st. 2). -/
  specialLawForYoung : Bool
  deriving Repr

/-- What the police do with the approval or the papers. -/
structure Measure where
  /-- Taken because of the conviction. -/
  onConviction : Bool
  /-- Taken on another ground (danger of misuse, a misdemeanour, a security measure of the court). -/
  onOtherGround : Bool
  deriving Repr, DecidableEq

/-- KZ čl. 14 st. 2: 'osim ako posebnim zakonom nije drukčije propisano'. -/
def young : Exception Person :=
  { source := federalSource "čl. 14 st. 2", holds := fun p => p.specialLawForYoung = true }

/-- KZ čl. 117 st. 2 with čl. 118 st. 1 tač. c (quoted above), under a reading of the common questions. Conditions: a fine, a court admonition, a suspended
sentence or a remitted punishment; an approval or weapon papers held. Exception: čl. 14 st. 2. Compliant: they are not taken because of the conviction. -/
def noLossUnder (r : Reading) : Norm Person Measure :=
  { source := federalSource "čl. 117 st. 2"
    enacted := 20030801
    scope := fun p => r.addressesCantons = true ∧ r.isConsequence = true ∧ p.conviction.sanction.NoConsequence ∧ ∃ h, p.holds = some h
    exceptions := [young]
    deontic := .duty fun _ m => m.onConviction = false }

def noLoss : Norm Person Measure := noLossUnder taken

/-- A federal permission of BIH-1792 (to admit the person: here, to issue the approval), read on persons who apply, with the exception of KZ čl. 14 st. 2. -/
def onPerson (n : Norm Case Decision) : Norm Person Decision :=
  { source := n.source
    enacted := n.enacted
    scope := fun p => n.scope p.conviction ∧ p.applies = true
    exceptions := young :: n.exceptions.map fun x => { source := x.source, holds := fun p => x.holds p.conviction }
    deontic := .permission fun _ d => d = .accept }

/-- The traffic offences left out by K10 and TK: by negligence, with bodily injury or material damage. -/
def NegligentTraffic (t : Traffic) : Prop := t = .negligentInjuryOrDamage

/-- The traffic offences left out by USK, HNK and ZDK: all. -/
def AnyTraffic (t : Traffic) : Prop := t ≠ .none

/-- The condition on convictions is not met: convicted (not a mere admonition), the conviction not deleted, the offence not one of the traffic offences left out. -/
def NotMet (leftOut : Traffic → Prop) (p : Person) : Prop :=
  Convicted p.conviction.sanction ∧ ¬ p.conviction.Deleted ∧ ¬ leftOut p.traffic

def services (src : Source) : Exception Person := { source := src, holds := fun p => p.service = true }

def unchecked (src : Source) : Exception Person := { source := src, holds := fun p => p.notChecked = true }

/-- The loss. Conditions: the paper held; since its issue the condition has ceased to be met. Exception: the services. Compliant: it is taken because of the conviction. -/
def loss (src svc : Source) (h : Paper) (case : Person → Prop) : Norm Person Measure :=
  { source := src
    scope := fun p => p.holds = some h ∧ p.convictedSinceIssue = true ∧ case p
    exceptions := [services svc]
    deontic := .duty fun _ m => m.onConviction = true }

/-- The refusal. Conditions: an application; the condition not met. Exceptions: the services and those the act lists in `ex`. Compliant: the approval is not issued. -/
def refusal (src svc : Source) (case : Person → Prop) (ex : List (Exception Person) := []) : Norm Person Decision :=
  { source := src
    scope := fun p => p.applies = true ∧ case p
    exceptions := services svc :: ex
    deontic := .duty fun _ d => d = .shutOut }

/-- An adult who holds `h` and is convicted of theft (KZ čl. 286 st. 1, 'novčanom kaznom ili kaznom zatvora do tri godine'), the judgment just final: the fine
not yet paid, or the probation still running. Nothing else speaks against them. -/
def owner (h : Paper) (s : Sanction) : Person :=
  { conviction := { post := .licenceHeld, sanction := s, monthsSince := none, deletionBlocked := false, deletedByCourt := false,
                    consequenceEndedByCourt := false, securityMeasure := false, eligible := true }
    traffic := .none, holds := some h, convictedSinceIssue := true, applies := false, proceedings := false, service := false, notChecked := false
    specialLawForYoung := false }

/-- An adult who holds nothing and applies for an approval. -/
def applicant (c : Case) : Person :=
  { conviction := c, traffic := .none, holds := none, convictedSinceIssue := false, applies := true, proceedings := false, service := false
    notChecked := false, specialLawForYoung := false }

theorem owner_notMet {leftOut : Traffic → Prop} (hl : ¬ leftOut .none) (h : Paper) {s : Sanction} (hs : s ≠ .admonition) : NotMet leftOut (owner h s) :=
  ⟨hs, fun ⟨_, _, ht, _⟩ => Option.noConfusion ht, hl⟩

/-- Every holder of an approval or of weapon papers convicted since, with a sanction KZ čl. 117 st. 2 names (an admonition aside), the conviction not deleted,
outside the exceptions, is a case of the conflict. -/
theorem loss_genuineAt {src svc : Source} {leftOut : Traffic → Prop} (canton : String) (hj : src.jurisdiction = .canton canton) {h : Paper} {p : Person}
    (hh : p.holds = some h) (hc : p.convictedSinceIssue = true) (hn : NotMet leftOut p) (hs : p.conviction.sanction.NoConsequence)
    (hv : p.service = false) (hy : p.specialLawForYoung = false) :
    GenuineConflictAt noLoss (loss src svc h (NotMet leftOut)) p := by
  refine ⟨⟨⟨⟨rfl, rfl, hs, h, hh⟩, ?_⟩, ⟨⟨hh, hc, hn⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  · intro e he
    cases List.mem_singleton.1 he
    exact fun h' => Bool.false_ne_true (hy.symm.trans h')
  · intro e he
    cases List.mem_singleton.1 he
    exact fun h' => Bool.false_ne_true (hv.symm.trans h')
  · intro m hm
    have h1 : m.onConviction = false := hm.1
    have h2 : m.onConviction = true := hm.2
    exact Bool.false_ne_true (h1.symm.trans h2)

/-- The owner of the witness, for each paper and a fine, a suspended sentence or a remitted punishment. -/
theorem owner_conflict {src svc : Source} {leftOut : Traffic → Prop} (canton : String) (hj : src.jurisdiction = .canton canton) (hl : ¬ leftOut .none)
    (h : Paper) (s : Sanction) (hs : s.NoConsequence) (ha : s ≠ .admonition) : GenuineConflict noLoss (loss src svc h (NotMet leftOut)) :=
  ⟨owner h s, loss_genuineAt canton hj rfl rfl (owner_notMet hl h ha) hs rfl rfl⟩

/-- No exception of a refusal holds for an applicant of the witnesses. -/
theorem applicant_no_exception {svc : Source} {ex : List (Exception Person)} (c : Case) (hx : ∀ e ∈ ex, ¬ e.holds (applicant c)) :
    ∀ e ∈ services svc :: ex, ¬ e.holds (applicant c) := by
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · exact Bool.false_ne_true
  · exact hx e he

/-- A new approval after prison: six years for robbery (KZ čl. 289 st. 1, 'kaznom zatvora od jedne do deset godina'), served eleven years ago. In genuine
conflict with KZ čl. 121 st. 1, whether or not the bar is a legal consequence. -/
theorem refusal_after_prison (isConsequence : Bool) {src svc : Source} {leftOut : Traffic → Prop} {ex : List (Exception Person)} (canton : String)
    (hj : src.jurisdiction = .canton canton) (hl : ¬ leftOut .none) (hx : ∀ e ∈ ex, ¬ e.holds (applicant (afterPrison .licenceHeld))) :
    GenuineConflict (onPerson (rehabilitationUnder ⟨isConsequence, true⟩)) (refusal src svc (NotMet leftOut) ex) := by
  refine ⟨applicant (afterPrison .licenceHeld), ⟨⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, rfl⟩, ?_⟩,
    ⟨⟨rfl, by simp [Convicted, applicant, afterPrison], afterPrison_not_deleted _, hl⟩, applicant_no_exception _ hx⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onPerson, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact Bool.false_ne_true
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- A new approval after a fine paid a year ago: in genuine conflict with KZ čl. 117 st. 2. -/
theorem refusal_after_fine {src svc : Source} {leftOut : Traffic → Prop} {ex : List (Exception Person)} (canton : String)
    (hj : src.jurisdiction = .canton canton) (hl : ¬ leftOut .none) (hx : ∀ e ∈ ex, ¬ e.holds (applicant (afterFine .licenceHeld))) :
    GenuineConflict (onPerson noConsequence) (refusal src svc (NotMet leftOut) ex) := by
  refine ⟨applicant (afterFine .licenceHeld), ⟨⟨⟨⟨rfl, rfl, trivial, rfl⟩, rfl⟩, ?_⟩,
    ⟨⟨rfl, by simp [Convicted, applicant, afterFine], afterFine_not_deleted _, hl⟩, applicant_no_exception _ hx⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onPerson, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.false_ne_true

/-! ### Where nothing collides, and the readings not taken -/

/-- After a prison sentence KZ čl. 117 st. 2 does not speak: the loss collides with nothing. -/
theorem no_collision_after_prison (n : Norm Person Measure) {p : Person} (hp : p.conviction.sanction.IsPrison) : ¬ Collide noLoss n p := by
  rintro ⟨hf, _⟩
  have h1 : p.conviction.sanction.NoConsequence := hf.1.2.2.1
  cases hs : p.conviction.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-- Within ten years after prison the refusal is a legal consequence KZ allows, unless a court ended it. -/
theorem no_refusal_collision_within_ten_years {src svc : Source} {leftOut : Traffic → Prop} {ex : List (Exception Person)} {p : Person}
    (ht : ∀ t, p.conviction.monthsSince = some t → t ≤ 120) (hcourt : p.conviction.consequenceEndedByCourt = false) :
    ¬ Collide (onPerson rehabilitation) (refusal src svc (NotMet leftOut) ex) p :=
  fun ⟨hf, hb, _⟩ => hf.2 { source := (byConsequence taken).source, holds := fun p => (byConsequence taken).holds p.conviction }
    (by simp [onPerson, rehabilitation, rehabilitationUnder]) ⟨rfl, hf.1.1.2.1, ht, hb.1.2.2.1, hcourt⟩

/-- If a loss the police must carry out were no legal consequence of the conviction (a mere condition of fitness), nothing would collide. -/
theorem no_conflict_if_not_consequence (b : Bool) (n : Norm Person Measure) : ¬ GenuineConflict (noLossUnder ⟨false, b⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.2.1

/-- On that reading the refusal after a fine would not collide either. -/
theorem no_refusal_conflict_after_fine_if_not_consequence (b : Bool) (n : Norm Person Decision) :
    ¬ GenuineConflict (onPerson (noConsequenceUnder ⟨false, b⟩)) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1.2.1

/-- If the general part of KZ did not address cantonal laws, nothing would collide. -/
theorem no_conflict_if_not_addressed (b : Bool) (n : Norm Person Measure) (m : Norm Person Decision) :
    ¬ GenuineConflict (noLossUnder ⟨b, false⟩) n ∧ ¬ GenuineConflict (onPerson (rehabilitationUnder ⟨b, false⟩)) m ∧
      ¬ GenuineConflict (onPerson (noConsequenceUnder ⟨b, false⟩)) m :=
  ⟨fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1, fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1.1, fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1.1⟩

/-- **The other reading of 'ili'**: one of the two conditions is enough, so the point is not met only by a convicted person against whom proceedings also run. -/
def BothFail (leftOut : Traffic → Prop) (p : Person) : Prop := NotMet leftOut p ∧ p.proceedings = true

/-- On that reading neither the loss nor the refusal reaches a convicted person against whom nothing runs, such as every witness here. -/
theorem literal_or_does_not_reach (src svc : Source) (h : Paper) (leftOut : Traffic → Prop) (ex : List (Exception Person)) {p : Person}
    (hp : p.proceedings = false) :
    ¬ (loss src svc h (BothFail leftOut)).applies p ∧ ¬ (refusal src svc (BothFail leftOut) ex).applies p :=
  ⟨fun ha => Bool.false_ne_true (hp.symm.trans ha.1.2.2.2), fun ha => Bool.false_ne_true (hp.symm.trans ha.1.2.2)⟩

/-! ## BIH-3999: Kanton 10 -/

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o oružju i streljivu Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 7/26", article }

/-- čl. 48 st. 1 with čl. 9 st. 2 tač. d. Conditions: the owner has the papers; convicted since, not of a negligent traffic offence with injury or damage. -/
def papersTaken : Norm Person Measure := loss (k10 "čl. 48 st. 1") (k10 "čl. 5") .weaponPapers (NotMet NegligentTraffic)

/-- čl. 21 st. 3 with čl. 9 st. 2 tač. d. The same for an approval not yet used. -/
def approvalAnnulled : Norm Person Measure := loss (k10 "čl. 21 st. 3") (k10 "čl. 5") .approval (NotMet NegligentTraffic)

/-- čl. 22 st. 1 with čl. 9 st. 2 tač. d. Conditions: an application; convicted, as above. Exception: čl. 9 st. 6. -/
def applicationRefused : Norm Person Decision :=
  refusal (k10 "čl. 22 st. 1") (k10 "čl. 5") (NotMet NegligentTraffic) [unchecked (k10 "čl. 9 st. 6")]

theorem unchecked_fails (src : Source) (c : Case) : ∀ e ∈ [unchecked src], ¬ e.holds (applicant c) := by
  intro e he
  cases List.mem_singleton.1 he
  exact Bool.false_ne_true

/-- The witness in words: the adult owner of a hunting weapon with valid papers is fined for theft by a judgment that has just become final; no proceedings run
and nothing else speaks against them. Čl. 48 st. 1 orders the police to take the papers because čl. 9 st. 2 tač. d is no longer met; KZ čl. 117 st. 2 with
čl. 118 st. 1 tač. c lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict noLoss papersTaken :=
  owner_conflict "10" rfl (by simp [NegligentTraffic]) .weaponPapers .fine trivial (by decide)

/-- The same owner with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict noLoss papersTaken :=
  owner_conflict "10" rfl (by simp [NegligentTraffic]) .weaponPapers .suspended trivial (by decide)

/-- A person fined for theft who holds an approval not yet used. -/
theorem conflict_approval : GenuineConflict noLoss approvalAnnulled :=
  owner_conflict "10" rfl (by simp [NegligentTraffic]) .approval .fine trivial (by decide)

/-- A person who paid a fine a year ago applies for an approval. -/
theorem conflict_refusal_after_fine : GenuineConflict (onPerson noConsequence) applicationRefused :=
  refusal_after_fine "10" rfl (by simp [NegligentTraffic]) (unchecked_fails _ _)

/-- A person who served six years for robbery eleven years ago applies for an approval; on either reading of the first common question. -/
theorem conflict_refusal_after_prison (isConsequence : Bool) :
    GenuineConflict (onPerson (rehabilitationUnder ⟨isConsequence, true⟩)) applicationRefused :=
  refusal_after_prison isConsequence "10" rfl (by simp [NegligentTraffic]) (unchecked_fails _ _)

end BihLaw.Findings.Bih3999
