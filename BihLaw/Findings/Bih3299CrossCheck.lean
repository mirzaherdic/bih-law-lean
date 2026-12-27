import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3299, cross-check (MH-2421)

Second formalization, written without reading `BihLaw.Findings.Bih3299` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2421 and the texts in `corpus/`.

**The texts.**

* Primary schools čl. 138 st. 12: "Dužnost direktora i vršioca dužnosti direktora ne može vršiti lice: … c) protiv kojeg je potvrđena
  optužnica ili izrečena pravosnažna presuda ili mjera za jedno ili više krivičnih djela za koja se odredbama važećeg Krivičnog zakona
  Bosne i Hercegovine i Krivičnog zakona Federacije Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri mjeseca i više."
* Secondary schools čl. 145 st. 12 tač. c: the same, with 'osuđujuća pravosnažna presuda'.
* The board appoints the head and the acting head (čl. 138 and 145 st. 2, 4, 9), the minister an acting head where it does not (st. 10).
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
* The words bar performing the duty, so they reach a person in the post as well as a candidate. For a serving head the acts also have a
  suspension of their own (čl. 147, 154); the witnesses are candidates.
* 'Krivičnog zakona Bosne i Hercegovine i Krivičnog zakona Federacije': an offence of either code; no offence is laid down by both at once.
* 'Kazna zatvora do pet godina' is the ceiling laid down for the offence, five years included; an offence with only a fine has ceiling 0.
* The situations are all before the final end of the proceedings. The article's other limb, the final judgment, is left out: it is no
  consequence of the proceedings having started, and čl. 19 lets it stand.
* 'Restricted' means restricted because of the proceedings. Another ground of the same act that has nothing to do with them is not modelled.
-/

namespace BihLaw.Findings.Bih3299CrossCheck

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

inductive Post where
  /-- a candidate for head or acting head -/
  | candidate
  /-- the person is head or acting head -/
  | inOffice
  | otherPost
  deriving Repr, DecidableEq

/-- A person against whom criminal proceedings run. -/
structure Situation where
  school : School
  post : Post
  offence : Offence
  stage : Stage
  /-- the proceedings run before a court or prosecutor bound by the FBiH ZKP (čl. 1), not before the Court of BiH -/
  underFbihCpc : Bool
  /-- another rule prescribes a restriction for the proceedings -/
  otherRulePrescribes : Bool
  /-- the ZKP itself sets another moment ('ako ovim zakonom nije drugačije određeno') -/
  cpcProvidesOtherwise : Bool
  deriving Repr, DecidableEq

/-- What the school board or the minister does. -/
structure Conduct where
  /-- the person is kept from the duty of head or acting head because of the criminal proceedings -/
  restricted : Bool
  deriving Repr, DecidableEq

/-- čl. 138 st. 12 tač. c: head or acting head, or a candidate for it, of a primary school; indictment confirmed; an offence of the state or FBiH code; three months or more. -/
def primary138Scope (s : Situation) : Prop :=
  s.school = .primary ∧ s.post ≠ .otherPost ∧ (s.offence.code = .fbih ∨ s.offence.code = .state) ∧ 3 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- čl. 145 st. 12 tač. c: head or acting head, or a candidate for it, of a secondary school; indictment confirmed; an offence of the state or FBiH code; three months or more. -/
def secondary145Scope (s : Situation) : Prop :=
  s.school = .secondary ∧ s.post ≠ .otherPost ∧ (s.offence.code = .fbih ∨ s.offence.code = .state) ∧ 3 ≤ s.offence.maxMonths ∧
    s.stage.afterConfirmation

/-- One of the cantonal articles of this finding prescribes the restriction for the situation. -/
def cantonalRulePrescribes (s : Situation) : Prop :=
  primary138Scope s ∨ secondary145Scope s

/-- čl. 138 st. 12 tač. c: the person may not perform the duty of head or acting head, so whoever appoints must keep the person from it. -/
def primary138 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Unsko-sanski", rank := .law
      act := "Zakon o osnovnom odgoju i obrazovanju"
      gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26"
      article := "čl. 138 st. 12 tač. c" }
  scope := primary138Scope
  deontic := .duty fun _ c => c.restricted = true

