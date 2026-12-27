import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3300, cross-check (MH-2421)

Second formalization, written without reading `BihLaw.Findings.Bih3300` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2421 and the texts in `corpus/`.

**The texts.**

* Primary schools čl. 98 st. 10: "Za direktora osnovne škole i vršioca dužnosti direktora osnovne škole ne može se konačno imenovati: …
  b) osoba protiv koje je potvrđena optužnica ili izrečena pravosnažna presuda ili mjera za jedno ili više krivičnih djela za koja se
  odredbama važećeg Krivičnog zakona Federacije Bosne i Hercegovine i Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri
  mjeseca i više; c) osoba protiv koje je pokrenut krivični postupak; …"
* Secondary schools čl. 141 st. 12: "Za direktora srednje škole i vršioca dužnosti direktora srednje škole ne može se imenovati: …" with
  tač. b in the same words and "d) osoba protiv koje je pokrenut krivični postupak."
* FBiH Zakon o krivičnom postupku (ZKP) čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje
  određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o
  krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od
  dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna."
* ZKP čl. 1: the law binds the municipal and cantonal courts, the Supreme Court of the Federation, the prosecutor and the other
  participants. Čl. 2 st. 2: before a final judgment a suspect or accused may be limited in rights "samo pod uvjetima koje propisuje
  ovaj zakon".

**Readings.**

* A bar from a post is a restriction of a right: the person may otherwise take part in the public competition and be chosen or stay in
  the post. The canton names the confirmed indictment in tač. b and 'pokrenut krivični postupak', the very words of čl. 19, in tač. c and d; čl. 19 fixes the earliest moment for every rule that ties such a consequence to the
  proceedings. Both are inferences from its words (with ZKP čl. 2 st. 2); on the opposite reading, that a condition of eligibility is no
  consequence of the proceedings, čl. 19 would not govern the case of a candidate.
* 'Može izreći … tri mjeseca i više': the ceiling is at least three months. On the stricter reading (the least sentence is three months) the
  witness offence still qualifies.
* 'Konačno imenovati' (primary schools) is the board's final decision; the situations are at that decision.
* 'Kazna zatvora do pet godina' is the ceiling laid down for the offence, five years included; an offence with only a fine has ceiling 0.
* The situations are all before the final end of the proceedings. The article's other limb, the final judgment, is left out: it is no
  consequence of the proceedings having started, and čl. 19 lets it stand.
* 'Restricted' means restricted because of the proceedings. Another ground of the same act that has nothing to do with them is not modelled.
-/

namespace BihLaw.Findings.Bih3300CrossCheck

open BihLaw

/-- How far the criminal proceedings have come (all before their final end). -/
inductive Stage where
  | investigation
  | indictmentConfirmed
  | convictedNotFinal
  | acquittedNotFinal
  deriving Repr, DecidableEq

/-- The indictment has been confirmed and the proceedings have not ended. -/
def Stage.afterConfirmation (t : Stage) : Prop := t ≠ .investigation

/-- The code that lays down the offence. -/
inductive Code where
  | fbih
  | state
  | other
  deriving Repr, DecidableEq

/-- An offence as the code lays it down. -/
structure Offence where
  code : Code
  /-- the ceiling of imprisonment laid down, in months (0 = only a fine) -/
  maxMonths : Nat
  deriving Repr, DecidableEq

inductive School where
  | primary
  | secondary
  | otherInstitution
  deriving Repr, DecidableEq

/-- A person against whom criminal proceedings run. -/
structure Situation where
  school : School
  /-- the (final) appointment as head or acting head is being decided -/
  toBeAppointed : Bool
  offence : Offence
  stage : Stage
  /-- the proceedings run before a court or prosecutor bound by the FBiH ZKP (čl. 1), not before the Court of BiH -/
  underFbihCpc : Bool
  /-- another rule prescribes a restriction for the proceedings -/
  otherRulePrescribes : Bool
  /-- the ZKP itself sets another moment ('ako ovim zakonom nije drugačije određeno') -/
  cpcProvidesOtherwise : Bool
  deriving Repr, DecidableEq

