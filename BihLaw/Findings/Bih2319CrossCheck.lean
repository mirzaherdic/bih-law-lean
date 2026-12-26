import BihLaw.Defeasible

/-!
# BIH-2319, cross-check (MH-2152)

Second formalization, written without reading `BihLaw.Findings.Bih2319` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2152 and the text in `corpus/`. All articles are of the Zakon o državljanstvu BiH.

* Čl. 17: "Državljanstvo BiH se ne može izgubiti ako bi lice koje je u pitanju time ostalo bez državljanstva (apatrid), osim u
  slučaju utvrđenim članom 23. tačka a)." (withdrawal of a citizenship acquired by fraud)
* Čl. 19 st. 1: "Građanin koji je napunio 18 godina, koji živi u inostranstvu i ima državljanstvo druge države, ili mu je
  zagarantirano sticanje državljanstva druge države, ima pravo da se odrekne državljanstva BiH."
* Čl. 21: release may be granted to a person living in BiH who is 18, is not prosecuted (or has served the sentence), has paid
  what is due, "d) da je stekao ili mu je garantirano državljanstvo druge države", and has done military duty.

**When citizenship ends.** By renunciation and release (čl. 18 a, b) on delivery of the decision (čl. 19 st. 3, čl. 24 st. 1), not on
acquiring the other citizenship. Who has only a guarantee is then without any. Čl. 20 lets the renunciation be annulled at the request of
a person who 'nije steklo državljanstvo države koja mu je izdala garanciju': the law knows the gap, and mends it afterwards
and on request. Čl. 17 forbids that it arises.

**Can the articles be reconciled?**
* *Čl. 17 as a limit on čl. 19 and 21* (`docs/method/conflicts.md`, "A ban on using a power the same act gives"): the ban
  names the loss of citizenship, not renunciation or release, and a guarantee would never be enough: the words 'ili mu je
  zagarantirano' would do nothing, since whoever has another citizenship is covered by the words before them.
* *The guarantee as a special case that čl. 17 leaves alone*: taken alone, for people with no other citizenship, it is strictly narrower
  than čl. 17 (`settled_if_limb_alone`). But čl. 17 itself says which case it leaves out, čl. 23 tač. a, and no other. Nor are čl. 19 and 21
  written as rules for that group: each is one right on alternative conditions, and compared as written the scopes cross.
-/

namespace BihLaw.Findings.Bih2319CrossCheck

open BihLaw

/-- How the citizenship of BiH would be lost (čl. 18). -/
inductive Way where
  | renunciation
  | release
  /-- withdrawal under čl. 23 tač. a (fraud, false information, a concealed fact) -/
  | withdrawalForFraud
  /-- withdrawal under čl. 23 tač. b) to f) -/
  | otherWithdrawal
  deriving DecidableEq, Repr

structure Citizen where
  way : Way
  age : Nat
  /-- lives abroad (čl. 19); otherwise in BiH (čl. 21) -/
  livesAbroad : Bool
  /-- has the citizenship of another state now -/
  hasOther : Bool
  /-- another state has guaranteed that they will acquire its citizenship -/
  guaranteed : Bool
  /-- the citizen has asked to renounce or to be released -/
  applied : Bool
  /-- čl. 21 tač. b: no prosecution ex officio, or the sentence served -/
  noProceedings : Bool
  /-- čl. 21 tač. c: contributions, taxes and other dues paid -/
  duesPaid : Bool
  /-- čl. 21 tač. e: military duties done -/
  militaryDone : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- the citizenship of BiH is ended by delivering the decision -/
  | endCitizenship
  | keepCitizenship
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

/-- Čl. 19 st. 1 (with st. 3): 18 years, living abroad, another citizenship 'ili' the guarantee of one. The citizen may
renounce, and the citizenship ends. -/
def renounce : Norm Citizen Conduct where
  source := src "čl. 19 st. 1"
  scope s := s.way = .renunciation ∧ s.applied = true ∧ 18 ≤ s.age ∧ s.livesAbroad = true ∧
    (s.hasOther = true ∨ s.guaranteed = true)
  deontic := .permission fun _ c => c = .endCitizenship

/-- Čl. 21: a person living in BiH who asks for it and meets tač. a) to e). Release may be granted, and the citizenship ends. -/
def release : Norm Citizen Conduct where
  source := src "čl. 21 tač. d"
  scope s := s.way = .release ∧ s.applied = true ∧ 18 ≤ s.age ∧ s.livesAbroad = false ∧ s.noProceedings = true ∧
    s.duesPaid = true ∧ (s.hasOther = true ∨ s.guaranteed = true) ∧ s.militaryDone = true
  deontic := .permission fun _ c => c = .endCitizenship

