import BihLaw.Defeasible

/-!
# BIH-3166: fine of a civil servant who discriminates, 200 to 800 KM (state Zakon o državnoj službi čl. 63a st. 8 tač. b) vs the ranges of čl. 19 of the state Zakon o zabrani diskriminacije

Formalized in MH-2190. Result: settled for the discrimination law.

**The civil service law** ("ZDS"), čl. 63a st. 8: 'Novčanom kaznom u iznosu od 200,00 KM do 800,00 KM kaznit će se za prekršaj državni službenik koji: … b) izvrši
diskriminaciju, … kao i svaki drugi oblik diskriminacije u skladu sa zakonom (član 54. stav 2. tačka m)).' Čl. 63a was inserted by 43/09 (published 2. 6. 2009, in
force on the eighth day). The later amendments (8/10, 40/12, 93/17, 18/24) did not change it.

**The discrimination law** ("ZZD"), čl. 19 (59/09, published 28. 7. 2009, in force on the eighth day; not touched by 66/16):
* st. 2: 'Za prekršaj iz stava (1) ovog člana također će se kazniti i odgovorno lice u državnoj … instituciji … od 700 KM do 1.500 KM.'
* st. 3: '… također će se kazniti i fizičko lice, i to novčanom kaznom u iznosu od 550 KM do 1.500 KM.'
* st. 4: 'Ako se prekršaj iz stava (1) ovog člana učini propuštanjem da se postupi po preporuci Ombudsmena … odgovorno lice u pravnom licu ili fizičko lice … od 1.000 KM do
  3.000 KM.'
* st. 5: 'Ako se prekršaj iz stava (1) ovog člana učini propuštanjem da se postupi po nalogu suda, … odgovorno lice u pravnom licu ili fizičko lice … od 2.000 KM do 5.000 KM.'

**One misdemeanour or two.** One. Both provisions punish the breach of one ban, on discrimination as the law defines it ('u skladu sa zakonom'), by the same act of the same
person, and both laws are of one body (`docs/method/conflicts.md`, "Two fine ranges for one act"). Were they two, each range would bound its own fine
(state Zakon o prekršajima čl. 21) and nothing would collide (`no_collision_if_two`). So neither answer leaves a finding.

**Priority.** One legal order, one rank.
* *Posterior* points to the ZZD.
* *Specialis* points to neither. A paragraph of čl. 19 covers persons who are no civil servants; čl. 63a covers servants outside that paragraph (a responsible person is
  not in st. 3, a servant whom no court ordered anything is not in st. 5). So the conditions cross for each paragraph (`not_narrower`).
* *The clause.* ZZD čl. 24 st. 1: 'U slučaju neusaglašenosti drugih zakona s ovim zakonom u postupcima po ovom zakonu, primjenjivat će se ovaj zakon.' Misdemeanour
  proceedings for čl. 19 are such proceedings on the law's own words: čl. 7 st. 2 tač. j speaks of the 'postupku za zaštitu od diskriminacije za prekršaje propisane ovim
  zakonom', and čl. 15 st. 8 has to take misdemeanour proceedings out of the 'postupcima predviđenim ovim zakonom' of st. 1. Since there is one misdemeanour, the proceedings
  about it are about a misdemeanour of the ZZD too. This is an inference; the result stands without it (`settled_without_clause`).

**The reading not taken**: čl. 19 as one norm with a figure for each case. Then čl. 63a is strictly narrower and *specialis* points back, so the rules disagree
(`genuine_if_article_whole`). It is not taken: a court fines under one paragraph, each paragraph has conditions and a range of its own, and st. 4 and 5 ask for a fact
(a recommendation, an order not followed) of which čl. 63a says nothing. The clause also answers this case in words: the later law says that it applies.

Amounts are in KM. The witness has no mitigating circumstances.
-/

namespace BihLaw.Findings.Bih3166

