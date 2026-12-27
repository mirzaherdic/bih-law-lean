import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3737, cross-check (MH-2556)

Second formalization, written without reading `BihLaw.Findings.Bih3737` or the finding's explanation
(docs/method/cross-check.md). Written from the claim, `corpus/rs/zakon-o-zastiti-na-radu/` and
`corpus/rs/zakon-o-prekrsajima-republike-srpske/`.

* Zakon o zaštiti na radu čl. 64 st. 1: "Novčanom kaznom od 2.500 do 15.000 KM kazniće se za prekršaj poslodavac ako: …". čl. 3
  st. 1: the employer is "svako pravno i fizičko lice koje zapošljava jednog ili više radnika". In force from 12. 1. 2008.
* Zakon o prekršajima čl. 43 st. 3: "Za prekršaj propisan zakonom novčana kazna ne može se propisati za fizičko lice u iznosu većem
  od 10.000 KM, za odgovorno lice u pravnom licu i preduzetniku u iznosu većem od 20.000 KM, a za pravno lice u iznosu većem od
  200.000 KM." St. 4 is the rule for misdemeanours of decrees and decisions, st. 5 the one for taxes, customs and finance. In
  force from 26. 7. 2014. čl. 4 st. 2: bodies that lay down misdemeanours may do so only 'u granicama koje određuje ovaj zakon'.
* čl. 21 st. 1 lists the 'fizičko lice' and the 'preduzetnik' apart. An entrepreneur's limit is 20.000 KM, so the conflict is only for
  a natural person who employs and is no entrepreneur.

**Priority.** The safety law is the earlier and special one, the misdemeanour law the later and general one, and the latter has no
clause on older laws (its final provisions, čl. 241 to 245, were read; čl. 113 st. 2 of the FBiH law has no counterpart).
-/

namespace BihLaw.Findings.Bih3737CrossCheck

open BihLaw

/-- Who is liable (Zakon o prekršajima čl. 21 st. 1). -/
inductive Lice where
  /-- a natural person who is not an entrepreneur -/
  | fizicko
  | preduzetnik
  | odgovorno
  | pravno
  deriving Repr, DecidableEq

/-- What lays the misdemeanour down. -/
inductive Prekrsaj where
  /-- čl. 64 st. 1 of the safety law -/
  | zastitaNaRadu
  /-- another law; `finansije`: in the field of taxes, customs and finance (čl. 43 st. 5) -/
  | drugiZakon (finansije : Bool)
  /-- a decree or decision of the Government or an assembly (čl. 43 st. 4) -/
  | podzakonski
  deriving Repr, DecidableEq

structure Situation where
  lice : Lice
  brojRadnika : Nat
  prekrsaj : Prekrsaj

/-- The highest fine of čl. 43 st. 3, in KM. -/
def najvise : Lice → Nat
  | .fizicko => 10000
  | .preduzetnik => 20000
  | .odgovorno => 20000
  | .pravno => 200000

/-- čl. 64 st. 1 of the safety law. Conditions: a breach of st. 1 by an employer, a legal or natural person with at least one worker
(čl. 3 st. 1); the responsible person has a fine of its own in st. 2. The conduct is the fine in KM: 2.500 to 15.000 is allowed. -/
def safetyFine : Norm Situation Nat :=
  { source :=
      { jurisdiction := .rs
        rank := .law
        act := "Zakon o zaštiti na radu"
        gazette := "Službeni glasnik Republike Srpske 1/08, 13/10"
        article := "čl. 64 st. 1" }
    enacted := 20080112
    scope := fun s => s.prekrsaj = .zastitaNaRadu ∧ 1 ≤ s.brojRadnika ∧ s.lice ≠ .odgovorno
    deontic := .permission fun _ iznos => 2500 ≤ iznos ∧ iznos ≤ 15000 }

/-- čl. 43 st. 5 of the misdemeanour law: taxes, customs and finance have a limit of their own. -/
def financeException : Exception Situation :=
  { source :=
      { jurisdiction := .rs
        rank := .law
        act := "Zakon o prekršajima Republike Srpske"
        gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23"
        article := "čl. 43 st. 5" }
    holds := fun s => s.prekrsaj = .drugiZakon true }

/-- čl. 43 st. 3 of the misdemeanour law. Condition: a misdemeanour laid down by a law. The fine is at most the limit of the person. -/
def fineLimit : Norm Situation Nat :=
  { source :=
      { jurisdiction := .rs
        rank := .law
        act := "Zakon o prekršajima Republike Srpske"
        gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23"
        article := "čl. 43 st. 3" }
    enacted := 20140726
    scope := fun s => s.prekrsaj ≠ .podzakonski
    exceptions := [financeException]
    deontic := .duty fun s iznos => iznos ≤ najvise s.lice }

/-- A natural person, no entrepreneur, employs two workers and breaks čl. 64 st. 1. -/
def witness : Situation := { lice := .fizicko, brojRadnika := 2, prekrsaj := .zastitaNaRadu }

