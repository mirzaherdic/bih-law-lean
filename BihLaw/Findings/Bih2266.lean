import BihLaw.Defeasible

/-!
# BIH-2266: an offence committed in prison and punishable by a fine or up to a year: punished with the penalty of a serious disciplinary offence (FBiH Zakon o izvršenju krivičnih sankcija čl. 95) vs sentenced by the court (FBiH Krivični zakon čl. 56 st. 1 and 2)

Formalized in MH-1628. "ZIKS": Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine, 44/98 to 39/24. "KZ": Krivični zakon Federacije Bosne i
Hercegovine, 36/03 to 58/25. "ZKP": Zakon o krivičnom postupku Federacije Bosne i Hercegovine, 35/03 to 74/20.

* ZIKS čl. 95: 'Ako osuđena osoba za vrijeme izdržavanja kazne zatvora učini u ustanovi novo krivično djelo za koje je propisana novčana kazna ili kazna
  zatvora do godinu dana, kaznit će se kaznom predviđenom za teški disciplinski prekršaj.' That penalty is a fine or up to 20 days of solitary (čl. 96
  st. 2), imposed by a commission the head of the prison appoints (čl. 97 st. 1).
* KZ čl. 56 st. 1: 'Ako se osuđenoj osobi sudi za krivično djelo učinjeno prije nego što je započela izdržavanje kazne po ranijoj osudi, ili za krivično
  djelo učinjeno za vrijeme izdržavanja kazne zatvora, kazne dugotrajnog zatvora ili kazne maloljetničkog zatvora, sud će izreći jedinstvenu kaznu za sva
  krivična djela …'
* KZ čl. 56 st. 2: 'Za krivično djelo učinjeno za vrijeme izdržavanja kazne zatvora, … sud će učinitelju izreći kaznu neovisno od ranije izrečene kazne ako
  se primjenom odredaba člana 53. ovog zakona ne bi mogla ostvariti svrha kažnjavanja …'
* ZKP čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako zakonom nije drugačije propisano.'

**In place of the sentence, or beside it?** Čl. 95 is read as putting the disciplinary penalty in place of the sentence. It says what the punishment for the
*criminal offence* is ('kaznit će se'), and it stops at offences punishable by up to a year: as a mere addition the limit would make no sense, since the
graver offence would then carry the lighter consequence of the two. If it only added a penalty, nothing would collide (`no_collision_if_beside`).

**'Ako se … sudi'** (KZ čl. 56 st. 1) names the stage at which the court acts; it does not leave open whether the person is tried, which ZKP čl. 18
decides, and st. 2 does not have the words. If they were a condition of the rule, čl. 95 would no longer be the narrower one, for it also covers offences
nobody tries, and the later KZ would prevail (`settled_if_trial_is_condition`).

**Priority.** ZIKS čl. 95 (1 December 1998) is narrower: in the prison, up to a year. The KZ (1 August 2003) is later. Neither refers to the other. ZKP
čl. 18 yields to another law on *prosecution*, not on the sentence, and is no part of the pair. Until 42/10 čl. 26 deleted it, KZ čl. 56 had a st. 3 on such
offences; the deletion speaks for the code, but no clause orders the two laws, and čl. 95 was left standing when ZIKS was amended later (42/11, 39/24).

Situation type: an adult sentenced by a court of the Federation (ZIKS čl. 1a leaves the convicts of the Court of BiH to state law), not in juvenile
imprisonment (which has its own rules on discipline), and an offence of the law of the Federation that they are proved to have committed.
-/

namespace BihLaw.Findings.Bih2266

open BihLaw

/-- When the offence was committed, seen from the earlier sentence. -/
inductive Moment where
  | beforeServing
  | whileServing
  | afterServing
  deriving DecidableEq, Repr

/-- An offence proved against a convicted person. -/
structure Offence where
  moment : Moment
  /-- committed in the prison ('u ustanovi') -/
  inPrison : Bool
  /-- the longest prison term laid down for it, in months; 0 when only a fine is -/
  maxMonths : Nat
  /-- the person is tried for it -/
  tried : Bool
  deriving DecidableEq, Repr

/-- The two ways of sentencing in KZ čl. 56. -/
inductive Sentence where
  /-- one sentence with the earlier one (st. 1) -/
  | single
  /-- independent of the earlier one (st. 2) -/
  | separate
  deriving DecidableEq, Repr

