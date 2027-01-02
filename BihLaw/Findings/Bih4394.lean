import BihLaw.Defeasible

/-!
# BIH-4394: one public job in Tuzlanski kanton, two equal candidates, each with priority under another cantonal law (**rejected**: the later law prevails)

Formalized in MH-3754.

* Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom ("A") čl. 86 st. 4: bodies and legal persons of the canton or a municipality, financed from its budget 'sa učešćem od najmanje 25% dužni su
  pod jednakim uslovima prilikom prijema u radni odnos osigurati prioritet licima iz stava 1. ovog člana' (children without parental care, with a disability, of families with the permanent allowance; unemployed, registered,
  meeting the conditions of the job). St. 3 excludes who lost an earlier priority job by fault or with severance pay, or draws a family pension.
* Закон о допунским правима бранилаца и чланова њихових породица ("B") čl. 14 st. 5: bodies, institutions and legal persons founded by the canton, a city or a municipality 'дужни су обезбиједити предност лицима из чланова 1. и 2. овог
  закона'. St. 2 has the same exclusions.

**Dates of the two provisions** (read in the gazette issues on the Assembly's site, not in `corpus/`).
* A: the paragraph stands, as čl. 101, in the first consolidated text 5/12 (30. 4. 2012). The law in 13/16 (December 2016) added the city beside the municipality. The later amending laws (4/18, 12/20, 22/21, 5/22, 8/22, 10/22,
  14/22, 19/22, 12/23, 7/24) do not touch it; 18/23 only renumbers it.
* B: the paragraph was written by čl. 13 of the law in 6/20 (adopted 8. 5. 2020, in force on its publication), then as čl. 16 st. 5; čl. 14 st. 1 is of 9/23 (June 2023).
So B's rule is the later one. The theorem holds for any two days in that order.

**Priority.** One canton, one rank, two acts. Neither rule is narrower: each also governs hirings without a candidate of the other group (`not_narrower`). No clause orders them. *Lex posterior* decides: the veteran goes first.
That the legislator of 2020 did not speak of the older priority is no clause against this. If priority only meant priority over candidates who have none, nothing would collide at all (`no_collision_if_only_over_others`).
-/

namespace BihLaw.Findings.Bih4394

open BihLaw

/-- One vacancy. -/
structure Hiring where
  /-- a body, institution or legal person of the canton, a city or a municipality (A čl. 86 st. 4, B čl. 14 st. 5) -/
  publicEmployer : Bool
  /-- the share of its money from that budget, in percent (A čl. 86 st. 4) -/
  budgetShare : Nat
  /-- an unemployed, registered candidate of a group of A čl. 86 st. 1 who meets the conditions of the job, not excluded by st. 3 -/
  socialCandidate : Bool
  /-- an unemployed candidate of B čl. 1 or 2 who meets the conditions of the job, not excluded by B čl. 14 st. 2 -/
  veteranCandidate : Bool
  /-- nobody has a better result than the candidates with priority ('pod jednakim uslovima') -/
  equal : Bool
  deriving Repr

/-- Who gets the job. -/
inductive Choice where
  | social
  | veteran
  | other
  deriving DecidableEq, Repr

/-- A čl. 86 st. 4 with st. 1 and 3 (quoted above), in force from `day`. -/
def socialFirst (day : Nat) : Norm Hiring Choice :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law
        act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
        gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := "čl. 86 st. 1, 3, 4" }
    enacted := day
    scope := fun h => h.publicEmployer = true ∧ 25 ≤ h.budgetShare ∧ h.socialCandidate = true ∧ h.equal = true
    deontic := .duty fun _ c => c = .social }

/-- B čl. 14 st. 5 with st. 1 and 2 (quoted above), in force from `day`. It names no equal conditions; they are asked for here too, which only narrows the rule. -/
def veteranFirst (day : Nat) : Norm Hiring Choice :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law
        act := "Закон о допунским правима бранилаца и чланова њихових породица"
        gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst", article := "čl. 14 st. 1, 2, 5" }
    enacted := day
    scope := fun h => h.publicEmployer = true ∧ h.veteranCandidate = true ∧ h.equal = true
    deontic := .duty fun _ c => c = .veteran }

/-- A public institution paid wholly by the canton; a person who grew up without parental care and a demobilised veteran have the same result. -/
def witness : Hiring := ⟨true, 100, true, true, true⟩

/-- Taken literally, the two priorities cannot both be given. -/
theorem collide (dA dB : Nat) : Collide (socialFirst dA) (veteranFirst dB) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ h => Choice.noConfusion (h.1.symm.trans h.2)⟩

/-- Neither rule is the special one. -/
theorem not_narrower (dA dB : Nat) :
    ¬ MoreSpecific (socialFirst dA) (veteranFirst dB) ∧ ¬ MoreSpecific (veteranFirst dB) (socialFirst dA) :=
  ⟨fun h => Bool.noConfusion (h.1 ⟨true, 100, true, false, true⟩ ⟨rfl, by decide, rfl, rfl⟩).2.1,
    fun h => Bool.noConfusion (h.1 ⟨true, 100, false, true, true⟩ ⟨rfl, rfl, rfl⟩).2.2.1⟩

/-- The rule for veterans is the later one, and nothing points to the older rule: the pair is settled. -/
theorem settled {dA dB : Nat} (h0 : 0 < dA) (h : dA < dB) : Settled (veteranFirst dB) (socialFirst dA) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [veteranFirst, socialFirst], h0, h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (not_narrower dA dB).1 hp.2.2
  | posterior => exact Nat.lt_asymm h hp.2.2.2.2
  | superior =>
    rcases hp.1 with h | h | h
    · exact Nat.lt_irrefl _ h.2
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- So there is no genuine conflict. -/
theorem not_genuine {dA dB : Nat} (h0 : 0 < dA) (h : dA < dB) : ¬ GenuineConflict (socialFirst dA) (veteranFirst dB) :=
  fun ⟨_, hg⟩ => hg.2.2 (settled h0 h)

/-! ## Controls -/

/-- Priority read only as priority over candidates who have none. -/
def onlyOverOthers (n : Norm Hiring Choice) : Norm Hiring Choice := { n with deontic := .duty fun _ c => c ≠ .other }

theorem no_collision_if_only_over_others (dA dB : Nat) (s : Hiring) :
    ¬ Collide (onlyOverOthers (socialFirst dA)) (onlyOverOthers (veteranFirst dB)) s :=
  fun hc => hc.2.2 .veteran ⟨fun h => Choice.noConfusion h, fun h => Choice.noConfusion h⟩

/-- Were the two paragraphs of one day, nothing would order them and the conflict would be genuine: the result rests on the dates. -/
theorem genuine_if_same_day (d : Nat) : GenuineConflict (socialFirst d) (veteranFirst d) := by
  have key : ∀ {a b : Norm Hiring Choice}, a.source.jurisdiction = .canton "Tuzlanski" → ¬ MoreSpecific a b → a.enacted = b.enacted →
      (¬ b.yields a.source) → (¬ a.overrides b.source) → ¬ Settled a b := by
    intro a b _ hs hd hy ho ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => exact Nat.lt_irrefl _ (hd ▸ hp.2.2.2.2)
    | superior => cases hr
    | express => exact hp.elim hy fun h => ho h.1
  exact ⟨witness, collide d d, key rfl (not_narrower d d).1 rfl id id, key rfl (not_narrower d d).2 rfl id id⟩

end BihLaw.Findings.Bih4394
