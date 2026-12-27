import BihLaw.Defeasible

/-!
# BIH-3307, cross-check (MH-2430)

Written from the articles and the claim alone, before the first module was opened. Bosansko-podrinjski kanton Goražde: a candidate for the police
against whom criminal proceedings run before a court of the Federation. The cantonal law makes the start of proceedings a
ground of ineligibility; čl. 19 of the FBiH criminal procedure law says from when such a consequence sets in.

Two readings are proved. Side by side, the articles collide (`conflict`). If čl. 19 is read as the rule that completes every
provision which attaches a consequence to the start of proceedings, the cantonal words get their moment from it and nothing
collides (`not_genuine_if_timing_rule`).
-/

namespace BihLaw.Findings.Bih3307CrossCheck

/-- A candidate and the state of the criminal case, when the police body decides on the condition. -/
structure Situation where
  /-- Applies through the public competition for an entry rank (policajac, mlađi inspektor). -/
  entryRank : Bool
  /-- The selection has reached the stage at which this condition is decided. -/
  conditionDecided : Bool
  /-- 'pokrenut krivični (kazneni) postupak' against the candidate. -/
  proceedingsStarted : Bool
  /-- The case is conducted under the FBiH criminal procedure law (its čl. 1). -/
  underFbihProcedure : Bool
  /-- 'krivična djela protiv sigurnosti saobraćaja'. -/
  trafficOffence : Bool
  /-- Highest prison sentence laid down for the offence, in years. -/
  maxPrisonYears : Nat
  /-- 'novčanom kaznom kao glavnom kaznom'. -/
  fineAsMainPenalty : Bool
  indictmentConfirmed : Bool
  /-- 'donesena osuđujuća presuda', final or not. -/
  convicted : Bool
  /-- Exclusion from the selection is an 'ograničenje određenih prava' (čl. 19): the reading of the claim. -/
  exclusionRestrictsRight : Bool
  /-- 'ako ovim zakonom nije drugačije određeno': the procedure law itself sets another moment. -/
  otherMomentInProcedureLaw : Bool

/-- What the body does about the proceedings: exclude the candidate because of them, or not. -/
inductive Conduct where
  | excludeForProceedings
  | doNotExcludeForProceedings
  deriving DecidableEq

def cantonSource : Source where
  jurisdiction := .canton "Bosansko-podrinjski"
  rank := .law
  act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
  gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
  article := "čl. 54 st. 1 tač. g"

def procedureSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
  article := "čl. 19"

/-- Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde:
* čl. 54 st. 1: 'Da bi bila zaposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … g) da
  protiv nje nije pokrenut krivični postupak i da nije izrečena pravomoćna kazna zatvora za krivično djelo, osim za
  krivična djela protiv sigurnosti saobraćaja u skladu sa krivičnim zakonodavstvom, …', under the heading 'Uvjeti za
  zapošljavanje u početnim činovima' (`entryRank`; officers of other bodies come in under čl. 55 and 56);
* čl. 54 st. 4: the police obtain the data of tač. g 'samo za kandidate koji su predloženi za zapošljavanje', and čl. 62
  st. 3: where 'se utvrdi da ne ispunjava uslove iz tačke g)' (Cyrillic in the text) 'odabire se prvi sljedeći kandidat'
  (the duty, and the stage `conditionDecided`).
Whether the words on traffic offences qualify only the prison sentence or the proceedings too is unclear; they are taken for both,
the narrower reading of the condition. -/
def canton : Norm Situation Conduct where
  source := cantonSource
  scope s := s.entryRank = true ∧ s.conditionDecided = true ∧ s.proceedingsStarted = true ∧ s.trafficOffence = false
  deontic := .duty fun _ c => c = .excludeForProceedings

/-- Second sentence of čl. 19: 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom
kaznom'. -/
def Lighter (s : Situation) : Prop := s.maxPrisonYears ≤ 5 ∨ s.fineAsMainPenalty = true

