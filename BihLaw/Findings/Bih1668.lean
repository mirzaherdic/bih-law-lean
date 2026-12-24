import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1668: one-off aid for a disability below 60 %: due on any disability (Zakon o plaćama i naknadama u organima vlasti čl. 37) vs only from 60 % (Uredba o naknadama koje nemaju karakter plaće čl. 4 st. 3)

Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10, 111/12, 20/17) and
Uredba o naknadama koje nemaju karakter plaće (Službene novine Federacije BiH 29/25, 48/25). Formalized in MH-1238.

The texts.
* Law čl. 37: 'U slučaju povrede na radu, teške bolesti ili invalidnosti državnog službenika ili namještenika ili člana njegove uže
  porodice isplaćuje se jednokratna novčana pomoć u visini od dvije prosječne neto plaće …'
* Law čl. 43: 'Postupak ostvarivanja prava na naknade i visinu tih naknada, u skladu sa tim zakonskim odredbama, utvrđuje Vlada Federacije …'
* Decree čl. 4 st. 1: 'U slučaju nastanka teške invalidnosti ili teške bolesti državnog službenika i namještenika, ili člana njegove uže
  porodice, isplaćuje mu se jednokratna novčana pomoć u visini određenoj zakonom.' St. 2 lists the serious illnesses, 'kao i teške
  tjelesne povrede'. St. 3: 'Pravo na jednokratnu novčanu pomoć …, na osnovu teške invalidnosti ostvaruje se za utvrđeni stepen
  invalidnosti od najmanje 60%.'

The reading `conflict` rests on: in 'teške bolesti ili invalidnosti' the adjective belongs to the illness only. Grammar allows both.
For this one: the pay law of the police, passed in the same gazette issue (45/10), writes the same aid as 'teške invalidnosti ili teške
bolesti' (čl. 15), repeating the adjective where it wants it for both. If it belongs to both nouns, the decree only sets the degree
and the disability alone gives no collision (`apart_if_both`).

A second ground does not depend on that reading (`conflict_injury`): the law gives the aid for *every* injury at work, a ground the
decree leaves out. An injury at work that is no serious bodily injury and leaves 40 % gives a right under the law on either reading and
none under the decree. This one rests instead on reading čl. 4 as the whole of the conditions (čl. 1: the decree regulates 'uvjeti,
kriteriji i način ostvarivanja'; čl. 6: rights 'predviđena u odredbama čl. 2. do 5.' are realised by decision).

What does not decide it. The law is above the decree. Čl. 43 leaves the Government the procedure and the amount, 'u skladu sa tim
zakonskim odredbama', not a further condition; so it is no clause by which the law gives way.

The income census of čl. 42 ('oporezive naknade … uvjetovane su prihodovnim cenzusom', by a separate law that was not found) is an
exception to the law's norm; the witnesses are not excluded by it.
-/

namespace BihLaw.Findings.Bih1668

open BihLaw

/-- A request for the aid for a civil servant or employee of a federal body, or a member of the close family. -/
structure Case where
  /-- 'povreda na radu' -/
  injuryAtWork : Bool
  /-- a serious illness or a serious bodily injury (law: 'teška bolest'; decree čl. 4 st. 2) -/
  seriousIllness : Bool
  /-- the established degree of disability in per cent; 0: none ('utvrđeni stepen invalidnosti') -/
  disability : Nat
  /-- the income census of law čl. 42 excludes the person -/
  aboveCensus : Bool
  deriving DecidableEq, Repr

/-- What 'teške' belongs to in 'teške bolesti ili invalidnosti'. -/
inductive Teske where
  | illnessOnly
  | both
  deriving DecidableEq, Repr

/-- The disability čl. 37 asks for. For `both` the decree's own degree is taken as what 'teška' means, the reading most favourable to
the decree. -/
def Teske.disabled : Teske → Nat → Prop
  | .illnessOnly, d => 0 < d
  | .both, d => 60 ≤ d

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article }

