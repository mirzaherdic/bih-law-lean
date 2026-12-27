import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3311, cross-check (MH-2421)

Second formalization, written without reading `BihLaw.Findings.Bih3311` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2421 and the texts in `corpus/`.

**The texts.**

* Čl. 11 st. 2: "Policijska uprava izdat će podnositelju zahtjeva … odobrenje za nabavu vatrenog oružja kategorije B … ako ispunjava opće i
  posebne uvjete." Čl. 25 st. 1: the request is refused if the conditions are not met.
* Čl. 12 st. 1 tač. b: "da nije pravomoćno osuđen, odnosno da nije pokrenut kazneni postupak za kaznena dijela protiv: integriteta BiH i
  ustavnog ustrojstva Federacije, … čovječnosti i vrijednosti zaštićenih međunarodnim pravom, … života i tijela, … opće sigurnosti ljudi
  i imovine, … zdravlja ljudi" (unauthorised production, sale, possession and enabling the use of drugs), "… okoliša" (torturing and
  killing animals, unlawful hunting), "te kaznena djela koja u sebi sadrže elemente nasilja" from eight more listed groups.
* Čl. 54 st. 1: "Oružje i streljivo, kao i isprave o oružju, oduzet će se rješenjem od fizičke osobe ako prestanu ispunjavati uvjete
  utvrđene u članku 12. stavak (1) točke b), c), d) i e)" and čl. 13.
* Čl. 2 takes out the armed forces, police and other listed bodies. Čl. 36 st. 2: conditions checked on employment are not checked again.
* FBiH Zakon o krivičnom postupku (ZKP) čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje
  određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o
  krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od
  dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna."
* ZKP čl. 1: the law binds the municipal and cantonal courts, the Supreme Court of the Federation, the prosecutor and the other
  participants. Čl. 2 st. 2: before a final judgment a suspect or accused may be limited in rights "samo pod uvjetima koje propisuje
  ovaj zakon".

**Readings.**

* A person who meets the conditions is to be given the approval (čl. 11 st. 2), so refusing it, and taking away an approval or a weapon, restricts
  a right. The canton ties this to the criminal proceedings; čl. 19 fixes the earliest moment for every such rule. Both are
  inferences from its words (with ZKP čl. 2 st. 2); on the opposite reading, that a condition for an approval is no consequence of the
  proceedings, čl. 19 would not govern the refusal.
* The weapons acts have other grounds that can be used without waiting for a conviction: circumstances that point to misuse (čl. 12 st. 1 tač. d)
  and the seizure of a weapon used for an offence (čl. 59). They rest on danger or evidence, not on the proceedings as such.
* 'Pravomoćno osuđen, odnosno … pokrenut kazneni postupak': either of the two defeats the condition; the list of offences goes with both.
* The violent offences of the last part of the list are one group here (`listedViolent`).
* 'Kazna zatvora do pet godina' is the ceiling laid down for the offence, five years included; an offence with only a fine has ceiling 0.
* The situations are all before the final end of the proceedings. The article's other limb, the final judgment, is left out: it is no
  consequence of the proceedings having started, and čl. 19 lets it stand.
* 'Restricted' means restricted because of the proceedings. Another ground of the same act that has nothing to do with them is not modelled.
-/

namespace BihLaw.Findings.Bih3311CrossCheck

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

/-- The groups of offences of čl. 12 st. 1 tač. b. -/
inductive Group where
  | integrityAndConstitutionalOrder
  | humanityAndInternationalLaw
  | lifeAndBody
  | generalSafety
  /-- the drug offences named under 'zdravlje ljudi' -/
  | drugs
  /-- torturing and killing animals, unlawful hunting -/
  | animalsAndHunting
  /-- with elements of violence, against property, freedoms, sexual freedom, marriage and family, justice, public order, official duty or
  the armed forces -/
  | listedViolent
  | notListed
  deriving Repr, DecidableEq

/-- An offence as the criminal code lays it down. -/
structure Offence where
  group : Group
  /-- the ceiling of imprisonment laid down, in months (0 = only a fine) -/
  maxMonths : Nat
  deriving Repr, DecidableEq

/-- Čl. 12 st. 1 tač. b: an offence of one of the listed groups. -/
def Offence.listed (o : Offence) : Prop := o.group ≠ .notListed

inductive Position where
  /-- a request for an approval to acquire a weapon of category B is being decided -/
  | applicant
  /-- the person holds a weapon and the proceedings started afterwards ('prestanu ispunjavati uvjete') -/
  | weaponHolder
  | otherPosition
  deriving Repr, DecidableEq

