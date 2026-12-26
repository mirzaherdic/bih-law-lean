import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2674, cross-check (MH-2362)

Second formalization, written without reading `BihLaw.Findings.Bih2674` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2362 and the texts in `corpus/`.

**The texts.**

* Primary schools čl. 122 st. 5: "U slučaju kada je protiv lica iz stava (1) ovog člana potvrđena optužnica za krivična djela za koja se
  odredbama važećeg Krivičnog zakona Federacije Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri mjeseca i više, škola je
  obavezna donijeti odluku o suspenziji tih lica iz nastavnog procesa do okončanja krivičnog postupka." St. 1: "Nosioci rukovodnih pozicija
  u tijelima osnovne škole te nastavno, stručno i drugo osoblje".
* Primary schools čl. 147 st. 1, secondary schools čl. 154 st. 1: the same for the head ('protiv direktora'), for offences of the
  "Krivičnog zakona Bosne i Hercegovine i Krivičnog zakona Federacije Bosne i Hercegovine".
* Preschool čl. 71 st. 2: the same for "Nosioci rukovodnih pozicija u tijelima predškolske ustanove te nastavno, stručno i drugo osoblje"
  (the heading names the head too), for offences of both codes.
* Secondary schools čl. 135 st. 5: FBiH code, "a posebno za krivična djela protiv braka, porodice i mladeži te sve vidove teških krivičnih
  djela, kao i djela za koje se može izreći kazna zatvora u trajanju od tri mjeseca i više".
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
* 'Može izreći … tri mjeseca i više': the ceiling is at least three months. On the stricter reading (the least sentence is three
  months) the witness offence still qualifies, since its least sentence is six months.
* 'Krivičnog zakona Bosne i Hercegovine i Krivičnog zakona Federacije': offences of either code; no offence stands in both.
* Čl. 135 st. 5: 'svi vidovi teških krivičnih djela' adds nothing here, because every such offence carries three months or more.
* Members of the school board have rules of their own (primary čl. 135 st. 9, preschool čl. 62 st. 14, secondary čl. 142 st. 9).
-/

namespace BihLaw.Findings.Bih2674CrossCheck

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

/-- The code that lays down the offence. -/
inductive Code where
  | fbih
  | state
  | other
  deriving Repr, DecidableEq

/-- An offence as the code lays it down. -/
structure Offence where
  code : Code
  /-- an offence against marriage, family and youth (KZ FBiH, chapter XX) -/
  familyAndYouth : Bool
  /-- the ceiling of imprisonment laid down, in months (0 = only a fine) -/
  maxMonths : Nat
  deriving Repr, DecidableEq

inductive Institution where
  | primarySchool
  | preschool
  | secondarySchool
  deriving Repr, DecidableEq

inductive Person where
  | head
  /-- another holder of a leading position ('nosioci rukovodnih pozicija') -/
  | leadingPosition
  /-- teaching, professional and other staff -/
  | staff
  /-- anyone else, a board member included -/
  | otherPerson
  deriving Repr, DecidableEq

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

/-- Čl. 122 st. 5: persons of st. 1; indictment confirmed; offence of the FBiH code; three months or more. -/
def primary122Scope (s : Situation) : Prop :=
  s.institution = .primarySchool ∧ s.person ≠ .otherPerson ∧ s.offence.code = .fbih ∧ 3 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- Čl. 147 st. 1: the head; offence of the BiH or the FBiH code. -/
def primary147Scope (s : Situation) : Prop :=
  s.institution = .primarySchool ∧ s.person = .head ∧ s.offence.code ≠ .other ∧ 3 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- Preschool čl. 71 st. 2: persons of st. 1; offence of either code. -/
def preschool71Scope (s : Situation) : Prop :=
  s.institution = .preschool ∧ s.person ≠ .otherPerson ∧ s.offence.code ≠ .other ∧ 3 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- Secondary čl. 135 st. 5: persons of st. 1; FBiH code; family and youth offences, or three months or more. -/
def secondary135Scope (s : Situation) : Prop :=
  s.institution = .secondarySchool ∧ s.person ≠ .otherPerson ∧ s.offence.code = .fbih ∧
    (s.offence.familyAndYouth = true ∨ 3 ≤ s.offence.maxMonths) ∧ s.stage.afterConfirmation

/-- Secondary čl. 154 st. 1: the head; offence of either code. -/
def secondary154Scope (s : Situation) : Prop :=
  s.institution = .secondarySchool ∧ s.person = .head ∧ s.offence.code ≠ .other ∧ 3 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- One of the cantonal articles of this finding prescribes the restriction for the situation. -/
def cantonalRulePrescribes (s : Situation) : Prop :=
  primary122Scope s ∨ primary147Scope s ∨ preschool71Scope s ∨ secondary135Scope s ∨ secondary154Scope s

/-- Primary schools čl. 122 st. 5: the school must suspend the person until the proceedings end. -/
def primary122 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Unsko-sanski", rank := .law
      act := "Zakon o osnovnom odgoju i obrazovanju"
      gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26"
      article := "čl. 122 st. 5" }
  scope := primary122Scope
  deontic := .duty fun _ c => c.restricted = true

