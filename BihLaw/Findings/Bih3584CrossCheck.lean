import BihLaw.Defeasible

/-!
# BIH-3584, second formalization (MH-2538)

Written from the claim and the articles alone. The state law on concessions (32/02, in force since 15 November 2002) čl. 8 st. 2: whoever
was convicted of an offence, or is being tried, cannot be appointed to the Concession Commission. The state Krivični zakon (in force since
1 March 2003, čl. 252) caps the consequences of a conviction: none after a fine, a suspended sentence or a release from punishment (čl. 113
st. 2), and a ban on acquiring a right, a function included (čl. 114 st. 2 tač. a), for at most ten years after the punishment (čl. 115
st. 2); beyond that the convicted person may acquire every right (čl. 117 st. 1).

The norms collide. **Whether a rule of priority settles the collision depends on what is compared**, and the texts do not say:

* `conflict`: the code's articles are one rule on every bar that a conviction under the laws of BiH brings, and its limits are the content
  of that rule. Of čl. 8 st. 2 only what the code speaks of is compared: convictions under the laws of BiH. Then čl. 8 st. 2 is the
  narrower and the earlier rule, *specialis* and *posterior* point opposite ways, and nothing settles the pair.
* `settled_if_compared_whole`: čl. 8 st. 2 as written. It also reaches convictions under the entity codes, Brčko's or a foreign one, and
  čl. 13 st. 1 applies the general part to offences "propisanih u zakonima Bosne i Hercegovine". The conditions then cross and the later
  code prevails. `settled_if_limits_are_conditions` gives the same where the limits are read as conditions of the permission.
* `no_conflict_if_condition_of_office`: the clean record read as a requirement of the office and no consequence of the conviction.

After ten years a conviction may still stand: one to more than five and up to ten years of prison is erased only after fifteen (čl. 121
st. 1 tač. f). An erased one leaves the person "neosuđivan" (st. 7), outside čl. 8 st. 2.
-/

namespace BihLaw.Findings.Bih3584CrossCheck

inductive Sentence where
  | prison
  | fine
  | suspended
  | released
  deriving Repr, DecidableEq

/-- A person with a past before the criminal courts, and a right they want to acquire. -/
structure Situation where
  /-- The right is a seat on the Commission: proposed to the Parliamentary Assembly (čl. 8 st. 1). -/
  forCommission : Bool
  /-- Convicted by a final judgment. -/
  convicted : Bool
  /-- The conviction has been erased (čl. 121). -/
  erased : Bool
  /-- The offence is laid down in a law of BiH (čl. 13 st. 1). -/
  offenceOfStateLaw : Bool
  sentence : Sentence
  /-- The prison sentence has been served, remitted or is time-barred. -/
  punishmentOver : Bool
  /-- Full years since then. -/
  yearsSince : Nat
  /-- A security measure bars the function (čl. 117 st. 1, 73). -/
  securityMeasure : Bool
  /-- Criminal proceedings are running. -/
  proceedings : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | appoint
  | refuse
  deriving Repr, DecidableEq

def concessions : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o koncesijama Bosne i Hercegovine", gazette := "Službeni glasnik BiH 32/02, 56/04"
    article := "čl. 8 st. 2" }

def code : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article := "čl. 113 st. 2; čl. 115 st. 2; čl. 117 st. 1" }

/-- No bar from the conviction can stand any more. Čl. 113 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je … izrečena novčana
kazna, uvjetna osuda ili kad je učinilac oslobođen od kazne." Čl. 115 st. 2: "traju najduže deset godina od dana izdržane, oproštene ili
zastarjele kazne". -/
def BeyondLimits (s : Situation) : Prop :=
  s.sentence ≠ .prison ∨ (s.punishmentOver = true ∧ 10 < s.yearsSince)

/-- Čl. 8 st. 2 as written: "Lice koje je osuđivano zbog krivičnog djela ili se protiv njega vodi krivični postupak ne može biti imenovano
za člana Komisije." -/
def bar : Norm Situation Conduct :=
  { source := concessions, enacted := 20021115
    scope := fun s => s.forCommission = true ∧ ((s.convicted = true ∧ s.erased = false) ∨ s.proceedings = true)
    deontic := .duty fun _ c => c = .refuse }

/-- The same bar as to what the code speaks of: a conviction for an offence of the laws of BiH. -/
def barAfterStateConviction : Norm Situation Conduct :=
  { bar with scope := fun s => s.forCommission = true ∧ s.convicted = true ∧ s.erased = false ∧ s.offenceOfStateLaw = true }

/-- The code's rule on every bar from a conviction, its limits as content: čl. 117 st. 1 "mogu sticati sva prava, osim onih koja su im
ograničena mjerom sigurnosti ili nastupanjem pravne posljedice osude". -/
def limits : Norm Situation Conduct :=
  { source := code, enacted := 20030301
    scope := fun s => s.convicted = true ∧ s.offenceOfStateLaw = true
    deontic := .permission fun s c => c = .appoint ∧ BeyondLimits s ∧ s.securityMeasure = false }

