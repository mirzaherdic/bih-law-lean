import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3310, cross-check (MH-2421)

Second formalization, written without reading `BihLaw.Findings.Bih3310` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2421 and the texts in `corpus/`.

**The texts.**

* Čl. 11 st. 3: "Nadležna policijska uprava izdaje fizičkom licu odobrenje za nabavljanje oružja kategorije A1 i B ukoliko ispunjava opće i
  posebne uslove." St. 4: "Opći uslovi … su: … d) da protiv lica nije u Bosni i Hercegovini potvrđena optužnica, niti da se vodi
  krivična istraga za krivična djela propisana krivičnim zakonodavstvom u Bosni i Hercegovini za koja je propisana kazna zatvora od pet
  godina ili više, za druga djela kod kojih je radnja izvršenja nasilje, kao i za ista krivična djela počinjena u državi čiji je
  državljanin i u kojoj ima prebivalište ili boravište".
* Čl. 28 st. 1: the approval "oduzima se fizičkom licu ako nakon izdavanja odobrenja nastupi neki od slučajeva koji bi bio u suprotnosti
  sa uslovima propisanim u članu 11. st. (4) tač. a), c), d), e) i f)" and others.
* Čl. 51 st. 1: "Nadležna policijska uprava donosi rješenje o oduzimanju oružja i municije i isprava o oružju od fizičkog lica ako nastupi
  neki od slučajeva koji bi bili u suprotnosti sa uslovima utvrđenim u čl. 11. st. (4) tač. a), c), d), e) i f)" and others.
* Čl. 3 takes out the armed forces, police and other listed bodies and their staff under special rules. Čl. 11 st. 7 and 8: no check of
  the general conditions for a holder of a valid weapon paper who asks for a further weapon; st. 13: nor for persons of čl. 3.
* FBiH Zakon o krivičnom postupku (ZKP) čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje
  određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o
  krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od
  dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna."
* ZKP čl. 1: the law binds the municipal and cantonal courts, the Supreme Court of the Federation, the prosecutor and the other
  participants. Čl. 2 st. 2: before a final judgment a suspect or accused may be limited in rights "samo pod uvjetima koje propisuje
  ovaj zakon".

**Readings.**

* A person who meets the conditions is to be given the approval (čl. 11 st. 3, čl. 19 st. 1), so refusing it, and taking away an approval or a weapon, restricts
  a right. The canton ties this to the criminal proceedings; čl. 19 fixes the earliest moment for every such rule. Both are
  inferences from its words (with ZKP čl. 2 st. 2); on the opposite reading, that a condition for an approval is no consequence of the
  proceedings, čl. 19 would not govern the refusal.
* The weapons acts have other grounds that can be used without waiting for a conviction: circumstances that point to misuse (čl. 11 st. 4 tač. f, čl. 53 st. 2)
  and the seizure of a weapon used for an offence (čl. 53 st. 1). They rest on danger or evidence, not on the proceedings as such.
* Item d has three groups: offences with 'pet godina ili više', other offences committed by violence whatever their penalty, and the
  same offences abroad. A violent offence up to five years is in the second group, so nothing turns on how 'propisana kazna od pet
  godina ili više' is read; here it is the ceiling. Proceedings abroad do not run under the ZKP and are left out.
* 'Nije potvrđena optužnica, niti da se vodi krivična istraga': each of the two alone defeats the condition.
* 'Kazna zatvora do pet godina' is the ceiling laid down for the offence, five years included; an offence with only a fine has ceiling 0.
* The situations are all before the final end of the proceedings. The article's other limb, the final judgment, is left out: it is no
  consequence of the proceedings having started, and čl. 19 lets it stand.
* 'Restricted' means restricted because of the proceedings. Another ground of the same act that has nothing to do with them is not modelled.
-/

namespace BihLaw.Findings.Bih3310CrossCheck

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

/-- An offence laid down by criminal legislation in Bosnia and Herzegovina. -/
structure Offence where
  /-- 'djela kod kojih je radnja izvršenja nasilje' -/
  violent : Bool
  /-- the ceiling of imprisonment laid down, in months (0 = only a fine) -/
  maxMonths : Nat
  deriving Repr, DecidableEq

/-- Čl. 11 st. 4 tač. d: 'od pet godina ili više', or another offence committed by violence. -/
def Offence.ofItemD (o : Offence) : Prop := 60 ≤ o.maxMonths ∨ o.violent = true

inductive Position where
  /-- a request for an approval to acquire a weapon of category A1 or B is being decided -/
  | applicant
  /-- an approval was issued and the proceedings began afterwards -/
  | approvalHolder
  /-- the person holds a weapon and the proceedings began afterwards -/
  | weaponHolder
  | otherPosition
  deriving Repr, DecidableEq