/-- What the school board does. -/
structure Conduct where
  /-- the person is refused the appointment because of the criminal proceedings -/
  restricted : Bool
  deriving Repr, DecidableEq

/-- 'Pokrenut' (started). The proceedings have certainly started once the indictment is confirmed. The ZKP does not say whether an
investigation already starts them, so `inv` keeps both readings: `true` counts the investigation. -/
def Stage.started (inv : Bool) (t : Stage) : Prop := t.afterConfirmation ∨ inv = true

/-- čl. 98 st. 10 tač. b: to be appointed head or acting head of a primary school; indictment confirmed; an offence of the FBiH or state code; three months or more. -/
def primary98bScope (s : Situation) : Prop :=
  s.school = .primary ∧ s.toBeAppointed = true ∧ (s.offence.code = .fbih ∨ s.offence.code = .state) ∧ 3 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- čl. 98 st. 10 tač. c: to be appointed head or acting head of a primary school; criminal proceedings started, for any offence. -/
def primary98cScope (inv : Bool) (s : Situation) : Prop :=
  s.school = .primary ∧ s.toBeAppointed = true ∧ s.stage.started inv

/-- čl. 141 st. 12 tač. b: to be appointed head or acting head of a secondary school; indictment confirmed; an offence of the FBiH or state code; three months or more. -/
def secondary141bScope (s : Situation) : Prop :=
  s.school = .secondary ∧ s.toBeAppointed = true ∧ (s.offence.code = .fbih ∨ s.offence.code = .state) ∧ 3 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- čl. 141 st. 12 tač. d: to be appointed head or acting head of a secondary school; criminal proceedings started, for any offence. -/
def secondary141dScope (inv : Bool) (s : Situation) : Prop :=
  s.school = .secondary ∧ s.toBeAppointed = true ∧ s.stage.started inv

/-- One of the cantonal articles of this finding prescribes the restriction for the situation. -/
def cantonalRulePrescribes (inv : Bool) (s : Situation) : Prop :=
  primary98bScope s ∨ primary98cScope inv s ∨ secondary141bScope s ∨ secondary141dScope inv s

/-- čl. 98 st. 10 tač. b: the person may not be appointed. -/
def primary98b : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zeničko-dobojski", rank := .law
      act := "Zakon o osnovnoj školi"
      gazette := "Službene novine Zeničko-dobojskog kantona 3/18"
      article := "čl. 98 st. 10 tač. b" }
  scope := primary98bScope
  deontic := .duty fun _ c => c.restricted = true

/-- čl. 98 st. 10 tač. c: the person may not be appointed. -/
def primary98c (inv : Bool) : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zeničko-dobojski", rank := .law
      act := "Zakon o osnovnoj školi"
      gazette := "Službene novine Zeničko-dobojskog kantona 3/18"
      article := "čl. 98 st. 10 tač. c" }
  scope := primary98cScope inv
  deontic := .duty fun _ c => c.restricted = true

/-- čl. 141 st. 12 tač. b: the person may not be appointed. -/
def secondary141b : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zeničko-dobojski", rank := .law
      act := "Zakon o srednjoj školi"
      gazette := "Službene novine Zeničko-dobojskog kantona 9/17"
      article := "čl. 141 st. 12 tač. b" }
  scope := secondary141bScope
  deontic := .duty fun _ c => c.restricted = true

/-- čl. 141 st. 12 tač. d: the person may not be appointed. -/
def secondary141d (inv : Bool) : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zeničko-dobojski", rank := .law
      act := "Zakon o srednjoj školi"
      gazette := "Službene novine Zeničko-dobojskog kantona 9/17"
      article := "čl. 141 st. 12 tač. d" }
  scope := secondary141dScope inv
  deontic := .duty fun _ c => c.restricted = true

/-- Where the reservation of čl. 19 stands. -/
def cpcSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := "čl. 19" }

/-- From when čl. 19 lets a prescribed consequence of the proceedings begin. First sentence: from the confirmation of the
indictment. Second sentence: for offences 'do pet godina' (60 months) or punished by a fine, from the convicting judgment, final or not. -/
def mayBegin (s : Situation) : Prop :=
  if s.offence.maxMonths ≤ 60 then s.stage = .convictedNotFinal
  else s.stage.afterConfirmation

