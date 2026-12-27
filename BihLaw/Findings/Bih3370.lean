import BihLaw.Defeasible

/-!
# BIH-3370: an accused who acted while insane but is well at judgment is placed in a health institution for six months (FBiH Zakon o krivičnom postupku čl. 410 st. 3) vs detention only of persons who are mentally ill (European Convention čl. 5 st. 1 tač. e)

Formalized in MH-2371; rejected in the cross-check (MH-2492, `not_genuine`). The result rests on the reading of čl. 410 st. 3 (`Reading`), and the Supreme
Court of the Federation reads it so that nothing collides.

**The criminal procedure law** ("ZKP"), čl. 410 (as replaced by 9/09):
* st. 1: 'Ako je osumnjičeni počinio protivpravno djelo u stanju neuračunljivosti i postoje zakonom određeni uvjeti za određivanje prisilnog smještaja osobe sa težim duševnim smetnjama u zdravstvenu ustanovu, tužitelj će u optužnici postaviti
  prijedlog da sud utvrdi da je osumnjičeni počinio protivpravno djelo u stanju neuračunljivosti, te i da mu se privremeno odredi prisilni smještaj'.
* st. 3: 'Ako sud nakon provedene glavne rasprave utvrdi da je optuženi počinio protivpravno djelo u stanju neuračunljivosti donijet će presudu … i posebnim rješenjem će mu se privremeno odrediti prisilni smještaj u zdravstvenoj ustanovi
  u trajanju od šest mjeseci.'
* st. 5 and 6 say what follows when the accused was sane at the time of the act. No paragraph says what follows when the accused has recovered.
Insanity may be passing: FBiH Krivični zakon čl. 36 st. 1 names 'privremene duševne bolesti, privremene duševne poremećenosti'.

**Are the conditions for compulsory placement looked at again at judgment?** (`Reading`)
* *No* (`.literal`), the reading of `conflict`, kept as a control: st. 3 names one condition, the state of mind at the time of the act, and says 'će mu se … odrediti'; the conditions of st. 1 bind the prosecutor when the indictment is written.
* *Yes* (`.conditionsAtJudgment`): st. 3 decides on the proposal of st. 1, and a court asked for a compulsory placement orders it only while its statutory conditions exist. Then nothing collides (`no_collision_if_conditions_at_judgment`).
  This is the reading of the Supreme Court of the Federation, ruling 09 0 K 034448 20 Kž of 21 May 2021: st. 3 'mora se tumačiti i primjenjivati u vezi sa odredbom stava 1.', and the court orders the placement 'ako utvrdi da su
  ispunjeni uvjeti za određivanje prisilnog smještaja osoba sa težim duševnim smetnjama' (excerpt published on advokat-prnjavorac.com, read in MH-2492, not in `corpus/`). The conditions are in the Zakon o zaštiti osoba sa duševnim smetnjama:
  čl. 22 st. 1 a person 'sa težim duševnim smetnjama' who is a serious and direct danger because of them; čl. 3 tač. 12 defines 'prisilni smještaj' as the placement of such a person.

