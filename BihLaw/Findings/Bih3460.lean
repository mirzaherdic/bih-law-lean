import BihLaw.Findings.Bih3299

/-!
# BIH-3460: Notary charged with an intentional offence punishable by up to five years: must be removed from service for the time being once the indictment is filed (FBiH Zakon o notarima čl. 124 st. 2) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2432, on the models of BIH-2146 and 3312. Law on notaries: Zakon o notarima (Službene novine Federacije BiH 45/02, 30/16 (presuda Ustavnog suda FBiH)). Criminal procedure law: Zakon o
krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20). Both are unofficial consolidations in `corpus/`.

* čl. 124 st. 2: 'Notar će biti privremeno udaljen iz službe ako je protiv njega podignuta optužnica ili određen pritvor zbog krivičnog djela počinjenog s umišljajem, ili ako izdržava kaznu zatvora do šest
  mjeseci.' St. 3: the first-instance disciplinary council decides.
* čl. 124 st. 1: in a disciplinary procedure 'može se donijeti rješenje o njegovom privremenom udaljenju', where needed for the honour of the service or the interests of clients. čl. 34 st. 1: a removal where
  proceedings on legal capacity or on dismissal run. čl. 34 st. 2: detention has the effects of the removal by law.
* čl. 35 st. 2: 'Za vrijeme privremenog udaljenja iz službe notar ne smije poduzimati nikakve službene radnje iz nadležnosti notara.'
* čl. 135: 'Ovaj zakon stupa na snagu osmog dana od dana objavljivanja …, a počeće se primjenjivati nakon proteka roka od 18 mjeseci od dana stupanja na snagu ovog zakona.' Published 20. 9. 2002.
* ZKP čl. 19 (quoted in `BihLaw/Findings/Bih3299.lean`); čl. 459: in force on 1. 8. 2003.

**Is the removal a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146: it follows from the state of the proceedings alone. St. 1 weighs the honour of the service and the interests of clients, st. 2
weighs nothing. It limits a right the notary holds. On the reading **not** taken, a measure of the profession outside čl. 19, nothing collides (`no_conflict_if_professional_measure`).

**The stage.** St. 2 names it itself: the indictment is filed ('podignuta'). So čl. 19 cannot be read as supplying the first day.

**One limb of st. 2.** Indictment, detention and serving a sentence are different facts, each with its own effect, and are compared one by one (`docs/method/conflicts.md`, "Two fine ranges for one act"). Only
the first is claimed.

**Which law is the earlier one?** The law on notaries. It was in force on 28. 9. 2002 and applied from the end of March 2004; the ZKP was in force on 1. 8. 2003. *Posterior* asks which rule the
legislator laid down last, and for that the entry into force counts (`docs/method/temporal.md`): the postponed application changes when the rule governs, not when it was made. Counted from the first day of
application the law on notaries would be later and special, and the pair settled for it (`settled_if_counted_from_application`). No amendment touched čl. 124 or ZKP čl. 19.

**Priority.** One legal order, one rank; the rules point opposite ways, as in BIH-3312: *posterior* to the ZKP, *specialis* to the law on notaries. Čl. 19 states its condition in the words 'Kad je propisano
da …': every case in which some provision attaches a limitation of rights to criminal proceedings; čl. 124 st. 2 is one such provision. That places the times of čl. 19 in what it orders ('nastupaju'). If
they are put among its conditions, the conditions cross, *specialis* points nowhere and the later ZKP prevails (`settled_if_time_is_condition`).
-/

namespace BihLaw.Findings.Bih3460

open BihLaw

/-- A person and the state of criminal proceedings before the courts of the Federation (under the ZKP). -/
structure Person where
  /-- a notary in office -/
  notary : Bool
  /-- 'podignuta optužnica' -/
  indictmentFiled : Bool
  indictmentConfirmed : Bool
  /-- 'krivično djelo počinjeno s umišljajem' -/
  intentional : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- the longest prison term prescribed for the offence, in years; 0 where a fine is the only main punishment -/
  maxPrisonYears : Nat
  /-- a ground of removal that lies outside the criminal proceedings (čl. 124 st. 1, čl. 34 st. 1), or a sentence being served -/
  otherGround : Bool
  /-- a provision other than čl. 124 attaches a limitation of rights to these proceedings -/
  otherLimitation : Bool
  detained : Bool
  /-- banned by the court from business activities or official duties (ZKP čl. 140a) -/
  restrictedByCourt : Bool
  deriving Repr

