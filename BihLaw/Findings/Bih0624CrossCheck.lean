import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0624, cross-check (MH-718)

Second formalization, written without reading `BihLaw.Findings.Bih0624` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-718 and the text in
`corpus/fbih/uredba-o-sumama/` (Uredba o šumama, Službene novine Federacije BiH 83/09 with 26/10, 38/10 and
60/11 applied by the project; the correction 33/10 is not read, `meta.json` notes).

**The texts** (čl. 6, as 26/10 čl. 2 left it: a new st. 3 inserted, "Dosadašnji st. 3., 4., 5., 6. i 7.
postaju st. 4., 5., 6., 7. i 8."):

* st. 4: "Doznaka i sječa stabala ne može se vršiti u šumama za koje imovinsko-pravni odnosi nisu riješeni,
  granice utvrđene i na terenu vidno i na propisani način obilježene." A prohibition addressed to whoever
  marks or fells; it names no body, no procedure and no decision.
* st. 5: "Doznaka stabala za sječu i obim šumsko-uzgojnih radova u privatnim šumama vrši se na osnovu
  rješenja kantonalne uprave." The only paragraph of čl. 6 that provides for a 'rješenje'.
* st. 6: "Doznaka i sječa stabala, odnosno površina za sječu, može se odobriti samo vlasniku koji pribavi i
  podnese dokaze o pravu vlasništva." (an approval; taken, conservatively, as a decision too).
* st. 7: "Protiv rješenja iz stava 4. ovog člana može se izjaviti žalba Federalnom ministarstvu u roku od
  osam dana od dana prijema istog."

**The rule.** st. 7 gives a right of appeal (a permission: lodge an appeal to the Federal Ministry within
eight days of receipt). Its one condition: the party has received a decision "iz stava 4. ovog člana", a
decision st. 4 provides for. The act uses "iz stava N" for what paragraph N provides (čl. 47 st. 4 "naknadu iz stava 1. ovog
člana", the charge st. 1 sets; čl. 58 st. 2 "Do donošenja šumsko privrednih osnova iz stava 1. ovog
člana", the plans st. 1 requires).
A situation is a decision received by a party, with the provision it was issued under (`Basis`); a
decision is issued only under a provision that provides for one (`Decision.basis_ok`). st. 4 provides for
none, so no decision is "iz stava 4." and the condition never holds (`defect`).

**Readings.**

* *The decision of st. 5* (the cantonal administration's decision on marking in private forests, which
  st. 6, then the appeal paragraph, cited as st. 4 in 83/09): the reference very likely meant; on it the
  rule is live (`st5_reading_live`). The text, as 26/10 left it, does not say it.
* *A decision that applies st. 4* (a refusal of marking because ownership or boundaries are not settled) is
  a decision under st. 5 or st. 6, which st. 4's prohibition only informs; it is "iz stava 5." or "iz
  stava 6.", not "iz stava 4.". The same act writes this distinction itself: čl. 56 tač. 2 punishes felling
  "bez prethodno izdatog rješenja i doznake (član 6. stav 4.)", citing the decision on marking by its 83/09
  number, the paragraph that provided for it.
* The eight days and the Federal Ministry are the content of the permission, not conditions; `DeadRule`
  concerns the condition only.
-/

namespace BihLaw.Findings.Bih0624CrossCheck

open BihLaw

/-- Provisions under which a decision touching marking and felling can be issued. -/
inductive Basis where
  /-- čl. 6 st. 4: a prohibition of marking and felling; provides for no decision -/
  | c6st4
  /-- čl. 6 st. 5: "na osnovu rješenja kantonalne uprave" -/
  | c6st5
  /-- čl. 6 st. 6: marking and felling "može se odobriti samo vlasniku …" -/
  | c6st6
  /-- any other provision (čl. 2 st. 3, čl. 38, čl. 47 st. 4, other acts), conservatively one that may -/
  | other
  deriving DecidableEq, Repr

/-- The provision's text provides for a decision. Only čl. 6 st. 4 is `false`: its words forbid marking
and felling and name no body and no decision. -/
def Basis.providesDecision : Basis → Bool
  | .c6st4 => false
  | .c6st5 => true
  | .c6st6 => true
  | .other => true

/-- A decision ('rješenje') received by a party. -/
structure Decision where
  /-- the provision the decision was issued under -/
  basis : Basis
  /-- days since the party received it -/
  daysSinceReceipt : Nat
  /-- a decision is issued only under a provision that provides for one -/
  basis_ok : basis.providesDecision = true

/-- An appeal the party may lodge. -/
structure Appeal where
  toFederalMinistry : Bool
  dayLodged : Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o šumama"
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11", article }

/-- čl. 6 st. 7: "Protiv rješenja iz stava 4. ovog člana može se izjaviti žalba Federalnom ministarstvu u
roku od osam dana od dana prijema istog." Condition: a decision "iz stava 4.", i.e. issued under st. 4.
Content: an appeal to the Federal Ministry within eight days of receipt. -/
def appealSt7 : Norm Decision Appeal :=
  { source := src "čl. 6 st. 7"
    enacted := 20091231
    scope := fun d => d.basis = .c6st4
    deontic := .permission fun _ a => a.toFederalMinistry = true ∧ a.dayLodged ≤ 8 }

/-- No decision is issued under čl. 6 st. 4, which provides for none: the appeal of st. 7 has no object,
so its condition holds in no situation. -/
theorem defect : DeadRule appealSt7 := by
  intro d h
  have hok := d.basis_ok
  simp only [appealSt7] at h
  rw [h] at hok
  exact Bool.false_ne_true hok

/-- Control: read as the appeal against the decision of st. 5 (the paragraph 83/09 numbered 4), the rule
is live: a decision of the cantonal administration on marking in a private forest, received today. -/
def appealSt5Reading : Norm Decision Appeal :=
  { appealSt7 with scope := fun d => d.basis = .c6st5 }

theorem st5_reading_live : ¬ DeadRule appealSt5Reading :=
  not_deadRule_of_scope (s := ⟨.c6st5, 0, rfl⟩) rfl

end BihLaw.Findings.Bih0624CrossCheck
