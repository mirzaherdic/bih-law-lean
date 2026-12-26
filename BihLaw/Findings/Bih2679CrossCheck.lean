import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2679, cross-check (MH-2362)

Second formalization, written without reading `BihLaw.Findings.Bih2679` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2362 and the texts in `corpus/`.

**The texts.**

* Primary schools čl. 115 st. 11: "Ако је за неко од кривичних дјела из члана 87. став (1) овог закона потврђена оптужница или донесена
  наредба о спровођењу истраге против вршиоца дужности директора, школски одбор дужан је истог првог наредног дана разријешити са
  функције вршиоца дужности директора и на ту функцију именовати друго лице."
* Secondary schools čl. 136 st. 11: the same, for the offences of čl. 105 st. 1, 'неодложно'.
* Primary čl. 87 st. 1, secondary čl. 105 st. 1: offences "против уставног поретка, против човјечности и међународног права, против живота
  и тијела, против сполне слободе и морала, против брака и породице, против здравља људи, против јавног реда и правног промета,
  подмићивања или против службене или друге одговорне функције".
* Preschool čl. 72a st. 11: "Ako je za neko od kaznenih djela iz stavka (1) ovog članka potvrđena optužnica, određen pritvor ili donesena
  naredba o sprovođenju istrage protiv vršitelja dužnosti ravnatelja, upravni odbor dužan je istog prvog narednog dana razriješiti".
  St. 1: bribery and official duty, sexual freedom and morality, other offences over five years, and a list of named offences.
* FBiH Zakon o krivičnom postupku (ZKP) čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje
  određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o
  krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od
  dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna."
* ZKP čl. 1: the law binds the municipal and cantonal courts, the Supreme Court of the Federation, the prosecutor and the other
  participants. Čl. 2 st. 2: before a final judgment a suspect or accused may be limited in rights "samo pod uvjetima koje propisuje
  ovaj zakon".

**Readings.**

* Dismissal from the function of acting head takes away a function with all the rights and duties of the head (primary čl. 110 st. 2) and is
  tied to the criminal proceedings, so it is a restriction of rights in the sense of čl. 19. The canton names the ordered
  investigation and the confirmed indictment, not 'pokretanje postupka'; čl. 19 fixes the earliest moment for every such rule. Inferences
  from its words.
* 'Kazna zatvora do pet godina' is the ceiling laid down for the offence, five years included; an offence with only a fine has ceiling 0.
* While only an investigation runs, čl. 19 lets no consequence begin, whatever the penalty (`primary115_investigation_any_penalty` and its two siblings).
* The reference of the school laws to čl. 87 (105) st. 1 takes over the groups of offences listed there, not the final conviction that
  paragraph asks for: st. 11 has its own stage. Čl. 87 (105) also leaves out rehabilitated persons, which cannot matter before a judgment.
* The duty must be met on the next day (primary, preschool) or without delay (secondary); the situations are after that day.
* The situation type holds cases at liberty; detention, a further ground in the preschool law, is a measure of its own and is left out.
-/

namespace BihLaw.Findings.Bih2679CrossCheck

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

/-- The groups (chapters) of offences the articles name. -/
inductive Chapter where
  | constitutionalOrder
  | humanityAndInternationalLaw
  | lifeAndBody
  | sexualFreedomAndMorality
  | marriageAndFamily
  | health
  | publicOrderAndLegalTransactions
  | briberyAndOfficialDuty
  | otherChapter
  deriving Repr, DecidableEq

/-- An offence as the criminal code lays it down. -/
structure Offence where
  chapter : Chapter
  /-- named in preschool čl. 72a st. 1, from 'Izazivanje nacionalne, rasne i vjerske mržnje' to 'Posebni slučajevi krivotvorenja isprave' -/
  named : Bool
  /-- the ceiling of imprisonment laid down, in months (0 = only a fine) -/
  maxMonths : Nat
  deriving Repr, DecidableEq