/-- A person against whom criminal proceedings run. -/
structure Situation where
  /-- a natural person under the act in Kanton Sarajevo (čl. 1, 2) -/
  coveredPerson : Bool
  position : Position
  /-- čl. 3: a member of the listed bodies, acting under special rules -/
  specialRegime : Bool
  /-- čl. 11 st. 7, 8 and 13: the general conditions are not checked for this request -/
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
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
    gazette := "Službene novine Kantona Sarajevo 18/26"
    article := art }

/-- What the police administration does. -/
structure Conduct where
  /-- the approval is refused, or the approval, weapon, ammunition and papers are taken away, because of the criminal proceedings -/
  restricted : Bool
  deriving Repr, DecidableEq

/-- Čl. 11 st. 3, st. 4 tač. d: a request for an approval; investigation running or indictment confirmed; an offence of item d. -/
def refusal11Scope (s : Situation) : Prop :=
  s.coveredPerson = true ∧ s.position = .applicant ∧ s.offence.ofItemD ∧
    (s.stage = .investigation ∨ s.stage.afterConfirmation)

/-- Čl. 28 st. 1: the holder of an approval; investigation running or indictment confirmed; an offence of item d. -/
def withdrawal28Scope (s : Situation) : Prop :=
  s.coveredPerson = true ∧ s.position = .approvalHolder ∧ s.offence.ofItemD ∧
    (s.stage = .investigation ∨ s.stage.afterConfirmation)

/-- Čl. 51 st. 1: a person who holds a weapon; investigation running or indictment confirmed; an offence of item d. -/
def seizure51Scope (s : Situation) : Prop :=
  s.coveredPerson = true ∧ s.position = .weaponHolder ∧ s.offence.ofItemD ∧
    (s.stage = .investigation ∨ s.stage.afterConfirmation)

/-- One of the cantonal articles of this finding prescribes the restriction for the situation. -/
def cantonalRulePrescribes (s : Situation) : Prop :=
  refusal11Scope s ∨ withdrawal28Scope s ∨ seizure51Scope s

/-- Čl. 11 st. 3 with st. 4 tač. d: no approval may be issued (čl. 3 and 11 st. 7, 8, 13 are exceptions). -/
def refusal11 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Sarajevo", rank := .law
      act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
      gazette := "Službene novine Kantona Sarajevo 18/26"
      article := "čl. 11 st. 3, st. 4 tač. d" }
  scope := refusal11Scope
  exceptions := [⟨weaponsSource "čl. 3", fun s => s.specialRegime = true⟩, ⟨weaponsSource "čl. 11 st. 7, 8, 13", fun s => s.conditionsNotChecked = true⟩]
  deontic := .duty fun _ c => c.restricted = true

/-- Čl. 28 st. 1: the approval is taken away (čl. 3 is an exception). -/
def withdrawal28 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Sarajevo", rank := .law
      act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
      gazette := "Službene novine Kantona Sarajevo 18/26"
      article := "čl. 28 st. 1" }
  scope := withdrawal28Scope
  exceptions := [⟨weaponsSource "čl. 3", fun s => s.specialRegime = true⟩]
  deontic := .duty fun _ c => c.restricted = true

/-- Čl. 51 st. 1: the weapon, ammunition and papers are taken away (čl. 3 is an exception). -/
def seizure51 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Sarajevo", rank := .law
      act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
      gazette := "Službene novine Kantona Sarajevo 18/26"
      article := "čl. 51 st. 1" }
  scope := seizure51Scope
  exceptions := [⟨weaponsSource "čl. 3", fun s => s.specialRegime = true⟩]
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
def federal : Norm Situation Conduct where
  source := cpcSource
  scope s := s.underFbihCpc = true ∧ (cantonalRulePrescribes s ∨ s.otherRulePrescribes = true)
  exceptions := [⟨cpcSource, fun s => s.cpcProvidesOtherwise = true⟩]
  deontic := .duty fun s c => c.restricted = true → mayBegin s

/-- A cantonal duty to restrict collides with čl. 19, unsettled, wherever both apply and čl. 19 does not yet let it begin: two legal
orders, and neither norm yields. -/
theorem genuine_of_early {n : Norm Situation Conduct} {s : Situation} (hd : n.deontic = .duty fun _ c => c.restricted = true)
    (hj : n.source.jurisdiction = .canton "Sarajevo") (hy : ¬ n.yields cpcSource) (hn : n.applies s)
    (hc : s.underFbihCpc = true) (hr : cantonalRulePrescribes s) (hx : s.cpcProvidesOtherwise = false) (he : ¬ mayBegin s) :
    GenuineConflictAt n (federal) s := by
  refine ⟨⟨hn, ⟨⟨hc, Or.inl hr⟩, by simp [federal, hx]⟩, ?_⟩,
    unsettled_of_order_ne (by rw [hj]; simp [federal, cpcSource]) hy (fun h => h)⟩
  rw [hd]
  intro c h
  exact he (h.2 h.1)

