import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3501: an offence under a law with a set duration is punished under that law whenever it is tried (RS Krivični zakonik čl. 9 st. 3) vs the milder new law (RS Constitution čl. 110 st. 3; Covenant čl. 15 st. 1)

Formalized in MH-2473. The candidate (MH-2341) named the Covenant only; the Constitution of Republika Srpska has the same rule, binds the RS courts directly and stands above the code, so
`conflict` rests on it and `conflict_covenant` is the second result.

**The code** (64/17 to 78/26, all gazettes in `kzSource`), čl. 9 st. 3: 'Na učinioca krivičnog djela koje je propisano zakonom sa određenim vremenskim trajanjem, primijeniće se taj zakon bez obzira
na to kada mu se sudi, osim ako tim zakonom nije drugačije određeno.' St. 2 has the rule of the mildest law; st. 3 takes these laws out of it, with no exception for a milder new one.

**The Constitution of Republika Srpska**, čl. 110 st. 3: 'Kažnjiva djela utvrđuju se i kazne za njih izriču prema zakonu, odnosno prema drugom propisu, koji je važio u vrijeme izvršenja dela, osim
ako je novi zakon, odnosno propis, blaži za učinioca.' No exception for laws with a set duration. Čl. 108 st. 1: laws must agree with the Constitution. Čl. 121 st. 2: courts judge 'na osnovu
Ustava i zakona'.

**The Covenant** (unofficial Bosnian translation), čl. 15 st. 1, third sentence: 'Ako poslije izvršenja ovog krivičnog djela zakon predviđa lakšu kaznu, krivac treba da se koristi time.' Čl. 4 st. 2
allows no derogation from čl. 15, and čl. 50 extends the Covenant to all parts of federal states.

Modelling choices.
* 'Osim ako je novi zakon … blaži' is read as: then the new law is applied. If the words only lifted the order to apply the old law and left the choice to the legislator, čl. 9 st. 3 could fill
  the room and nothing would collide (`no_collision_if_only_lifted`). Not taken: the sentence says by which law penalties are imposed, and it would then say nothing for the milder case.
* **Only a new law on the same act counts.** Where the law with a set duration merely expires, no new law is milder and both rules order the old one (`no_collision_if_only_expired`). That is the usual
  reason for čl. 9 st. 3; its words ('bez obzira na to kada mu se sudi') go further. If they were limited to expiry, nothing would collide (`no_collision_if_expiry_only`).
* 'Blaži' is judged for the offender. Here a law that lays down only a fine is milder than one that lays down prison, and of two prison bands the one that is lower at one end and not higher at the
  other. Other comparisons are not decided; the witness is the clearest case.
* Mitigation (čl. 53, 54 st. 1 tač. 3) takes a minimum of five years down to three, never to a fine: `no_way_out_by_mitigation`.
* The Covenant is read as speaking to the court: 'niko ne može biti osuđen', 'krivac treba da se koristi time'. If it bound only the state as a party (čl. 2), it would ask nothing of the court's
  sentence (`no_collision_if_covenant_binds_only_state`); the result on the Constitution does not depend on that.
* Priority: law against constitution, and entity against state: no reconciling rule. *Lex superior* names the Constitution (`constitution_superior`) and does not cure čl. 9 st. 3.
* No RS law with a set duration and penal provisions is in corpus/: the clash is between two rules, with no known case.
-/

namespace BihLaw.Findings.Bih3501

/-- What a criminal law lays down for the act. -/
inductive Law where
  /-- A fine only. -/
  | fine
  /-- Prison from `lo` to `hi` months. -/
  | prison (lo hi : Nat)
  deriving DecidableEq, Repr

/-- Conduct: the penalty the court imposes. -/
inductive Penalty where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- The penalty is one the law lays down: the court applies that law. -/
def Law.allows : Law → Penalty → Prop
  | .fine, .fine => True
  | .prison lo hi, .prison m => lo ≤ m ∧ m ≤ hi
  | _, _ => False

/-- The new law `n` is milder for the offender than the old law `o` (see the header). -/
def Milder : Law → Law → Prop
  | .fine, .prison _ _ => True
  | .prison a b, .prison c d => a ≤ c ∧ b ≤ d ∧ (a < c ∨ b < d)
  | _, _ => False

/-- An offence being tried in Republika Srpska, before a final judgment. -/
structure Trial where
  /-- The law in force when the act was committed. -/
  old : Law
  /-- That law was passed for a set time ('zakonom sa određenim vremenskim trajanjem'). -/
  setDuration : Bool
  /-- That law itself provides otherwise about later trials. -/
  providesOtherwise : Bool
  /-- A new law that lays down a penalty for the same act, in force since the act; `none` if the old law only expired. -/
  new : Option Law
  deriving Repr

/-- A new law is there and it is milder. -/
def NewMilder (s : Trial) : Prop := ∃ n, s.new = some n ∧ Milder n s.old

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

def constitutionSource : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article := "čl. 110 st. 3" }

def covenantSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article := "čl. 15 st. 1" }

/-- Čl. 9 st. 3, quoted above. Condition: the offence is laid down by a law with a set duration. Exception: that law provides otherwise. Compliant: a penalty of that law. -/
def durationRule : Norm Trial Penalty :=
  { source := kzSource "čl. 9 st. 3"
    scope := fun s => s.setDuration = true
    exceptions := [{ source := kzSource "čl. 9 st. 3 (osim ako tim zakonom nije drugačije određeno)", holds := fun s => s.providesOtherwise = true }]
    deontic := .duty fun s c => s.old.allows c }