/-- ZKP čl. 19, both sentences. It applies where the proceedings run under this law (čl. 1) and a rule prescribes that they entail
a restriction of rights ('Kad je propisano da …'): the cantonal articles above, or another rule. 'Ako ovim zakonom nije drugačije
određeno' is an exception. Complying means that no such restriction exists before the day the article names. -/
def federal (inv : Bool) : Norm Situation Conduct where
  source := cpcSource
  scope s := s.underFbihCpc = true ∧ (cantonalRulePrescribes inv s ∨ s.otherRulePrescribes = true)
  exceptions := [⟨cpcSource, fun s => s.cpcProvidesOtherwise = true⟩]
  deontic := .duty fun s c => c.restricted = true → mayBegin s

/-- A cantonal duty to restrict collides with čl. 19, unsettled, wherever both apply and čl. 19 does not yet let it begin: two legal
orders, and neither norm yields. -/
theorem genuine_of_early (inv : Bool) {n : Norm Situation Conduct} {s : Situation} (hd : n.deontic = .duty fun _ c => c.restricted = true)
    (hj : n.source.jurisdiction = .canton "Zeničko-dobojski") (hy : ¬ n.yields cpcSource) (hn : n.applies s)
    (hc : s.underFbihCpc = true) (hr : cantonalRulePrescribes inv s) (hx : s.cpcProvidesOtherwise = false) (he : ¬ mayBegin s) :
    GenuineConflictAt n (federal inv) s := by
  refine ⟨⟨hn, ⟨⟨hc, Or.inl hr⟩, by simp [federal, hx]⟩, ?_⟩,
    unsettled_of_order_ne (by rw [hj]; simp [federal, cpcSource]) hy (fun h => h)⟩
  rw [hd]
  intro c h
  exact he (h.2 h.1)

/-- A candidate for head of a primary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def primary98bWitness : Situation :=
  ⟨.primary, true, ⟨.fbih, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 98 st. 10 tač. b, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. It holds on both readings of "pokrenut". -/
theorem conflict (inv : Bool) : GenuineConflict primary98b (federal inv) :=
  have hs : primary98bScope primary98bWitness := by simp [primary98bScope, primary98bWitness, Stage.afterConfirmation, Stage.started]
  ⟨primary98bWitness, genuine_of_early inv rfl rfl (fun h => h) (Norm.applies_of_no_exceptions rfl hs) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, primary98bWitness])⟩

/-- A candidate for head of a primary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def primary98cWitness : Situation :=
  ⟨.primary, true, ⟨.fbih, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 98 st. 10 tač. c, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. It holds on both readings of "pokrenut". -/
theorem conflict_primary98c (inv : Bool) : GenuineConflict (primary98c inv) (federal inv) :=
  have hs : primary98cScope inv primary98cWitness := by simp [primary98cScope, primary98cWitness, Stage.afterConfirmation, Stage.started]
  ⟨primary98cWitness, genuine_of_early inv rfl rfl (fun h => h) (Norm.applies_of_no_exceptions rfl hs) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, primary98cWitness])⟩

/-- A candidate for head of a secondary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def secondary141bWitness : Situation :=
  ⟨.secondary, true, ⟨.fbih, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 141 st. 12 tač. b, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. It holds on both readings of "pokrenut". -/
theorem conflict_secondary141b (inv : Bool) : GenuineConflict secondary141b (federal inv) :=
  have hs : secondary141bScope secondary141bWitness := by simp [secondary141bScope, secondary141bWitness, Stage.afterConfirmation, Stage.started]
  ⟨secondary141bWitness, genuine_of_early inv rfl rfl (fun h => h) (Norm.applies_of_no_exceptions rfl hs) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, secondary141bWitness])⟩

/-- A candidate for head of a secondary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def secondary141dWitness : Situation :=
  ⟨.secondary, true, ⟨.fbih, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 141 st. 12 tač. d, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. It holds on both readings of "pokrenut". -/
