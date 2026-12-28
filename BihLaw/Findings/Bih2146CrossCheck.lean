import BihLaw.Defeasible

/-!
# BIH-2146, cross-check (MH-1926)

A police officer of Unsko-sanski kanton is prosecuted for an offence punishable by up to five years. The cantonal law orders
the suspension within 24 hours of learning that proceedings were started or the indictment confirmed; the Federation's law
on criminal procedure lets such consequences begin only with the convicting judgment.

Written from the claim and the articles in `corpus/`, before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih2146CrossCheck

/-- Why an officer is suspended. -/
inductive Ground where
  /-- Because criminal proceedings run: started, or the indictment confirmed. -/
  | proceedings
  /-- On any other ground of the article (custody, a prohibition measure, a power to suspend). -/
  | other
  deriving DecidableEq

/-- One officer of the canton's police at one moment. -/
structure Situation where
  /-- Criminal proceedings against the officer were started ('pokrenut krivični postupak'). -/
  proceedingsStarted : Bool
  /-- An indictment against the officer was confirmed ('potvrđena optužnica'). -/
  indictmentConfirmed : Bool
  /-- Custody was ordered ('određen pritvor', the third case of st. 1). -/
  custodyOrdered : Bool
  /-- A power to suspend under st. 2 (disciplinary proceedings) or st. 3 (suspicion and harm to the service) exists. -/
  discretionaryGround : Bool
  /-- Full hours since the police body learned of the proceedings. -/
  hoursSinceLearned : Nat
  /-- The proceedings are conducted under the Federation's law, before its courts (čl. 1). -/
  underFederationProcedure : Bool
  /-- The highest prison term laid down for the offence, in months. -/
  maxPrisonMonths : Nat
  /-- A fine is laid down as the main penalty. -/
  fineAsMainPenalty : Bool
  /-- A convicting judgment has been given, final or not. -/
  convictingJudgment : Bool
  /-- The criminal procedure law itself sets another moment for the consequence. -/
  procedureLawProvidesOtherwise : Bool

/-- 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom'. -/
def Situation.lesserOffence (s : Situation) : Prop :=
  s.maxPrisonMonths ≤ 60 ∨ s.fineAsMainPenalty = true

/-- Another ground of čl. 114 exists: custody (st. 1) or a power of st. 2 or 3. -/
def Situation.otherGround (s : Situation) : Prop :=
  s.custodyOrdered = true ∨ s.discretionaryGround = true

/-- Whether the officer is suspended, and on which ground. -/
structure Conduct where
  suspended : Option Ground

def policeSource : Source where
  jurisdiction := .canton "Unsko-sanski"
  rank := .law
  act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
  gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
  article := "čl. 114 st. 1"

def zkpSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
  article := "čl. 19"

/-- Zakon o policijskim službenicima USK, čl. 114 st. 1: 'Policijski službenik će biti suspendiran iz policijskog organa
ako je protiv njega pokrenut krivični postupak, odnosno ako je protiv njega potvrđena optužnica ili ako mu je određen
pritvor i to u roku od 24 sata od momenta saznanja za postojanje navedenih okolnosti.'

Conditions encoded: proceedings started or indictment confirmed, whatever the offence, and the 24 hours run out (before
that the body may still wait). Custody is another ground (`otherGround`). The director decides on a written proposal of
the head of the unit (st. 4): a step inside the police body, no condition of the duty. The suspension limits rights:
70 or 85 per cent of the pay (čl. 115), no weapon, badge or uniform (čl. 114a). -/
def suspension : Norm Situation Conduct where
  source := policeSource
  scope s := (s.proceedingsStarted = true ∨ s.indictmentConfirmed = true) ∧ 24 ≤ s.hoursSinceLearned
  deontic := .duty fun s c =>
    c.suspended = some .proceedings ∨ (s.otherGround ∧ c.suspended = some .other)

/-- Zakon o krivičnom postupku FBiH, čl. 19: 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu
ograničenje određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice.
Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove
posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna.'

Conditions encoded: proceedings under this law, before the courts of the Federation (čl. 1); an offence of the second
sentence, by the highest prison term laid down or with a fine as the main penalty; no convicting judgment given yet. What
it forbids then: the consequence of the proceedings taking effect. A suspension on another ground is not such a
consequence. 'Kad je propisano' names no source, so a cantonal law is included. The saving
clause ('ako ovim zakonom nije drugačije određeno') is an exception; no such rule on suspension was found in the law. -/
def zkp19 : Norm Situation Conduct where
  source := zkpSource
  scope s := s.underFederationProcedure = true ∧ s.lesserOffence ∧ s.convictingJudgment = false
  exceptions := [⟨zkpSource, fun s => s.procedureLawProvidesOtherwise = true⟩]
  deontic := .duty fun _ c => c.suspended ≠ some .proceedings

/-- An officer at liberty whose indictment has been confirmed for offering a gift so that an official does what he must
do anyway (Krivični zakon FBiH čl. 381 st. 2: 'novčanom kaznom ili kaznom zatvora do tri godine').
The police body has known for a day, no other ground to suspend exists, and no judgment has been given. The duty of čl. 114
st. 1 is due, and the offence is one of the second sentence of čl. 19. -/
def witness : Situation where
  proceedingsStarted := true
  indictmentConfirmed := true
  custodyOrdered := false
  discretionaryGround := false
  hoursSinceLearned := 24
  underFederationProcedure := true
  maxPrisonMonths := 36
  fineAsMainPenalty := true
  convictingJudgment := false
  procedureLawProvidesOtherwise := false

/-- Two legal orders, and neither article gives way to the other. -/
theorem unsettled : ¬ Settled suspension zkp19 ∧ ¬ Settled zkp19 suspension :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- In the witness situation the cantonal law orders the suspension because of the proceedings, the only ground there is,
and čl. 19 lets that consequence begin only with a convicting judgment. -/
theorem conflict : GenuineConflict suspension zkp19 := by
  refine ⟨witness, ⟨⟨⟨Or.inl rfl, by decide⟩, ?_⟩, ⟨⟨rfl, Or.inl (by decide), rfl⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he; cases he
  · intro e he hs
    simp [zkp19] at he
    subst he
    simp [witness] at hs
  · intro c hc
    rcases hc.1 with h | h
    · exact hc.2 h
    · simp [Situation.otherGround, witness] at h

/-- Control: where another ground of the article exists too, suspending on it honours both. -/
theorem no_collision_with_other_ground (s : Situation) (h : s.otherGround) : ¬ Collide suspension zkp19 s :=
  fun hc => hc.2.2 ⟨some .other⟩ ⟨Or.inr ⟨h, rfl⟩, by simp⟩

/-- Control: once a convicting judgment is given, čl. 19 no longer stands against the suspension. -/
theorem no_collision_after_judgment (s : Situation) (h : s.convictingJudgment = true) :
    ¬ Collide suspension zkp19 s := by
  intro hc
  have := hc.2.1.1.2.2
  rw [h] at this
  cases this

/-- Control: for a graver offence (over five years and no fine as main penalty) the second sentence does not apply. -/
theorem no_collision_for_graver_offence (s : Situation) (h : 60 < s.maxPrisonMonths)
    (hf : s.fineAsMainPenalty = false) : ¬ Collide suspension zkp19 s := by
  intro hc
  rcases hc.2.1.1.2.1 with h' | h'
  · omega
  · rw [hf] at h'; cases h'

end BihLaw.Findings.Bih2146CrossCheck
