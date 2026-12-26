import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2676, cross-check (MH-2362)

Second formalization, written without reading `BihLaw.Findings.Bih2676` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2362 and the texts in `corpus/`.

**The texts.**

* Canton čl. 105 st. 1: "Nosioci funkcija u organima škole i radnici škole imaju naglašenu društvenu odgovornost." St. 3: "U slučaju kada je
  protiv lica iz stava (1) ovog člana potvrđena optužnica za krivična djela za koja se odredbama Krivičnog zakona Federacije Bosne i
  Hercegovine (…) može izreći kazna zatvora u trajanju od šest mjeseci i više, škola je obavezna donijeti odluku o suspenziji tih lica iz
  nastavnog procesa do okončanja krivičnog postupka."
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
* 'Može izreći … šest mjeseci i više': the ceiling is at least six months. On the stricter reading (the least sentence is six
  months) the witness offence still qualifies.
-/

namespace BihLaw.Findings.Bih2676CrossCheck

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
  /-- the ceiling of imprisonment laid down, in months (0 = only a fine) -/
  maxMonths : Nat
  deriving Repr, DecidableEq

inductive Person where
  /-- a holder of a function in a body of the school -/
  | officeHolder
  /-- a worker of the school -/
  | worker
  | otherPerson
  deriving Repr, DecidableEq

/-- A person against whom criminal proceedings run. -/
structure Situation where
  /-- a primary or secondary school in Kanton Sarajevo (čl. 1) -/
  schoolUnderAct : Bool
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
  /-- the person is suspended from teaching because of the criminal proceedings -/
  restricted : Bool
  deriving Repr, DecidableEq

/-- Čl. 105 st. 3: persons of st. 1; indictment confirmed; offence of the FBiH code; six months or more. -/
def cantonalScope (s : Situation) : Prop :=
  s.schoolUnderAct = true ∧ s.person ≠ .otherPerson ∧ s.offence.code = .fbih ∧ 6 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- One of the cantonal articles of this finding prescribes the restriction for the situation. -/
def cantonalRulePrescribes (s : Situation) : Prop :=
  cantonalScope s

/-- Čl. 105 st. 3: the school must suspend the person from teaching until the proceedings end. -/
def cantonal : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Sarajevo", rank := .law
      act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
      gazette := "Službene novine Kantona Sarajevo 27/24"
      article := "čl. 105 st. 3" }
  scope := cantonalScope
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

/-- A school teacher. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def cantonalWitness : Situation :=
  ⟨true, .worker, ⟨.fbih, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of the cantonal article, so the institution must suspend now. The offence carries at most five years and
there is no convicting judgment, so čl. 19 lets no consequence begin yet. The two laws belong to different legal orders and neither yields. -/
theorem conflict : GenuineConflict cantonal federal :=
  have hs : cantonalScope cantonalWitness := by simp [cantonalScope, cantonalWitness, Stage.afterConfirmation]
  ⟨cantonalWitness,
    collide_of_early rfl (Norm.applies_of_no_exceptions rfl hs)
      (federal_applies rfl (by simp only [cantonalRulePrescribes]; simp [hs]) rfl) (by simp [mayBegin, cantonalWitness]),
    unsettled_of_order_ne (by simp [cantonal, federal, cpcSource]) (fun h => h) (fun h => h)⟩

/-- Control: after a first-instance conviction, final or not, čl. 19 lets the restriction exist and nothing collides. -/
theorem no_collision_after_conviction (s : Situation) (h : s.stage = .convictedNotFinal) :
    ¬ Collide cantonal federal s := by
  have hb : mayBegin s := by simp [mayBegin, h]
  exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- Control: for an offence punishable by more than five years čl. 19 lets the restriction begin with the confirmed indictment, so
nothing collides at that stage. -/
theorem no_collision_over_five_years (s : Situation) (h : 60 < s.offence.maxMonths) (ht : s.stage = .indictmentConfirmed) :
    ¬ Collide cantonal federal s := by
  have hb : mayBegin s := by simp [mayBegin, ht, Nat.not_le.mpr h]
  exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

end BihLaw.Findings.Bih2676CrossCheck