/-- Primary čl. 87 st. 1 and secondary čl. 105 st. 1: an offence of one of the eight groups, for which prison can be imposed. -/
def Offence.ofSchoolLaws (o : Offence) : Prop := o.chapter ≠ .otherChapter ∧ 0 < o.maxMonths

/-- Preschool čl. 72a st. 1. -/
def Offence.ofPreschoolLaw (o : Offence) : Prop :=
  o.chapter = .briberyAndOfficialDuty ∨ o.chapter = .sexualFreedomAndMorality ∨ 60 < o.maxMonths ∨ o.named = true

/-- A person against whom an investigation has been ordered, on or after the day by which the board must act. -/
structure Situation where
  institution : Institution
  /-- the person was appointed acting head ('вршилац дужности директора') -/
  actingHead : Bool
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
  /-- the acting head is dismissed because of the criminal proceedings -/
  restricted : Bool
  deriving Repr, DecidableEq

/-- Primary čl. 115 st. 11: an acting head; investigation ordered or indictment confirmed; an offence of čl. 87 st. 1. -/
def primary115Scope (s : Situation) : Prop :=
  s.institution = .primarySchool ∧ s.actingHead = true ∧ s.offence.ofSchoolLaws ∧
    (s.stage = .investigationOrdered ∨ s.stage.afterConfirmation)

/-- Preschool čl. 72a st. 11: the same for an offence of st. 1 of that article. -/
def preschool72aScope (s : Situation) : Prop :=
  s.institution = .preschool ∧ s.actingHead = true ∧ s.offence.ofPreschoolLaw ∧
    (s.stage = .investigationOrdered ∨ s.stage.afterConfirmation)

/-- Secondary čl. 136 st. 11: the same for an offence of čl. 105 st. 1. -/
def secondary136Scope (s : Situation) : Prop :=
  s.institution = .secondarySchool ∧ s.actingHead = true ∧ s.offence.ofSchoolLaws ∧
    (s.stage = .investigationOrdered ∨ s.stage.afterConfirmation)

/-- One of the cantonal articles of this finding prescribes the restriction for the situation. -/
def cantonalRulePrescribes (s : Situation) : Prop :=
  primary115Scope s ∨ preschool72aScope s ∨ secondary136Scope s

/-- Primary čl. 115 st. 11: the board must dismiss the acting head. -/
def primary115 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о основном одгоју и образовању"
      gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25"
      article := "čl. 115 st. 11" }
  scope := primary115Scope
  deontic := .duty fun _ c => c.restricted = true

/-- Preschool čl. 72a st. 11: the board must dismiss the acting head. -/
def preschool72a : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о предшколском одгоју и образовању"
      gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25"
      article := "čl. 72a st. 11" }
  scope := preschool72aScope
  deontic := .duty fun _ c => c.restricted = true

/-- Secondary čl. 136 st. 11: the board must dismiss the acting head. -/
def secondary136 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о средњем образовању и одгоју"
      gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25"
      article := "čl. 136 st. 11" }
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