/-- A person against whom criminal proceedings run. -/
structure Situation where
  /-- a natural person under the act in the canton (čl. 1, 3, 11 st. 1) -/
  coveredPerson : Bool
  position : Position
  /-- čl. 2: a member of the listed bodies -/
  specialRegime : Bool
  /-- čl. 36 st. 2: the conditions were checked on employment and are not checked for this request -/
  conditionsNotChecked : Bool
  offence : Offence
  stage : Stage
  /-- the proceedings run before a court or prosecutor bound by the FBiH ZKP (čl. 1), not before the Court of BiH -/
  underFbihCpc : Bool
  /-- another rule prescribes a restriction for the proceedings -/
  otherRulePrescribes : Bool
  /-- the ZKP itself sets another moment ('ako ovim zakonom nije drugačije određeno') -/
  cpcProvidesOtherwise : Bool
  deriving Repr, DecidableEq

/-- The canton's weapons law, at a given article. -/
def weaponsSource (art : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o oružju i streljivu"
    gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21"
    article := art }

/-- What the police administration does. -/
structure Conduct where
  /-- the approval is refused, or the weapon, ammunition and papers are taken away, because of the criminal proceedings -/
  restricted : Bool
  deriving Repr, DecidableEq

/-- 'Pokrenut' (started). The proceedings have certainly started once the indictment is confirmed. The ZKP does not say whether an
investigation already starts them, so `inv` keeps both readings: `true` counts the investigation. -/
def Stage.started (inv : Bool) (t : Stage) : Prop := t.afterConfirmation ∨ inv = true

/-- Čl. 11 st. 2, čl. 12 st. 1 tač. b: a request for an approval; criminal proceedings started for a listed offence. -/
def refusal12Scope (inv : Bool) (s : Situation) : Prop :=
  s.coveredPerson = true ∧ s.position = .applicant ∧ s.offence.listed ∧ s.stage.started inv

/-- Čl. 54 st. 1: a person who holds a weapon; criminal proceedings started for a listed offence. -/
def seizure54Scope (inv : Bool) (s : Situation) : Prop :=
  s.coveredPerson = true ∧ s.position = .weaponHolder ∧ s.offence.listed ∧ s.stage.started inv

/-- One of the cantonal articles of this finding prescribes the restriction for the situation. -/
def cantonalRulePrescribes (inv : Bool) (s : Situation) : Prop :=
  refusal12Scope inv s ∨ seizure54Scope inv s

/-- Čl. 11 st. 2 with čl. 12 st. 1 tač. b (and čl. 25 st. 1): no approval may be issued (čl. 2 and 36 st. 2 are exceptions). -/
def refusal12 (inv : Bool) : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o oružju i streljivu"
      gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21"
      article := "čl. 11 st. 2, čl. 12 st. 1 tač. b" }
  scope := refusal12Scope inv
  exceptions := [⟨weaponsSource "čl. 2", fun s => s.specialRegime = true⟩, ⟨weaponsSource "čl. 36 st. 2", fun s => s.conditionsNotChecked = true⟩]
  deontic := .duty fun _ c => c.restricted = true

/-- Čl. 54 st. 1: the weapon, ammunition and papers are taken away (čl. 2 is an exception). -/
def seizure54 (inv : Bool) : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o oružju i streljivu"
      gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21"
      article := "čl. 54 st. 1" }
  scope := seizure54Scope inv
  exceptions := [⟨weaponsSource "čl. 2", fun s => s.specialRegime = true⟩]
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
    (hj : n.source.jurisdiction = .canton "Zapadnohercegovački") (hy : ¬ n.yields cpcSource) (hn : n.applies s)
    (hc : s.underFbihCpc = true) (hr : cantonalRulePrescribes inv s) (hx : s.cpcProvidesOtherwise = false) (he : ¬ mayBegin s) :
    GenuineConflictAt n (federal inv) s := by
  refine ⟨⟨hn, ⟨⟨hc, Or.inl hr⟩, by simp [federal, hx]⟩, ?_⟩,
    unsettled_of_order_ne (by rw [hj]; simp [federal, cpcSource]) hy (fun h => h)⟩
  rw [hd]
  intro c h
  exact he (h.2 h.1)

/-- A person applying for an approval to acquire a weapon. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. It is an offence against life and body. -/
def refusal12Witness : Situation :=
  ⟨true, .applicant, false, false, ⟨.lifeAndBody, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 11 st. 2, čl. 12 st. 1 tač. b, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. It holds on both readings of "pokrenut". -/