/-- Law čl. 42 st. 1: 'Za korisnike naknada po ovom zakonu, oporezive naknade, osim plaće, uvjetovane su prihodovnim cenzusom.' -/
def census : Exception Case := { source := lawSrc "čl. 42 st. 1", holds := fun c => c.aboveCensus = true }

/-- Law čl. 37 (quoted above). Conditions encoded: an injury at work, or a serious illness, or a disability (`Teske`), of a person the
article names (every `Case`). Exception: `census`. Compliant: the aid is paid. -/
def aidDue (r : Teske) : Norm Case Bool :=
  { source := lawSrc "čl. 37", enacted := 20100730,
    scope := fun c => c.injuryAtWork = true ∨ c.seriousIllness = true ∨ r.disabled c.disability,
    exceptions := [census],
    deontic := .duty fun _ paid => paid = true }

/-- Decree čl. 4 st. 3 with st. 1 and 2 (quoted above). Conditions encoded: no serious illness or bodily injury of st. 2; a disability
established below 60 %. Compliant: the aid is not paid. -/
def refusedBelowSixty : Norm Case Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o naknadama koje nemaju karakter plaće",
        gazette := "Službene novine Federacije BiH 29/25, 48/25", article := "čl. 4 st. 3" }
    enacted := 20250419
    scope := fun c => c.seriousIllness = false ∧ 0 < c.disability ∧ c.disability < 60
    deontic := .duty fun _ paid => paid = false }

/-- A civil servant with an established disability of 40 %, not from an injury at work or a listed illness. -/
def disabled40 : Case := { injuryAtWork := false, seriousIllness := false, disability := 40, aboveCensus := false }

/-- An employee whom an injury at work, no serious bodily injury, left with a disability of 40 %. -/
def injured40 : Case := { disabled40 with injuryAtWork := true }

theorem collide_of {r : Teske} {c : Case} (h : (aidDue r).scope c) (hc : c.aboveCensus = false)
    (hd : refusedBelowSixty.scope c) : Collide (aidDue r) refusedBelowSixty c := by
  refine ⟨⟨h, ?_⟩, Norm.applies_of_no_exceptions rfl hd, fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩
  intro e he
  simp only [aidDue, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion (hc.symm.trans h)

/-- The witness in words: a civil servant has an established disability of 40 %, from neither an injury at work nor an illness on the
decree's list. The law orders the aid 'u slučaju … invalidnosti'; the decree gives it only from 60 %. A bylaw against its law, and no
clause by which either gives way. -/
theorem conflict : GenuineConflict (aidDue .illnessOnly) refusedBelowSixty :=
  ⟨disabled40,
    collide_of (Or.inr (Or.inr (by decide : 0 < 40))) rfl ⟨rfl, (by decide : 0 < 40), (by decide : 40 < 60)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Whatever 'teške' belongs to: an injury at work that leaves 40 % gives the aid under the law and not under the decree. -/
theorem conflict_injury (r : Teske) : GenuineConflict (aidDue r) refusedBelowSixty :=
  ⟨injured40, collide_of (Or.inl rfl) rfl ⟨rfl, (by decide : 0 < 40), (by decide : 40 < 60)⟩,
    unsettled_of_rank_ne (show Rank.law ≠ Rank.bylaw by decide) (fun h => h) (fun h => h)⟩

/-- Control: with 'teške' for both nouns, a disability that comes from no injury at work gives no collision. -/
theorem apart_if_both (c : Case) (hi : c.injuryAtWork = false) : ¬ Collide (aidDue .both) refusedBelowSixty c := by
  intro ⟨⟨h, _⟩, ⟨⟨h1, _, h3⟩, _⟩, _⟩
  rcases h with h | h | h
  · exact Bool.noConfusion (hi.symm.trans h)
  · exact Bool.noConfusion (h1.symm.trans h)
  · exact Nat.not_lt.2 h h3

end BihLaw.Findings.Bih1668
