import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0787, cross-check (MH-1136)

Second formalization, written without reading `BihLaw.Findings.Bih0787` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1136 and the text in `corpus/`: OZOSO = Okvirni zakon o
osnovnom i srednjem obrazovanju u BiH (18/03), ZSŠ = Zakon o odgoju i obrazovanju u srednjoj školi of
Zapadnohercegovački kanton (20/17, 11/24), OZSSO = Okvirni zakon o srednjem stručnom obrazovanju i obuci u BiH (63/08).

**The state's rule.** OZOSO čl. 51 st. 1: "Svaka škola ima školski odbor." St. 3: "Članovi školskog odbora biraju se iz
reda osoblja škole, osnivača škole, lokalne zajednice i roditelja, u skladu sa zakonom propisanom procedurom, a po
principu ravnopravne zastupljenosti predstavnika navedenih struktura." The law of the canton sets the procedure, not
the structures. 'Ravnopravna zastupljenost' may mean equal numbers or only that each structure is represented. The duty
below uses the weaker meaning (each has a member), so the result does not depend on the choice.

**The canton's rule.** ZSŠ čl. 102 st. 1: "Školski odbor srednje škole ima pet članova." St. 3: one representative of the
Government, one of the founder, two of the teachers' council, one of the parents. St. 8 has other rules for private
schools. St. 13 (the board reflects the national composition of the community) gives the local community no
representative.

**The founder's member.** Where the municipal council founded the school (ZSŠ čl. 21 st. 1), its member could be said
to speak for the local community too. The duty below counts that member for both, in the canton's favour; the
witness is a school the cantonal Assembly founded. The Government is the canton's executive, not the local community.
-/

namespace BihLaw.Findings.Bih0787CrossCheck

open BihLaw

/-- Who founded the school (ZSŠ čl. 21 st. 1 and 2). -/
inductive Founder where
  /-- "Skupština Županije" -/
  | assembly
  /-- "općinska/gradska vijeća" -/
  | council
  /-- "domaće pravne i fizičke osobe" -/
  | privatePerson
  deriving DecidableEq, Repr

/-- A secondary school whose board is to be appointed. -/
structure Situation where
  inCanton : Bool
  founder : Founder
  /-- the school gives secondary vocational education (technical, vocational, art school …), alone or beside a
  gymnasium programme -/
  vocational : Bool
  /-- the board was dismissed or its term ended with no new one, and a commission of three acts (ZSŠ čl. 103 st. 2) -/
  commission : Bool
  deriving DecidableEq, Repr

/-- The board as appointed: how many members represent each structure. -/
structure Conduct where
  government : Nat
  founder : Nat
  staff : Nat
  parents : Nat
  localCommunity : Nat
  deriving DecidableEq, Repr

def Conduct.size (b : Conduct) : Nat := b.government + b.founder + b.staff + b.parents + b.localCommunity

/-- Members who can speak for the local community: its own, and a municipal founder's. -/
def localVoices (s : Situation) (b : Conduct) : Nat :=
  b.localCommunity + if s.founder = .council then b.founder else 0

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zss (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u srednjoj školi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article }

/-- OZSSO čl. 16 st. 2: in vocational schools the members are chosen "među uposlenima u školi, osnivačima škole, roditeljima,
predstavnicima lokalne zajednice i tržišta rada": a special rule of the same legal order (OZOSO čl. 59 st. 5 applies
its principles to them only "do donošenja posebnog zakona"). -/
def vocationalRule : Exception Situation :=
  { source :=
      { jurisdiction := .state, rank := .law
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini"
        gazette := "Službeni glasnik BiH 63/08", article := "čl. 16 st. 2" }
    holds := fun s => s.vocational = true }

/-- ZSŠ čl. 103 st. 2: "ministar imenuje tročlano povjerenstvo, koje ima ovlaštenja školskog odbora". -/
def commissionActs : Exception Situation :=
  { source := zss "čl. 103 st. 2", holds := fun s => s.commission = true }

/-- OZOSO čl. 51 st. 1 and 3 (quoted above), binding the canton and its schools by čl. 1 st. 16. Conditions: any school.
Exception: vocational schools. Each of the four structures has a representative. -/
def stateNorm : Norm Situation Conduct :=
  { source := ozoso "čl. 51 st. 3; čl. 1 st. 16"
    enacted := 20030701
    scope := fun _ => True
    exceptions := [vocationalRule]
    deontic := .duty fun s b => 1 ≤ b.staff ∧ 1 ≤ b.founder ∧ 1 ≤ b.parents ∧ 1 ≤ localVoices s b }