**The Convention** (Bosnian translation of the Council of Europe), čl. 5 st. 1: 'Niko ne smije biti lišen slobode izuzev u niže navedenim slučajevima', among them e: 'pritvaranja mentalno oboljelih osoba'. The illness must exist on the day the measure is
ordered (the Court's Guide on Article 5, § 126); a finding of insanity is no conviction in the sense of point a (§ 66).

**Priority.** Constitution of BiH čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.' So the Convention is applied
(`convention_prevails`); that names the norm to apply and does not cure the law of the Federation. No date is given: between two legal orders *lex posterior* never applies.
-/

namespace BihLaw.Findings.Bih3370

/-- An accused at the end of the trial, after a proposal under ZKP čl. 410 st. 1. -/
structure Accused where
  /-- the prosecutor made the proposal of st. 1 and has not withdrawn it -/
  proposal : Bool
  /-- the court finds that the unlawful act was committed in a state of insanity -/
  insaneAtAct : Bool
  /-- the accused is mentally ill on the day of the judgment -/
  illAtJudgment : Bool
  /-- the statutory conditions for compulsory placement exist on the day of the judgment (they presuppose a mental disorder then, ZKP čl. 410 st. 1 'osobe sa težim duševnim smetnjama') -/
  conditionsAtJudgment : illAtJudgment = true → Bool
  /-- another point of the Convention's list (a to d, f) or another case of point e is met -/
  otherGround : Bool

/-- Whether the court orders the placement. -/
abbrev Placed := Bool

/-- Whether st. 3 takes over the conditions of st. 1. -/
inductive Reading where
  | literal
  | conditionsAtJudgment
  deriving Repr, DecidableEq

def zkpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

/-- ZKP čl. 410 st. 3 (quoted above). Conditions: the proposal and the finding of insanity at the time of the act; on the other reading also the statutory conditions at judgment. Compliant: the placement is ordered. -/
def placement (r : Reading) : Norm Accused Placed :=
  { source := zkpSource "čl. 410 st. 3"
    scope := fun s => s.proposal = true ∧ s.insaneAtAct = true ∧ (r = .conditionsAtJudgment → ∃ h : s.illAtJudgment = true, s.conditionsAtJudgment h = true)
    deontic := .duty fun _ c => c = true }

/-- Convention čl. 5 st. 1 (quoted above). Condition: none, compulsory placement for six months takes liberty away. Exceptions: its points. Compliant: no placement. -/
def liberty : Norm Accused Placed :=
  { source := conventionSource "čl. 5 st. 1"
    scope := fun _ => True
    exceptions := [{ source := conventionSource "čl. 5 st. 1 tač. e", holds := fun s => s.illAtJudgment = true },
      { source := conventionSource "čl. 5 st. 1 tač. a–f", holds := fun s => s.otherGround = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = false }

/-- Insane at the time of the act, well at judgment, the proposal still standing, no other ground. -/
def witness : Accused := ⟨true, true, false, fun h => Bool.noConfusion h, false⟩

theorem placement_applies : (placement .literal).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Reading.noConfusion h⟩

theorem liberty_applies : liberty.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with h | h
  · subst h; exact fun h => Bool.noConfusion h
  · cases List.mem_singleton.1 h; exact fun h => Bool.noConfusion h

/-- The witness in words: the accused did the act in a passing mental disorder and was ill when the indictment was written. By the end of the trial the expert finds them well. The prosecutor lets the proposal stand. ZKP čl. 410 st. 3 tells the
court to order six months in a health institution; the Convention allows no detention of a person who is not ill, on no other ground. -/
theorem conflict : GenuineConflict (placement .literal) liberty := by
  refine ⟨witness, ⟨placement_applies, liberty_applies, ?_⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c hc
  exact Bool.noConfusion (hc.1.symm.trans hc.2)

/-- The Convention is the norm to apply in the witness situation. -/
theorem convention_prevails : Prevails liberty (placement .literal) witness := by
  refine ⟨liberty_applies, placement_applies, ⟨.superior, Or.inr (Or.inr (fun h => Rank.noConfusion h)), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-! ## Controls -/

/-- If the statutory conditions for compulsory placement must exist at judgment, nothing collides. -/
theorem no_collision_if_conditions_at_judgment (s : Accused) : ¬ Collide (placement .conditionsAtJudgment) liberty s := by
  intro h
  obtain ⟨hi, _⟩ := h.1.1.2.2 rfl
  exact h.2.1.2 _ (List.mem_cons.2 (Or.inl rfl)) hi

/-- **BIH-3370, rejected.** On the Supreme Court's reading of st. 3 there is no conflict: whoever is placed is mentally ill on the day of the judgment, which is the case of čl. 5 st. 1 tač. e. -/
theorem not_genuine : ¬ GenuineConflict (placement .conditionsAtJudgment) liberty :=
  fun ⟨s, hc, _⟩ => no_collision_if_conditions_at_judgment s hc

/-- Where the illness lasts, both norms can be honoured. -/
theorem no_collision_if_ill (r : Reading) (s : Accused) (h : s.illAtJudgment = true) : ¬ Collide (placement r) liberty s :=
  fun hc => hc.2.1.2 _ (List.mem_cons.2 (Or.inl rfl)) h

end BihLaw.Findings.Bih3370