/-- What the disciplinary council decides. -/
inductive Decision where
  | noRemoval
  | removedBecauseOfIndictment
  | removedOnOtherGround
  deriving DecidableEq, Repr

/-- The conditions of čl. 124 st. 2, first limb. -/
def MustRemove (s : Person) : Prop :=
  s.notary = true ∧ s.indictmentFiled = true ∧ s.intentional = true

def notaries : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o notarima",
    gazette := "Službene novine Federacije BiH 45/02, 30/16 (presuda Ustavnog suda FBiH)", article := "čl. 124 st. 2" }

/-- čl. 124 st. 2 (quoted above), with the date that counts for *posterior*. Compliant: the notary is removed, because of the indictment or on another ground that is given. -/
def removeFrom (enacted : Nat) : Norm Person Decision :=
  { source := notaries, enacted
    scope := MustRemove
    deontic := .duty fun s d => d = .removedBecauseOfIndictment ∨ (d = .removedOnOtherGround ∧ s.otherGround = true) }

/-- The law on notaries by its entry into force, 28. 9. 2002. -/
def remove : Norm Person Decision := removeFrom 20020928

/-- ZKP čl. 19: the consequences of the proceedings have begun. Up to five years or a fine: with the convicting judgment. Otherwise: with the confirmation of the indictment. -/
def begun (s : Person) : Bool :=
  if s.maxPrisonYears ≤ 5 then s.convicted else s.indictmentConfirmed