theorem conflict (inv : Bool) : GenuineConflict (refusal12 inv) (federal inv) :=
  have hs : refusal12Scope inv refusal12Witness := by simp [refusal12Scope, refusal12Witness, Stage.afterConfirmation, Stage.started, Offence.listed]
  ⟨refusal12Witness, genuine_of_early inv rfl rfl (fun h => h) (⟨hs, by simp [refusal12, refusal12Witness]⟩) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, refusal12Witness])⟩

/-- A person who holds a registered weapon; the proceedings came after it. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. It is an offence against life and body. -/
def seizure54Witness : Situation :=
  ⟨true, .weaponHolder, false, false, ⟨.lifeAndBody, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 54 st. 1, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. It holds on both readings of "pokrenut". -/
theorem conflict_seizure54 (inv : Bool) : GenuineConflict (seizure54 inv) (federal inv) :=
  have hs : seizure54Scope inv seizure54Witness := by simp [seizure54Scope, seizure54Witness, Stage.afterConfirmation, Stage.started, Offence.listed]
  ⟨seizure54Witness, genuine_of_early inv rfl rfl (fun h => h) (⟨hs, by simp [seizure54, seizure54Witness]⟩) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, seizure54Witness])⟩

/-- Control: after a first-instance conviction, final or not, čl. 19 lets the restriction exist and nothing collides. -/
theorem no_collision_after_conviction (inv : Bool) (s : Situation) (h : s.stage = .convictedNotFinal) :
    ¬ Collide (refusal12 inv) (federal inv) s ∧ ¬ Collide (seizure54 inv) (federal inv) s := by
  have hb : mayBegin s := by simp [mayBegin, h, Stage.afterConfirmation]
  refine ⟨?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- Control: for an offence punishable by more than five years čl. 19 lets the restriction begin with the confirmed indictment. -/
theorem no_collision_over_five_years (inv : Bool) (s : Situation) (h : 60 < s.offence.maxMonths) (ht : s.stage = .indictmentConfirmed) :
    ¬ Collide (refusal12 inv) (federal inv) s ∧ ¬ Collide (seizure54 inv) (federal inv) s := by
  have hb : mayBegin s := by simp [mayBegin, ht, Nat.not_le.mpr h, Stage.afterConfirmation]
  refine ⟨?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- While only an investigation runs, čl. 19 lets no consequence begin, whatever the penalty. -/
theorem refusal12_investigation_any_penalty (inv : Bool) (s : Situation) (h : (refusal12 inv).applies s)
    (ht : s.stage = .investigation) (hc : s.underFbihCpc = true) (hx : s.cpcProvidesOtherwise = false) :
    GenuineConflictAt (refusal12 inv) (federal inv) s :=
  have hs : refusal12Scope inv s := h.1
  genuine_of_early inv rfl rfl (fun h => h) h hc (by simp only [cantonalRulePrescribes]; simp [hs]) hx
    (by simp [mayBegin, ht, Stage.afterConfirmation])

/-- While only an investigation runs, čl. 19 lets no consequence begin, whatever the penalty. -/
theorem seizure54_investigation_any_penalty (inv : Bool) (s : Situation) (h : (seizure54 inv).applies s)
    (ht : s.stage = .investigation) (hc : s.underFbihCpc = true) (hx : s.cpcProvidesOtherwise = false) :
    GenuineConflictAt (seizure54 inv) (federal inv) s :=
  have hs : seizure54Scope inv s := h.1
  genuine_of_early inv rfl rfl (fun h => h) h hc (by simp only [cantonalRulePrescribes]; simp [hs]) hx
    (by simp [mayBegin, ht, Stage.afterConfirmation])

/-! ## Added after the comparison with the first module -/

/-- The other reading of a rule that names only the started proceedings ('pokrenut') and no day. Here čl. 12 st. 1
tač. b, to which čl. 54 st. 1 refers. Čl. 19 is written for a rule of just
this kind ('Kad je propisano da pokretanje krivičnog postupka ima za posljedicu …') and says from which day its consequence begins. So read, the
canton orders the restriction and čl. 19 gives its first day. -/
def fromOnset (n : Norm Situation Conduct) : Norm Situation Conduct :=
  { n with scope := fun s => n.scope s ∧ mayBegin s }

/-- On that reading the two laws complete each other and never collide. -/
theorem no_collision_if_zkp_sets_the_day (inv : Bool) (s : Situation) :
    ¬ Collide (fromOnset (refusal12 inv)) (federal inv) s ∧ ¬ Collide (fromOnset (seizure54 inv)) (federal inv) s :=
  ⟨fun h => h.2.2 ⟨true⟩ ⟨rfl, fun _ => h.1.1.2⟩, fun h => h.2.2 ⟨true⟩ ⟨rfl, fun _ => h.1.1.2⟩⟩

end BihLaw.Findings.Bih3311CrossCheck
