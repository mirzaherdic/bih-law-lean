import BihLaw.Defeasible

/-!
# BIH-3478, blind cross-check (MH-2551)

Independent second formalization, from the claim and the corpus text only. Čl. 254 st. 1 punishes whoever prefers one creditor
and 'time znatno ošteti drugog povjerioca' with six months to three years; st. 3 punishes the act of st. 1 with two to ten years 'ako je
djelom … povjeriocu prouzrokovana znatna šteta'. The basic form already asks for the harm that makes the graver form. The court keeps to the
limits laid down for the offence (čl. 52 st. 1).
-/

namespace BihLaw.Findings.Bih3478CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for the one offence: prison in full months (`none`: no prison) and whether a fine is imposed. -/
structure Sentence where
  prison : Option Nat
  fine : Bool

/-- Prison of `lo` to `hi` months is part of the sentence. -/
def Prison (lo hi : Nat) (p : Sentence) : Prop := ∃ m, p.prison = some m ∧ lo ≤ m ∧ m ≤ hi

/-- One act of one person towards the creditors of a business. -/
structure Situation where
  /-- 'Ko u subjektu privrednog poslovanja' -/
  inBusinessEntity : Bool
  /-- 'znajući da je taj subjekt postao nesposoban za plaćanje' -/
  knowsInsolvent : Bool
  /-- 'isplatom duga ili na drugi način stavi kojeg povjerioca u povoljniji položaj' -/
  prefersCreditor : Bool
  /-- st. 2: the aim to thwart or harm a creditor, by an untrue claim, a false contract or another fraud that harms the creditor -/
  fraudOfParagraph2 : Bool
  /-- st. 3: restructuring or bankruptcy was opened against the harmed person because of it -/
  proceedingsOpened : Bool

/-- 'Znatna šteta' of a creditor (st. 3); st. 1 has the same words as a verb, 'znatno ošteti'. The code gives no amount. -/
def considerableHarm : OpenTerm Situation :=
  { term := "znatna šteta"
    source := kz "čl. 254 st. 3"
    decidedBy := "the criminal court"
    why := "the code gives no amount and no criterion for considerable harm to a creditor" }

/-- The act of st. 1 with all its conditions, the considerable harm among them. -/
def Act1 (s : Situation) : Prop :=
  s.inBusinessEntity = true ∧ s.knowsInsolvent = true ∧ s.prefersCreditor = true ∧ considerableHarm.Holds s

/-- Čl. 254 st. 1: '… i time znatno ošteti drugog povjerioca, kazniće se kaznom zatvora od šest mjeseci do tri godine'. -/
def basic : Norm Situation Sentence where
  source := kz "čl. 254 st. 1, čl. 52 st. 1"
  scope := Act1
  deontic := .duty fun _ p => Prison 6 36 p

/-- Čl. 254 st. 3 for the act of st. 1: 'Ako je djelom iz st. 1. … povjeriocu prouzrokovana znatna šteta ili ako je prema oštećenom zbog
toga došlo do pokretanja postupka restrukturiranja ili stečaja, učinilac će se kazniti kaznom zatvora od dvije do deset godina'. The acts of
st. 1 and of st. 2 are different facts and are compared one by one. -/
def graver : Norm Situation Sentence where
  source := kz "čl. 254 st. 3, čl. 52 st. 1"
  scope s := Act1 s ∧ (considerableHarm.Holds s ∨ s.proceedingsOpened = true)
  deontic := .permission fun _ p => Prison 24 120 p

/-- Every case of st. 1 is a case of st. 3: the graver paragraph asks for nothing more. -/
theorem same_cases (s : Situation) : graver.scope s ↔ basic.scope s :=
  ⟨fun h => h.1, fun h => ⟨h, Or.inl h.2.2.2⟩⟩

/-- The manager of an insolvent company pays one creditor in full, so that nothing is left for another. No proceedings are opened. -/
def witness : Situation :=
  { inBusinessEntity := true, knowsInsolvent := true, prefersCreditor := true, fraudOfParagraph2 := false, proceedingsOpened := false }

/-- If the court finds the other creditor considerably harmed, st. 1 and st. 3 both hold. Five years of prison lie in the band of st. 3 and
above the ceiling of st. 1, which mitigation never lifts. -/
theorem conflict (h : considerableHarm.Holds witness) : GenuineConflict graver basic := by
  have hb : Act1 witness := ⟨rfl, rfl, rfl, h⟩
  refine ⟨witness, ⟨⟨⟨hb, Or.inl h⟩, by simp [graver]⟩, ⟨hb, by simp [basic]⟩, ⟨some 60, false⟩, ?_, ?_⟩, ?_⟩
  · simp [Prison]
  · simp [Prison]
  · exact unsettled_within_act rfl rfl same_cases (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: st. 3 with the acts of st. 1 and st. 2 taken together. -/
def graverWhole : Norm Situation Sentence :=
  { graver with
    scope := fun s => (Act1 s ∨ (s.inBusinessEntity = true ∧ s.knowsInsolvent = true ∧ s.fraudOfParagraph2 = true)) ∧
      (considerableHarm.Holds s ∨ s.proceedingsOpened = true) }

/-- So compared st. 1 would be strictly narrower and prevail, and st. 3 would never reach an act of st. 1, though it names that act. That
is why the two acts are compared one by one. -/
theorem settled_if_compared_whole : Settled basic graverWhole := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun t h => ⟨Or.inl h, Or.inl h.2.2.2⟩, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact ⟨{ witness with prefersCreditor := false, fraudOfParagraph2 := true, proceedingsOpened := true },
    ⟨Or.inr ⟨rfl, rfl, rfl⟩, Or.inr rfl⟩, fun h => Bool.noConfusion h.2.2.1⟩

/-- Control: a reading that puts 'znatna šteta' of st. 3 on a higher step than 'znatno ošteti' of st. 1 (`higher`), and has the graver
paragraph take its cases from the lighter one, as is usual within one article. -/
def basicIfGraded (higher : Situation → Prop) : Norm Situation Sentence :=
  { basic with exceptions := [{ source := kz "čl. 254 st. 3", holds := fun s => higher s ∨ s.proceedingsOpened = true }] }

def graverIfGraded (higher : Situation → Prop) : Norm Situation Sentence :=
  { graver with scope := fun s => Act1 s ∧ (higher s ∨ s.proceedingsOpened = true) }

/-- On that reading nothing collides. The words give no such step: the finding rests on their being the same. -/
theorem no_conflict_if_graded (higher : Situation → Prop) :
    ¬ GenuineConflict (graverIfGraded higher) (basicIfGraded higher) := by
  intro ⟨_, ⟨hg, hb, _⟩, _⟩
  exact hb.2 _ (List.mem_singleton.2 rfl) hg.1.2

end BihLaw.Findings.Bih3478CrossCheck