theorem conflict_secondary141d (inv : Bool) : GenuineConflict (secondary141d inv) (federal inv) :=
  have hs : secondary141dScope inv secondary141dWitness := by simp [secondary141dScope, secondary141dWitness, Stage.afterConfirmation, Stage.started]
  ⟨secondary141dWitness, genuine_of_early inv rfl rfl (fun h => h) (Norm.applies_of_no_exceptions rfl hs) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, secondary141dWitness])⟩

/-- Control: after a first-instance conviction, final or not, čl. 19 lets the restriction exist and nothing collides. -/
theorem no_collision_after_conviction (inv : Bool) (s : Situation) (h : s.stage = .convictedNotFinal) :
    ¬ Collide primary98b (federal inv) s ∧ ¬ Collide (primary98c inv) (federal inv) s ∧ ¬ Collide secondary141b (federal inv) s ∧ ¬ Collide (secondary141d inv) (federal inv) s := by
  have hb : mayBegin s := by simp [mayBegin, h, Stage.afterConfirmation]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- Control: for an offence punishable by more than five years čl. 19 lets the restriction begin with the confirmed indictment. -/
theorem no_collision_over_five_years (inv : Bool) (s : Situation) (h : 60 < s.offence.maxMonths) (ht : s.stage = .indictmentConfirmed) :
    ¬ Collide primary98b (federal inv) s ∧ ¬ Collide (primary98c inv) (federal inv) s ∧ ¬ Collide secondary141b (federal inv) s ∧ ¬ Collide (secondary141d inv) (federal inv) s := by
  have hb : mayBegin s := by simp [mayBegin, ht, Nat.not_le.mpr h, Stage.afterConfirmation]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- While only an investigation runs, čl. 19 lets no consequence begin, whatever the penalty. -/
theorem primary98c_investigation_any_penalty (inv : Bool) (s : Situation) (h : (primary98c inv).applies s)
    (ht : s.stage = .investigation) (hc : s.underFbihCpc = true) (hx : s.cpcProvidesOtherwise = false) :
    GenuineConflictAt (primary98c inv) (federal inv) s :=
  have hs : primary98cScope inv s := h.1
  genuine_of_early inv rfl rfl (fun h => h) h hc (by simp only [cantonalRulePrescribes]; simp [hs]) hx
    (by simp [mayBegin, ht, Stage.afterConfirmation])

/-- While only an investigation runs, čl. 19 lets no consequence begin, whatever the penalty. -/
theorem secondary141d_investigation_any_penalty (inv : Bool) (s : Situation) (h : (secondary141d inv).applies s)
    (ht : s.stage = .investigation) (hc : s.underFbihCpc = true) (hx : s.cpcProvidesOtherwise = false) :
    GenuineConflictAt (secondary141d inv) (federal inv) s :=
  have hs : secondary141dScope inv s := h.1
  genuine_of_early inv rfl rfl (fun h => h) h hc (by simp only [cantonalRulePrescribes]; simp [hs]) hx
    (by simp [mayBegin, ht, Stage.afterConfirmation])

/-! ## Added after the comparison with the first module -/

/-- The other reading of a rule that names only the started proceedings ('pokrenut') and no day. Here čl. 98 st. 10 tač. c and
čl. 141 st. 12 tač. d; tač. b names the confirmed indictment and so sets the day itself. Čl. 19 is written for a rule of just
this kind ('Kad je propisano da pokretanje krivičnog postupka ima za posljedicu …') and says from which day its consequence begins. So read, the
canton orders the restriction and čl. 19 gives its first day. -/
def fromOnset (n : Norm Situation Conduct) : Norm Situation Conduct :=
  { n with scope := fun s => n.scope s ∧ mayBegin s }

/-- On that reading the two laws complete each other and never collide. -/
theorem no_collision_if_zkp_sets_the_day (inv : Bool) (s : Situation) :
    ¬ Collide (fromOnset (primary98c inv)) (federal inv) s ∧ ¬ Collide (fromOnset (secondary141d inv)) (federal inv) s :=
  ⟨fun h => h.2.2 ⟨true⟩ ⟨rfl, fun _ => h.1.1.2⟩, fun h => h.2.2 ⟨true⟩ ⟨rfl, fun _ => h.1.1.2⟩⟩

end BihLaw.Findings.Bih3300CrossCheck