/-- A natural person fined for one act of discrimination that both laws describe or may describe. -/
structure Case where
  /-- 'državni službenik' of an institution of BiH -/
  servant : Bool
  /-- 'odgovorno lice' in the institution or legal person -/
  responsible : Bool
  /-- the person discriminated, in one of the ways of ZZD čl. 3 and 4 on a ground of čl. 2 -/
  discriminated : Bool
  /-- by failing to follow a recommendation of the Ombudsman -/
  againstRecommendation : Bool
  /-- by failing to follow a court's order -/
  againstOrder : Bool
  deriving Repr

abbrev FineKM := Nat

def zdsSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24", article := "čl. 63a st. 8 tač. b" }

def zzdSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article }

/-- ZDS čl. 63a st. 8 tač. b (quoted above). Conditions: a civil servant; discrimination. Compliant: a fine of 200 to 800 KM. -/
def servantFine : Norm Case FineKM :=
  { source := zdsSource
    enacted := 20090610
    scope := fun s => s.servant = true ∧ s.discriminated = true
    deontic := .duty fun _ f => 200 ≤ f ∧ f ≤ 800 }

/-- The paragraphs of ZZD čl. 19 that fine natural persons. -/
inductive Para where
  | st2 | st3 | st4 | st5
  deriving Repr, DecidableEq

/-- When a paragraph applies. St. 4 and 5 are the graver forms and take their cases from st. 2 and 3. -/
def Para.covers : Para → Case → Prop
  | .st2, s => s.responsible = true ∧ s.againstRecommendation = false ∧ s.againstOrder = false
  | .st3, s => s.responsible = false ∧ s.againstRecommendation = false ∧ s.againstOrder = false
  | .st4, s => s.againstRecommendation = true
  | .st5, s => s.againstOrder = true

def Para.low : Para → Nat
  | .st2 => 700 | .st3 => 550 | .st4 => 1000 | .st5 => 2000

def Para.high : Para → Nat
  | .st2 => 1500 | .st3 => 1500 | .st4 => 3000 | .st5 => 5000

/-- A paragraph of ZZD čl. 19 (quoted above), with the clause of čl. 24 st. 1. Conditions: discrimination and those of the paragraph. -/
def zzdFine (p : Para) : Norm Case FineKM :=
  { source := zzdSource "čl. 19 st. 2, 3, 4 i 5"
    enacted := 20090805
    scope := fun s => s.discriminated = true ∧ p.covers s
    overrides := fun src => src.act ≠ "Zakon o zabrani diskriminacije"
    deontic := .duty fun _ f => p.low ≤ f ∧ f ≤ p.high }

/-- A servant keeps harassing a colleague because of religion although a court has ordered it to stop. -/
def witness : Case := ⟨true, false, true, false, true⟩

/-- No fine meets both ranges where a court's order was not followed. -/
theorem collide : Collide servantFine (zzdFine .st5) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro f h
  have h1 : f ≤ 800 := h.1.2
  have h2 : 2000 ≤ f := h.2.1
  exact absurd (Nat.le_trans h2 h1) (by decide)

/-- A servant outside the paragraph. -/
def outside : Para → Case
  | .st2 => ⟨true, false, true, false, false⟩
  | .st3 => ⟨true, true, true, false, false⟩
  | .st4 => ⟨true, false, true, false, false⟩
  | .st5 => ⟨true, false, true, false, false⟩

/-- Čl. 63a is not narrower than any paragraph of čl. 19. -/
theorem not_narrower (p : Para) : ¬ MoreSpecific servantFine (zzdFine p) := by
  refine not_moreSpecific_of (t := outside p) (by cases p <;> exact ⟨rfl, rfl⟩) ?_
  intro h
  have h2 := h.2
  cases p <;> simp [Para.covers, outside] at h2

theorem later : 20090610 < 20090805 := by decide

theorem other_act : "Zakon o zabrani diskriminacije" ≠ "Zakon o državnoj službi u institucijama Bosne i Hercegovine" := by decide

/-- A paragraph of čl. 19 with any clause on priority. -/
def zzdFineWith (ov : Source → Prop) (p : Para) : Norm Case FineKM := { zzdFine p with overrides := ov }