theorem safetyFine_witness : safetyFine.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : 1 ≤ 2), by decide⟩

theorem fineLimit_witness : fineLimit.applies witness := by
  refine ⟨by simp [fineLimit, witness], ?_⟩
  intro e he
  simp only [fineLimit, List.mem_singleton] at he
  subst he
  simp [financeException, witness]

theorem clash : Deontic.Clash safetyFine.deontic fineLimit.deontic witness :=
  ⟨15000, ⟨by decide, by decide⟩, (by decide : ¬ 15000 ≤ 10000)⟩

/-- The safety law's fine is the special rule: every breach of its čl. 64 is a misdemeanour laid down by a law, not the reverse. -/
theorem special : PrevailsBy .specialis safetyFine fineLimit := by
  refine ⟨rfl, rfl, ?_, { witness with prekrsaj := .drugiZakon false }, ?_, ?_⟩
  · intro t h
    have h1 : t.prekrsaj = .zastitaNaRadu := h.1
    simp [fineLimit, h1]
  · simp [fineLimit]
  · simp [safetyFine]

/-- The misdemeanour law is the later act. -/
theorem later : PrevailsBy .posterior fineLimit safetyFine :=
  ⟨rfl, rfl, by simp [fineLimit, safetyFine], by decide, by decide⟩

/-- **The conflict.** For the employer in `witness` čl. 64 st. 1 allows a fine of 15.000 KM and čl. 43 st. 3 none over 10.000 KM. The
special law is the earlier one, the later law the general one, so neither rule of priority decides. -/
theorem conflict : GenuineConflict safetyFine fineLimit :=
  ⟨witness, ⟨safetyFine_witness, fineLimit_witness, clash⟩, unsettled_specialis_posterior special later⟩

/-- Control: for a legal person or an entrepreneur the whole range is within the limit. -/
theorem no_collision_otherwise (s : Situation) (h : s.lice ≠ .fizicko) : ¬ Collide safetyFine fineLimit s := by
  intro ⟨_, _, c, hp, hn⟩
  apply hn
  have hc : c ≤ 15000 := hp.2
  show c ≤ najvise s.lice
  cases hl : s.lice with
  | fizicko => exact absurd hl h
  | preduzetnik => simp only [najvise]; omega
  | odgovorno => simp only [najvise]; omega
  | pravno => simp only [najvise]; omega

/-! ## Added in the comparison with the first module (MH-2556) -/

/-- The limit for natural persons taken as a rule of its own. -/
def naturalLimit : Norm Situation Nat :=
  { fineLimit with scope := fun s => s.lice = .fizicko ∧ s.prekrsaj ≠ .podzakonski }

/-- The fine of čl. 64 st. 1 for employers who are natural persons, taken as a rule of its own. -/
def naturalFine : Norm Situation Nat :=
  { safetyFine with scope := fun s => s.lice = .fizicko ∧ s.prekrsaj = .zastitaNaRadu ∧ 1 ≤ s.brojRadnika }

/-- With both rules divided by the class of offender the conflict stays: the fine is still special and earlier. -/
theorem conflict_by_class : GenuineConflict naturalFine naturalLimit := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 1 ≤ 2)⟩,
    ⟨⟨rfl, by simp [witness]⟩, fineLimit_witness.2⟩, clash⟩, unsettled_specialis_posterior ?_ ?_⟩
  · refine ⟨rfl, rfl, ?_, { witness with prekrsaj := .drugiZakon false }, ⟨rfl, by simp⟩, ?_⟩
    · intro t h
      have h1 : t.prekrsaj = .zastitaNaRadu := h.2.1
      exact ⟨h.1, by simp [h1]⟩
    · simp [naturalFine]
  · exact ⟨rfl, rfl, by simp [naturalLimit, naturalFine, fineLimit, safetyFine], by decide, by decide⟩

/-- Control: with the limit alone divided and čl. 64 st. 1 left whole, the conditions cross and the later law prevails. Alternatives
are divided on both sides or on neither, so the module does not follow it. -/
theorem settled_if_only_limit_divided : Settled naturalLimit safetyFine := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [naturalLimit, fineLimit, safetyFine], by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have h' := (h.2.2.1 { witness with lice := .pravno } ⟨rfl, (by decide : 1 ≤ 2), by decide⟩).1
    cases h'
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior => simp [PrevailsBy, SameOrder, StateConstitutionOver, naturalLimit, fineLimit, safetyFine, Rank.Above] at h
  | express => simp [PrevailsBy, naturalLimit, fineLimit, safetyFine] at h

/-- Control: if čl. 43 st. 3 speaks only to whoever lays a fine down and not to the court, nothing collides. -/
theorem no_conflict_if_legislator_only :
    ¬ GenuineConflict safetyFine { fineLimit with deontic := .duty fun _ _ => True } :=
  fun ⟨_, ⟨_, _, _, _, hn⟩, _⟩ => hn trivial

end BihLaw.Findings.Bih3737CrossCheck
