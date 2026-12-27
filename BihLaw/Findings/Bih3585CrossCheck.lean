import BihLaw.Defeasible

/-!
# BIH-3585, second formalization (MH-2538)

Written from the claim and the articles alone. The law on the Central Bank (1/97, in force since 20 June 1997) čl. 11 st. 1 tač. c: the
Presidency removes a member of the Governing Board found guilty of an offence for which they were, or could be, sentenced to prison without
the option of a fine. The state Krivični zakon (in force since 1 March 2003) čl. 113 st. 2: no legal consequence of a conviction can follow
a suspended sentence. The end of a function in a public body or another legal person is such a consequence (čl. 114 st. 1 tač. a).

The norms collide for a member with a suspended sentence. **Whether a rule of priority settles it depends on what is compared**:

* `conflict`: tač. c has two alternatives. "Bio … osuđen na kaznu zatvora" never meets čl. 113 st. 2. "Mogao biti" covers those who got
  another sentence, and only these are compared, for offences of the laws of BiH. This half is narrower than čl. 113 st. 2 and earlier, so
  *specialis* and *posterior* point opposite ways.
* `settled_if_compared_whole`: tač. c whole also removes a member sent to prison, whom čl. 113 st. 2 does not protect. The conditions cross
  and the later code prevails. `settled_with_other_codes` gives the same for the second alternative alone, once it is seen that it also
  covers offences of the entity codes, to which the general part does not apply (čl. 13 st. 1).
* `no_conflict_if_removal_is_no_consequence`: consequences set in "po sili zakona" (čl. 113 st. 3), while here the Presidency decides;
  read so, the removal is a ground of its own and čl. 113 st. 2 does not reach it.
-/

namespace BihLaw.Findings.Bih3585CrossCheck

inductive Sentence where
  | prison
  | fine
  | suspended
  | released
  deriving Repr, DecidableEq

/-- A person found guilty of an offence by a final judgment, and a function they hold. -/
structure Situation where
  /-- The function is membership of the Governing Board of the Central Bank. -/
  boardMember : Bool
  /-- The offence carries prison without the option of a fine. -/
  prisonOnlyOffence : Bool
  /-- The offence is laid down in a law of BiH (Krivični zakon čl. 13 st. 1). -/
  offenceOfStateLaw : Bool
  sentence : Sentence
  deriving Repr, DecidableEq

/-- What happens to the function because of the conviction. -/
inductive Outcome where
  | keeps
  | removed
  deriving Repr, DecidableEq

def bank : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article := "čl. 11 st. 1" }

def code : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article := "čl. 113 st. 2; čl. 113 st. 1; čl. 114 st. 1" }

/-- Čl. 11 st. 1: "Predsjednišvo Bosne i Hercegovine odstranit će iz Vijeća svakog člana: … c. koji je proglašen krivim za prestup za koji
je bio, ili bi mogao biti, osuđen na kaznu zatvora bez mogućnosti plaćanja novčane kazne". No amending act changed it. -/
def removal : Norm Situation Outcome :=
  { source := bank, enacted := 19970620
    scope := fun s => s.boardMember = true ∧ s.prisonOnlyOffence = true
    deontic := .duty fun _ c => c = .removed }

/-- The second alternative alone: could have been sentenced to prison, and was not. A suspended sentence only fixes the punishment, which
is not carried out (Krivični zakon čl. 59 st. 1). -/
def removalNotImprisoned : Norm Situation Outcome :=
  { removal with scope := fun s => s.boardMember = true ∧ s.prisonOnlyOffence = true ∧ s.sentence ≠ .prison }

/-- That alternative for offences of the laws of BiH. -/
def removalCompared : Norm Situation Outcome :=
  { removal with
    scope := fun s => s.boardMember = true ∧ s.prisonOnlyOffence = true ∧ s.sentence ≠ .prison ∧ s.offenceOfStateLaw = true }

