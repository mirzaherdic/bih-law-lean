import BihLaw.Defeasible

/-!
# BIH-2468, second formalization (MH-2284)

Written from the claim and the articles alone. Several workers of the Indirect Taxation Authority cause it damage and their shares cannot be
determined. The rulebook holds them jointly and severally liable (čl. 89 st. 3), so the Authority may claim the whole from one; the state
labour law has them pay in equal parts (čl. 67 st. 3) and keeps joint and several liability for an intentional criminal offence (st. 4).

What carries the result:

* **The labour law reaches the Authority's staff**: employees by Zakon o Upravi za indirektno oporezivanje čl. 34 st. 4, civil servants by
  čl. 1 st. 3 of the labour law where the civil service law is not contrary (it has no rule on damage by several persons). The Authority's
  own law sets the liability (čl. 64 st. 1) and says nothing on several workers.
* **'Solidarno odgovorni'** means that each owes the whole to the creditor. The rulebook adds that they compensate 'u jednakim dijelovima':
  read with the first words, that is how they share the burden among themselves. If it limited what the Authority may claim from each,
  nothing would collide (`no_conflict_if_equal_claims`).
* **St. 4 confirms the limit of st. 3**: joint and several liability is a special case with conditions of its own.
* **The clause on the rulebook** (čl. 57 st. 4 and čl. 64 st. 2 of the Authority's law) is no leave to depart from another law. Read so,
  it would settle the pair (`settled_if_law_gives_way`).
-/

namespace BihLaw.Findings.Bih2468CrossCheck

/-- Workers of the Authority have caused damage to it, and it claims compensation from one of them. -/
structure Situation where
  /-- How many of them caused it. -/
  workers : Nat
  /-- They are civil servants (`false`: employees). -/
  civilServants : Bool
  /-- The civil service law has a contrary rule (labour law čl. 1 st. 3). -/
  civilServiceLawContrary : Bool
  /-- At work or in connection with it. -/
  atWork : Bool
  /-- Intentionally or through gross negligence, each of them. -/
  intentOrGrossNegligence : Bool
  /-- The share of each can be determined. -/
  sharesKnown : Bool
  /-- Caused by an intentional criminal offence. -/
  intentionalCrime : Bool
  /-- The damage, in fening. -/
  damage : Nat
  deriving Repr, DecidableEq

/-- What the Authority claims from one of them, in fening. -/
abbrev Claim := Nat

def labourLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje"
    gazette := "Službeni glasnik BiH 6/20", article }

/-- Čl. 89 st. 3: "U slučaju kada nije moguće odrediti udio svakog zaposlenog u prouzrokovanoj šteti, smatra se da su solidarno odgovorni i
štetu nadoknađuju u jednakim dijelovima", under the conditions of st. 1 ("na radu ili u vezi s radom, namjerno ili iz krajnje nepažnje") and
2 ("više zaposlenih"). For every worker of the Authority (čl. 2 tač. a). -/
def jointly : Norm Situation Claim :=
  { source := rulebook "čl. 89 st. 3"
    scope := fun s => 2 ≤ s.workers ∧ s.atWork = true ∧ s.intentOrGrossNegligence = true ∧ s.sharesKnown = false
    deontic := .permission fun s c => c ≤ s.damage }

/-- Čl. 67 st. 4: "Ako je više zaposlenika prouzrokovalo štetu krivičnim djelom s umišljajem, za štetu odgovaraju solidarno." -/
def crime : Exception Situation :=
  { source := labourLaw "čl. 67 st. 4", holds := fun s => s.intentionalCrime = true }

/-- Čl. 67 st. 3: "Ako se za svakog zaposlenika ne može utvrditi dio štete koju je on prouzrokovao, smatra se da su svi zaposlenici
podjednako odgovorni i štetu naknađuju u jednakim dijelovima." St. 1: "na radu ili u vezi s radom namjerno ili krajnom nepažnjom". The
claim against one is at most the equal part. -/
def equalParts : Norm Situation Claim :=
  { source := labourLaw "čl. 67 st. 3; čl. 67 st. 4"
    scope := fun s => 2 ≤ s.workers ∧ s.atWork = true ∧ s.intentOrGrossNegligence = true ∧ s.sharesKnown = false ∧
      (s.civilServants = true → s.civilServiceLawContrary = false)
    exceptions := [crime]
    deontic := .duty fun s c => c * s.workers ≤ s.damage }

/-- Two employees damage the Authority's vehicle at work through gross negligence, for 2.000 KM; who caused what cannot be told. -/
def witness : Situation :=
  { workers := 2, civilServants := false, civilServiceLawContrary := false, atWork := true, intentOrGrossNegligence := true
    sharesKnown := false, intentionalCrime := false, damage := 200000 }

theorem equalParts_applies {s : Situation} (h : equalParts.scope s) (hc : s.intentionalCrime = false) : equalParts.applies s := by
  refine ⟨h, ?_⟩
  intro e he hs
  simp only [equalParts, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact absurd (hc.symm.trans hs) (by decide)

/-- **BIH-2468.** The rulebook lets the Authority claim the whole 2.000 KM from one of the two employees of the witness situation; under the
labour law each owes 1.000 KM. -/
theorem conflict : GenuineConflict jointly equalParts :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩,
    equalParts_applies ⟨by decide, rfl, rfl, rfl, fun h => by cases h⟩ rfl,
    200000, Nat.le_refl _, fun h => absurd (show 200000 * 2 ≤ 200000 from h) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for two civil servants, whose law has no rule on this. -/
theorem conflict_civil_servants : GenuineConflictAt jointly equalParts { witness with civilServants := true } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩,
    equalParts_applies ⟨by decide, rfl, rfl, rfl, fun _ => rfl⟩ rfl,
    200000, Nat.le_refl _, fun h => absurd (show 200000 * 2 ≤ 200000 from h) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- After an intentional criminal offence nothing collides: the labour law too holds them jointly liable. -/
theorem no_conflict_after_crime {s : Situation} (h : s.intentionalCrime = true) : ¬ GenuineConflictAt jointly equalParts s :=
  not_genuine_of_defeated (Or.inr ⟨crime, List.mem_cons_self .., h⟩)

/-- Control: 'u jednakim dijelovima' in the rulebook read as the limit of what may be claimed from each. -/
def equalClaims : Norm Situation Claim := { jointly with deontic := .permission fun s c => c * s.workers ≤ s.damage }

theorem no_conflict_if_equal_claims : ¬ GenuineConflict equalClaims equalParts :=
  fun ⟨_, hg⟩ => hg.1.2.2.elim fun _ h => h.2 h.1

/-- Control: the clause on the rulebook read as making čl. 67 st. 3 give way. -/
def givesWay : Norm Situation Claim := { equalParts with yields := fun src => src.act = jointly.source.act }

theorem settled_if_law_gives_way : Settled jointly givesWay := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih2468CrossCheck