/-- ZSŠ čl. 102 st. 1 and 3 (quoted above). Conditions: a secondary school in the canton founded by the Assembly or a
municipal or city council (private schools: st. 8). Exception: the commission of čl. 103. -/
def cantonNorm : Norm Situation Conduct :=
  { source := zss "čl. 102 st. 1, 3; čl. 21 st. 1"
    enacted := 20171124
    scope := fun s => s.inCanton = true ∧ s.founder ≠ .privatePerson
    exceptions := [commissionActs]
    deontic := .duty fun _ b =>
      b.size = 5 ∧ b.government = 1 ∧ b.founder = 1 ∧ b.staff = 2 ∧ b.parents = 1 }

theorem state_applies {s : Situation} (h : s.vocational = false) : stateNorm.applies s := by
  refine ⟨trivial, ?_⟩
  intro e he
  have : e = vocationalRule := by simpa [stateNorm] using he
  subst this
  simp [vocationalRule, h]

theorem canton_applies {s : Situation} (h : cantonNorm.scope s) (hc : s.commission = false) : cantonNorm.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  have : e = commissionActs := by simpa [cantonNorm] using he
  subst this
  simp [commissionActs, hc]

/-- The canton's five seats are all taken: none is left for the local community. -/
theorem no_local_seat {s : Situation} {b : Conduct}
    (h : b.size = 5 ∧ b.government = 1 ∧ b.founder = 1 ∧ b.staff = 2 ∧ b.parents = 1) (hf : s.founder = .assembly) :
    localVoices s b = 0 := by
  obtain ⟨h5, h1, h2, h3, h4⟩ := h
  have : b.localCommunity = 0 := by unfold Conduct.size at h5; omega
  simp [localVoices, hf, this]

/-- No board honours both in any non-vocational school the cantonal Assembly founded. -/
theorem collides (s : Situation) (hi : s.inCanton = true) (hf : s.founder = .assembly) (hv : s.vocational = false)
    (hc : s.commission = false) : Collide stateNorm cantonNorm s := by
  refine ⟨state_applies hv, canton_applies ⟨hi, by simp [hf]⟩ hc, ?_⟩
  intro b ⟨ha, hb⟩
  have h0 := no_local_seat (s := s) hb hf
  have h1 := ha.2.2.2
  omega

/-- A gymnasium founded by the Assembly of Zapadnohercegovački kanton, with a regular board to be appointed. -/
def witness : Situation := { inCanton := true, founder := .assembly, vocational := false, commission := false }

/-- The gymnasium's board must have a member from the local community (OZOSO) and has no seat for one (ZSŠ). Two legal
orders, and neither text gives way to the other (OZOSO leaves the procedure to the law, not the structures): genuine. -/
theorem conflict : GenuineConflict stateNorm cantonNorm :=
  ⟨witness, collides witness rfl rfl rfl rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The stronger reading of 'ravnopravna zastupljenost': the four structures have equal numbers. No board of the canton's
composition meets it, whoever founded the school and whoever the founder's member speaks for: two teachers, one founder. -/
theorem never_equal (b : Conduct) (h : b.founder = 1 ∧ b.staff = 2) : b.staff ≠ b.founder := by omega

/-- Control: on the weak reading alone, a school founded by a municipal council escapes if the founder's member
also speaks for the local community. The finding should not rest on such a school. -/
theorem municipal_founder_weak_reading :
    ∃ b, localVoices { witness with founder := .council } b = 1 ∧ b.size = 5 ∧ b.government = 1 ∧ b.founder = 1 ∧
      b.staff = 2 ∧ b.parents = 1 ∧ b.localCommunity = 0 :=
  ⟨⟨1, 1, 2, 1, 0⟩, by decide⟩

/-- Control: in a vocational school OZOSO čl. 51 st. 3 gives way to OZSSO čl. 16 st. 2, and this pair does not collide. -/
theorem no_collide_vocational (s : Situation) (h : s.vocational = true) : ¬ Collide stateNorm cantonNorm s :=
  not_collide_of_defeated_left ⟨vocationalRule, by simp [stateNorm], h⟩

end BihLaw.Findings.Bih0787CrossCheck