/-- Whatever clause the discrimination law has, no rule points to the civil service law. -/
theorem nothing_for_servant (ov : Source → Prop) (p : Para) (β : Basis) : ¬ PrevailsBy β servantFine (zzdFineWith ov p) := by
  intro h
  cases β with
  | specialis => exact not_narrower p h.2.2
  | posterior => exact Nat.lt_asymm later h.2.2.2.2
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Rank.above_ne h.2 rfl
    · exact Rank.noConfusion h.2.1
    · exact h

/-- The later discrimination law prevails, whatever its clause. -/
theorem settled_with (ov : Source → Prop) (p : Para) : Settled (zzdFineWith ov p) servantFine :=
  ⟨⟨.posterior, rfl, rfl, rfl, other_act, Nat.succ_pos _, later⟩, nothing_for_servant ov p⟩

theorem settled (p : Para) : Settled (zzdFine p) servantFine :=
  settled_with _ p

/-- Its own clause points the same way. -/
theorem clause_agrees (p : Para) : PrevailsBy .express (zzdFine p) servantFine :=
  Or.inr ⟨other_act.symm, rfl, rfl⟩

/-- So no paragraph of čl. 19 is in genuine conflict with čl. 63a. -/
theorem not_genuine (p : Para) : ¬ GenuineConflict servantFine (zzdFine p) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr (settled p)) h

/-- The same if čl. 24 st. 1 did not reach misdemeanour proceedings. -/
theorem settled_without_clause (p : Para) : Settled (zzdFineWith (fun _ => False) p) servantFine :=
  settled_with _ p

/-! ## The readings not taken -/

/-- Čl. 19 as one norm: a fine is right when it is in the range of a paragraph that applies. -/
def zzdWhole : Norm Case FineKM :=
  { source := zzdSource "čl. 19"
    enacted := 20090805
    scope := fun s => s.discriminated = true
    overrides := fun src => src.act ≠ "Zakon o zabrani diskriminacije"
    deontic := .duty fun s f => ∀ p : Para, p.covers s → p.low ≤ f ∧ f ≤ p.high }

theorem genuine_if_article_whole : GenuineConflict servantFine zzdWhole := by
  have hs : PrevailsBy .specialis servantFine zzdWhole :=
    ⟨rfl, rfl, fun _ h => h.2, ⟨false, false, true, false, false⟩, rfl, fun h => Bool.noConfusion h.1⟩
  have hp : PrevailsBy .posterior zzdWhole servantFine := ⟨rfl, rfl, by decide, by decide, by decide⟩
  have hu := unsettled_specialis_posterior hs hp
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, hu.1, hu.2⟩
  intro f h
  have h1 : f ≤ 800 := h.1.2
  have h2 : 2000 ≤ f := (h.2 .st5 rfl).1
  exact absurd (Nat.le_trans h2 h1) (by decide)

/-- A fine fixed for one of two misdemeanours: that of the ZDS (`true`) or that of the ZZD (`false`). -/
structure Fixing where
  underZds : Bool
  amount : FineKM
  deriving Repr

def servantFineIfTwo : Norm Case Fixing :=
  { source := zdsSource, enacted := servantFine.enacted, scope := servantFine.scope
    deontic := .duty fun _ f => f.underZds = true → 200 ≤ f.amount ∧ f.amount ≤ 800 }

def zzdFineIfTwo (p : Para) : Norm Case Fixing :=
  { source := (zzdFine p).source, enacted := (zzdFine p).enacted, scope := (zzdFine p).scope
    deontic := .duty fun _ f => f.underZds = false → p.low ≤ f.amount ∧ f.amount ≤ p.high }

theorem no_collision_if_two (p : Para) (s : Case) : ¬ Collide servantFineIfTwo (zzdFineIfTwo p) s :=
  fun h => h.2.2 ⟨true, 500⟩ ⟨fun _ => ⟨by decide, by decide⟩, fun h' => Bool.noConfusion h'⟩

end BihLaw.Findings.Bih3166