/-- Čl. 113 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učiniocu izrečena novčana kazna, uvjetna osuda ili
kad je učinilac oslobođen od kazne." The person keeps the function so far as the conviction goes. -/
def noConsequence : Norm Situation Outcome :=
  { source := code, enacted := 20030301
    scope := fun s => s.offenceOfStateLaw = true ∧ s.sentence ≠ .prison
    deontic := .permission fun _ c => c = .keeps }

/-- A member given a suspended sentence for an offence of the state code that carries prison only. -/
def witness : Situation :=
  { boardMember := true, prisonOnlyOffence := true, offenceOfStateLaw := true, sentence := .suspended }

theorem noConsequence_applies : noConsequence.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩

theorem collide : Collide noConsequence removal witness :=
  ⟨noConsequence_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .keeps, rfl, fun h => by cases h⟩

theorem unsettled : ¬ Settled noConsequence removalCompared ∧ ¬ Settled removalCompared noConsequence :=
  (unsettled_specialis_posterior (a := removalCompared) (b := noConsequence)
    ⟨rfl, rfl, fun _ h => ⟨h.2.2.2, h.2.2.1⟩, { witness with boardMember := false }, ⟨rfl, by decide⟩, fun h => by cases h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩).symm

/-- **BIH-3585**, the second alternative of tač. c compared for offences of the laws of BiH: the Presidency must remove the member of the
witness situation, and the code lets no function end because of that conviction. -/
theorem conflict : GenuineConflict noConsequence removalCompared :=
  ⟨witness, ⟨noConsequence_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩, .keeps, rfl, fun h => by cases h⟩,
    unsettled⟩

/-- The later code prevails over a norm of the bank law that is not narrower. -/
theorem settled_of_later {b : Norm Situation Outcome} (hb : b.source = bank) (heb : b.enacted = 19970620)
    (hs : ¬ MoreSpecific b noConsequence) (ho : ∀ src, ¬ b.overrides src) (hr : ∀ src, ¬ b.outranks src) :
    Settled noConsequence b := by
  refine ⟨⟨.posterior, rfl, ?_, ?_, ?_, ?_, ?_⟩, ?_⟩
  · simp [SameOrder, hb, noConsequence, code, bank]
  · simp [SameRank, hb, noConsequence, code, bank]
  · simp [hb, noConsequence, code, bank]
  · omega
  · rw [heb]; decide
  · intro β hp
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => have h := hp.2.2.2.2; rw [heb] at h; exact absurd h (by decide)
    | express => exact hp.elim (fun h => h) (fun h => ho _ h.1)
    | superior =>
      rcases hp.1 with h | h | h
      · exact absurd h.2 (by rw [hb]; decide)
      · exact absurd h.2.1 (by rw [hb]; decide)
      · exact hr _ h

/-- Tač. c whole: a member sent to prison falls under it and not under čl. 113 st. 2. -/
theorem settled_if_compared_whole : Settled noConsequence removal :=
  settled_of_later rfl rfl
    (not_moreSpecific_of (t := { witness with sentence := .prison }) ⟨rfl, rfl⟩ (fun h => h.2 rfl)) (fun _ h => h) (fun _ h => h)

/-- The second alternative with offences of the other codes: a suspended sentence under an entity code. -/
theorem settled_with_other_codes : Settled noConsequence removalNotImprisoned :=
  settled_of_later rfl rfl
    (not_moreSpecific_of (t := { witness with offenceOfStateLaw := false }) ⟨rfl, rfl, by decide⟩ (fun h => by cases h.1))
    (fun _ h => h) (fun _ h => h)

/-- Control: the removal as a ground of its own, decided by the Presidency, and no "pravna posljedica osude". -/
def noConsequenceBesideRemoval : Norm Situation Outcome :=
  { noConsequence with exceptions := [{ source := bank, holds := fun s => s.boardMember = true }] }

theorem no_conflict_if_removal_is_no_consequence : ¬ GenuineConflict noConsequenceBesideRemoval removalCompared := by
  rintro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self .., hg.1.2.1.1.1⟩) hg

end BihLaw.Findings.Bih3585CrossCheck