/-- Primary schools čl. 147 st. 1: the school must suspend the head. -/
def primary147 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Unsko-sanski", rank := .law
      act := "Zakon o osnovnom odgoju i obrazovanju"
      gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26"
      article := "čl. 147 st. 1" }
  scope := primary147Scope
  deontic := .duty fun _ c => c.restricted = true

/-- Preschool čl. 71 st. 2: the institution must suspend the person. -/
def preschool71 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Unsko-sanski", rank := .law
      act := "Zakon o predškolskom odgoju i obrazovanju"
      gazette := "Službeni glasnik Unsko-sanskog kantona 5/26"
      article := "čl. 71 st. 2" }
  scope := preschool71Scope
  deontic := .duty fun _ c => c.restricted = true

/-- Secondary schools čl. 135 st. 5: the school must suspend the person. -/
def secondary135 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Unsko-sanski", rank := .law
      act := "Zakon o srednjem obrazovanju"
      gazette := "Službeni glasnik Unsko-sanskog kantona 29/25"
      article := "čl. 135 st. 5" }
  scope := secondary135Scope
  deontic := .duty fun _ c => c.restricted = true

/-- Secondary schools čl. 154 st. 1: the school must suspend the head. -/
def secondary154 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Unsko-sanski", rank := .law
      act := "Zakon o srednjem obrazovanju"
      gazette := "Službeni glasnik Unsko-sanskog kantona 29/25"
      article := "čl. 154 st. 1" }
  scope := secondary154Scope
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

/-- A primary school teacher. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def primary122Witness : Situation :=
  ⟨.primarySchool, .staff, ⟨.fbih, false, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict : GenuineConflict primary122 federal :=
  have hs : primary122Scope primary122Witness := by simp [primary122Scope, primary122Witness, Stage.afterConfirmation]
  ⟨primary122Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, primary122Witness]),
    unsettled_of_order_ne (by simp [primary122, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The head of a primary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def primary147Witness : Situation :=
  ⟨.primarySchool, .head, ⟨.fbih, false, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_primary147 : GenuineConflict primary147 federal :=
  have hs : primary147Scope primary147Witness := by simp [primary147Scope, primary147Witness, Stage.afterConfirmation]
  ⟨primary147Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, primary147Witness]),
    unsettled_of_order_ne (by simp [primary147, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- A preschool teacher. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def preschool71Witness : Situation :=
  ⟨.preschool, .staff, ⟨.fbih, false, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_preschool71 : GenuineConflict preschool71 federal :=
  have hs : preschool71Scope preschool71Witness := by simp [preschool71Scope, preschool71Witness, Stage.afterConfirmation]
  ⟨preschool71Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, preschool71Witness]),
    unsettled_of_order_ne (by simp [preschool71, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- A secondary school teacher. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def secondary135Witness : Situation :=
  ⟨.secondarySchool, .staff, ⟨.fbih, false, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_secondary135 : GenuineConflict secondary135 federal :=
  have hs : secondary135Scope secondary135Witness := by simp [secondary135Scope, secondary135Witness, Stage.afterConfirmation]
  ⟨secondary135Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, secondary135Witness]),
    unsettled_of_order_ne (by simp [secondary135, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- The head of a secondary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def secondary154Witness : Situation :=
  ⟨.secondarySchool, .head, ⟨.fbih, false, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict_secondary154 : GenuineConflict secondary154 federal :=
  have hs : secondary154Scope secondary154Witness := by simp [secondary154Scope, secondary154Witness, Stage.afterConfirmation]
  ⟨secondary154Witness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, secondary154Witness]),
    unsettled_of_order_ne (by simp [secondary154, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- Control: after a first-instance conviction, final or not, čl. 19 lets the restriction exist and nothing collides. -/
theorem no_collision_after_conviction (s : Situation) (h : s.stage = .convictedNotFinal) :
    ¬ Collide primary122 federal s ∧ ¬ Collide primary147 federal s ∧ ¬ Collide preschool71 federal s ∧ ¬ Collide secondary135 federal s ∧ ¬ Collide secondary154 federal s := by
  have hb : mayBegin s := by simp [mayBegin, h]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- Control: for an offence punishable by more than five years čl. 19 lets the restriction begin with the confirmed indictment, so
nothing collides at that stage. -/
theorem no_collision_over_five_years (s : Situation) (h : 60 < s.offence.maxMonths) (ht : s.stage = .indictmentConfirmed) :
    ¬ Collide primary122 federal s ∧ ¬ Collide primary147 federal s ∧ ¬ Collide preschool71 federal s ∧ ¬ Collide secondary135 federal s ∧ ¬ Collide secondary154 federal s := by
  have hb : mayBegin s := by simp [mayBegin, ht, Nat.not_le.mpr h]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

end BihLaw.Findings.Bih2674CrossCheck
