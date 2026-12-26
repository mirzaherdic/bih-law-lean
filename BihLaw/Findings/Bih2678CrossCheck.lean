import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2678, cross-check (MH-2362)

Second formalization, written without reading `BihLaw.Findings.Bih2678` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2362 and the texts in `corpus/`.

**The texts.**

* Primary schools čl. 88 st. 1: "U slučaju kada je protiv zaposlenika škole potvrđena optužnica za krivična djela podmićivanja i protiv
  službene i druge odgovorne dužnosti, krivična djela protiv spolne slobode i morala ili za druga krivična djela za koja se može izreći
  kazna zatvora veća od pet godina direktor škole obavezan je donijeti odluku o suspenziji tog zaposlenika, kao i za krivična djela
  Izazivanje nacionalne, rasne i vjerske mržnje, …, Teška tjelesna povreda, …, u kojim slučajevima je direktor škole dužan donijeti odluku o
  suspenziji zaposlenika bez obzira na visinu zaprijećene kazne."
* Primary čl. 115 st. 1 and secondary čl. 136 st. 1: the same duty of the school board towards the head; secondary čl. 106 st. 1: of the
  head towards an employee; preschool čl. 57b st. 1 and čl. 72a st. 1: the same for an employee and for the head, in the same words.
* St. 3 of each: the suspension lasts "до правоснажног окончања кривичног поступка".
* FBiH Zakon o krivičnom postupku (ZKP) čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje
  određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o
  krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od
  dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna."
* ZKP čl. 1: the law binds the municipal and cantonal courts, the Supreme Court of the Federation, the prosecutor and the other
  participants. Čl. 2 st. 2: before a final judgment a suspect or accused may be limited in rights "samo pod uvjetima koje propisuje
  ovaj zakon".

**Readings.**

* The suspension is a restriction of rights that the canton ties to the criminal proceedings. The canton names the confirmed indictment
  and not 'pokretanje postupka'; čl. 19 itself treats the confirmed indictment as the moment from which consequences of 'pokretanje'
  count, so it governs such a rule. This is an inference from its words.
* 'Kazna zatvora do pet godina' is the ceiling laid down for the offence, five years included; an offence with only a fine has ceiling 0.
* The duty arises with the confirmed indictment and the suspension lasts until the proceedings end ('do okončanja'), so a decision
  put off until a conviction does not comply while there is none.
* The situation type holds cases at liberty and in work or office. Detention, disciplinary proceedings and breach of the law are
  other grounds of suspension; they are not consequences of the proceedings and are left out.
* 'Za koja se može izreći kazna zatvora veća od pet godina' limits only the 'other' offences: the chapters on bribery and official duty
  and on sexual freedom are listed whatever their penalty, and for the named offences the article says so ('bez obzira na visinu').
* St. 2 of each (discretionary suspension once an investigation is ordered) is another rule and not part of this finding.
-/

namespace BihLaw.Findings.Bih2678CrossCheck

open BihLaw

/-- How far the criminal proceedings have come (all before their final end). -/
inductive Stage where
  | investigationOrdered
  | indictmentConfirmed
  | convictedNotFinal
  | acquittedNotFinal
  deriving Repr, DecidableEq

/-- The indictment has been confirmed and the proceedings have not ended. -/
def Stage.afterConfirmation (t : Stage) : Prop := t ≠ .investigationOrdered

inductive Institution where
  | primarySchool
  | preschool
  | secondarySchool
  deriving Repr, DecidableEq

inductive Person where
  | employee
  | head
  | otherPerson
  deriving Repr, DecidableEq

/-- An offence as the criminal code lays it down. -/
structure Offence where
  /-- bribery, or against official or other responsible duty -/
  briberyOrOfficialDuty : Bool
  /-- against sexual freedom and morality -/
  sexualFreedom : Bool
  /-- one of the offences the article names, from 'Izazivanje nacionalne, rasne i vjerske mržnje' to 'Posebni slučajevi krivotvorenja
  isprave' -/
  named : Bool
  /-- the ceiling of imprisonment laid down, in months (0 = only a fine) -/
  maxMonths : Nat
  deriving Repr, DecidableEq

/-- The offences of st. 1, the same in all six articles. -/
def Offence.listed (o : Offence) : Prop :=
  o.briberyOrOfficialDuty = true ∨ o.sexualFreedom = true ∨ 60 < o.maxMonths ∨ o.named = true

