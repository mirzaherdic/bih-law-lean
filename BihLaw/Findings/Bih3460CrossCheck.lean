import BihLaw.Defeasible

/-!
# BIH-3460, cross-check (MH-2515): notary removed from service when the indictment is filed

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Conduct (`Bool`): the notary (or other person) is under the restriction **because of** the criminal proceedings. The other grounds of čl. 124 st. 2
(detention, serving a sentence of up to six months), of st. 1 and of čl. 34 are separate ('ili') and are not meant.
-/

namespace BihLaw.Findings.Bih3460CrossCheck

inductive Penalty where
  /-- 'propisana kazna zatvora': the highest prescribed term, in years -/
  | prison (maxYears : Nat)
  /-- 'novčana kazna kao glavna kazna' -/
  | fine
  deriving Repr, DecidableEq

structure Case where
  notary : Bool
  /-- 'krivično djelo počinjeno s umišljajem' -/
  intentional : Bool
  investigationOpened : Bool
  /-- 'podignuta optužnica': sent to the judge (law on criminal procedure čl. 241), not yet confirmed (čl. 243) -/
  indictmentFiled : Bool
  indictmentConfirmed : Bool
  /-- 'donesena osuđujuća presuda', final or not -/
  convicted : Bool
  penalty : Penalty
  /-- Another law ties a restriction of this person's rights to the opening of the proceedings. -/
  otherRestriction : Bool
  /-- The law on criminal procedure itself sets another moment for the restriction. -/
  procedureLawOtherwise : Bool
  deriving Repr

def notaryLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o notarima"
    gazette := "Službene novine Federacije BiH 45/02, 30/16 (presuda Ustavnog suda FBiH)", article := "čl. 124 st. 2" }

def procedureLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := "čl. 19" }

/-- Čl. 124 st. 2, first ground: 'Notar će biti privremeno udaljen iz službe ako je protiv njega podignuta optužnica … zbog krivičnog djela
počinjenog s umišljajem'. An order, also to the disciplinary panel that decides (st. 3); the power of st. 1 is a different one. In force on the eighth
day after 20. 9. 2002 (čl. 135). -/
def removal : Norm Case Bool :=
  { source := notaryLaw, enacted := 20020928
    scope := fun s => s.notary = true ∧ s.intentional = true ∧ s.indictmentFiled = true
    deontic := .duty fun _ c => c = true }

/-- When čl. 19 lets the consequence begin: 'nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet
godina ili novčanom kaznom kao glavnom kaznom, … od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna'. -/
def begun (s : Case) : Bool :=
  match s.penalty with
  | .prison y => if y ≤ 5 then s.convicted else s.indictmentConfirmed
  | .fine => s.convicted

/-- It is prescribed that the proceedings restrict certain rights: for a notary under an indictment for an intentional offence by čl. 124 st. 2, for
others by another law. -/
def prescribed (s : Case) : Prop :=
  (s.notary = true ∧ s.intentional = true ∧ s.indictmentFiled = true) ∨ s.otherRestriction = true

/-- Čl. 19 as a whole, both sentences: one rule on when such consequences begin. Conditions: proceedings are open and the restriction is prescribed
('Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava'). Exception: 'ako ovim zakonom nije drugačije
određeno'; it names only this law, so the law on notaries is no such exception. In force 1. 8. 2003 (čl. 459). -/
def moment : Norm Case Bool :=
  { source := procedureLaw, enacted := 20030801
    scope := fun s => (s.investigationOpened = true ∨ s.indictmentFiled = true) ∧ prescribed s
    exceptions := [{ source := procedureLaw, holds := fun s => s.procedureLawOtherwise = true }]
    deontic := .duty fun s c => c = true → begun s = true }

/-- A notary indicted for an intentional offence with up to three years of prison; the indictment is filed; no judgment. -/
def witness : Case :=
  { notary := true, intentional := true, investigationOpened := true, indictmentFiled := true, indictmentConfirmed := false, convicted := false
    penalty := .prison 3, otherRestriction := false, procedureLawOtherwise := false }

/-- An official who is no notary and whose own law suspends them during proceedings. -/
def official : Case := { witness with notary := false, otherRestriction := true }

theorem removal_special : PrevailsBy .specialis removal moment :=
  ⟨rfl, rfl, fun _ h => ⟨Or.inr h.2.2, Or.inl h⟩, official, ⟨Or.inl rfl, Or.inr rfl⟩, fun h => absurd h.1 (by decide)⟩

theorem moment_later : PrevailsBy .posterior moment removal :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem collision : Collide removal moment witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨Or.inl rfl, Or.inl ⟨rfl, rfl, rfl⟩⟩, ?_⟩, ?_⟩
  · intro e he hh
    cases List.mem_singleton.1 he
    exact absurd hh (by decide)
  · intro c hc
    exact absurd (hc.2 hc.1) (by decide)

/-- **The conflict.** The panel must remove the indicted notary now; under čl. 19 the consequence begins only with a convicting judgment. The law on
notaries is the special one and the earlier one, so the priority rules point opposite ways. -/
theorem conflict : GenuineConflict removal moment :=
  ⟨witness, collision, unsettled_specialis_posterior removal_special moment_later⟩

/-! ## Controls -/

/-- The second sentence of čl. 19 taken as a norm of its own, for the lighter offences only. -/
def secondSentence : Norm Case Bool :=
  { moment with scope := fun s => moment.scope s ∧ (s.penalty = .fine ∨ ∃ y, s.penalty = .prison y ∧ y ≤ 5) }

/-- Control: with the second sentence cut off from the first, the conditions cross and the later law would settle the pair. The conflict therefore
rests on reading čl. 19 as one rule. -/
theorem settled_if_second_sentence_alone : Settled secondSentence removal := by
  refine ⟨⟨.posterior, rfl, moment_later⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := (hp.2.2.1 { witness with penalty := .prison 10 } ⟨rfl, rfl, rfl⟩).2
    rcases h with h | ⟨y, h, hy⟩
    · exact Penalty.noConfusion h
    · injection h with h
      omega
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Čl. 19 read narrowly: only for laws that name the opening of proceedings itself, not a filed indictment. -/
def momentNarrow : Norm Case Bool :=
  { moment with scope := fun s => (s.investigationOpened = true ∨ s.indictmentFiled = true) ∧ s.otherRestriction = true }

/-- Control: so read, čl. 19 does not reach the notary and nothing collides. -/
theorem no_collision_if_narrow (s : Case) (h : s.otherRestriction = false) : ¬ Collide removal momentNarrow s :=
  fun hc => absurd (h.symm.trans hc.2.1.1.2) (by decide)

end BihLaw.Findings.Bih3460CrossCheck