/-- The acting head of a primary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"), an offence against life and body, named in preschool čl. 72a st. 1; the indictment is confirmed, there is no judgment. -/
def primary115Witness : Situation :=
  ⟨.primarySchool, true, ⟨.lifeAndBody, true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the board must dismiss now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict : GenuineConflict primary115 federal :=
  have hs : primary115Scope primary115Witness := by simp [primary115Scope, primary115Witness, Stage.afterConfirmation, Offence.ofSchoolLaws, Offence.ofPreschoolLaw]
  ⟨primary115Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, primary115Witness]),
    unsettled_of_order_ne (by simp [primary115, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The acting head of a preschool institution. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"), an offence against life and body, named in preschool čl. 72a st. 1; the indictment is confirmed, there is no judgment. -/
def preschool72aWitness : Situation :=
  ⟨.preschool, true, ⟨.lifeAndBody, true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the board must dismiss now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_preschool72a : GenuineConflict preschool72a federal :=
  have hs : preschool72aScope preschool72aWitness := by simp [preschool72aScope, preschool72aWitness, Stage.afterConfirmation, Offence.ofSchoolLaws, Offence.ofPreschoolLaw]
  ⟨preschool72aWitness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, preschool72aWitness]),
    unsettled_of_order_ne (by simp [preschool72a, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The acting head of a secondary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"), an offence against life and body, named in preschool čl. 72a st. 1; the indictment is confirmed, there is no judgment. -/
def secondary136Witness : Situation :=
  ⟨.secondarySchool, true, ⟨.lifeAndBody, true, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the board must dismiss now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_secondary136 : GenuineConflict secondary136 federal :=
  have hs : secondary136Scope secondary136Witness := by simp [secondary136Scope, secondary136Witness, Stage.afterConfirmation, Offence.ofSchoolLaws, Offence.ofPreschoolLaw]
  ⟨secondary136Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, secondary136Witness]),
    unsettled_of_order_ne (by simp [secondary136, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- Control: after a first-instance conviction, final or not, čl. 19 lets the restriction exist and nothing collides. -/
theorem no_collision_after_conviction (s : Situation) (h : s.stage = .convictedNotFinal) :
    ¬ Collide primary115 federal s ∧ ¬ Collide preschool72a federal s ∧ ¬ Collide secondary136 federal s := by
  have hb : mayBegin s := by simp [mayBegin, h]
  refine ⟨?_, ?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- Control: for an offence punishable by more than five years čl. 19 lets the restriction begin with the confirmed indictment, so
nothing collides at that stage. -/
theorem no_collision_over_five_years (s : Situation) (h : 60 < s.offence.maxMonths) (ht : s.stage = .indictmentConfirmed) :
    ¬ Collide primary115 federal s ∧ ¬ Collide preschool72a federal s ∧ ¬ Collide secondary136 federal s := by
  have hb : mayBegin s := by simp [mayBegin, ht, Nat.not_le.mpr h]
  refine ⟨?_, ?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- The same for every listed offence, whatever its penalty, while only an investigation has been ordered: čl. 19 lets no consequence
begin before the indictment is confirmed. -/
theorem primary115_investigation_any_penalty (s : Situation) (h : primary115Scope s) (ht : s.stage = .investigationOrdered)
    (hc : s.underFbihCpc = true) (hx : s.cpcProvidesOtherwise = false) : GenuineConflictAt primary115 federal s :=
  ⟨collide_of_early rfl (Norm.applies_of_no_exceptions rfl h)
      (federal_applies hc (by simp only [cantonalRulePrescribes]; simp [h]) hx) (by simp [mayBegin, ht]),
    unsettled_of_order_ne (by simp [primary115, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The same for every listed offence, whatever its penalty, while only an investigation has been ordered: čl. 19 lets no consequence
begin before the indictment is confirmed. -/
theorem preschool72a_investigation_any_penalty (s : Situation) (h : preschool72aScope s) (ht : s.stage = .investigationOrdered)
    (hc : s.underFbihCpc = true) (hx : s.cpcProvidesOtherwise = false) : GenuineConflictAt preschool72a federal s :=
  ⟨collide_of_early rfl (Norm.applies_of_no_exceptions rfl h)
      (federal_applies hc (by simp only [cantonalRulePrescribes]; simp [h]) hx) (by simp [mayBegin, ht]),
    unsettled_of_order_ne (by simp [preschool72a, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The same for every listed offence, whatever its penalty, while only an investigation has been ordered: čl. 19 lets no consequence
begin before the indictment is confirmed. -/
theorem secondary136_investigation_any_penalty (s : Situation) (h : secondary136Scope s) (ht : s.stage = .investigationOrdered)
    (hc : s.underFbihCpc = true) (hx : s.cpcProvidesOtherwise = false) : GenuineConflictAt secondary136 federal s :=
  ⟨collide_of_early rfl (Norm.applies_of_no_exceptions rfl h)
      (federal_applies hc (by simp only [cantonalRulePrescribes]; simp [h]) hx) (by simp [mayBegin, ht]),
    unsettled_of_order_ne (by simp [secondary136, federal, cpcSource]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2679CrossCheck