/-- čl. 145 st. 12 tač. c: the person may not perform the duty of head or acting head, so whoever appoints must keep the person from it. -/
def secondary145 : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Unsko-sanski", rank := .law
      act := "Zakon o srednjem obrazovanju"
      gazette := "Službeni glasnik Unsko-sanskog kantona 29/25"
      article := "čl. 145 st. 12 tač. c" }
  scope := secondary145Scope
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
    (hj : n.source.jurisdiction = .canton "Unsko-sanski") (hy : ¬ n.yields cpcSource) (hn : n.applies s)
    (hc : s.underFbihCpc = true) (hr : cantonalRulePrescribes s) (hx : s.cpcProvidesOtherwise = false) (he : ¬ mayBegin s) :
    GenuineConflictAt n (federal) s := by
  refine ⟨⟨hn, ⟨⟨hc, Or.inl hr⟩, by simp [federal, hx]⟩, ?_⟩,
    unsettled_of_order_ne (by rw [hj]; simp [federal, cpcSource]) hy (fun h => h)⟩
  rw [hd]
  intro c h
  exact he (h.2 h.1)

/-- A candidate for head of a primary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def primary138Witness : Situation :=
  ⟨.primary, .candidate, ⟨.fbih, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 138 st. 12 tač. c, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. -/
theorem conflict : GenuineConflict primary138 federal :=
  have hs : primary138Scope primary138Witness := by simp [primary138Scope, primary138Witness, Stage.afterConfirmation]
  ⟨primary138Witness, genuine_of_early rfl rfl (fun h => h) (Norm.applies_of_no_exceptions rfl hs) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, primary138Witness])⟩

/-- A candidate for head of a secondary school. Serious bodily injury (KZ FBiH čl. 172 st. 1: "kaznom zatvora od šest mjeseci do pet godina"); the indictment is confirmed, there is no judgment. -/
def secondary145Witness : Situation :=
  ⟨.secondary, .candidate, ⟨.fbih, 60⟩, .indictmentConfirmed, true, false, false⟩

/-- The witness meets every condition of čl. 145 st. 12 tač. c, so the restriction is due now. The offence carries at most five years and there is no
convicting judgment, so čl. 19 lets no consequence begin yet. -/
theorem conflict_secondary145 : GenuineConflict secondary145 federal :=
  have hs : secondary145Scope secondary145Witness := by simp [secondary145Scope, secondary145Witness, Stage.afterConfirmation]
  ⟨secondary145Witness, genuine_of_early rfl rfl (fun h => h) (Norm.applies_of_no_exceptions rfl hs) rfl
    (by simp only [cantonalRulePrescribes]; simp [hs]) rfl (by simp [mayBegin, secondary145Witness])⟩

/-- Control: after a first-instance conviction, final or not, čl. 19 lets the restriction exist and nothing collides. -/
theorem no_collision_after_conviction (s : Situation) (h : s.stage = .convictedNotFinal) :
    ¬ Collide primary138 federal s ∧ ¬ Collide secondary145 federal s := by
  have hb : mayBegin s := by simp [mayBegin, h, Stage.afterConfirmation]
  refine ⟨?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

/-- Control: for an offence punishable by more than five years čl. 19 lets the restriction begin with the confirmed indictment. -/
theorem no_collision_over_five_years (s : Situation) (h : 60 < s.offence.maxMonths) (ht : s.stage = .indictmentConfirmed) :
    ¬ Collide primary138 federal s ∧ ¬ Collide secondary145 federal s := by
  have hb : mayBegin s := by simp [mayBegin, ht, Nat.not_le.mpr h, Stage.afterConfirmation]
  refine ⟨?_, ?_⟩ <;>
    exact fun hc => hc.2.2 ⟨true⟩ ⟨rfl, fun _ => hb⟩

end BihLaw.Findings.Bih3299CrossCheck