/-- Constitution čl. 110 st. 3, quoted above. Every offence. Compliant: a penalty of the new law if there is one and it is milder, otherwise one of the law in force at the time of the act. -/
def constitution : Norm Trial Penalty :=
  { source := constitutionSource
    scope := fun _ => True
    deontic := .duty fun s c => (∀ n, s.new = some n → Milder n s.old → n.allows c) ∧ (¬ NewMilder s → s.old.allows c) }

/-- Covenant čl. 15 st. 1, third sentence, quoted above. Condition: a law after the act lays down a lighter penalty. Compliant: a penalty of that law. -/
def covenant : Norm Trial Penalty :=
  { source := covenantSource
    scope := NewMilder
    deontic := .duty fun s c => ∀ n, s.new = some n → Milder n s.old → n.allows c }

/-- Witness: a law passed for one year punishes an act with five to fifteen years; after it has run out a new law lays down a fine for the same act. -/
def witness : Trial := { old := .prison 60 180, setDuration := true, providesOtherwise := false, new := some .fine }

theorem duration_applies : durationRule.applies witness :=
  ⟨rfl, by
    intro e he h
    cases List.mem_singleton.1 he
    exact Bool.noConfusion h⟩

/-- No penalty is both one of the old law and one of the new. -/
theorem no_common_penalty (c : Penalty) (h : witness.old.allows c) (h' : Law.fine.allows c) : False := by
  cases c with
  | fine => exact h
  | prison _ => exact h'

/-- The witness in words: a law passed for one year for a shortage punishes hoarding a certain good with five to fifteen years. Someone hoards it that year and is tried two years later, when a new law
punishes the same act with a fine only. Čl. 9 st. 3 orders the court to apply the old law, so at least five years; the Constitution has the penalty imposed under the milder new law, so a fine. -/
theorem conflict : GenuineConflict durationRule constitution :=
  ⟨witness, ⟨duration_applies, Norm.applies_of_no_exceptions rfl trivial, fun c h => no_common_penalty c h.1 (h.2.1 .fine rfl trivial)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same witness against the Covenant. -/
theorem conflict_covenant : GenuineConflict durationRule covenant :=
  ⟨witness, ⟨duration_applies, Norm.applies_of_no_exceptions rfl ⟨.fine, rfl, trivial⟩, fun c h => no_common_penalty c h.1 (h.2 .fine rfl trivial)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The Constitution is the higher norm. That says which norm to apply and does not cure the code. -/
theorem constitution_superior : PrevailsBy .superior constitution durationRule :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

/-- Mitigated under čl. 54 st. 1 tač. 3 the sentence is still at least three years of prison: no penalty of the new law. -/
theorem no_way_out_by_mitigation (c : Penalty) : ¬ ((Law.prison 36 180).allows c ∧ Law.fine.allows c) := by
  intro ⟨h, h'⟩
  cases c with
  | fine => exact h
  | prison _ => exact h'

/-- If the law with a set duration only expired, both rules order the old law. -/
theorem no_collision_if_only_expired (s : Trial) (h : s.new = none) (hp : ∃ c, s.old.allows c) : ¬ Collide durationRule constitution s := by
  obtain ⟨c, hc⟩ := hp
  intro hx
  refine hx.2.2 c ⟨hc, ?_, fun _ => hc⟩
  intro n hn
  rw [h] at hn
  cases hn

/-- Čl. 9 st. 3 if its words meant only that expiry does not free the offender. -/
def durationRuleExpiryOnly : Norm Trial Penalty :=
  { durationRule with scope := fun s => s.setDuration = true ∧ s.new = none }

theorem no_collision_if_expiry_only (s : Trial) (hp : ∃ c, s.old.allows c) : ¬ Collide durationRuleExpiryOnly constitution s := by
  intro h
  exact no_collision_if_only_expired s h.1.1.2 hp ⟨⟨h.1.1.1, h.1.2⟩, h.2.1, h.2.2⟩

/-- Constitution čl. 110 st. 3 if a milder new law only lifted the order to apply the old one. -/
def constitutionOnlyLifts : Norm Trial Penalty :=
  { source := constitutionSource
    scope := fun _ => True
    exceptions := [{ source := constitutionSource, holds := NewMilder }]
    deontic := .duty fun s c => s.old.allows c }

theorem no_collision_if_only_lifted (s : Trial) (hp : ∃ c, s.old.allows c) : ¬ Collide durationRule constitutionOnlyLifts s := by
  obtain ⟨c, hc⟩ := hp
  exact fun h => h.2.2 c ⟨hc, hc⟩

/-- The Covenant if it bound only the state as a party: it asks nothing of the sentence. -/
def covenantBindsOnlyState : Norm Trial Penalty :=
  { covenant with deontic := .duty fun _ _ => True }

theorem no_collision_if_covenant_binds_only_state (s : Trial) (hp : ∃ c, s.old.allows c) : ¬ Collide durationRule covenantBindsOnlyState s := by
  obtain ⟨c, hc⟩ := hp
  exact fun h => h.2.2 c ⟨hc, trivial⟩

/-- If the law with a set duration itself lets the milder law in, čl. 9 st. 3 steps back. -/
theorem no_collision_if_provided_otherwise (s : Trial) (h : s.providesOtherwise = true) : ¬ Collide durationRule constitution s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih3501