/-- A person against whom criminal proceedings run. -/
structure Situation where
  institution : Institution
  person : Person
  offence : Offence
  stage : Stage
  /-- the proceedings run before a court or prosecutor bound by the FBiH ZKP (čl. 1), not before the Court of BiH -/
  underFbihCpc : Bool
  /-- another rule prescribes a restriction for the proceedings -/
  otherRulePrescribes : Bool
  /-- the ZKP itself sets another moment ('ako ovim zakonom nije drugačije određeno') -/
  cpcProvidesOtherwise : Bool
  deriving Repr, DecidableEq

/-- What the institution does. -/
structure Conduct where
  /-- the person is suspended because of the criminal proceedings -/
  restricted : Bool
  deriving Repr, DecidableEq

/-- čl. 88 st. 1: an employee; indictment confirmed; a listed offence. -/
def primary88Scope (s : Situation) : Prop :=
  s.institution = .primarySchool ∧ s.person = .employee ∧ s.offence.listed ∧ s.stage.afterConfirmation

/-- čl. 115 st. 1: the head; indictment confirmed; a listed offence. -/
def primary115Scope (s : Situation) : Prop :=
  s.institution = .primarySchool ∧ s.person = .head ∧ s.offence.listed ∧ s.stage.afterConfirmation

/-- čl. 57b st. 1: an employee; indictment confirmed; a listed offence. -/
def preschool57bScope (s : Situation) : Prop :=
  s.institution = .preschool ∧ s.person = .employee ∧ s.offence.listed ∧ s.stage.afterConfirmation

/-- čl. 72a st. 1: the head; indictment confirmed; a listed offence. -/
def preschool72aScope (s : Situation) : Prop :=
  s.institution = .preschool ∧ s.person = .head ∧ s.offence.listed ∧ s.stage.afterConfirmation

/-- čl. 106 st. 1: an employee; indictment confirmed; a listed offence. -/
def secondary106Scope (s : Situation) : Prop :=
  s.institution = .secondarySchool ∧ s.person = .employee ∧ s.offence.listed ∧ s.stage.afterConfirmation

/-- čl. 136 st. 1: the head; indictment confirmed; a listed offence. -/
def secondary136Scope (s : Situation) : Prop :=
  s.institution = .secondarySchool ∧ s.person = .head ∧ s.offence.listed ∧ s.stage.afterConfirmation

/-- One of the cantonal articles of this finding prescribes the restriction for the situation. -/
def cantonalRulePrescribes (s : Situation) : Prop :=
  primary88Scope s ∨ primary115Scope s ∨ preschool57bScope s ∨ preschool72aScope s ∨ secondary106Scope s ∨ secondary136Scope s

/-- čl. 88 st. 1: the head must suspend the employee until the proceedings end. -/
def primary88 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о основном одгоју и образовању"
      gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25"
      article := "čl. 88 st. 1" }
  scope := primary88Scope
  deontic := .duty fun _ c => c.restricted = true

/-- čl. 115 st. 1: the board must suspend the head until the proceedings end. -/
def primary115 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о основном одгоју и образовању"
      gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25"
      article := "čl. 115 st. 1" }
  scope := primary115Scope
  deontic := .duty fun _ c => c.restricted = true

/-- čl. 57b st. 1: the head must suspend the employee until the proceedings end. -/
def preschool57b : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о предшколском одгоју и образовању"
      gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25"
      article := "čl. 57b st. 1" }
  scope := preschool57bScope
  deontic := .duty fun _ c => c.restricted = true

/-- čl. 72a st. 1: the board must suspend the head until the proceedings end. -/
def preschool72a : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о предшколском одгоју и образовању"
      gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25"
      article := "čl. 72a st. 1" }
  scope := preschool72aScope
  deontic := .duty fun _ c => c.restricted = true

/-- čl. 106 st. 1: the head must suspend the employee until the proceedings end. -/
def secondary106 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о средњем образовању и одгоју"
      gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25"
      article := "čl. 106 st. 1" }
  scope := secondary106Scope
  deontic := .duty fun _ c => c.restricted = true

/-- čl. 136 st. 1: the board must suspend the head until the proceedings end. -/
def secondary136 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о средњем образовању и одгоју"
      gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25"
      article := "čl. 136 st. 1" }
  scope := secondary136Scope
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
  else s.stage = .indictmentConfirmed ∨ s.stage = .convictedNotFinal ∨ s.stage = .acquittedNotFinal