/-- What follows the offence. -/
structure Response where
  /-- the penalty of a serious disciplinary offence is imposed -/
  disciplinary : Bool
  /-- the court's sentence, if any -/
  sentence : Option Sentence
  deriving DecidableEq, Repr

/-- ZIKS čl. 95 (quoted above). Conditions: committed while serving, in the prison, punishable by a fine or by up to a year. `inPlace`: the penalty takes
the place of the sentence. In force on the eighth day after 23 November 1998 (čl. 239). -/
def disciplinaryPenalty (inPlace : Prop) : Norm Offence Response :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article := "čl. 95" }
    enacted := 19981201
    scope := fun o => o.moment = .whileServing ∧ o.inPrison = true ∧ o.maxMonths ≤ 12
    deontic := .duty fun _ r => r.disciplinary = true ∧ (inPlace → r.sentence = none) }

/-- KZ čl. 56 st. 1 and 2 (quoted above), taken together: which of the two sentences it is depends on the purpose of punishment, but one of them the court
imposes. Conditions: committed before or while serving the earlier sentence. `trialIsCondition`: 'ako se … sudi' is a condition of the rule. -/
def courtSentence (trialIsCondition : Prop) : Norm Offence Response :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
                article := "čl. 56 st. 1 i 2" }
    enacted := 20030801
    scope := fun o => (o.moment = .beforeServing ∨ o.moment = .whileServing) ∧ (trialIsCondition → o.tried = true)
    deontic := .duty fun _ r => r.sentence ≠ none }

/-- An offence punishable by up to a year, committed in the prison while serving, and tried. -/
def witness : Offence := { moment := .whileServing, inPrison := true, maxMonths := 12, tried := true }

theorem collide (trialIsCondition : Prop) : Collide (disciplinaryPenalty True) (courtSentence trialIsCondition) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, fun _ => rfl⟩,
    fun _ h => h.2 (h.1.2 trivial)⟩

theorem acts_differ (p q : Prop) : (courtSentence p).source.act ≠ (disciplinaryPenalty q).source.act := by
  show "Krivični zakon Federacije Bosne i Hercegovine" ≠ "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
  decide

/-- The code is the later law. -/
theorem code_later (p q : Prop) : PrevailsBy .posterior (courtSentence p) (disciplinaryPenalty q) :=
  ⟨rfl, rfl, acts_differ p q, by show 0 < 19981201; decide, by show 19981201 < 20030801; decide⟩

/-- Čl. 95 is the narrower rule. -/
theorem penalty_narrower : PrevailsBy .specialis (disciplinaryPenalty True) (courtSentence False) :=
  ⟨rfl, rfl, fun _ h => ⟨Or.inr h.1, False.elim⟩,
    { moment := .whileServing, inPrison := true, maxMonths := 60, tried := true }, ⟨Or.inr rfl, False.elim⟩,
    fun h => absurd h.2.2 (by decide)⟩

/-- The witness in words: a prisoner commits in the prison an offence for which the law lays down up to a year of prison. Under ZIKS čl. 95 they are punished
with the disciplinary penalty in place of a sentence; under KZ čl. 56 the court must sentence them. The earlier special law stands against the later general
one, so neither is settled over the other. -/
theorem conflict : GenuineConflict (disciplinaryPenalty True) (courtSentence False) :=
  ⟨witness, collide False, unsettled_specialis_posterior penalty_narrower (code_later _ _)⟩

/-! ## The readings not taken -/

/-- If čl. 95 only adds a disciplinary penalty to the sentence, both can be carried out in every situation. -/
theorem no_collision_if_beside (p : Prop) (o : Offence) : ¬ Collide (disciplinaryPenalty False) (courtSentence p) o :=
  fun h => h.2.2 { disciplinary := true, sentence := some .single } ⟨⟨rfl, False.elim⟩, fun h => Option.noConfusion h⟩

/-- If 'ako se … sudi' is a condition of KZ čl. 56, čl. 95 is not the narrower rule and the later code prevails. -/
theorem settled_if_trial_is_condition : Settled (courtSentence True) (disciplinaryPenalty True) := by
  refine ⟨⟨.posterior, rfl, code_later _ _⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact Bool.noConfusion ((hp.2.2.1 { moment := .whileServing, inPrison := true, maxMonths := 12, tried := false }
      ⟨rfl, rfl, by decide⟩).2 trivial)
  | posterior => exact absurd hp.2.2.2.2 (by show ¬ 20030801 < 19981201; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | h | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim id (fun h => h.1)

end BihLaw.Findings.Bih2266
