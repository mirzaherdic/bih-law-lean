import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3301, cross-check (MH-2421)

Second formalization, written without reading `BihLaw.Findings.Bih3301` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2421 and the texts in `corpus/`.

**The texts.**

* Čl. 109 st. 10: "Za direktora i pomoćnika direktora/voditelja dijela nastavnog procesa ne može biti imenovano lice protiv kojeg je
  potvrđena optužnica ili izrečena pravosnažna presuda ili mjera za jedno ili više krivičnih djela za koja se odredbama Krivičnog zakona
  Federacije Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri mjeseca i više."
* Čl. 109 st. 14: "Školski odbor obavezan je razriješiti dužnosti direktora i prije isteka mandata zbog dokazanog kršenja zakona ili
  profesionalne nekompetentnosti ili u slučaju nastupanja okolnosti iz st. (8), (9) i (10) ovog člana."
* FBiH Zakon o krivičnom postupku (ZKP) čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje
  određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o
  krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od
  dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna."
* ZKP čl. 1: the law binds the municipal and cantonal courts, the Supreme Court of the Federation, the prosecutor and the other
  participants. Čl. 2 st. 2: before a final judgment a suspect or accused may be limited in rights "samo pod uvjetima koje propisuje
  ovaj zakon".

**Readings.**

* A bar from a post is a restriction of a right: the person may otherwise take part in the public competition and be chosen or stay in
  the post. The canton names the confirmed indictment and not 'pokretanje postupka'; čl. 19 fixes the earliest moment for every rule that ties such a consequence to the
  proceedings. Both are inferences from its words (with ZKP čl. 2 st. 2); on the opposite reading, that a condition of eligibility is no
  consequence of the proceedings, čl. 19 would not govern the case of a candidate.
* 'Može izreći … tri mjeseca i više': the ceiling is at least three months. On the stricter reading (the least sentence is three months) the
  witness offence still qualifies.
* St. 14 speaks only of the head; čl. 113 st. 4 takes over only st. 7 for the assistant, who can be dismissed on the head's request
  (čl. 113 st. 6). So the assistant falls only under st. 10. St. 14 needs the circumstance of st. 10 to arise during the term
  ('nastupanja'); each limb of st. 10 is such a circumstance of its own, so the confirmed indictment is enough.
* 'Kazna zatvora do pet godina' is the ceiling laid down for the offence, five years included; an offence with only a fine has ceiling 0.
* The situations are all before the final end of the proceedings. The article's other limb, the final judgment, is left out: it is no
  consequence of the proceedings having started, and čl. 19 lets it stand.
* 'Restricted' means restricted because of the proceedings. Another ground of the same act that has nothing to do with them is not modelled.
-/

namespace BihLaw.Findings.Bih3301CrossCheck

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

inductive Position where
  /-- the appointment as head or assistant head (leader of a part of teaching) is being decided -/
  | toBeAppointed
  /-- serving as head -/
  | servingHead
  /-- serving as assistant head -/
  | servingAssistant
  | otherPosition
  deriving Repr, DecidableEq

/-- A person against whom criminal proceedings run. -/
structure Situation where
  /-- a primary or secondary school in Kanton Sarajevo (čl. 1) -/
  schoolUnderAct : Bool
  position : Position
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
  /-- the person is refused the appointment, or dismissed as head, because of the criminal proceedings -/
  restricted : Bool
  deriving Repr, DecidableEq

/-- Čl. 109 st. 10: to be appointed head or assistant head; indictment confirmed; an offence of the FBiH code; three months or more. -/
def bar109_10Scope (s : Situation) : Prop :=
  s.schoolUnderAct = true ∧ s.position = .toBeAppointed ∧ s.offence.code = .fbih ∧ 3 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- Čl. 109 st. 14 with st. 10: a serving head; indictment confirmed; an offence of the FBiH code; three months or more. -/
def dismissal109_14Scope (s : Situation) : Prop :=
  s.schoolUnderAct = true ∧ s.position = .servingHead ∧ s.offence.code = .fbih ∧ 3 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- One of the cantonal articles of this finding prescribes the restriction for the situation. -/
def cantonalRulePrescribes (s : Situation) : Prop :=
  bar109_10Scope s ∨ dismissal109_14Scope s

/-- Čl. 109 st. 10: the person may not be appointed. -/
def bar109_10 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Sarajevo", rank := .law
      act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
      gazette := "Službene novine Kantona Sarajevo 27/24"
      article := "čl. 109 st. 10" }
  scope := bar109_10Scope
  deontic := .duty fun _ c => c.restricted = true

/-- Čl. 109 st. 14: the board must dismiss the head before the term ends. -/
def dismissal109_14 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Sarajevo", rank := .law
      act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
      gazette := "Službene novine Kantona Sarajevo 27/24"
      article := "čl. 109 st. 14" }
  scope := dismissal109_14Scope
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

/-- A candidate for head of a school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def bar109_10Witness : Situation :=
  ⟨true, .toBeAppointed, ⟨.fbih, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 109 st. 10, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. -/
theorem conflict : GenuineConflict bar109_10 federal :=
  have hs : bar109_10Scope bar109_10Witness := by simp [bar109_10Scope, bar109_10Witness, Stage.afterConfirmation]
  ⟨bar109_10Witness, genuine_of_early rfl rfl (fun h => h) (Norm.applies_of_no_exceptions rfl hs) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, bar109_10Witness])⟩

/-- A serving head of a school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def dismissal109_14Witness : Situation :=
  ⟨true, .servingHead, ⟨.fbih, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 109 st. 14, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. -/
theorem conflict_dismissal109_14 : GenuineConflict dismissal109_14 federal :=
  have hs : dismissal109_14Scope dismissal109_14Witness := by simp [dismissal109_14Scope, dismissal109_14Witness, Stage.afterConfirmation]
  ⟨dismissal109_14Witness, genuine_of_early rfl rfl (fun h => h) (Norm.applies_of_no_exceptions rfl hs) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, dismissal109_14Witness])⟩

/-- Control: after a first-instance conviction, final or not, čl. 19 lets the restriction exist and nothing collides. -/
theorem no_collision_after_conviction (s : Situation) (h : s.stage = .convictedNotFinal) :
    ¬ Collide bar109_10 federal s ∧ ¬ Collide dismissal109_14 federal s := by
  have hb : mayBegin s := by simp [mayBegin, h, Stage.afterConfirmation]
  refine ⟨?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- Control: for an offence punishable by more than five years čl. 19 lets the restriction begin with the confirmed indictment. -/
theorem no_collision_over_five_years (s : Situation) (h : 60 < s.offence.maxMonths) (ht : s.stage = .indictmentConfirmed) :
    ¬ Collide bar109_10 federal s ∧ ¬ Collide dismissal109_14 federal s := by
  have hb : mayBegin s := by simp [mayBegin, ht, Nat.not_le.mpr h, Stage.afterConfirmation]
  refine ⟨?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

end BihLaw.Findings.Bih3301CrossCheck