/-- ZKP čl. 19, both sentences. It applies where the proceedings run under this law (čl. 1) and a rule prescribes that they entail
a restriction of rights ('Kad je propisano da …'): the cantonal articles below, or another rule. 'Ako ovim zakonom nije drugačije
određeno' is an exception. Complying means that no such restriction exists before the day the article names. -/
def federal : Norm Situation Conduct where
  source := cpcSource
  scope s := s.underFbihCpc = true ∧ (cantonalRulePrescribes s ∨ s.otherRulePrescribes = true)
  exceptions := [⟨cpcSource, fun s => s.cpcProvidesOtherwise = true⟩]
  deontic := .duty fun s c => c.restricted = true → mayBegin s

/-- Any cantonal duty to impose the restriction collides with čl. 19 wherever both apply and čl. 19 does not yet let it begin. -/
theorem collide_of_early {n : Norm Situation Conduct} {s : Situation} (hd : n.deontic = .duty fun _ c => c.restricted = true)
    (hn : n.applies s) (hf : federal.applies s) (he : ¬ mayBegin s) : Collide n federal s := by
  refine ⟨hn, hf, ?_⟩
  rw [hd]
  intro c h
  exact he (h.2 h.1)

/-- The federal norm applies to a case under the FBiH ZKP, without another rule of the ZKP, that a cantonal article covers. -/
theorem federal_applies {s : Situation} (hc : s.underFbihCpc = true) (hr : cantonalRulePrescribes s)
    (hx : s.cpcProvidesOtherwise = false) : federal.applies s :=
  ⟨⟨hc, Or.inl hr⟩, by simp [federal, hx]⟩