/-- A person applying for an approval to acquire a weapon. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. It is an offence committed by violence. -/
def refusal11Witness : Situation :=
  ⟨true, .applicant, false, false, ⟨true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 11 st. 3, st. 4 tač. d, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. -/
theorem conflict : GenuineConflict refusal11 federal :=
  have hs : refusal11Scope refusal11Witness := by simp [refusal11Scope, refusal11Witness, Stage.afterConfirmation, Offence.ofItemD]
  ⟨refusal11Witness, genuine_of_early rfl rfl (fun h => h) (⟨hs, by simp [refusal11, refusal11Witness]⟩) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, refusal11Witness])⟩

/-- A person who holds an approval; the proceedings came after it. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. It is an offence committed by violence. -/
def withdrawal28Witness : Situation :=
  ⟨true, .approvalHolder, false, false, ⟨true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 28 st. 1, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. -/
theorem conflict_withdrawal28 : GenuineConflict withdrawal28 federal :=
  have hs : withdrawal28Scope withdrawal28Witness := by simp [withdrawal28Scope, withdrawal28Witness, Stage.afterConfirmation, Offence.ofItemD]
  ⟨withdrawal28Witness, genuine_of_early rfl rfl (fun h => h) (⟨hs, by simp [withdrawal28, withdrawal28Witness]⟩) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, withdrawal28Witness])⟩

/-- A person who holds a registered weapon; the proceedings came after it. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. It is an offence committed by violence. -/
def seizure51Witness : Situation :=
  ⟨true, .weaponHolder, false, false, ⟨true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 51 st. 1, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. -/
theorem conflict_seizure51 : GenuineConflict seizure51 federal :=
  have hs : seizure51Scope seizure51Witness := by simp [seizure51Scope, seizure51Witness, Stage.afterConfirmation, Offence.ofItemD]
  ⟨seizure51Witness, genuine_of_early rfl rfl (fun h => h) (⟨hs, by simp [seizure51, seizure51Witness]⟩) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, seizure51Witness])⟩

/-- Control: after a first-instance conviction, final or not, čl. 19 lets the restriction exist and nothing collides. -/
theorem no_collision_after_conviction (s : Situation) (h : s.stage = .convictedNotFinal) :
    ¬ Collide refusal11 federal s ∧ ¬ Collide withdrawal28 federal s ∧ ¬ Collide seizure51 federal s := by
  have hb : mayBegin s := by simp [mayBegin, h, Stage.afterConfirmation]
  refine ⟨?_, ?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- Control: for an offence punishable by more than five years čl. 19 lets the restriction begin with the confirmed indictment. -/
theorem no_collision_over_five_years (s : Situation) (h : 60 < s.offence.maxMonths) (ht : s.stage = .indictmentConfirmed) :
    ¬ Collide refusal11 federal s ∧ ¬ Collide withdrawal28 federal s ∧ ¬ Collide seizure51 federal s := by
  have hb : mayBegin s := by simp [mayBegin, ht, Nat.not_le.mpr h, Stage.afterConfirmation]
  refine ⟨?_, ?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- While only an investigation runs, čl. 19 lets no consequence begin, whatever the penalty. -/
theorem refusal11_investigation_any_penalty (s : Situation) (h : refusal11.applies s)
    (ht : s.stage = .investigation) (hc : s.underFbihCpc = true) (hx : s.cpcProvidesOtherwise = false) :
    GenuineConflictAt refusal11 federal s :=
  have hs : refusal11Scope s := h.1
  genuine_of_early rfl rfl (fun h => h) h hc (by simp only [cantonalRulePrescribes]; simp [hs]) hx
    (by simp [mayBegin, ht, Stage.afterConfirmation])

/-- While only an investigation runs, čl. 19 lets no consequence begin, whatever the penalty. -/
theorem withdrawal28_investigation_any_penalty (s : Situation) (h : withdrawal28.applies s)
    (ht : s.stage = .investigation) (hc : s.underFbihCpc = true) (hx : s.cpcProvidesOtherwise = false) :
    GenuineConflictAt withdrawal28 federal s :=
  have hs : withdrawal28Scope s := h.1
  genuine_of_early rfl rfl (fun h => h) h hc (by simp only [cantonalRulePrescribes]; simp [hs]) hx
    (by simp [mayBegin, ht, Stage.afterConfirmation])

/-- While only an investigation runs, čl. 19 lets no consequence begin, whatever the penalty. -/
theorem seizure51_investigation_any_penalty (s : Situation) (h : seizure51.applies s)
    (ht : s.stage = .investigation) (hc : s.underFbihCpc = true) (hx : s.cpcProvidesOtherwise = false) :
    GenuineConflictAt seizure51 federal s :=
  have hs : seizure51Scope s := h.1
  genuine_of_early rfl rfl (fun h => h) h hc (by simp only [cantonalRulePrescribes]; simp [hs]) hx
    (by simp [mayBegin, ht, Stage.afterConfirmation])

end BihLaw.Findings.Bih3310CrossCheck
