import BihLaw.Defeasible

/-!
# BIH-2268: a convicted addict whose prison sentence ends before the treatment does: fined for not continuing the obligatory treatment (FBiH Zakon o izvršenju krivičnih sankcija čl. 228 st. 1, čl. 183 st. 2) vs the measure lasts at most until the end of the sentence (FBiH Krivični zakon čl. 75 st. 2 with čl. 74 st. 3)

Formalized in MH-1628. "ZIKS": Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine, 44/98 to 39/24. "KZ": Krivični zakon Federacije Bosne i
Hercegovine, 36/03 to 58/25.

* ZIKS čl. 228 st. 1: 'Novčanom kaznom u iznosu od 50 do 200 KM kaznit će se za prekršaj osuđena osoba kojoj je izrečena mjera sigurnosti obaveznog liječenja
  narkomana i alkoholičara, …, kao i osuđena osoba koja po otpuštanju iz određene ustanove za izvršenje kazne zatvora ne nastavi sa obaveznim liječenjem, koje
  je po ocjeni ustanove potrebno (stav 2. člana 183. i stav 2. člana 185.).'
* ZIKS čl. 183 st. 2: 'Ako do isteka kazne zatvora nije dovršeno obavezno liječenje osuđene osobe iz stava 1. ovog člana, ustanova iz koje se otpušta takva
  osoba obavijestit će o tome sud koji je mjeru izrekao, … kako bi se organizovao njen prihvat radi nastavka liječenja na slobodi.'
* KZ čl. 74 st. 3: 'Sigurnosna mjera obaveznog psihijatrijskog liječenja traje dok ne prestanu razlozi zbog kojih je izrečena, ali najduže do isteka izdržavanja
  kazne zatvora ili izvršenja rada za opće dobro na slobodi ili isteka vremena provjeravanja uz uvjetnu osudu.'
* KZ čl. 75 st. 2: the measure of obligatory treatment of addiction is imposed 'uz istu krivičnopravnu sankciju, u istom trajanju i na isti način'.

**The reading.** ZIKS čl. 228 st. 1 punishes whoever does not go on with the treatment after release, so it obliges them to go on. The case is that of čl. 183
st. 2, which it cites: the sentence has run out. From KZ čl. 74 st. 3 the freedom to stop is read a contrario: the measure is taken to be the ground
on which a convicted person is bound to be treated, and it has ended. The measure for 'narkomani i alkoholičari' (ZIKS) is taken to be that of KZ čl. 75.

**Does the later law settle it?** Not by itself. The KZ (1 August 2003) is later, but its rule covers the end of the measure beside each sanction and for each
reason, while čl. 228 with čl. 183 st. 2 (1 December 1998) covers only the prisoner whose sentence ended with the treatment unfinished and still needed. The
special rule is the earlier one, the general rule the later one.

**Readings that remove the conflict**, each proved below:
* KZ čl. 74 st. 3 ends the sanction and says nothing of other duties: then it allows nothing (`no_collision_if_silent`).
* 'Obavezno liječenje' in čl. 228 means treatment under a measure still running, whose length the KZ alone fixes: then čl. 228 does not reach the person
  (`no_collision_if_measure_must_run`). Against it: čl. 228 cites čl. 183 st. 2, whose case is the end of the sentence.
* Čl. 228 st. 1 also reaches a person released on conditional release, whose measure runs on (KZ čl. 75 st. 4): then it is not the narrower rule and the KZ
  prevails as the later one (`settled_if_conditional_release_included`). Against it: the same citation.
-/

namespace BihLaw.Findings.Bih2268

open BihLaw

/-- The sanction beside which the measure was imposed (KZ čl. 74 st. 2, 75 st. 2). -/
inductive Sanction where
  | prison
  | communityWork
  | suspendedSentence
  deriving DecidableEq, Repr

/-- A person on whom the measure of obligatory treatment of addiction was imposed. -/
structure Person where
  sanction : Sanction
  /-- the sentence is served, the work done, or the probation time over -/
  over : Bool
  /-- released from prison on conditional release, the sentence still running -/
  conditionallyReleased : Bool
  /-- the reasons for the measure have ceased -/
  reasonsCeased : Bool
  /-- the treatment is completed -/
  completed : Bool
  deriving DecidableEq, Repr

/-- Conduct: the person goes on with the treatment. -/
abbrev Continues := Bool

def ziks : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article := "čl. 228 st. 1" }

/-- The need for further treatment. -/
def needed : OpenTerm Person :=
  { term := "koje je po ocjeni ustanove potrebno", source := ziks,
    decidedBy := "the prison from which the person is released",
    why := "the law gives no criteria for the assessment" }