/-- Čl. 17, 'osim u slučaju utvrđenim članom 23. tačka a)'. -/
def fraudException : Exception Citizen := ⟨src "čl. 17; čl. 23 tač. a", fun s => s.way = .withdrawalForFraud⟩

/-- Čl. 17: a person whom the loss would leave with no citizenship, that is one who has no other when the loss takes effect. The
citizenship cannot be lost, in whatever way. -/
def noStatelessness : Norm Citizen Conduct where
  source := src "čl. 17"
  scope s := s.hasOther = false
  exceptions := [fraudException]
  deontic := .duty fun _ c => c ≠ .endCitizenship

/-- A citizen of 30 living abroad, with no other citizenship and a guarantee from the state they live in, renounces. -/
def abroad : Citizen := ⟨.renunciation, 30, true, false, true, true, true, true, true⟩

/-- The same citizen living in BiH, who meets the other conditions of čl. 21 and asks for release. -/
def atHome : Citizen := ⟨.release, 30, false, false, true, true, true, true, true⟩

/-- The same two with a foreign citizenship in hand: čl. 19 and 21 cover them, čl. 17 does not. -/
def abroadWithOther : Citizen := { abroad with hasOther := true }
def atHomeWithOther : Citizen := { atHome with hasOther := true }

/-- A child: čl. 17 covers it, čl. 19 st. 1 and čl. 21 do not. -/
def minor : Citizen := { abroad with age := 10 }

theorem ban_applies {s : Citizen} (h : s.hasOther = false) (hw : s.way ≠ .withdrawalForFraud) :
    noStatelessness.applies s := by
  refine ⟨h, fun e he => ?_⟩
  simp [noStatelessness] at he
  subst he
  exact hw

/-- Čl. 19 st. 1 gives the citizen of `abroad` the right to renounce on the guarantee alone, and the citizenship ends when the
decision is delivered. They have no other then, so čl. 17 says it cannot be lost; renunciation is not the case it excepts. One act, crossing
conditions, no clause on priority: neither is settled. -/
theorem conflict : GenuineConflict renounce noStatelessness :=
  ⟨abroad,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [renounce, abroad]), ban_applies rfl (by decide),
      .endCitizenship, rfl, fun h => h rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := abroadWithOther) (by simp [renounce, abroadWithOther, abroad])
        (by simp [noStatelessness, abroadWithOther]))
      (not_moreSpecific_of (t := minor) rfl (by simp [renounce, minor]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same for release from citizenship of a person living in BiH (čl. 21 tač. d). -/
theorem conflict_release : GenuineConflict release noStatelessness :=
  ⟨atHome,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [release, atHome]), ban_applies rfl (by decide),
      .endCitizenship, rfl, fun h => h rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := atHomeWithOther) (by simp [release, atHomeWithOther, atHome])
        (by simp [noStatelessness, atHomeWithOther]))
      (not_moreSpecific_of (t := minor) rfl (by simp [release, minor, abroad]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Who already has another citizenship meets no obstacle in čl. 17. -/
theorem no_collision_with_other {s : Citizen} (h : s.hasOther = true) :
    ¬ Collide renounce noStatelessness s ∧ ¬ Collide release noStatelessness s := by
  constructor <;>
  · intro ⟨_, hb, _⟩
    have : s.hasOther = false := hb.1
    rw [h] at this
    cases this

/-- The guarantee of čl. 19 st. 1 cut out as a rule of its own, for people without another citizenship. -/
def renounceOnGuarantee : Norm Citizen Conduct :=
  { renounce with scope := fun s => renounce.scope s ∧ s.hasOther = false }

/-- Control: cut out like that, it is strictly narrower than čl. 17 and would prevail as *lex specialis*. This is the reading not
taken: čl. 17 names the only case it leaves out. -/
theorem settled_if_limb_alone : Settled renounceOnGuarantee noStatelessness :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, minor, rfl, fun h => by simp [renounceOnGuarantee, renounce, minor] at h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: with čl. 17 as a limit on čl. 19, the words 'ili mu je zagarantirano' add nobody to those who have another
citizenship already. -/
theorem guarantee_idle_if_limit {s : Citizen} (_ : renounce.scope s) (hl : ¬ noStatelessness.scope s) :
    s.hasOther = true := by
  cases hh : s.hasOther with
  | true => rfl
  | false => exact absurd hh hl

end BihLaw.Findings.Bih2319CrossCheck