/-- A primary school teacher. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"), named in the article as 'Teška tjelesna povreda'; the indictment is confirmed, there is no judgment. -/
def primary88Witness : Situation :=
  ⟨.primarySchool, .employee, ⟨false, false, true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict : GenuineConflict primary88 federal :=
  have hs : primary88Scope primary88Witness := by simp [primary88Scope, primary88Witness, Stage.afterConfirmation, Offence.listed]
  ⟨primary88Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, primary88Witness]),
    unsettled_of_order_ne (by simp [primary88, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The head of a primary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"), named in the article as 'Teška tjelesna povreda'; the indictment is confirmed, there is no judgment. -/
def primary115Witness : Situation :=
  ⟨.primarySchool, .head, ⟨false, false, true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_primary115 : GenuineConflict primary115 federal :=
  have hs : primary115Scope primary115Witness := by simp [primary115Scope, primary115Witness, Stage.afterConfirmation, Offence.listed]
  ⟨primary115Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, primary115Witness]),
    unsettled_of_order_ne (by simp [primary115, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- A preschool teacher. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"), named in the article as 'Teška tjelesna povreda'; the indictment is confirmed, there is no judgment. -/
def preschool57bWitness : Situation :=
  ⟨.preschool, .employee, ⟨false, false, true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_preschool57b : GenuineConflict preschool57b federal :=
  have hs : preschool57bScope preschool57bWitness := by simp [preschool57bScope, preschool57bWitness, Stage.afterConfirmation, Offence.listed]
  ⟨preschool57bWitness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, preschool57bWitness]),
    unsettled_of_order_ne (by simp [preschool57b, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The head of a preschool institution. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"), named in the article as 'Teška tjelesna povreda'; the indictment is confirmed, there is no judgment. -/
def preschool72aWitness : Situation :=
  ⟨.preschool, .head, ⟨false, false, true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_preschool72a : GenuineConflict preschool72a federal :=
  have hs : preschool72aScope preschool72aWitness := by simp [preschool72aScope, preschool72aWitness, Stage.afterConfirmation, Offence.listed]
  ⟨preschool72aWitness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, preschool72aWitness]),
    unsettled_of_order_ne (by simp [preschool72a, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- A secondary school teacher. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"), named in the article as 'Teška tjelesna povreda'; the indictment is confirmed, there is no judgment. -/
def secondary106Witness : Situation :=
  ⟨.secondarySchool, .employee, ⟨false, false, true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_secondary106 : GenuineConflict secondary106 federal :=
  have hs : secondary106Scope secondary106Witness := by simp [secondary106Scope, secondary106Witness, Stage.afterConfirmation, Offence.listed]
  ⟨secondary106Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, secondary106Witness]),
    unsettled_of_order_ne (by simp [secondary106, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The head of a secondary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"), named in the article as 'Teška tjelesna povreda'; the indictment is confirmed, there is no judgment. -/
def secondary136Witness : Situation :=
  ⟨.secondarySchool, .head, ⟨false, false, true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_secondary136 : GenuineConflict secondary136 federal :=
  have hs : secondary136Scope secondary136Witness := by simp [secondary136Scope, secondary136Witness, Stage.afterConfirmation, Offence.listed]
  ⟨secondary136Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, secondary136Witness]),
    unsettled_of_order_ne (by simp [secondary136, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- Control: after a first-instance conviction, final or not, čl. 19 lets the restriction exist and nothing collides. -/
theorem no_collision_after_conviction (s : Situation) (h : s.stage = .convictedNotFinal) :
    ¬ Collide primary88 federal s ∧ ¬ Collide primary115 federal s ∧ ¬ Collide preschool57b federal s ∧ ¬ Collide preschool72a federal s ∧ ¬ Collide secondary106 federal s ∧ ¬ Collide secondary136 federal s := by
  have hb : mayBegin s := by simp [mayBegin, h]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- Control: for an offence punishable by more than five years čl. 19 lets the restriction begin with the confirmed indictment, so
nothing collides at that stage. -/
theorem no_collision_over_five_years (s : Situation) (h : 60 < s.offence.maxMonths) (ht : s.stage = .indictmentConfirmed) :
    ¬ Collide primary88 federal s ∧ ¬ Collide primary115 federal s ∧ ¬ Collide preschool57b federal s ∧ ¬ Collide preschool72a federal s ∧ ¬ Collide secondary106 federal s ∧ ¬ Collide secondary136 federal s := by
  have hb : mayBegin s := by simp [mayBegin, ht, Nat.not_le.mpr h]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-! ## Added after the comparison with the first module (not part of the blind formalization)

Serious bodily injury, the offence of the witnesses above, is one against life and body, for which st. 2 of each article also allows a
suspension. Forging a document (KZ FBiH čl. 373 st. 1: "novčanom kaznom ili kaznom zatvora do tri godine"), the witness of the first
module, is named in st. 1 and outside the groups of st. 2, so no such power is given. -/

/-- A person charged with forging a document; the indictment is confirmed, there is no judgment. -/
def forgery (i : Institution) (p : Person) : Situation :=
  ⟨i, p, ⟨false, false, true, 36⟩, .indictmentConfirmed, true, false, false⟩

/-- The conflict of `primary88` for a person charged with forging a document. -/
theorem primary88_forgery : GenuineConflictAt primary88 federal (forgery .primarySchool .employee) :=
  have hs : primary88Scope (forgery .primarySchool .employee) := by simp [primary88Scope, forgery, Stage.afterConfirmation, Offence.listed]
  ⟨collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, forgery]),
    unsettled_of_order_ne (by simp [primary88, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The conflict of `primary115` for a person charged with forging a document. -/
theorem primary115_forgery : GenuineConflictAt primary115 federal (forgery .primarySchool .head) :=
  have hs : primary115Scope (forgery .primarySchool .head) := by simp [primary115Scope, forgery, Stage.afterConfirmation, Offence.listed]
  ⟨collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, forgery]),
    unsettled_of_order_ne (by simp [primary115, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The conflict of `preschool57b` for a person charged with forging a document. -/
theorem preschool57b_forgery : GenuineConflictAt preschool57b federal (forgery .preschool .employee) :=
  have hs : preschool57bScope (forgery .preschool .employee) := by simp [preschool57bScope, forgery, Stage.afterConfirmation, Offence.listed]
  ⟨collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, forgery]),
    unsettled_of_order_ne (by simp [preschool57b, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The conflict of `preschool72a` for a person charged with forging a document. -/
theorem preschool72a_forgery : GenuineConflictAt preschool72a federal (forgery .preschool .head) :=
  have hs : preschool72aScope (forgery .preschool .head) := by simp [preschool72aScope, forgery, Stage.afterConfirmation, Offence.listed]
  ⟨collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, forgery]),
    unsettled_of_order_ne (by simp [preschool72a, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The conflict of `secondary106` for a person charged with forging a document. -/
theorem secondary106_forgery : GenuineConflictAt secondary106 federal (forgery .secondarySchool .employee) :=
  have hs : secondary106Scope (forgery .secondarySchool .employee) := by simp [secondary106Scope, forgery, Stage.afterConfirmation, Offence.listed]
  ⟨collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, forgery]),
    unsettled_of_order_ne (by simp [secondary106, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The conflict of `secondary136` for a person charged with forging a document. -/
theorem secondary136_forgery : GenuineConflictAt secondary136 federal (forgery .secondarySchool .head) :=
  have hs : secondary136Scope (forgery .secondarySchool .head) := by simp [secondary136Scope, forgery, Stage.afterConfirmation, Offence.listed]
  ⟨collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, forgery]),
    unsettled_of_order_ne (by simp [secondary136, federal, cpcSource]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2678CrossCheck