/-- The measure has ended under KZ čl. 74 st. 3. -/
def Ended (p : Person) : Prop := p.reasonsCeased = true ∨ p.over = true

/-- KZ čl. 75 st. 2 with čl. 74 st. 3 (quoted above). Condition: the reasons have ceased, or the sanction beside which the measure stands is over. `free`: the end
of the measure leaves the person free to stop. -/
def mayStop (free : Prop) : Norm Person Continues :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
                article := "čl. 75 st. 2 i čl. 74 st. 3" }
    enacted := 20030801
    scope := Ended
    deontic := .permission fun _ _ => free }

/-- ZIKS čl. 228 st. 1, last limb, with čl. 183 st. 2 (quoted above). Conditions: the measure stood beside prison; the person is released in one of the ways
`released`; the treatment is not completed; the prison finds it necessary. -/
def mustContinue (released : Person → Prop) : Norm Person Continues :=
  { source := ziks
    enacted := 19981201
    scope := fun p => p.sanction = .prison ∧ released p ∧ p.completed = false ∧ needed.Holds p
    deontic := .duty fun _ c => c = true }

/-- The case of čl. 183 st. 2: 'do isteka kazne zatvora'. -/
def sentenceOver (p : Person) : Prop := p.over = true

/-- The sentence is served, the treatment is not completed. -/
def witness : Person :=
  { sanction := .prison, over := true, conditionallyReleased := false, reasonsCeased := false, completed := false }

theorem acts_differ (f : Prop) (r : Person → Prop) : (mayStop f).source.act ≠ (mustContinue r).source.act := by
  show "Krivični zakon Federacije Bosne i Hercegovine" ≠ "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
  decide

theorem code_later (f : Prop) (r : Person → Prop) : PrevailsBy .posterior (mayStop f) (mustContinue r) :=
  ⟨rfl, rfl, acts_differ f r, by show 0 < 19981201; decide, by show 19981201 < 20030801; decide⟩

theorem duty_narrower (f : Prop) : PrevailsBy .specialis (mustContinue sentenceOver) (mayStop f) :=
  ⟨rfl, rfl, fun _ h => Or.inr h.2.1,
    { sanction := .communityWork, over := true, conditionallyReleased := false, reasonsCeased := false, completed := false }, Or.inr rfl,
    fun h => Sanction.noConfusion h.1⟩

/-- The witness in words: the prison sentence ran out yesterday, the treatment is not completed and the prison finds it still necessary. The person stops. Under the
KZ the measure has ended and they may; under ZIKS čl. 228 st. 1 they are fined. If the prison has made that assessment (`h`), the two collide, and the
earlier special rule stands against the later general one. -/
theorem conflict (h : Determined [needed] witness) : GenuineConflict (mayStop True) (mustContinue sentenceOver) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl),
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h needed (by simp)⟩, false, trivial, fun hc => Bool.noConfusion hc⟩,
    (unsettled_specialis_posterior (duty_narrower True) (code_later True _)).symm⟩

/-! ## The readings not taken -/

/-- If the KZ only ends the sanction and leaves other duties alone, it allows nothing čl. 228 forbids. -/
theorem no_collision_if_silent (r : Person → Prop) (p : Person) : ¬ Collide (mayStop False) (mustContinue r) p :=
  fun h => h.2.2.elim fun _ hc => hc.1

/-- If čl. 228 speaks only of treatment under a measure still running, no situation falls under both. -/
theorem no_collision_if_measure_must_run (f : Prop) (p : Person) : ¬ Collide (mayStop f) (mustContinue fun q => ¬ Ended q) p :=
  fun h => h.2.1.1.2.1 h.1.1

/-- On conditional release, the treatment not completed. -/
def onConditionalRelease : Person :=
  { sanction := .prison, over := false, conditionallyReleased := true, reasonsCeased := false, completed := false }

/-- If čl. 228 also reaches the person on conditional release (`h`: further treatment can be needed there), it is not the narrower rule and the later KZ
prevails. -/
theorem settled_if_conditional_release_included (f : Prop) (h : needed.Holds onConditionalRelease) :
    Settled (mayStop f) (mustContinue fun p => p.over = true ∨ p.conditionallyReleased = true) := by
  refine ⟨⟨.posterior, rfl, code_later _ _⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (hp.2.2.1 onConditionalRelease ⟨rfl, Or.inr rfl, rfl, h⟩).elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)
  | posterior => exact absurd hp.2.2.2.2 (by show ¬ 20030801 < 19981201; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | h | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim id (fun h => h.1)

end BihLaw.Findings.Bih2268