/-- The same rule with the limits as conditions of the permission. -/
def mayAcquire : Norm Situation Conduct :=
  { limits with
    scope := fun s => s.convicted = true ∧ s.offenceOfStateLaw = true ∧ BeyondLimits s ∧ s.securityMeasure = false
    deontic := .permission fun _ c => c = .appoint }

/-- Sentenced by the Court of BiH to six years for an offence of the state code, served twelve years ago; no measure, no new proceedings. -/
def witness : Situation :=
  { forCommission := true, convicted := true, erased := false, offenceOfStateLaw := true, sentence := .prison, punishmentOver := true
    yearsSince := 12, securityMeasure := false, proceedings := false }

/-- A suspended sentence for such an offence, still in the record. -/
def suspendedWitness : Situation := { witness with sentence := .suspended, punishmentOver := false, yearsSince := 0 }

theorem collide : Collide limits bar witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩, .appoint,
    ⟨rfl, Or.inr ⟨rfl, by decide⟩, rfl⟩, fun h => by cases h⟩

theorem barAfterStateConviction_narrower : MoreSpecific barAfterStateConviction limits :=
  ⟨fun _ h => ⟨h.2.1, h.2.2.2⟩, { witness with forCommission := false }, ⟨rfl, rfl⟩, fun h => by cases h.1⟩

theorem unsettled : ¬ Settled limits barAfterStateConviction ∧ ¬ Settled barAfterStateConviction limits :=
  (unsettled_specialis_posterior (a := barAfterStateConviction) (b := limits) ⟨rfl, rfl, barAfterStateConviction_narrower⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩).symm

/-- **BIH-3584**, compared as to convictions under the laws of BiH: the code lets the person of the witness situation acquire the seat,
the law on concessions bars them for good. -/
theorem conflict : GenuineConflict limits barAfterStateConviction :=
  ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, .appoint,
    ⟨rfl, Or.inr ⟨rfl, by decide⟩, rfl⟩, fun h => by cases h⟩, unsettled⟩

/-- The same after a suspended sentence. -/
theorem conflict_suspended : GenuineConflict limits barAfterStateConviction :=
  ⟨suspendedWitness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, .appoint,
    ⟨rfl, Or.inl (by decide), rfl⟩, fun h => by cases h⟩, unsettled⟩

/-- A later norm that the earlier one is not narrower than prevails, if no clause orders the two. -/
theorem settled_of_later {a b : Norm Situation Conduct} (hj : a.source = code) (hb : b.source = concessions)
    (hea : a.enacted = 20030301) (heb : b.enacted = 20021115) (hs : ¬ MoreSpecific b a)
    (hy : ∀ src, ¬ a.yields src) (ho : ∀ src, ¬ b.overrides src) (hr : ∀ src, ¬ b.outranks src) : Settled a b := by
  refine ⟨⟨.posterior, rfl, ?_, ?_, ?_, ?_, ?_⟩, ?_⟩
  · simp [SameOrder, hj, hb, code, concessions]
  · simp [SameRank, hj, hb, code, concessions]
  · simp [hj, hb, code, concessions]
  · omega
  · omega
  · intro β hp
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => have h := hp.2.2.2.2; omega
    | express => exact hp.elim (hy _) (fun h => ho _ h.1)
    | superior =>
      rcases hp.1 with h | h | h
      · exact absurd h.2 (by rw [hj, hb]; decide)
      · exact absurd h.2.1 (by rw [hb]; decide)
      · exact hr _ h

/-- The other comparison: čl. 8 st. 2 whole also bars a person convicted under an entity code, whom čl. 13 st. 1 leaves to that code. The
conditions cross and the later code prevails. -/
theorem settled_if_compared_whole : Settled limits bar :=
  settled_of_later rfl rfl rfl rfl
    (not_moreSpecific_of (t := { witness with offenceOfStateLaw := false }) ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩ (fun h => by cases h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With the limits as conditions the bar also covers a person two years after prison, whom the permission does not: they cross again. -/
theorem settled_if_limits_are_conditions : Settled mayAcquire barAfterStateConviction :=
  settled_of_later rfl rfl rfl rfl
    (not_moreSpecific_of (t := { witness with yearsSince := 2 }) ⟨rfl, rfl, rfl, rfl⟩
      (fun h => h.2.2.1.elim (fun h => h rfl) (fun h => absurd h.2 (by decide))))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the clean record as a requirement of the office, which the code's limits on "pravne posljedice osude" do not reach. -/
def limitsWithoutRequirementsOfOffice : Norm Situation Conduct :=
  { limits with exceptions := [{ source := concessions, holds := fun s => s.forCommission = true }] }

theorem no_conflict_if_condition_of_office : ¬ GenuineConflict limitsWithoutRequirementsOfOffice barAfterStateConviction := by
  rintro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self .., hg.1.2.1.1.1⟩) hg

end BihLaw.Findings.Bih3584CrossCheck