/-- The moment from which the consequences run: the convicting judgment for the lighter offences, 'bez obzira na to je li
postala pravomoćna'; for the others 'potvrđivanjem optužnice'. -/
def ConsequencesRun (s : Situation) : Prop :=
  (Lighter s ∧ s.convicted = true) ∨ (¬ Lighter s ∧ s.indictmentConfirmed = true)

/-- Zakon o krivičnom postupku FBiH čl. 19, both sentences: 'Kad je propisano da pokretanje krivičnog postupka ima za
posljedicu ograničenje određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem
optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom,
ove posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna.' Before that
moment nobody may be treated as if the consequence had set in. Čl. 2 st. 2 supports it: before a final judgment an accused may
be limited in 'drugim pravima, samo pod uvjetima koje propisuje ovaj zakon'. The scope does not mention any single kind of
right, so it covers more than candidates for the police. -/
def procedure : Norm Situation Conduct where
  source := procedureSource
  scope s := s.underFbihProcedure = true ∧ s.proceedingsStarted = true ∧ s.exclusionRestrictsRight = true ∧
    ¬ ConsequencesRun s
  exceptions := [{ source := procedureSource, holds := fun s => s.otherMomentInProcedureLaw = true }]
  deontic := .duty fun _ c => c = .doNotExcludeForProceedings

/-- A candidate for policajac, charged with a non-traffic offence punishable by up to three years; the indictment is confirmed,
so proceedings are started on any view of that word; no judgment yet. -/
def witness : Situation where
  entryRank := true
  conditionDecided := true
  proceedingsStarted := true
  underFbihProcedure := true
  trafficOffence := false
  maxPrisonYears := 3
  fineAsMainPenalty := false
  indictmentConfirmed := true
  convicted := false
  exclusionRestrictsRight := true
  otherMomentInProcedureLaw := false

/-- The witness: proceedings are started, so the cantonal law has the candidate excluded; the offence is a lighter one and there
is no convicting judgment, so under čl. 19 the start of proceedings has no consequence yet. The two laws belong to different
legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict canton procedure := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [canton, witness])
  · refine ⟨by simp [procedure, witness, ConsequencesRun, Lighter], ?_⟩
    intro e he
    simp only [procedure, List.mem_singleton] at he
    subst he
    simp [witness]
  · intro c ⟨h1, h2⟩
    have h1' : c = .excludeForProceedings := h1
    have h2' : c = .doNotExcludeForProceedings := h2
    rw [h1'] at h2'
    cases h2'
  · exact unsettled_of_order_ne (by simp [canton, procedure, cantonSource, procedureSource]) (fun h => h) (fun h => h)

/-- The other reading: čl. 19 speaks of exactly such provisions ('Kad je propisano da pokretanje krivičnog postupka ima za
posljedicu …') and fixes when their consequence sets in, so it is an exception of the cantonal condition until then. -/
def cantonTimed : Norm Situation Conduct :=
  { canton with exceptions := [{ source := procedureSource, holds := procedure.applies }] }

/-- Control: on that reading nothing collides in any situation. -/
theorem not_genuine_if_timing_rule : ¬ GenuineConflict cantonTimed procedure := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.mpr rfl, hg.1.2.1⟩) hg

/-- Control: if exclusion from a selection restricts no 'right', čl. 19 does not speak to it and nothing collides. -/
theorem no_collision_if_no_right (s : Situation) (h : s.exclusionRestrictsRight = false) :
    ¬ Collide canton procedure s := by
  intro hc
  have := hc.2.1.1.2.2.1
  rw [h] at this
  cases this

/-- Control: after a convicting judgment, final or not, both articles let the candidate be excluded. -/
theorem no_collision_after_conviction (s : Situation) (hl : Lighter s) (h : s.convicted = true) :
    ¬ Collide canton procedure s :=
  fun hc => hc.2.1.1.2.2.2 (Or.inl ⟨hl, h⟩)

end BihLaw.Findings.Bih3307CrossCheck