/-- 'Ako ovim zakonom nije drugačije određeno': detention, and the ban of čl. 140a. -/
def otherwiseInZkp : Exception Person :=
  { source := Bih3299.zkp "čl. 140a st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava': by čl. 124 st. 2 (on the reading `isConsequence`) or by another provision. -/
def LimitationPrescribed (isConsequence : Prop) (s : Person) : Prop :=
  (isConsequence ∧ MustRemove s) ∨ s.otherLimitation = true

/-- ZKP čl. 19, in force on 1. 8. 2003. Condition: a limitation of rights is prescribed as a consequence of the proceedings. Compliant: no removal because of the proceedings before its time. -/
def notBefore (isConsequence : Prop) : Norm Person Decision :=
  { source := Bih3299.zkp "čl. 19"
    enacted := 20030801
    scope := LimitationPrescribed isConsequence
    exceptions := [otherwiseInZkp]
    deontic := .duty fun s d => begun s = true ∨ ¬ (isConsequence ∧ d = .removedBecauseOfIndictment) }

/-! ## The collision -/

/-- Every case of the limb in which the time of čl. 19 has not come, no court measure is in force and no other ground is given. -/
theorem collision (e : Nat) (s : Person) (hs : MustRemove s) (hb : begun s = false) (hd : s.detained = false) (hr : s.restrictedByCourt = false) (ho : s.otherGround = false) :
    Collide (removeFrom e) (notBefore True) s :=
  ⟨Norm.applies_of_no_exceptions rfl hs,
    ⟨Or.inl ⟨trivial, hs⟩, fun x hx => by
      cases List.mem_singleton.1 hx
      exact fun h => h.elim (fun h => Bool.false_ne_true (hd.symm.trans h)) (fun h => Bool.false_ne_true (hr.symm.trans h))⟩,
    fun _ ⟨h1, h2⟩ => h2.elim (fun h => Bool.false_ne_true (hb.symm.trans h)) fun h =>
      h1.elim (fun x => h ⟨trivial, x⟩) fun x => Bool.false_ne_true (ho.symm.trans x.2)⟩

def witness : Person :=
  { notary := true, indictmentFiled := true, indictmentConfirmed := true, intentional := true, convicted := false, maxPrisonYears := 1, otherGround := false, otherLimitation := false,
    detained := false, restrictedByCourt := false }

/-- Someone who is no notary, to whose proceedings another provision attaches a limitation: under čl. 19, not under čl. 124. -/
def outsider : Person := { witness with notary := false, otherLimitation := true }

theorem specialis (e : Nat) : PrevailsBy .specialis (removeFrom e) (notBefore True) :=
  ⟨rfl, rfl, fun _ h => Or.inl ⟨trivial, h⟩, outsider, Or.inr rfl, fun h => Bool.false_ne_true h.1⟩

theorem posterior : PrevailsBy .posterior (notBefore True) remove :=
  ⟨rfl, rfl, (by decide : "Zakon o krivičnom postupku Federacije Bosne i Hercegovine" ≠ "Zakon o notarima"), (by decide : 0 < 20020928), (by decide : 20020928 < 20030801)⟩

/-- An earlier special law against a later general one: neither is settled. -/
theorem unsettled : ¬ Settled remove (notBefore True) ∧ ¬ Settled (notBefore True) remove :=
  unsettled_specialis_posterior (specialis _) posterior

/-- The witness in words: an indictment of a notary for a light bodily injury (Krivični zakon FBiH čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'), done with intent, is filed and
confirmed. There is no detention, no ban by the court, no judgment, and no disciplinary or other procedure. Čl. 124 st. 2 orders the removal; under ZKP čl. 19 such a consequence begins only on the day of the
convicting judgment. -/
theorem conflict : GenuineConflict remove (notBefore True) :=
  ⟨witness, collision _ witness ⟨rfl, rfl, rfl⟩ rfl rfl rfl rfl, unsettled⟩

/-! ## Controls -/

/-- The reading not taken: the removal is a measure of the profession and no consequence in the sense of čl. 19. -/
theorem no_conflict_if_professional_measure : ¬ GenuineConflict remove (notBefore False) :=
  fun ⟨_, h, _⟩ => h.2.2 .removedBecauseOfIndictment ⟨Or.inl rfl, Or.inr fun x => x.1⟩

/-- Where another ground is given, a removal on it honours both. -/
theorem no_collision_with_other_ground (s : Person) (h : s.otherGround = true) : ¬ Collide remove (notBefore True) s :=
  fun ⟨_, _, hc⟩ => hc .removedOnOtherGround ⟨Or.inr ⟨rfl, h⟩, Or.inr fun x => Decision.noConfusion x.2⟩

/-- A notary in detention: čl. 19 leaves the matter to the rules on detention. -/
theorem no_collision_in_detention (s : Person) (h : s.detained = true) : ¬ Collide remove (notBefore True) s :=
  fun ⟨_, hb, _⟩ => hb.2 otherwiseInZkp (List.mem_singleton.2 rfl) (Or.inl h)

/-- Offences punishable by more than five years: once the indictment is confirmed the two laws agree. -/
theorem no_collision_heavier_confirmed (s : Person) (hy : 5 < s.maxPrisonYears) (hi : s.indictmentConfirmed = true) : ¬ Collide remove (notBefore True) s :=
  fun ⟨_, _, hc⟩ => hc .removedBecauseOfIndictment ⟨Or.inl rfl, Or.inl (by simp [begun, Nat.not_le.2 hy, hi])⟩

/-- An indictment filed and not yet confirmed: the laws collide for heavier offences too. -/
theorem collision_heavier_before_confirmation (s : Person) (hs : MustRemove s) (hy : 5 < s.maxPrisonYears) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (ho : s.otherGround = false) : Collide remove (notBefore True) s :=
  collision _ s hs (by simp [begun, Nat.not_le.2 hy, hi]) hd hr ho

/-- The other date: counted from any day after 1. 8. 2003, as the first day of application (the end of March 2004), the law on notaries is later and special, and the pair is settled. -/
theorem settled_if_counted_from_application (e : Nat) (he : 20030801 < e) : Settled (removeFrom e) (notBefore True) := by
  refine ⟨⟨.specialis, rfl, specialis e⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.false_ne_true (hp.2.2.1 outsider (Or.inr rfl)).1
  | posterior => exact absurd hp.2.2.2.2 (Nat.lt_asymm he)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by show ¬ Rank.law.Above .law; decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim (fun h => h) fun h => h.1

/-- Čl. 19 with its times among the conditions: it governs only cases in which the time has not come. -/
def notBeforeTimed : Norm Person Decision :=
  { notBefore True with
    scope := fun s => LimitationPrescribed True s ∧ begun s = false
    deontic := .duty fun _ d => ¬ (True ∧ d = .removedBecauseOfIndictment) }

/-- Then the conditions cross (after the convicting judgment only čl. 124 applies), *specialis* points nowhere and the later ZKP prevails: the pair would be settled and no finding. -/
theorem settled_if_time_is_condition : Settled notBeforeTimed remove := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 { witness with convicted := true } ⟨rfl, rfl, rfl⟩).2 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim (fun h => h) fun h => h.1

end BihLaw.Findings.Bih3460
